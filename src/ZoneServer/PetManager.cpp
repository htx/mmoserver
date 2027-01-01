/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2010 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#include "PetManager.h"

#include "Companions.h"
#include "Datapad.h"
#include "Followers.h"
#include "Heightmap.h"
#include "LairObject.h"
#include "NonPersistentNpcFactory.h"
#include "PlayerObject.h"
#include "SkillManager.h"
#include "StateManager.h"
#include "WorldConfig.h"
#include "WorldManager.h"

#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/EachRow.h"
#include "Utils/logger.h"
#include "Utils/rand.h"
#include "Utils/Scheduler.h"

#include <cppconn/resultset.h>

#include <algorithm>
#include <cmath>
#include <ctime>
#include <sstream>

using pets::now;
using pets::say;

PetManager* PetManager::mSingleton = NULL;

namespace {
const uint64 kPeriod = 500;
const uint64 kSaveEvery = 300000;
const uint64 kLooksEvery = 5000;		// at how they grow
const uint64 kLiesFor = 240000;			// "will autostore in 4 minutes if not revived" (notes of publish 5)

const uint32 kNoviceHandler = 338;

std::vector<std::string> split(const std::string& text, char at)
{
    std::vector<std::string> parts;
    std::stringstream stream(text);
    for (std::string part; std::getline(stream, part, at);)
    {
        parts.push_back(part);
    }
    return parts;
}

double numberIn(const PetLines& lines, const char* name, double otherwise = 0)
{
    const auto line = lines.find(name);
    return line != lines.end() ? atof(line->second.c_str()) : otherwise;
}
}

//=============================================================================

void PetManager::Init(Database* database)
{
    if (!mSingleton)
    {
        mSingleton = new PetManager(database);
    }
}

PetManager::PetManager(Database* database) : mDatabase(database)
{
    const std::string galaxy = std::string(database->galaxy()) + ".";
    eachRow(database, "SELECT name, value FROM " + galaxy + "pet_settings", [this] (const sql::ResultSet& row) {
        mRules.set(row.getString(1).c_str(), row.getDouble(2));
    });
    eachRow(database, "SELECT body, least_size, most_size, run, gallop FROM " + galaxy + "pet_mounts", [this] (const sql::ResultSet& row) {
        mMounts[row.getString(1).c_str()] = PetMount{static_cast<float>(row.getDouble(2)), static_cast<float>(row.getDouble(3)),
            static_cast<float>(row.getDouble(4)), static_cast<float>(row.getDouble(5))};
    });
    eachRow(database, "SELECT kind, name, device, babies, speed, size FROM " + galaxy + "pet_kinds", [this] (const sql::ResultSet& row) {
        const NpcTemplates::Npc* creature = gNonPersistentNpcFactory->templateOf(row.getUInt64(1));
        if (!creature)
        {
            LOG(WARNING) << "PetManager: no creature " << row.getUInt64(1);
            return;
        }
        PetKind kind;
        kind.id = row.getUInt64(1);
        kind.name = row.getString(2).c_str();
        kind.device = row.getString(3).c_str();
        kind.babies = row.getDouble(4);
        kind.speed = static_cast<float>(row.getDouble(5));
        kind.size = static_cast<float>(row.getDouble(6));
        kind.model = BString(creature->model).getAnsi();
        kind.species = BString(creature->species).getAnsi();
        kind.level = creature->level;
        kind.machine = creature->machine != 0;
        kind.bodyRadius = creature->bodyRadius;
        kind.bodyLength = creature->bodyLength;
        for (const NpcTemplates::Attribute& line : creature->attributes)
        {
            kind.lines[BString(line.key->name).getAnsi()] = line.value;
        }
        mKinds[kind.id] = kind;
    });
    if (mKinds.empty() || mRules.empty())
    {
        LOG(ERR) << "PetManager: no kinds, nobody can have a pet (has migration 351 run?)";
    }
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &PetManager::_process), 7, kPeriod, NULL);
    LOG(INFO) << "PetManager: " << mKinds.size() << " kinds";
}

const PetKind* PetManager::kind(uint64 id) const
{
    const auto found = mKinds.find(id);
    return found != mKinds.end() ? &found->second : NULL;
}

common::PetKeeper PetManager::_keeperOf(PlayerObject* player) const
{
    // "The tame level is a cap": nothing he wears raises it.
    const int more = player->getSkillModValue(SMod_tame_bonus);
    return common::PetKeeper{player->checkSkill(kNoviceHandler),
        player->getSkillModValue(SMod_tame_level) - player->getAddedSkillMod(SMod_tame_level),
        player->getSkillModValue(SMod_tame_non_aggro) + more, player->getSkillModValue(SMod_tame_aggro) + more,
        player->getSkillModValue(SMod_keep_creature) - player->getAddedSkillMod(SMod_keep_creature), player->getSkillModValue(SMod_stored_pets)};
}

