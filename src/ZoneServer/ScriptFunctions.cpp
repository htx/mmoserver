/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html

This library is free software; you can redistribute it and/or
modify it under the terms of the GNU Lesser General Public
License as published by the Free Software Foundation; either
version 2.1 of the License, or (at your option) any later version.

This library is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Lesser General Public License for more details.

You should have received a copy of the GNU Lesser General Public
License along with this library; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA
---------------------------------------------------------------------------------------
*/

#include "ScriptFunctions.h"

#include "AttackableCreature.h"
#include "AttackableStaticNpc.h"
#include "Badge.h"
#include "CharSheetManager.h"
#include "Container.h"
#include "ContainerManager.h"
#include "Datapad.h"
#include "EntertainerManager.h"
#include "FactionManager.h"
#include "Inventory.h"
#include "Item.h"
#include "NonPersistentItemFactory.h"
#include "NonPersistentNpcFactory.h"
#include "NPCObject.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "SkillManager.h"
#include "SpatialIndexManager.h"
#include "TradeManager.h"
#include "Tutorial.h"
#include "WaypointObject.h"
#include "WorldManager.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/logger.h"

#include <cmath>
#include <cstring>
#include <memory>
#include <sstream>
#include <vector>

#include <cppconn/resultset.h>
#include <cppconn/resultset_metadata.h>

namespace {

//=============================================================================
//
// What a function gets, and gives
//

std::wstring wide(const std::string& utf8)
{
    std::wstring text;
    for(size_t i = 0; i < utf8.size();)
    {
        const unsigned char first = static_cast<unsigned char>(utf8[i++]);
        uint32_t code = first < 0x80 ? first : first < 0xE0 ? first & 0x1F : first < 0xF0 ? first & 0x0F : first & 0x07;
        for(int more = first < 0xC0 ? 0 : first < 0xE0 ? 1 : first < 0xF0 ? 2 : 3; more > 0 && i < utf8.size(); --more)
        {
            code = (code << 6) | (static_cast<unsigned char>(utf8[i++]) & 0x3F);
        }
        // the client's strings are 16 bits a character
        text += static_cast<wchar_t>(code > 0xFFFF ? L'?' : code);
    }
    return text;
}

class Values
{
public:
    Values(const DotNetValue* values, int32_t count) : mValues(values), mCount(count) {}

    uint64		id(int32_t i) const { return at(i).integer; }
    int32		integer(int32_t i) const { return static_cast<int32>(static_cast<int64_t>(at(i).integer)); }
    float		number(int32_t i) const { return static_cast<float>(at(i).number); }
    bool		yes(int32_t i) const { return at(i).integer != 0; }
    std::string	text(int32_t i) const { return at(i).text ? at(i).text : ""; }

    Object*		object(int32_t i) const { return id(i) ? gWorldManager->getObjectById(id(i)) : NULL; }
    template<typename T>
    T*			as(int32_t i) const { return dynamic_cast<T*>(object(i)); }

    // The eight fields of Message (src/Scripting/Objects.cs).
    ::common::OutOfBand message(int32_t i) const
    {
        ::common::ProsePackage prose(text(i), text(i + 1));
        prose.tu_custom_string = wide(text(i + 2));
        prose.tt_custom_string = wide(text(i + 3));
        prose.to_custom_string = wide(text(i + 4));
        prose.to_stf_file = text(i + 5);
        prose.to_stf_label = text(i + 6);
        prose.di_integer = integer(i + 7);
        return ::common::OutOfBand(prose);
    }

private:
    const DotNetValue& at(int32_t i) const
    {
        static const DotNetValue nothing = {};
        return i < mCount ? mValues[i] : nothing;
    }

    const DotNetValue*	mValues;
    int32_t				mCount;
};

struct Answer
{
    explicit Answer(DotNetValue& value) : value(value) {}

    void operator=(uint64 id) { value.kind = DotNetValue::Integer; value.integer = id; }
    void operator=(int32 number) { *this = static_cast<uint64>(static_cast<int64_t>(number)); }
    void operator=(bool yes) { *this = static_cast<uint64>(yes ? 1 : 0); }
    void operator=(float number) { value.kind = DotNetValue::Number; value.number = number; }
    void operator=(const std::string& text)
    {
        kept = text;
        value.kind = DotNetValue::Text;
        value.text = kept.c_str();
    }

