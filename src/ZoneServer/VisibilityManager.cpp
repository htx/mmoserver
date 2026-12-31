/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2026 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "VisibilityManager.h"

#include <ctime>

#include "AttackableCreature.h"
#include "BountyManager.h"
#include "CompanionObject.h"
#include "Feuds.h"
#include "NPCObject.h"
#include "PlayerObject.h"
#include "SpatialIndexManager.h"
#include "WorldManager.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/EachRow.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/logger.h"
#include "Utils/Scheduler.h"

VisibilityManager* VisibilityManager::mSingleton = nullptr;

namespace
{
// How often a Jedi's place is written down, and those of all are read; and when he counts as gone.
const int kEvery = 10;
const int kGone = 45;

int64 now()
{
    return static_cast<int64>(time(NULL));
}
} // namespace

VisibilityManager::VisibilityManager(Database* database) : mDatabase(database)
{
    _readRules();
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &VisibilityManager::_process), 7, 1000, NULL);
}

void VisibilityManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new VisibilityManager(database);
    }
}

void VisibilityManager::_readRules()
{
    eachRow(mDatabase, std::string("SELECT name, value FROM ") + mDatabase->galaxy() + ".jedi_settings", [this] (const sql::ResultSet& row)
    {
        mSettings[row.getString(1).c_str()] = row.getDouble(2);
    });
    const common::VisibilityRules usual;
    mRules.most = setting("visibility_most", usual.most);
    mRules.listed = setting("visibility_listed", usual.listed);
    mRules.fades = setting("visibility_fades_seconds", usual.fades);
    mRules.range = setting("visibility_range", usual.range);
    mRules.saber = setting("visibility_saber", usual.saber);
    mRules.fight = setting("visibility_fight", usual.fight);
    mRules.power = setting("visibility_power", usual.power);
}

double VisibilityManager::setting(const std::string& name, double otherwise) const
{
    const auto known = mSettings.find(name);
    return known != mSettings.end() ? known->second : otherwise;
}

//=============================================================================
// showing himself
//=============================================================================

// "All PCs and all non-animal NPCs that observe a Jedi ... observed as defined as within 32 meters" (the game's help, April 2005).
bool VisibilityManager::_counts(PlayerObject* jedi, Object* viewer)
{
    CreatureObject* creature = dynamic_cast<CreatureObject*>(viewer);
    if (!creature || creature == jedi || creature->isDead() || creature->isIncapacitated() || dynamic_cast<CompanionObject*>(creature))
    {
        return false;
    }
    if (dynamic_cast<PlayerObject*>(creature))
    {
        return true;
    }
    if (creature->getCreoGroup() == CreoGroup_AttackableObject || !dynamic_cast<NPCObject*>(creature))
    {
        return false;
    }
    // Townspeople are people; of those that can be fought it is written down.
    return !dynamic_cast<AttackableCreature*>(creature)
        || (creature->hasInternalAttribute("creature_humanoid") && creature->getInternalAttribute<std::string>("creature_humanoid") != "0");
}

void VisibilityManager::seen(PlayerObject* jedi, Action action)
{
    static const char* const kNames[] = { "saber", "fight", "power" };
    const double amount = action == Saber ? mRules.saber : action == Fight ? mRules.fight : mRules.power;
    ObjectSet around;
    gSpatialIndexManager->getObjectsInRange(jedi, &around, ObjType_Creature | ObjType_NPC | ObjType_Player, static_cast<float>(mRules.range), true);
    double shares = 0;
    int viewers = 0;
    for (Object* object : around)
    {
        if (_counts(jedi, object))
        {
            ++viewers;
            shares += common::ViewerShare(jedi->getFaction().getAnsi(), dynamic_cast<CreatureObject*>(object)->getFaction().getAnsi());
        }
    }
    if (viewers)
    {
        Self& self = mSelves[jedi->getId()];
        const double before = of(jedi);
        self.value = std::min(before + amount * shares, mRules.most);
        self.at = now();
        if ((before < mRules.listed) != (self.value < mRules.listed))
        {
            LOG(INFO) << "Jedi " << jedi->getId() << " is known to the bounty hunters from now on: " << self.value;
            _save(jedi, self, true);
        }
    }
    gScriptEngine->raiseEvent(ScriptEvent("jedi_seen", jedi->getId()).set("action", kNames[action]).set("viewers", static_cast<double>(viewers)).set("visibility", of(jedi)));
}