//=============================================================================
//
// What it is like now.

int PetManager::_steps(const PetData& data) const
{
    return data.cycles.steps(common::PetCycles::cycleAt(data.tamedAt, time(NULL), mRules["grow_hours"]));
}

int PetManager::_lastRideable(const PetKind& kind, const PetData& data) const
{
    int last = -1;
    if (const PetMount* mount = _mountOf(kind))
    {
        const double adult = numberIn(data.own, "size", kind.size);
        for (int steps = 0; steps <= common::kPetGrownSteps; ++steps)
        {
            const double size = common::PetSize(adult, mRules["baby_size"], steps);
            last = size >= mount->leastSize - 0.001 && size <= mount->mostSize + 0.001 ? steps : last;
        }
    }
    return last;
}

PetFigures PetManager::figuresOf(const PetKind& kind, const PetData& data) const
{
    PetLines lines = kind.lines;
    for (const auto& own : data.own)
    {
        lines[own.first] = own.second;
    }
    PetFigures figures;
    figures.steps = _steps(data);
    figures.adultLevel = static_cast<int>(numberIn(data.own, "level", kind.level));
    figures.level = common::PetLevel(figures.adultLevel, figures.steps);
    figures.aggressive = numberIn(lines, "creature_is_aggressive") > 0;
    const double health = numberIn(lines, "creature_health", 500);
    const double pool = (numberIn(lines, "creature_ham_min", health) + numberIn(lines, "creature_ham_max", health)) / 2.0;
    static const char* const pools[] = {"pool_health", "pool_action", "pool_mind"};		// clones have three
    for (int i = 0; i < 3; ++i)
    {
        figures.pools[i] = std::max(1, static_cast<int>(common::PetGrown(numberIn(data.own, pools[i], pool), figures.steps) + 0.5));
    }
    figures.dependable = static_cast<int>(numberIn(data.own, "dependability"));
    figures.colors[0] = static_cast<int>(numberIn(data.own, "color1", -1));
    figures.colors[1] = static_cast<int>(numberIn(data.own, "color2", -1));
    static const char* const stats[] = {"creature_strength", "creature_constitution", "creature_quickness", "creature_stamina", "creature_focus", "creature_willpower"};
    for (int i = 0; i < 6; ++i)
    {
        figures.stats[i] = static_cast<int>(common::PetGrown(numberIn(lines, stats[i], 500), figures.steps));
    }
    figures.minDamage = static_cast<int>(common::PetGrown(numberIn(lines, "creature_damage_min"), figures.steps) + 0.5);
    figures.maxDamage = static_cast<int>(common::PetGrown(numberIn(lines, "creature_damage_max"), figures.steps) + 0.5);
    figures.toHit = static_cast<int>(numberIn(lines, "creature_tohit"));
    figures.seconds = std::max(1.0, numberIn(lines, "creature_attack", 2.0));
    figures.killer = numberIn(lines, "killer") > 0;
    figures.reach = static_cast<float>(numberIn(lines, "creature_damage_max_range", 4));
    figures.ranged = figures.reach >= 20.0f;

    // Before he has said whether it should stop, it stays as large as a mount can be.
    int size = data.sizeSteps >= 0 ? std::min(data.sizeSteps, figures.steps) : figures.steps;
    const int last = _lastRideable(kind, data);
    if (data.sizeSteps < 0 && !data.asked && last >= 0)
    {
        size = std::min(size, last);
    }
    figures.size = common::PetSize(numberIn(data.own, "size", kind.size), mRules["baby_size"], size);
    for (const auto& line : lines)
    {
        if (line.second.empty())
        {
            continue;		// a clone hasn't got what its kind has
        }
        if (line.first.compare(0, 9, "cat_armor") == 0 || line.first.compare(0, 9, "spec_atk_") == 0 || line.first == "armor_rating" || line.first == "creature_tohit")
        {
            figures.lines.insert(line);
        }
    }
    return figures;
}

std::string PetManager::nameOf(const PetKind& kind, const PetData& data) const
{
    return !data.name.empty() ? data.name : _steps(data) < common::kPetGrownSteps ? kind.name + " (baby)" : "";
}

//=============================================================================
//
// From the database and back.