    DotNetValue&		value;
    static std::string	kept;
};
std::string Answer::kept;

typedef void (*Function)(const Values& in, Answer& out);
struct Named
{
    const char*	name;
    Function	function;
};

Database* database()
{
    return gWorldManager->getDatabase();
}

Tutorial* tutorialOf(const Values& in)
{
    PlayerObject* player = in.as<PlayerObject>(0);
    return player ? player->getTutorial() : NULL;
}

void removeWaypoint(PlayerObject* player, const std::string& name)
{
    Datapad* datapad = player->getDataPad();
    WaypointObject* waypoint = datapad ? datapad->getWaypointByName(name.c_str()) : NULL;
    if(waypoint)
    {
        gObjectFactory->deleteObjectFromDB(waypoint);
        gWorldManager->destroyObject(waypoint);
    }
}

//=============================================================================
//
// The functions. The first value is what it is about.
//

const Named kFunctions[] = {
    // the zone
    {"players", [] (const Values&, Answer& out) {
        std::ostringstream ids;
        for(const auto& entry : *gWorldManager->getPlayerAccMap())
        {
            ids << entry.second->getId() << ' ';
        }
        out = ids.str();
    }},
    {"tell_all", [] (const Values& in, Answer&) { gWorldManager->zoneSystemMessage(wide(in.text(0))); }},
    {"weather", [] (const Values& in, Answer&) {
        gWorldManager->updateWeather(in.number(1), in.number(2), in.number(3), static_cast<uint32>(in.integer(0)));
    }},
    {"database", [] (const Values&, Answer& out) { out = std::string(database()->galaxy()); }},
    {"query", [] (const Values& in, Answer&) {
        const uint64 query = in.id(0);
        database()->executeAsyncSql(in.text(1), [query] (DatabaseResult* result) {
            std::vector<std::unique_ptr<std::string> > texts;
            int32_t columns = 0;
            if(result && result->getResultSet())
            {
                sql::ResultSet& rows = *result->getResultSet();
                columns = static_cast<int32_t>(rows.getMetaData()->getColumnCount());
                while(rows.next())
                {
                    for(int32_t column = 1; column <= columns; ++column)
                    {
                        const sql::SQLString text = rows.getString(column);
                        texts.emplace_back(rows.wasNull() ? NULL : new std::string(text.c_str()));
                    }
                }
            }
            std::vector<const char*> cells;
            cells.reserve(texts.size());
            for(const auto& text : texts)
            {
                cells.push_back(text ? text->c_str() : NULL);
            }
            gScriptEngine->dotNet().rows(query, columns, cells);
        });
    }},

    // anything
    {"object_exists", [] (const Values& in, Answer& out) { out = in.object(0) != NULL; }},
    {"object_parent", [] (const Values& in, Answer& out) { out = in.object(0) ? in.object(0)->getParentId() : uint64(0); }},
    {"object_place", [] (const Values& in, Answer& out) {
        const Object* object = in.object(0);
        out = object ? object->mPosition[in.integer(1)] : 0.0f;
    }},
    {"object_destroy", [] (const Values& in, Answer&) {
        if(Object* object = in.object(0))
        {
            gWorldManager->destroyObject(object);
        }
    }},
    {"object_fly_text", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(1);
        if(in.object(0) && player)
        {
            gMessageLib->sendFlyText(in.object(0), player, in.text(2), in.text(3), static_cast<uint8>(in.integer(4)),
                                     static_cast<uint8>(in.integer(5)), static_cast<uint8>(in.integer(6)), static_cast<uint8>(in.integer(7)));
        }
    }},
    {"container_count", [] (const Values& in, Answer& out) {
        int32 count = 0;
        if(Container* container = in.as<Container>(0))
        {
            for(uint64 id : *container->getObjects())
            {
                TangibleObject* item = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(id));
                count += item && item->getPrivateOwner() == in.id(1);
            }
        }
        out = count;
    }},

    // creatures
    {"creature_dead", [] (const Values& in, Answer& out) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        out = !creature || creature->isDead();
    }},
    {"creature_combat", [] (const Values& in, Answer& out) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        out = creature && creature->states.checkState(CreatureState_Combat);
    }},
    {"creature_target", [] (const Values& in, Answer& out) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        out = creature ? creature->getTargetId() : uint64(0);
    }},
    {"creature_points", [] (const Values& in, Answer& out) {
        static const uint8 bars[] = {HamBar_Health, HamBar_Action, HamBar_Mind};
        CreatureObject* creature = in.as<CreatureObject>(0);
        out = creature && in.id(1) < 3 ? creature->getHam()->getPropertyValue(bars[in.id(1)], HamProperty_CurrentHitpoints) : 0;
    }},
    {"creature_say", [] (const Values& in, Answer&) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        PlayerObject* player = in.as<PlayerObject>(1);
        if(creature && (player ? player->isConnected() : !in.id(1)))
        {
            gMessageLib->SendSpatialChat(creature, wide(in.text(2)), player, 0, 0x32, in.yes(3) ? kSocialChatShout : kSocialChatNone);
        }
    }},
    {"creature_say_message", [] (const Values& in, Answer&) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        PlayerObject* player = in.as<PlayerObject>(1);
        if(creature && (player ? player->isConnected() : !in.id(1)))
        {
            gMessageLib->SendSpatialChat(creature, in.message(2), player);
        }
    }},
    {"creature_animate", [] (const Values& in, Answer&) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        PlayerObject* player = in.as<PlayerObject>(1);
        if(creature && player)
        {
            gMessageLib->sendCreatureAnimation(creature, in.text(2), player);
        }
        else if(creature && !in.id(1))
        {
            gMessageLib->sendCreatureAnimation(creature, in.text(2));
        }
    }},
    {"creature_gesture", [] (const Values& in, Answer&) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        PlayerObject* player = in.as<PlayerObject>(1);
        if(!creature || !player)
        {
            return;
        }
        if(in.id(3) && creature->getTargetId() != in.id(3))
        {
            creature->setTarget(in.id(3));
            gMessageLib->sendTargetUpdateDeltasCreo6(creature);
        }
        gMessageLib->sendCreatureAnimation(creature, gWorldManager->getNpcConverseAnimation(static_cast<uint32>(in.integer(2))), player);
    }},
    {"creature_effect", [] (const Values& in, Answer&) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        PlayerObject* player = in.as<PlayerObject>(1);
        if(creature && player && player->isConnected())
        {
            gMessageLib->sendPlayClientEffectObjectMessage(in.text(2), "", creature, player);
        }
    }},
    {"creature_kill", [] (const Values& in, Answer&) {
        if(CreatureObject* creature = in.as<CreatureObject>(0))
        {
            creature->die();
        }
    }},
    {"creature_attackable", [] (const Values& in, Answer&) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        PlayerObject* player = in.as<PlayerObject>(1);
        if(creature && player)
        {
            creature->togglePvPStateOn(CreaturePvPStatus_Attackable);
            gMessageLib->sendUpdatePvpStatus(creature, player);
        }
    }},

    // players
    {"player_name", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = std::string(player ? player->getFirstName().getAnsi() : "");
    }},
    {"player_connected", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->isConnected();
    }},
    {"player_ready", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->isConnected() && player->getReady();
    }},
    {"player_tell", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(player && player->isConnected())
        {
            gMessageLib->SendSystemMessage(wide(in.text(1)), player);
        }
    }},
    {"player_tell_message", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(player && player->isConnected())
        {
            gMessageLib->SendSystemMessage(in.message(1), player);
        }
    }},
    {"player_sound", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            gMessageLib->sendPlayMusicMessage(static_cast<uint32>(in.integer(1)), player);
        }
    }},
    {"player_commands", [] (const Values& in, Answer& out) {
        std::string names;
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            for(uint32 command : *player->getSkillCommands())
            {
                names += gSkillManager->getSkillCmdById(command).getAnsi();
                names += '\n';
            }
        }
        out = names;
    }},
    // For good: beside the skills' own commands (character_learned_commands). As in
    // everything a player is given here, the last value tells that the database has it already.
    {"player_learn", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const std::string command = in.text(1);
        if(!player || gSkillManager->getSkillCmdIdByName(command.c_str()) <= 0 || !player->mLearnedCommands.insert(command).second)
        {
            out = false;
            return;
        }
        if(!in.yes(2))
        {
            std::stringstream sql;
            sql << "INSERT IGNORE INTO " << database()->galaxy() << ".character_learned_commands (character_id, command) VALUES ("
                << player->getId() << ",'" << database()->escapeString(command) << "')";
            database()->executeAsyncSql(sql);
        }
        player->prepareSkillCommands();
        gMessageLib->sendSkillCmdDeltasPLAY_9(player);
        out = true;
    }},
    {"player_skill_mod", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const std::string name = in.text(1);
        int32 value = 0;
        if(player)
        {
            for(const auto& mod : *player->getSkillMods())
            {
                if(name == gSkillManager->getSkillModById(mod.first).getAnsi())
                {
                    value = mod.second;
                }
            }
        }
        out = value;
    }},
    {"player_skill_points", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player ? static_cast<int32>(player->getSkillPointsLeft()) : 0;
    }},
    {"player_performing", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const bool music = player && player->getPerformingState() == PlayerPerformance_Music;
        const bool dance = player && player->getPerformingState() == PlayerPerformance_Dance;
        const PerformanceStruct* going = music || dance ? static_cast<const PerformanceStruct*>(player->getPerformance()) : NULL;
        out = going ? std::string(music ? "music:" : "dance:") + going->performanceName : std::string();
    }},
    {"player_pay", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->getInventory() && player->getInventory()->updateCredits(in.integer(1), in.yes(2));
    }},
    {"player_experience", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const uint32 type = gSkillManager->getXPTypeIdByName(in.text(1));
        if(player && type)
        {
            gSkillManager->addExperience(type, in.integer(2), player, false, in.yes(3));
        }
    }},
    {"player_experience_room", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const uint32 type = gSkillManager->getXPTypeIdByName(in.text(1));
        out = player && type ? gSkillManager->experienceRoom(type, in.integer(2), player) : 0;
    }},
    {"player_standing", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const uint32 faction = gCharSheetManager->getFactionIdByName(in.text(1).c_str());
        out = player && faction ? gFactionManager->standing(player, faction) : 0;
    }},
    {"player_standing_add", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            gFactionManager->adjustStanding(player, in.text(1), in.integer(2), in.yes(3));
        }
    }},
    {"player_standing_room", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const uint32 faction = gCharSheetManager->getFactionIdByName(in.text(1).c_str());
        out = player && faction ? gFactionManager->standingRoom(player, faction, in.integer(2)) : 0;
    }},
    {"player_badge", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        Badge* badge = gCharSheetManager->getBadgeByName(in.text(1).c_str());
        out = player && badge && !player->checkBadges(badge->getId());
        if(out.value.integer)
        {
            player->addBadge(badge->getId(), in.yes(2));
        }
    }},
    // On this planet if none is named. In its place if there is one of that name.
    {"player_waypoint", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const std::string planet = in.text(2).empty() ? gWorldManager->getPlanetNameThis() : in.text(2);
        const int32 planetId = gWorldManager->getPlanetIdByName(planet.c_str());
        if(player && player->getDataPad() && planetId >= 0)
        {
            removeWaypoint(player, in.text(1));
            player->getDataPad()->requestNewWaypoint(BString(in.text(1).c_str()), glm::vec3(in.number(3), in.number(4), in.number(5)),
                                                     static_cast<uint16>(planetId), static_cast<uint8>(in.integer(6)));
        }
    }},
    {"player_waypoint_remove", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            removeWaypoint(player, in.text(1));
        }
    }},
    // An item that is in the inventory in the database, but not here yet.
    {"player_item_ready", [] (const Values& in, Answer&) {
        if(in.as<PlayerObject>(0))
        {
            gObjectFactory->createIteminInventory(gTradeManager, in.id(1), TanGroup_Item);
        }
    }},
    {"player_room", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->getInventory() && player->getInventory()->checkSlots(static_cast<uint8>(in.integer(1)));
    }},
    {"player_has", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->getInventory() && player->getInventory()->itemExist(static_cast<uint32>(in.integer(1)), static_cast<uint32>(in.integer(2)));
    }},
    {"player_give", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(player && player->getInventory())
        {
            gObjectFactory->requestNewDefaultItem(player->getInventory(), static_cast<uint32>(in.integer(1)), static_cast<uint32>(in.integer(2)),
                                                  player->getInventory()->getId(), 99, glm::vec3(), "");
        }
    }},
    {"player_move", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(!player)
        {
            return;
        }
        player->mPosition = glm::vec3(in.number(2), in.number(3), in.number(4));
        player->setParentId(in.id(1));
        if(in.id(1))
        {
            gMessageLib->sendDataTransformWithParent053(player);
            gMessageLib->sendUpdateTransformMessageWithParent(player);
            return;
        }
        gMessageLib->sendDataTransform053(player);
        gMessageLib->sendUpdateTransformMessage(player);
        if(player->checkIfMounted() && player->getMount())
        {
            player->getMount()->mPosition = player->mPosition;
            gMessageLib->sendDataTransform053(player->getMount());
            gMessageLib->sendUpdateTransformMessage(player->getMount());
        }
    }},
    // What the client's quest journal shows: rows that are on, rows that are done, and
    // quests of the client's lists, each "name active completed done number".
    {"player_journal", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(!player)
        {
            return;
        }
        QuestJournal journal;
        std::istringstream active(in.text(1)), completed(in.text(2)), quests(in.text(3));
        for(uint32 row; active >> row;)
        {
            QuestJournal::setRow(journal.active, row);
        }
        for(uint32 row; completed >> row;)
        {
            QuestJournal::setRow(journal.completed, row);
        }
        std::string name;
        for(QuestJournal::Quest quest; quests >> name >> quest.active >> quest.completed >> quest.done >> quest.number;)
        {
            quest.crc = BString(name.c_str()).getCrc();
            journal.quests.push_back(quest);
        }
        gMessageLib->sendQuestJournalUpdate(player, journal);
    }},
    {"player_hud", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            const BString element(in.text(1).c_str());
            in.yes(2) ? gMessageLib->sendEnableHudElement(player, element) : gMessageLib->sendDisableHudElement(player, element);
        }
    }},
    {"player_holocron", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            gMessageLib->sendOpenHolocron(player);
        }
    }},
    {"player_ask_report", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            gMessageLib->sendUpdateTutorialRequest(player, BString(in.text(1).c_str()));
        }
    }},

    // NPCs and items
    {"npc_create", [] (const Values& in, Answer& out) {
        ScriptFunctions::Spawn spawn;
        spawn.cell = in.id(1);
        spawn.position = glm::vec3(in.number(2), in.number(3), in.number(4));
        spawn.facing = in.number(5);
        spawn.seated = in.yes(6);
        spawn.owner = in.id(7);
        out = ScriptFunctions::Instance().createNpc(in.id(0), spawn);
    }},
    {"npc_carry", [] (const Values& in, Answer&) {
        ScriptFunctions::Instance().carry(in.id(0), static_cast<uint32>(in.integer(1)), in.id(2));
    }},
    {"item_type", [] (const Values& in, Answer& out) {
        Item* item = in.as<Item>(0);
        out = item ? static_cast<int32>(item->getItemType()) : 0;
    }},
    {"item_remove", [] (const Values& in, Answer&) {
        Item* item = in.as<Item>(0);
        TangibleObject* holder = item ? dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(item->getParentId())) : NULL;
        if(holder)
        {
            gContainerManager->deleteObject(item, holder);
        }
    }},

    // The tutorial's state, which the station's NPCs and terminals look at
    // too (Tutorial).
    {"tutorial_step", [] (const Values& in, Answer& out) {
        Tutorial* tutorial = tutorialOf(in);
        out = tutorial ? static_cast<int32>(tutorial->getSubState()) : 0;
    }},
    {"tutorial_set_step", [] (const Values& in, Answer&) {
        if(Tutorial* tutorial = tutorialOf(in))
        {
            tutorial->setSubState(static_cast<uint32>(in.integer(1)));
        }
    }},
    {"tutorial_state", [] (const Values& in, Answer& out) {
        Tutorial* tutorial = tutorialOf(in);
        out = tutorial ? static_cast<int32>(tutorial->getState()) : 0;
    }},
    {"tutorial_room", [] (const Values& in, Answer& out) {
        Tutorial* tutorial = tutorialOf(in);
        out = tutorial ? static_cast<int32>(tutorial->getRoom()) : 0;
    }},
    // The client's planet selection, from which the player leaves.
    {"tutorial_destinations", [] (const Values& in, Answer&) {
        if(Tutorial* tutorial = tutorialOf(in))
        {
            tutorial->sendStartingLocationList();
        }
    }},
    {"tutorial_profession", [] (const Values& in, Answer& out) {
        Tutorial* tutorial = tutorialOf(in);
        out = std::string(tutorial ? tutorial->getStartingProfession().getAnsi() : "");
    }},
};