double VisibilityManager::of(const PlayerObject* jedi) const
{
    const auto self = mSelves.find(jedi->getId());
    return self != mSelves.end() ? common::VisibilityAfter(mRules, self->second.value, now() - self->second.at) : 0.0;
}

void VisibilityManager::arrives(PlayerObject* player)
{
    const uint64 id = player->getId();
    if (!player->getJediState() || mSelves[id].known)
    {
        return;
    }
    mDatabase->executeAsyncSql(std::string("SELECT value, value_at FROM ") + mDatabase->galaxy() + ".jedi_visibility WHERE character_id = " + std::to_string(id),
        [this, id] (DatabaseResult* result)
        {
            const auto self = mSelves.find(id);
            if (self == mSelves.end() || self->second.known)
            {
                return;
            }
            self->second.known = true;
            if (result && result->getResultSet() && result->getResultSet()->next())
            {
                // What he has done since he came is added to it.
                const sql::ResultSet& row = *result->getResultSet();
                const double since = common::VisibilityAfter(mRules, self->second.value, now() - self->second.at);
                self->second.value = std::min(since + common::VisibilityAfter(mRules, row.getDouble(1), now() - row.getInt64(2)), mRules.most);
                self->second.at = now();
            }
        });
}

void VisibilityManager::leaves(uint64 playerId)
{
    const auto self = mSelves.find(playerId);
    if (self == mSelves.end())
    {
        return;
    }
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId)))
    {
        _save(player, self->second, false);
    }
    mSelves.erase(self);
}

void VisibilityManager::hunted(PlayerObject* jedi)
{
    Self& self = mSelves[jedi->getId()];
    self.value = 0;
    self.at = now();
    self.known = true;
    _save(jedi, self, true);
    mDatabase->executeAsyncSql(std::string("UPDATE ") + mDatabase->galaxy() + ".jedi_visibility SET hunted_at = " + std::to_string(self.at) + " WHERE character_id = "
                               + std::to_string(jedi->getId()));
    const auto mark = mMarks.find(jedi->getId());
    if (mark != mMarks.end())
    {
        mark->second.visibility = 0;
        mark->second.huntedAt = self.at;
    }
}

//=============================================================================
// who knows of him
//=============================================================================

void VisibilityManager::_save(const PlayerObject* player, const Self& self, bool here)
{
    const auto hunted = mMarks.find(player->getId());
    if (!self.known || (self.value <= 0 && hunted == mMarks.end()))
    {
        return;             // nobody has seen him yet, or he has more than is known here
    }
    const glm::vec3 at = player->getWorldPosition();
    mDatabase->executeAsyncSql(std::string("INSERT INTO ") + mDatabase->galaxy() + ".jedi_visibility (character_id, value, value_at, planet_id, x, z, seen_at) VALUES ("
        + std::to_string(player->getId()) + ", " + std::to_string(self.value) + ", " + std::to_string(self.at) + ", " + std::to_string(gWorldManager->getZoneId()) + ", "
        + std::to_string(at.x) + ", " + std::to_string(at.z) + ", " + std::to_string(here ? now() : 0)
        + ") ON DUPLICATE KEY UPDATE value = VALUES(value), value_at = VALUES(value_at), planet_id = VALUES(planet_id), x = VALUES(x), z = VALUES(z), seen_at = VALUES(seen_at)");
}

const JediMark* VisibilityManager::mark(uint64 playerId) const
{
    const auto mark = mMarks.find(playerId);
    return mark != mMarks.end() ? &mark->second : NULL;
}