void PetManager::load(PlayerObject* player)
{
    if (!player->getDataPad() || mKinds.empty())
    {
        return;
    }
    const uint64 playerId = player->getId();
    const std::string parent = std::to_string(player->getDataPad()->getId()), time = std::to_string(::time(NULL)),
        seconds = std::to_string(static_cast<int64>(std::max(1.0, mRules["grow_hours"] * 3600.0)));
    // He is logged in: that counts for all he has, whichever zone he comes into, and once however many of them say so.
    mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".pets SET attended = attended + 1, last_attended = GREATEST(0, ? - tamed_at) DIV ?"
        " WHERE parent = ? AND last_attended < GREATEST(0, ? - tamed_at) DIV ?", {time, seconds, parent, time, seconds},
        [this, playerId, parent] (DatabaseResult* result) { _ask(playerId, "parent = ?", parent, 0); });
}

// The pets of which this is so. `instead`: it is the creature that he has tamed.
void PetManager::_ask(uint64 playerId, const std::string& condition, const std::string& value, uint64 instead, bool fresh)
{
    mDatabase->executePreparedAsync(std::string("SELECT * FROM ") + mDatabase->galaxy() + ".pets WHERE " + condition + " ORDER BY nr", {value},
        [this, playerId, instead, fresh] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        AttackableCreature* creature = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(instead));
        while (player && player->getDataPad() && result && result->getResultSet() && result->getResultSet()->next())
        {
            PetData data;
            if (!_read(result, data))
            {
                // It stays in the database: it is there again when its kind is.
                LOG(ERR) << "Pet " << data.nr << " of " << playerId << " is of an unknown kind, " << data.kind;
                continue;
            }
            if (data.parent != player->getDataPad()->getId() || _deviceById(player, petDeviceId(data.nr)))
            {
                continue;
            }
            PetDevice* device = _add(player, data);
            if (device && instead)
            {
                say(player, "device_added");
                const Spot spot = creature ? Spot{creature->mPosition, creature->mDirection, creature->getParentId()} : Spot();
                _callNow(player, device, creature ? &spot : NULL);
            }
            else if (device && fresh)
            {
                say(player, "device_added");
                if (pets::canAct(player) && _whyNotCall(player, device).empty() && !player->checkIfMounted() && !player->states.checkState(CreatureState_Combat))
                {
                    _callNow(player, device);
                }
            }
        }
        if (creature)
        {
            // Who has left finds the pet in his datapad next time.
            if (LairObject* lair = dynamic_cast<LairObject*>(gWorldManager->getObjectById(creature->getLairId())))
            {
                lair->reportedDead(instead);
            }
            gWorldManager->destroyObject(creature);
        }
    });
}

bool PetManager::_read(DatabaseResult* result, PetData& data) const
{
    sql::ResultSet& row = *result->getResultSet();
    const auto text = [&row] (const char* column) { return std::string(row.getString(column).c_str()); };

    data.nr = row.getUInt64("nr");
    data.parent = row.getUInt64("parent");
    data.kind = row.getUInt64("kind");
    data.name = text("name");
    for (const std::string& line : split(text("own"), ';'))
    {
        const size_t is = line.find('=');
        if (is != std::string::npos)
        {
            data.own[line.substr(0, is)] = line.substr(is + 1);
        }
    }
    for (const std::string& word : split(text("words"), '\n'))
    {
        const size_t is = word.find('=');
        if (is != std::string::npos)
        {
            data.words[atoi(word.c_str())] = word.substr(is + 1);
        }
    }
    data.taught = split(text("taught"), '\n');
    data.paid = row.getUInt("paid");
    static const char* const pools[] = {"health", "action", "mind"};
    static const char* const wounds[] = {"health_wounds", "action_wounds", "mind_wounds"};
    for (int i = 0; i < 3; ++i)
    {
        data.pools[i] = row.getInt(pools[i]);
        data.wounds[i] = row.getInt(wounds[i]);
    }
    data.vitality = row.getInt("vitality");
    data.mostVitality = row.getInt("most_vitality");
    data.vitalityAt = row.getInt64("vitality_at");
    data.tamedAt = row.getInt64("tamed_at");
    data.cycles.attended = row.getInt("attended");
    data.cycles.last = row.getInt("last_attended");
    data.sizeSteps = row.getInt("size_steps");
    data.mount = row.getInt("mount") != 0;
    data.asked = row.getInt("asked") != 0;
    data.ranged = row.getInt("ranged") != 0;
    return kind(data.kind) != NULL;
}

// One statement at a time for each: they would overtake each other. What changes meanwhile goes with the next.
void PetManager::_save(PetDevice* device)
{
    if (device->saving)
    {
        device->unsaved = true;
        return;
    }
    _write(device);
}