const int32_t kCount = static_cast<int32_t>(sizeof(kFunctions) / sizeof(kFunctions[0]));

}

//=============================================================================

ScriptFunctions& ScriptFunctions::Instance()
{
    static ScriptFunctions instance;
    return instance;
}

int32_t ScriptFunctions::find(const char* name)
{
    for(int32_t i = 0; i < kCount; ++i)
    {
        if(std::strcmp(kFunctions[i].name, name) == 0)
        {
            return i;
        }
    }
    return -1;
}

int32_t ScriptFunctions::call(int32_t function, const DotNetValue* values, int32_t count, DotNetValue* answer)
{
    Answer out(*answer);
    try
    {
        if(function < 0 || function >= kCount)
        {
            out = std::string("no such function");
            return 0;
        }
        kFunctions[function].function(Values(values, count), out);
        return 1;
    }
    catch(const std::exception& error)
    {
        out = std::string(kFunctions[function].name) + ": " + error.what();
        return 0;
    }
}

//=============================================================================

uint64 ScriptFunctions::createNpc(uint64 templateId, const Spawn& spawn)
{
    const uint64 id = gWorldManager->getRandomNpNpcIdSequence();
    if(id)
    {
        mSpawns[id] = spawn;
        if(spawn.owner)
        {
            mPrivate[id] = spawn.owner;
        }
        gNonPersistentNpcFactory->requestNpcObject(this, templateId, id, spawn.cell, spawn.position,
                                                   glm::quat(std::cos(spawn.facing / 2.0f), 0.0f, std::sin(spawn.facing / 2.0f), 0.0f), 0);
    }
    return id;
}