void VisibilityManager::_readMarks()
{
    // Those who are in the game and visible enough, and all whom somebody hunts.
    const std::string galaxy = std::string(mDatabase->galaxy()) + ".";
    mDatabase->executeAsyncSql(
        "SELECT v.character_id, c.account_id, c.firstname, IFNULL(f.name, ''), l.base_model_string, v.value, v.value_at, v.planet_id, v.x, v.z, v.seen_at, v.hunted_at,"
        " (SELECT COUNT(*) FROM " + galaxy + "character_bounties b WHERE b.target_player = v.character_id),"
        " (SELECT IFNULL(SUM(k.skill_points_required), 0) FROM " + galaxy + "character_skills s INNER JOIN " + galaxy + "skills k ON (k.skill_id = s.skill_id)"
        "   WHERE s.character_id = v.character_id AND k.skill_name REGEXP '^force_(sensitive|discipline)_'),"
        " (SELECT IFNULL(MAX(IF(k.skill_name LIKE '%\\_novice', 0, IF(k.skill_name LIKE '%\\_master', 11, CAST(RIGHT(k.skill_name, 2) AS SIGNED)))), -1) FROM " + galaxy
        + "character_skills s INNER JOIN " + galaxy + "skills k ON (k.skill_id = s.skill_id) WHERE s.character_id = v.character_id AND k.skill_name LIKE 'force\\_rank\\_%')"
        " FROM " + galaxy + "jedi_visibility v INNER JOIN " + galaxy + "characters c ON (c.id = v.character_id AND c.archived = 0) INNER JOIN " + galaxy
        + "character_appearance l ON (l.character_id = c.id) LEFT JOIN " + galaxy + "character_attributes a ON (a.character_id = c.id) LEFT JOIN " + galaxy
        + "faction f ON (f.id = a.faction_id) WHERE (v.seen_at > " + std::to_string(now() - kGone) + " AND v.value > 0) OR EXISTS (SELECT 1 FROM " + galaxy
        + "character_bounties b WHERE b.target_player = v.character_id)",
        [this] (DatabaseResult* result) { _marks(result); });
}

void VisibilityManager::_marks(DatabaseResult* result)
{
    if (!result || !result->getResultSet())
    {
        return;
    }
    std::map<uint64, JediMark> marks;
    const int64 time = now();
    for (sql::ResultSet& row = *result->getResultSet(); row.next(); )
    {
        JediMark mark;
        mark.id = row.getUInt64(1);
        mark.account = row.getUInt(2);
        mark.name = row.getString(3).c_str();
        mark.side = row.getString(4).c_str();
        mark.model = row.getString(5).c_str();
        mark.visibility = common::VisibilityAfter(mRules, row.getDouble(6), time - row.getInt64(7));
        mark.planet = row.getUInt(8);
        mark.x = static_cast<float>(row.getDouble(9));
        mark.z = static_cast<float>(row.getDouble(10));
        mark.online = row.getInt64(11) > time - kGone;
        mark.huntedAt = row.getInt64(12);
        mark.hunters = row.getInt(13);
        mark.points = row.getInt(14);
        mark.rank = row.getInt(15);
        // Who is here is known better.
        if (PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(mark.id)))
        {
            const glm::vec3 at = player->getWorldPosition();
            mark.planet = gWorldManager->getZoneId();
            mark.x = at.x;
            mark.z = at.z;
            mark.online = player->isConnected();
            mark.visibility = of(player);
        }
        marks[mark.id] = mark;
    }
    mMarks.swap(marks);
    mKnows = true;
}

bool VisibilityManager::_process(uint64, void*)
{
    gFeuds->process();
    ++mSeconds;
    if (mSeconds % 60 == 0)
    {
        _readRules();
    }
    if (mSeconds % kEvery == 0)
    {
        for (const auto& self : mSelves)
        {
            PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(self.first));
            if (player && player->isConnected())
            {
                _save(player, self.second, true);
            }
        }
    }
    if (mSeconds % kEvery == kEvery / 2)
    {
        _readMarks();
    }
    return true;
}