void PetManager::_write(PetDevice* device)
{
    if (PetObject* pet = _bodyOf(device))
    {
        pet->remember(device->data().pools, device->data().wounds);
    }
    const PetData& data = device->data();
    std::string words, taught;
    for (const auto& word : data.words)
    {
        words += std::to_string(word.first) + "=" + word.second + "\n";
    }
    for (const std::string& word : data.taught)
    {
        taught += word + "\n";
    }
    device->saving = true;
    device->unsaved = false;
    const uint64 id = device->getId();
    // `parent` once more: one that has changed hands since isn't his to write. The cycles are `_attend`'s.
    mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".pets SET name = ?, words = ?, taught = ?, paid = ?, health = ?, action = ?, mind = ?,"
        " health_wounds = ?, action_wounds = ?, mind_wounds = ?, vitality = ?, most_vitality = ?, vitality_at = ?, size_steps = ?, mount = ?, asked = ?, ranged = ?"
        " WHERE nr = ? AND parent = ?",
        {data.name, words, taught, std::to_string(data.paid), std::to_string(data.pools[0]), std::to_string(data.pools[1]), std::to_string(data.pools[2]),
         std::to_string(data.wounds[0]), std::to_string(data.wounds[1]), std::to_string(data.wounds[2]), std::to_string(data.vitality), std::to_string(data.mostVitality),
         std::to_string(data.vitalityAt), std::to_string(data.sizeSteps), std::to_string(data.mount), std::to_string(data.asked), std::to_string(data.ranged),
         std::to_string(data.nr), std::to_string(data.parent)},
        [this, id] (DatabaseResult* result) {
            PetDevice* device = dynamic_cast<PetDevice*>(gWorldManager->getObjectById(id));
            if (!result)
            {
                LOG(ERR) << "Pet " << id << " couldn't be saved";
            }
            if (device)
            {
                device->saving = false;
                if (device->unsaved)
                {
                    _write(device);
                }
            }
        });
}

//=============================================================================
//
// Devices.

std::vector<PetDevice*> PetManager::_devicesOf(PlayerObject* player) const
{
    std::vector<PetDevice*> devices;
    if (Datapad* datapad = player ? player->getDataPad() : NULL)
    {
        for (IntangibleObject* data : *datapad->getData())
        {
            if (PetDevice* device = dynamic_cast<PetDevice*>(data))
            {
                devices.push_back(device);
            }
        }
    }
    return devices;
}

PetDevice* PetManager::_deviceById(PlayerObject* player, uint64 id) const
{
    Datapad* datapad = player ? player->getDataPad() : NULL;
    return datapad ? dynamic_cast<PetDevice*>(datapad->getDataById(id)) : NULL;
}

PetObject* PetManager::_bodyOf(PetDevice* device) const
{
    return device ? dynamic_cast<PetObject*>(gWorldManager->getObjectById(device->getId() + 1)) : NULL;
}

PetDevice* PetManager::deviceOf(PetObject* pet) const
{
    return pet ? dynamic_cast<PetDevice*>(gWorldManager->getObjectById(pet->device())) : NULL;
}

PetDevice* PetManager::_add(PlayerObject* player, const PetData& data)
{
    Datapad* datapad = player->getDataPad();
    PetDevice* device = new PetDevice(kind(data.kind), data);
    device->storedAt = now();
    if (!datapad->addData(device))
    {
        // It stays in the database and is there again when there is room.
        LOG(WARNING) << "Pet " << device->getId() << " doesn't fit into datapad " << datapad->getId();
        delete device;
        return NULL;
    }
    gWorldManager->addObject(device, true);
    gMessageLib->sendCreateInTangible(device, datapad->getId(), player);
    return device;
}

void PetManager::_drawAnew(PetDevice* device)
{
    device->setCustomName(nameOf(device->kind(), device->data()).c_str());
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(device->data().parent - DATAPAD_OFFSET)))
    {
        gMessageLib->sendDestroyObject(device->getId(), player);
        gMessageLib->sendCreateInTangible(device, device->getParentId(), player);
    }
}

void PetManager::destroy(PlayerObject* player, PetDevice* device)
{
    if (!_deviceById(player, device->getId()) || player->getTrade()->isHeld(device))
    {
        return;
    }
    if (PetObject* pet = _bodyOf(device))
    {
        if (!gCompanions.mayStore(player, pet->isFighting(), pet->foughtAt))
        {
            return;
        }
        _store(pet);
    }
    const uint64 id = device->getId(), nr = device->data().nr;
    LOG(INFO) << "Pet " << id << " is released by " << player->getId();
    mDatabase->executePreparedAsync(std::string("DELETE FROM ") + mDatabase->galaxy() + ".pets WHERE nr = ?", {std::to_string(nr)},
        [id] (DatabaseResult* result) { if (!result) LOG(ERR) << "Pet " << id << " couldn't be deleted"; });
    gWorldManager->destroyObject(device);
    say(player, "pet_released");
}

//=============================================================================
//
// Calling and storing.