void ScriptFunctions::carry(uint64 npcId, uint32 itemType, uint64 ownerId)
{
    const uint64 id = gWorldManager->getRandomNpId();
    if(id)
    {
        mCarried[id] = Carried{npcId, ownerId};
        NonPersistentItemFactory::Instance()->requestObject(this, itemType, id);
    }
}

void ScriptFunctions::handleObjectReady(Object* object)
{
    if(!object)
    {
        return;
    }
    const auto carried = mCarried.find(object->getId());
    if(carried != mCarried.end())
    {
        const Carried into = carried->second;
        mCarried.erase(carried);
        gWorldManager->addObject(object, true);
        CreatureObject* npc = dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(into.npc));
        Inventory* inventory = npc ? dynamic_cast<Inventory*>(npc->getEquipManager()->getEquippedObject(CreatureEquipSlot_Inventory)) : NULL;
        if(!inventory)
        {
            gWorldManager->destroyObject(object);
            return;
        }
        inventory->addObjectSecure(object);
        object->setParentId(inventory->getId());
        return;
    }

    NPCObject* npc = dynamic_cast<NPCObject*>(object);
    const auto wanted = mSpawns.find(object->getId());
    if(!npc || wanted == mSpawns.end())
    {
        gWorldManager->destroyObject(object);		// nobody waits for it any more
        return;
    }
    const Spawn spawn = wanted->second;
    mSpawns.erase(wanted);

    npc->setParentId(spawn.cell);
    npc->setCellIdForSpawn(spawn.cell);
    npc->setPrivateOwner(spawn.owner);
    npc->mPosition = spawn.position;
    npc->setSpawnPosition(spawn.position);
    npc->mDirection = npc->getSpawnDirection();
    npc->storeDefaultDirection();
    npc->setRespawnDelay(0);
    if(dynamic_cast<AttackableCreature*>(npc) || dynamic_cast<AttackableStaticNpc*>(npc))
    {
        npc->respawn();		// into the world, and to the NPCs' AI
    }
    else
    {
        if(spawn.seated)
        {
            npc->states.setPosture(CreaturePosture_Sitting);
            npc->states.toggleActionOn(CreatureState_SittingOnChair);
        }
        gSpatialIndexManager->createInWorld(npc);
    }
    gScriptEngine->raiseEvent(ScriptEvent("npc_ready", npc->getId()));
}

void ScriptFunctions::removeOwnedBy(PlayerObject* player)
{
    for(auto it = mPrivate.begin(); it != mPrivate.end();)
    {
        if(it->second != player->getId())
        {
            ++it;
            continue;
        }
        const uint64 id = it->first;
        it = mPrivate.erase(it);
        mSpawns.erase(id);
        if(Object* object = gWorldManager->getObjectById(id))
        {
            player->removeDefenderAndUpdateList(id);
            gWorldManager->destroyObject(object);
        }
    }
}