std::vector<PetObject*> PetManager::calledBy(uint64 playerId) const
{
    std::vector<PetObject*> found;
    const auto called = mCalled.find(playerId);
    if (called != mCalled.end())
    {
        for (uint64 id : called->second)
        {
            if (PetObject* pet = dynamic_cast<PetObject*>(gWorldManager->getObjectById(id)))
            {
                found.push_back(pet);
            }
        }
    }
    return found;
}

// A text of pet_menu, or empty.
std::string PetManager::_whyNotCall(PlayerObject* player, PetDevice* device) const
{
    if (!device || _bodyOf(device) || player->getTrade()->isHeld(device) || player->getTrade()->ItemTradeCheck(device->getId()))
    {
        return "-";
    }
    if (now() < device->wakesAt || gWorldManager->isSpace())
    {
        return "cant_call";
    }
    const common::PetKeeper keeper = _keeperOf(player);
    const PetFigures figures = figuresOf(device->kind(), device->data());
    if (!common::CanControl(mRules, keeper, figures.aggressive, figures.level, figures.adultLevel))
    {
        return keeper.handler ? "cannot_control" : "lack_skill";
    }
    int out = 0, levels = figures.level;
    for (PetObject* pet : calledBy(player->getId()))
    {
        ++out;
        levels += pet->getCL();
    }
    for (const auto& taming : mTamings)
    {
        const CreatureObject* baby = taming.second.player == player->getId() ? dynamic_cast<CreatureObject*>(gWorldManager->getObjectById(taming.first)) : NULL;
        out += baby != NULL;
        levels += baby ? const_cast<CreatureObject*>(baby)->getCL() : 0;
    }
    if (out >= common::PetsCalled(keeper))
    {
        return "too_many";
    }
    // "no more levels at one time than your tame level"
    if (out && levels > keeper.level)
    {
        return "control_exceeded";
    }
    // One mount or vehicle at a time.
    if (device->data().mount && (player->getMount() || hasMountOut(player->getId())))
    {
        return "at_max";
    }
    return "";
}

void PetManager::_call(PlayerObject* player, PetDevice* device)
{
    const uint64 id = device->getId();
    gCompanions.call(player, id, Companions::Kind_Pet, [this, id] (PlayerObject* player) { return _whyNotCall(player, _deviceById(player, id)); },
        [this, id] (PlayerObject* player) {
            if (PetDevice* device = _deviceById(player, id))
            {
                _callNow(player, device);
            }
        });
}

PetObject* PetManager::_callNow(PlayerObject* player, PetDevice* device, const Spot* spot)
{
    if (_bodyOf(device))
    {
        return NULL;
    }
    PetData& data = device->data();
    const PetFigures figures = figuresOf(device->kind(), data);
    PetObject* pet = new PetObject(device, player->getId());
    pet->fitOut(device->kind(), data, figures);

    // "Pets regenerate HAM damage in the datapad" as they do outside (Ham::updateRegenRates).
    const double seconds = (now() - device->storedAt) / 1000.0;
    const float dividers[] = {gWorldConfig->mHealthRegenDivider, gWorldConfig->mActionRegenDivider, gWorldConfig->mMindRegenDivider};
    static const int stats[] = {1, 3, 5};
    for (int i = 0; i < 3; ++i)
    {
        data.pools[i] = data.pools[i] < 0 ? -1 : data.pools[i] + static_cast<int>(seconds * (figures.stats[stats[i]] / dividers[i] / 10.0 + 1.0));		// putBack knows the most
    }
    pet->putBack(data.pools, data.wounds);
    if (spot)
    {
        pet->mDirection = spot->direction;
        pet->mPosition = spot->position;
        pet->setParentId(spot->room);
    }
    else
    {
        gCompanions.placeBeside(pet, player);
    }

    if (!gWorldManager->addObject(pet, true))
    {
        delete pet;
        say(player, "cant_call");
        return NULL;
    }
    mCalled[player->getId()].push_back(pet->getId());
    device->setOut(true);
    pet->handleEvents();		// it is there, in its room, too
    pet->breakOff();
    gWorldManager->addDormantNpc(pet->getId(), 1000);
    pet->getHam()->updateRegenRates();
    pet->getHam()->checkForRegen();
    gCompanions.follow(pet, player->getId());
    LOG(INFO) << "Pet " << device->getId() << " (" << device->kind().species << ", level " << figures.level << ") is called by " << player->getId();
    _save(device);
    return pet;
}

void PetManager::store(PetObject* pet)
{
    if (pet)
    {
        _store(pet);
    }
}

void PetManager::_store(PetObject* pet)
{
    PetDevice* device = deviceOf(pet);
    const uint64 owner = pet->owner();
    if (PlayerObject* rider = pet->rider ? dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(pet->rider)) : NULL)
    {
        rider->getOff();
    }
    gFollowers.stop(pet->getId());
    pet->breakOff();
    pet->leaveCombat(false);
    if (device)
    {
        pet->remember(device->data().pools, device->data().wounds);
        device->storedAt = now();
        device->wakesAt = pet->isIncapacitated() ? now() + pet->waitsToWake() : 0;
        device->setOut(false);
    }
    std::vector<uint64>& called = mCalled[owner];
    called.erase(std::remove(called.begin(), called.end(), pet->getId()), called.end());
    if (called.empty())
    {
        mCalled.erase(owner);
    }
    LOG(INFO) << "Pet " << pet->device() << " of " << owner << " is stored";
    gWorldManager->destroyObject(pet);
    if (device)
    {
        _save(device);
    }
}

void PetManager::leaves(PlayerObject* player)
{
    mGrowthAsked.erase(player->getId());
    mToldAt.erase(player->getId());
    for (PetObject* pet : calledBy(player->getId()))
    {
        _store(pet);
    }
    for (auto taming = mTamings.begin(); taming != mTamings.end();)
    {
        if (taming->second.player != player->getId() || taming->second.waits)
        {
            ++taming;
            continue;
        }
        const uint64 creature = taming->first;
        taming = mTamings.erase(taming);
        _release(dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(creature)), NULL, false);
    }
}

//=============================================================================
//
// What it doesn't get over by itself: "All pets have a vitality that starts at 100/100 and decreases each time they receive a deathblow", not
// from players and "not more often than once per 5 minutes".

void PetManager::down(PetObject* pet, uint64 by)
{
    pet->disabledAt = now();
    PetDevice* device = deviceOf(pet);
    AttackableCreature* killer = dynamic_cast<AttackableCreature*>(gWorldManager->getObjectById(by));
    if (!device || !killer || killer->masterId())
    {
        return;
    }
    const int64 time = ::time(NULL);
    PetData& data = device->data();
    if (killer->isKiller() && data.vitality > 0 && time - data.vitalityAt >= static_cast<int64>(mRules["vitality_minutes"] * 60.0))
    {
        data.vitality = std::max(0, data.vitality - common::kDroidDeathCosts);
        data.vitalityAt = time;
        _save(device);
    }
    // "When a pet is incap'd by NPCs or creatures, the AI will attack the pet's master, next."
    PlayerObject* master = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(pet->owner()));
    if (master && !master->isDead() && !master->isIncapacitated())
    {
        killer->taunt(master->getId());
    }
}

//=============================================================================
//
// Growing. The owner is logged in: each cycle that begins meanwhile counts.

void PetManager::_attend(PetDevice* device)
{
    PetData& data = device->data();
    if (data.cycles.attend(common::PetCycles::cycleAt(data.tamedAt, time(NULL), mRules["grow_hours"])))
    {
        mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".pets SET attended = attended + 1, last_attended = ? WHERE nr = ? AND last_attended < ?",
            {std::to_string(data.cycles.last), std::to_string(data.nr), std::to_string(data.cycles.last)}, [] (DatabaseResult*) {});
    }
}

void PetManager::_grow(PlayerObject* player, PetDevice* device)
{
    _attend(device);
    PetData& data = device->data();
    const PetKind& kind = device->kind();
    const int steps = _steps(data), last = _lastRideable(kind, data);
    if (data.sizeSteps < 0 && !data.asked && last >= 0 && last < common::kPetGrownSteps && steps >= last)
    {
        _askGrowth(player, device);
    }
    if (data.mount && !_fitsSaddle(kind, data) && !player->checkIfMounted())
    {
        _loseSaddle(player, device);
    }
    if (std::string(device->getCustomName().getAnsi()) != nameOf(kind, data))
    {
        _drawAnew(device);		// it isn't a baby any more
    }
    PetObject* pet = _bodyOf(device);
    if (!pet || pet->steps == steps)
    {
        return;
    }
    _refit(device, pet);
    // More than he can control: "too high goes back to the datapad".
    int levels = 0;
    for (PetObject* each : calledBy(player->getId()))
    {
        levels += each->getCL();
    }
    const common::PetKeeper keeper = _keeperOf(player);
    const PetFigures figures = figuresOf(kind, data);
    if (!common::CanControl(mRules, keeper, figures.aggressive, figures.level, figures.adultLevel) || (keeper.handler && levels > keeper.level && levels > figures.level))
    {
        say(player, "control_exceeded");
        _store(pet);
    }
}

// It has grown, or is as strong again: with the same part of its health as before.
void PetManager::_refit(PetDevice* device, PetObject* pet)
{
    PetData& data = device->data();
    const PetFigures figures = figuresOf(device->kind(), data);
    pet->endAllBuffs(BuffEnd::Removed);		// they are parts of what it was
    int before[3], most[3];
    for (int i = 0; i < 3; ++i)
    {
        most[i] = std::max(1, pet->getHam()->getPropertyValue(kMainPoolBars[i], HamProperty_MaxHitpoints));
        before[i] = pet->getHam()->getPropertyValue(kMainPoolBars[i], HamProperty_CurrentHitpoints);
    }
    pet->remember(data.pools, data.wounds);
    pet->fitOut(device->kind(), data, figures);
    int pools[3];
    for (int i = 0; i < 3; ++i)
    {
        const double part = static_cast<double>(before[i]) / most[i];
        pools[i] = data.pools[i] < 0 ? -1 : std::max(1, static_cast<int>(part * pet->getHam()->getPropertyValue(kMainPoolBars[i], HamProperty_MaxHitpoints)));
    }
    if (!pet->isIncapacitated())
    {
        pet->putBack(pools, data.wounds);
    }
    gMessageLib->sendMaxHitpointDeltasCreo6(pet, {HamBar_Health, HamBar_Action, HamBar_Mind});
    gMessageLib->sendCurrentHitpointDeltasCreo6(pet, {HamBar_Health, HamBar_Action, HamBar_Mind});
    gMessageLib->sendScaleUpdateCreo3(pet);
    gMessageLib->sendCombatLevelUpdate(pet);
    for (PlayerObject* watcher : *pet->getRegisteredWatchers())
    {
        gMessageLib->sendCreatureName(pet, watcher);
    }
    pet->getHam()->updateRegenRates();
    pet->getHam()->checkForRegen();
}

void PetManager::_moreExperience(PlayerObject* player, PetDevice* device, uint32 bit)
{
    PetData& data = device->data();
    if (!(data.paid & bit))
    {
        data.paid |= bit;
        gSkillManager->addExperience(XpType_creaturehandler, common::PetTeachingExperience(figuresOf(device->kind(), data).adultLevel), player);
    }
}

//=============================================================================

bool PetManager::_process(uint64 callTime, void* ref)
{
    const uint64 time = now();
    _processTaming(time);

    const std::map<uint64, std::vector<uint64> > called = mCalled;
    for (const auto& entry : called)
    {
        for (uint64 id : entry.second)
        {
            if (PetObject* pet = dynamic_cast<PetObject*>(gWorldManager->getObjectById(id)))
            {
                _processPet(pet, time);
            }
        }
    }
    if (time - mLooked > kLooksEvery)
    {
        mLooked = time;
        for (auto gallop = mGallops.begin(); gallop != mGallops.end();)
        {
            const bool over = !gallop->second.ends && time > gallop->second.winded + kLooksEvery;		// its rider has been told
            gallop = over ? mGallops.erase(gallop) : std::next(gallop);
        }
        for (const auto& entry : *gWorldManager->getPlayerAccMap())
        {
            PlayerObject* player = const_cast<PlayerObject*>(entry.second);
            if (player && player->isConnected())
            {
                for (PetDevice* device : _devicesOf(player))
                {
                    _grow(player, device);
                }
            }
        }
    }
    if (time - mSaved > kSaveEvery)
    {
        mSaved = time;
        for (const auto& entry : mCalled)
        {
            for (uint64 id : entry.second)
            {
                if (PetDevice* device = deviceOf(dynamic_cast<PetObject*>(gWorldManager->getObjectById(id))))
                {
                    _save(device);
                }
            }
        }
    }
    return true;
}

void PetManager::_processPet(PetObject* pet, uint64 time)
{
    if (!deviceOf(pet) || !gCompanions.waitsFor(pet, time) || (pet->isIncapacitated() && time - pet->disabledAt > kLiesFor))
    {
        _store(pet);
        return;
    }
    if (pet->rageEnds && time >= pet->rageEnds)
    {
        pet->rageEnds = 0;
        pet->rage(0);
    }
    if (pet->isIncapacitated())
    {
        return;
    }
    if (pet->rider)
    {
        _pace(pet, time);
        return;
    }
    gCompanions.settle(pet, time);
    // "Pets can no longer fight while swimming" (notes of publish 4).
    if (pet->isFighting() && _swims(pet))
    {
        pet->breakOff();
    }
    if (!pet->isFighting())
    {
        gCompanions.patrol(pet);
        _complain(pet, time);
    }
    if (!_swims(pet) && (gCompanions.defend(pet) || gCompanions.guard(pet)))
    {
        pet->standUp();
    }
    if (gFollowers.leaderOf(pet->getId()))
    {
        pet->standUp();
    }
}

// In the water, and not only at its edge.
bool PetManager::_swims(PetObject* pet) const
{
    const float kEdge = 4.0f;
    const glm::vec3& at = pet->mPosition;
    return !pet->getParentId() && gHeightmap && gHeightmap->isWater(at.x, at.z) && gHeightmap->isWater(at.x + kEdge, at.z) && gHeightmap->isWater(at.x - kEdge, at.z)
        && gHeightmap->isWater(at.x, at.z + kEdge) && gHeightmap->isWater(at.x, at.z - kEdge);
}

//=============================================================================
//
// Giving one away: by the word for it, or in the trade window. The database moves its line.

bool PetManager::mayGive(PlayerObject* player, PetDevice* device) const
{
    return _deviceById(player, device->getId()) && !_bodyOf(device) && !gCompanions.isCalling(player->getId(), device->getId());
}

bool PetManager::hasRoom(PlayerObject* player, int pets) const
{
    return static_cast<int>(_devicesOf(player).size()) + pets <= common::PetsStored(mRules, _keeperOf(player)) && player->getDataPad() && player->getDataPad()->getCapacity() >= pets;
}

const char* PetManager::_whyNotGive(PlayerObject* giver, PlayerObject* receiver, PetDevice* device) const
{
    const PetFigures figures = figuresOf(device->kind(), device->data());
    // "Players will be allowed to transfer a pet-control-device even if it doesn't know the transfer command, if the pet is too-high level
    // for them to call" (notes of publish 5).
    if (!device->data().words.count(common::PetCommand_Transfer) && common::CanControl(mRules, _keeperOf(giver), figures.aggressive, figures.level, figures.adultLevel))
    {
        return "no_xfer_command";
    }
    if (!common::CanControl(mRules, _keeperOf(receiver), figures.aggressive, figures.level, figures.adultLevel))
    {
        return "no_chance";
    }
    return hasRoom(receiver, 1) ? NULL : "targ_too_many_stored";
}

bool PetManager::offer(PlayerObject* player, PlayerObject* other, PetDevice* device)
{
    const char* refusal = mayGive(player, device) ? _whyNotGive(player, other, device) : "bad_type";
    if (refusal)
    {
        say(player, refusal);
    }
    return !refusal;
}

void PetManager::_transfer(PetObject* pet, PlayerObject* player, uint64 targetId)
{
    PetDevice* device = deviceOf(pet);
    PlayerObject* receiver = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(targetId));
    if (pet->owner() != player->getId() || !receiver || receiver == player || !receiver->isConnected() || glm::distance(receiver->getWorldPosition(), pet->getWorldPosition()) > 32.0f)
    {
        gCompanions.showConfused(pet);
        return;
    }
    if (!gCompanions.mayStore(player, pet->isFighting(), pet->foughtAt))
    {
        return;
    }
    const char* refusal = _whyNotGive(player, receiver, device);
    if (!refusal && static_cast<int>(calledBy(receiver->getId()).size()) >= common::PetsCalled(_keeperOf(receiver)))
    {
        refusal = "pet_too_many_pets";
    }
    if (refusal)
    {
        say(player, refusal);
        return;
    }
    const uint64 id = device->getId(), giverId = player->getId(), receiverId = receiver->getId();
    _store(pet);
    // Its own line is written first, so that this one finds it as it is.
    mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".pets SET parent = ? WHERE nr = ? AND parent = ?",
        {std::to_string(receiver->getDataPad()->getId()), std::to_string(device->data().nr), std::to_string(device->data().parent)},
        [this, id, giverId, receiverId] (DatabaseResult* result) {
            if (result)
            {
                handOver(dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(giverId)), dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(receiverId)), id);
            }
        });
}

void PetManager::handOver(PlayerObject* giver, PlayerObject* receiver, uint64 deviceId)
{
    LOG(INFO) << "Pet " << deviceId << " goes from " << (giver ? giver->getId() : 0) << " to " << (receiver ? receiver->getId() : 0);
    PetDevice* device = _deviceById(giver, deviceId);
    if (!receiver || !receiver->getDataPad())
    {
        if (device)
        {
            gWorldManager->destroyObject(device);
        }
        return;
    }
    if (!device)
    {
        load(receiver);
        return;
    }
    giver->getDataPad()->removeData(device);
    gMessageLib->sendDestroyObject(deviceId, giver);
    device->data().parent = receiver->getDataPad()->getId();
    device->setParentId(receiver->getDataPad()->getId());
    device->ResetRadialMenu();
    if (!receiver->getDataPad()->addData(device))
    {
        giver->getDataPad()->addData(device);		// destroyObject looks for it there
        device->setParentId(giver->getDataPad()->getId());
        gWorldManager->destroyObject(device);
        return;
    }
    gMessageLib->sendCreateInTangible(device, device->getParentId(), receiver);
    say(giver, "pet_transfer_succeed");
    // What was on its way for its old owner hasn't been written.
    _save(device);
}
