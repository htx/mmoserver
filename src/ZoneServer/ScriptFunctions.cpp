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

#include "ActiveConversation.h"
#include "AttackableCreature.h"
#include "AttackableStaticNpc.h"
#include "Badge.h"
#include "Bank.h"
#include "BuildingCollision.h"
#include "BuildingObject.h"
#include "CellObject.h"
#include "CharSheetManager.h"
#include "Container.h"
#include "ContainerManager.h"
#include "ConversationManager.h"
#include "DungeonManager.h"
#include "Datapad.h"
#include "EntertainerManager.h"
#include "FactionManager.h"
#include "Followers.h"
#include "Feuds.h"
#include "PetManager.h"
#include "HelperDroid.h"
#include "DroidManager.h"
#include "ForceManager.h"
#include "GroupManager.h"
#include "Heightmap.h"
#include "Inventory.h"
#include "Item.h"
#include "LearnedSchematics.h"
#include "LootManager.h"
#include "NewcomerPapers.h"
#include "NonPersistentItemFactory.h"
#include "NonPersistentNpcFactory.h"
#include "NpcManager.h"
#include "NPCObject.h"
#include "ObjectFactory.h"
#include "PlayerObject.h"
#include "ScriptedItem.h"
#include "ShipObject.h"
#include "SkillManager.h"
#include "SpaceManager.h"
#include "RegionObject.h"
#include "Stomach.h"
#include "ResourceContainer.h"
#include "Ham.h"
#include "JunkManager.h"
#include "SpatialIndexManager.h"
#include "TradeManager.h"
#include "Tutorial.h"
#include "UIListBox.h"
#include "UIManager.h"
#include "WaypointObject.h"
#include "WorldManager.h"

#include "Common/FactionRules.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "ScriptEngine/ScriptEngine.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>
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
    int32_t		count() const { return mCount; }
    std::string	text(int32_t i) const { return at(i).text ? at(i).text : ""; }

    Object*		object(int32_t i) const { return id(i) ? gWorldManager->getObjectById(id(i)) : NULL; }
    template<typename T>
    T*			as(int32_t i) const { return dynamic_cast<T*>(object(i)); }

    // The ten fields of Message (src/Scripting/Objects.cs).
    ::common::OutOfBand message(int32_t i) const
    {
        ::common::ProsePackage prose(text(i), text(i + 1));
        prose.tu_custom_string = wide(text(i + 2));
        prose.tt_custom_string = wide(text(i + 3));
        prose.to_custom_string = wide(text(i + 4));
        prose.to_stf_file = text(i + 5);
        prose.to_stf_label = text(i + 6);
        prose.di_integer = integer(i + 7);
        prose.tt_stf_file = text(i + 8);
        prose.tt_stf_label = text(i + 9);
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

// All of that name.
void removeWaypoint(PlayerObject* player, const std::string& name)
{
    Datapad* datapad = player->getDataPad();
    for(size_t most = datapad ? datapad->getWaypoints()->size() : 0; most > 0; --most)
    {
        WaypointObject* waypoint = datapad->getWaypointByName(name.c_str());
        if(!waypoint)
        {
            return;
        }
        gObjectFactory->deleteObjectFromDB(waypoint);
        gWorldManager->destroyObject(waypoint);
    }
}

glm::quat turned(float facing)
{
    return glm::quat(std::cos(facing / 2.0f), 0.0f, std::sin(facing / 2.0f), 0.0f);
}

// A building with its rooms, until it is destroyed; its rooms' ids follow its own.
uint64 createBuilding(const std::string& model, const glm::vec3& position, float facing)
{
    BuildingObject* building = new BuildingObject();
    building->setModelString(model.c_str());
    building->setBuildingFamily(BuildingFamily_None);
    building->mPosition = position;
    building->mDirection = turned(facing);
    const common::PortalLayout* layout = gBuildingCollision->layoutOf(building);
    const uint64 rooms = layout && !layout->cells.empty() ? layout->cells.size() - 1 : 0;

    uint64 id = 0;
    for(bool free = false; !free;)
    {
        id = gWorldManager->getRandomNpId();
        free = true;
        for(uint64 i = 0; i <= rooms && free; ++i)
        {
            free = !gWorldManager->getObjectById(id + i);
        }
    }
    building->setId(id);
    building->setMinCellId(id + 1);
    for(uint64 i = 1; i <= rooms; ++i)
    {
        CellObject* cell = new CellObject(id + i, id, "object/cell/shared_cell.iff");
        gWorldManager->addObject(cell, true);
        building->addCell(cell);
    }
    gWorldManager->addObject(building, true);
    gSpatialIndexManager->createInWorld(building);
    return id;
}

// Whether such an item is in one of the bags in there.
bool isInBags(TangibleObject* inventory, uint32 family, uint32 type)
{
    const auto is = [family, type] (uint64 id)
    {
        Item* item = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
        return item && item->getItemFamily() == family && item->getItemType() == type;
    };
    return std::any_of(inventory->getObjects()->begin(), inventory->getObjects()->end(), [&is] (uint64 id)
    {
        Item* bag = dynamic_cast<Item*>(gWorldManager->getObjectById(id));
        return bag && std::any_of(bag->getObjects()->begin(), bag->getObjects()->end(), is);
    });
}

// Something that can be used (Script.OnUse), until it is destroyed; one that holds so many
// things opens instead (Script.OnOpen), one with a conversation speaks. `parentId`: a room, or a container of a script's.
// `known`: what the client's own world has there already has this id for it, too.
uint64 createThing(const std::string& model, const std::string& nameFile, const std::string& name, uint64 parentId, const glm::vec3& position,
                   float facing, const std::string& menuText, uint16 holds, uint32 conversation, uint64 known)
{
    if(parentId && !gWorldManager->getObjectById(parentId))
    {
        LOG(ERR) << "Scripts: there is no " << parentId << " to put " << model << " in; wait until the building stands";
        return 0;
    }
    ScriptedThing* thing = new ScriptedThing();
    thing->setId(known && !gWorldManager->getObjectById(known) ? known : gWorldManager->getRandomNpId());
    thing->setModelString(model.c_str());
    thing->setNameFile(nameFile.c_str());
    thing->setName(name.c_str());
    thing->setParentId(parentId);
    thing->mPosition = position;
    thing->mDirection = turned(facing);
    thing->setMenuText(menuText);
    thing->setCapacity(holds);
    if(conversation)
    {
        thing->setConversation(conversation);
    }
    if(model.compare(0, 14, "object/static/") == 0)
    {
        // nothing but its shape: the client wants to know no more
        thing->setTangibleGroup(TanGroup_Static);
    }
    gWorldManager->addObject(thing, true);
    if(ScriptedThing* container = dynamic_cast<ScriptedThing*>(gWorldManager->getObjectById(parentId)))
    {
        container->addObjectSecure(thing);
        gContainerManager->createObjectToRegisteredPlayers(container, thing);
        return thing->getId();
    }
    if(CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(parentId)))
    {
        cell->addObjectSecure(thing);
    }
    gSpatialIndexManager->createInWorld(thing);
    return thing->getId();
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

    // Somewhere in the open where nothing stands: "x y z", or "" if there is no such place.
    {"clear_ground", [] (const Values& in, Answer& out) {
        out = std::string();
        for(int32 tries = 0; tries < 200 && gHeightmap; ++tries)
        {
            const float angle = gRandom->getRand() % 3600 / 1800.0f * 3.1415927f;
            const float distance = in.number(2) + (in.number(3) - in.number(2)) * (gRandom->getRand() % 1000) / 1000.0f;
            const glm::vec3 spot(in.number(0) + std::cos(angle) * distance, 0.0f, in.number(1) + std::sin(angle) * distance);
            if(NpcManager::Instance()->wildLairs().isClear(spot, NULL, in.yes(4)))
            {
                std::ostringstream text;
                text << spot.x << ' ' << gHeightmap->getHeight(spot.x, spot.z) << ' ' << spot.z;
                out = text.str();
                return;
            }
        }
    }},
    {"keep_clear", [] (const Values& in, Answer&) {
        NpcManager::Instance()->wildLairs().keepClear(glm::vec3(in.number(0), 0.0f, in.number(1)), in.yes(2));
    }},
    {"free_way", [] (const Values& in, Answer& out) {
        const auto ground = [] (float x, float z) { return glm::vec3(x, gHeightmap ? gHeightmap->getHeight(x, z) : 0.0f, z); };
        const glm::vec3 from = ground(in.number(0), in.number(1)), to = ground(in.number(2), in.number(3));
        out = gHeightmap && !gHeightmap->isWater(to.x, to.z) && std::fabs(to.y - from.y) < 0.6f * glm::distance(from, to) && gBuildingCollision->straightWay(from, to);
    }},
    {"ground_height", [] (const Values& in, Answer& out) { out = gHeightmap ? gHeightmap->getHeight(in.number(0), in.number(1)) : 0.0f; }},
    {"building_create", [] (const Values& in, Answer& out) {
        out = createBuilding(in.text(0), glm::vec3(in.number(1), in.number(2), in.number(3)), in.number(4));
    }},
    {"thing_create", [] (const Values& in, Answer& out) {
        out = createThing(in.text(0), in.text(1), in.text(2), in.id(3), glm::vec3(in.number(4), in.number(5), in.number(6)), in.number(7),
                          in.text(8), static_cast<uint16>(in.integer(9)), static_cast<uint32>(in.integer(10)), in.id(11));
    }},

    // Loot of that level, so many things, into a container of a script's: their numbers.
    {"chest_fill", [] (const Values& in, Answer& out) {
        std::ostringstream ids;
        const uint64 chest = in.id(0);
        if(gLootManager && in.object(0))
        {
            for(const auto& thing : gLootManager->fillChest(in.integer(1), static_cast<size_t>(std::max(0, static_cast<int>(in.integer(2)))), [chest] (const LootManager::ChestThing& one) {
                    const uint64 id = createThing(one.model, one.nameFile, one.name, chest, glm::vec3(), 0, "", 0, 0, 0);
                    if(ScriptedThing* made = one.ownName.empty() ? NULL : dynamic_cast<ScriptedThing*>(gWorldManager->getObjectById(id)))
                    {
                        made->setCustomName(one.ownName.c_str());
                    }
                    return id;
                }))
            {
                ids << thing.id << ' ';
            }
        }
        out = ids.str();
    }},
    {"chest_take", [] (const Values& in, Answer& out) { out = gLootManager && gLootManager->takeFromChest(in.id(0), in.as<PlayerObject>(1)); }},

    // What a thing's menu calls its use, for one player.
    {"thing_menu", [] (const Values& in, Answer&) {
        if(ScriptedThing* thing = dynamic_cast<ScriptedThing*>(in.object(0)))
        {
            thing->setMenuTextFor(in.id(1), in.text(2));
        }
    }},

    // anything
    {"object_exists", [] (const Values& in, Answer& out) { out = in.object(0) != NULL; }},
    {"object_parent", [] (const Values& in, Answer& out) { out = in.object(0) ? in.object(0)->getParentId() : uint64(0); }},
    {"object_place", [] (const Values& in, Answer& out) {
        const Object* object = in.object(0);
        out = object ? object->mPosition[in.integer(1)] : 0.0f;
    }},
    {"object_world", [] (const Values& in, Answer& out) {
        const Object* object = in.object(0);
        out = object ? object->getWorldPosition()[in.integer(1)] : 0.0f;
    }},
    {"object_destroy", [] (const Values& in, Answer&) {
        if(Object* object = in.object(0))
        {
            // what a script has put up; creatures see to it themselves
            if(dynamic_cast<BuildingObject*>(object) || dynamic_cast<ScriptedThing*>(object))
            {
                gSpatialIndexManager->RemoveObjectFromWorld(object);
            }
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
    // One of the client's effects at it, for one player or for all who see it.
    {"object_effect", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(1);
        if(in.object(0) && (player || !in.id(1)))
        {
            gMessageLib->sendPlayClientEffectObjectMessage(in.text(2), "", in.object(0), player);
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
        out = creature && in.id(1) < 3 ? creature->getHam()->getPropertyValue(bars[in.id(1)], in.yes(2) ? HamProperty_MaxHitpoints : HamProperty_CurrentHitpoints) : 0;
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
    // This much from each main pool; it may be the end of him.
    {"creature_harm", [] (const Values& in, Answer&) {
        CreatureObject* creature = in.as<CreatureObject>(0);
        if(creature && !creature->isDead() && !creature->isIncapacitated())
        {
            creature->getHam()->damageMainPools(MainPools{{in.integer(1), in.integer(2), in.integer(3)}});
        }
    }},
    // Into a fight, with those of its kind around.
    {"creature_fight", [] (const Values& in, Answer&) {
        AttackableCreature* creature = in.as<AttackableCreature>(0);
        if(creature && in.as<CreatureObject>(1))
        {
            creature->taunt(in.id(1));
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
    {"player_music", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            gMessageLib->sendPlayMusic(in.text(1), player);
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
    // For good: beside the skills' schematics (LearnedSchematics)
    {"player_learn_schematic", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gLearnedSchematics->teach(player, in.text(1));
    }},
    // -1: as often as he likes
    {"player_schematic_uses", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player ? gLearnedSchematics->usesOf(player, in.text(1)) : 0;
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
    {"player_has_skill", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        Skill* skill = gSkillManager->getSkillByName(in.text(1).c_str());
        out = player && skill && player->checkSkill(skill->mId);
    }},
    {"player_race", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player ? static_cast<int32>(player->getRaceId()) : -1;
    }},
    {"player_female", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->getGender();
    }},
    {"player_experience_points", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const uint32 type = gSkillManager->getXPTypeIdByName(in.text(1));
        out = player && type ? player->getXpAmount(type) : 0;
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
    {"player_cash", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->getInventory() ? static_cast<int32>(player->getInventory()->getCredits()) : 0;
    }},
    {"player_pay", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->getInventory() && player->getInventory()->updateCredits(in.integer(1), in.yes(2));
    }},
    // What is in his bank has been changed in the database.
    {"player_bank_changed", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(Bank* bank = player ? dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank)) : NULL)
        {
            bank->refresh();
        }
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
    {"player_side", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = std::string(player ? player->getFaction().getAnsi() : "");
    }},
    // For good on this side, and of its Special Forces: a knight.
    {"player_bind", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(player && ::common::IsFactionMember(in.text(1)))
        {
            gFactionManager->bind(player, in.text(1));
        }
    }},
    {"player_on_leave", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->getFactionStatus() == ::common::kFactionOnLeave;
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
    {"player_has_badge", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        Badge* badge = gCharSheetManager->getBadgeByName(in.text(1).c_str());
        out = player && badge && player->checkBadges(badge->getId());
    }},
    // On this planet if none is named. In its place if there is one of that name.
    {"player_waypoint", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const std::string planet = in.text(2).empty() ? gWorldManager->getPlanetNameThis() : in.text(2);
        const int32 planetId = gWorldManager->getPlanetIdByName(planet.c_str());
        if(player && player->getDataPad() && planetId >= 0)
        {
            if(!in.yes(7))
            {
                removeWaypoint(player, in.text(1));
            }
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
            gObjectFactory->createIteminInventory(gTradeManager, in.id(1), in.count() > 2 && in.yes(2) ? TanGroup_ResourceContainer : TanGroup_Item);
        }
    }},
    {"player_room", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->getInventory() && player->getInventory()->checkSlots(static_cast<uint8>(in.integer(1)));
    }},
    {"player_has", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const uint32 family = static_cast<uint32>(in.integer(1)), type = static_cast<uint32>(in.integer(2));
        out = player && player->getInventory() && (player->getInventory()->itemExist(family, type) || isInBags(player->getInventory(), family, type));
    }},
    // One of this type that he wears or holds.
    {"player_wears", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const uint32 type = static_cast<uint32>(in.integer(1));
        out = false;
        if(player)
        {
            const std::unique_ptr<ObjectList> worn(player->getEquipManager()->getEquippedObjects());
            out = std::any_of(worn->begin(), worn->end(), [type] (Object* object) {
                Item* item = dynamic_cast<Item*>(object);
                return item && item->getItemType() == type;
            });
        }
    }},
    // An NPC of a script that buys what a kind of junk dealer does (junk_items.buyer): whether the player has some of it; and the sale, as at a dealer's.
    {"npc_buys", [] (const Values& in, Answer& out) {
        NPCObject* npc = in.as<NPCObject>(0);
        PlayerObject* player = in.as<PlayerObject>(1);
        out = false;
        if(npc && player)
        {
            gJunkManager->addDealer(npc->getId(), in.text(2));
            out = gJunkManager->hasGoods(player, npc->getId());
            if(in.yes(3))
            {
                gJunkManager->openSale(player, npc->getId());
            }
        }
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
        if(player->getParentId() != in.id(1))
        {
            // out of the one room and into the other
            player->updatePosition(in.id(1), glm::vec3(in.number(2), in.number(3), in.number(4)));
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
    // To another planet: room (0 for none), place, and which way he looks. "player_stays" comes if nobody runs it.
    {"player_send", [] (const Values& in, Answer&) {
        gDungeonManager->send(in.as<PlayerObject>(0), static_cast<uint32>(in.integer(1)), in.id(2), glm::vec3(in.number(3), in.number(4), in.number(5)), in.number(6));
    }},
    // One of the client's effects somewhere, for him.
    {"player_effect_at", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(player && player->isConnected())
        {
            gMessageLib->sendPlayClientEffectLocMessage(in.text(1), glm::vec3(in.number(2), in.number(3), in.number(4)), player);
        }
    }},
    {"player_group", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        std::ostringstream ids;
        if(player && player->getGroupId())
        {
            for(PlayerObject* member : gGroupManager->getZoneMembers(player->getGroupId()))
            {
                ids << member->getId() << ' ';
            }
        }
        out = ids.str();
    }},
    // The client lets him into a room, or not.
    {"player_room_open", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        CellObject* cell = in.as<CellObject>(1);
        if(player && cell && player->isConnected())
        {
            gMessageLib->sendUpdateCellPermissionMessage(cell, in.yes(2), player);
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
    // What the journal shows at a task of a quest of the client's lists; a counter, or with no "of" the seconds that are left.
    {"player_journal_task", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(!player)
        {
            return;
        }
        BString what(in.text(3).c_str());
        what.convert(BSTRType_Unicode16);
        if(const int32 of = static_cast<int32>(in.integer(5)))
        {
            gMessageLib->sendQuestTaskCounter(player, in.text(1), static_cast<int32>(in.integer(2)), what, static_cast<int32>(in.integer(4)), of);
        }
        else
        {
            gMessageLib->sendQuestTaskTimer(player, in.text(1), static_cast<int32>(in.integer(2)), what, static_cast<int32>(in.integer(4)));
        }
    }},
    // The clock by which the client shows day and night, in seconds.
    {"server_time", [] (const Values&, Answer& out) { out = uint64(gWorldManager->getServerTime()); }},
    // What the page of the client's texts leaves open where he is spoken to just now.
    {"conversation_fill", [] (const Values& in, Answer&) {
        if(ActiveConversation* talk = gConversationManager->getActiveConversation(in.id(0)))
        {
            talk->setTTCustom(wide(in.text(1)).c_str());
            talk->setTUCustom(wide(in.text(2)).c_str());
            talk->setTOCustom(wide(in.text(3)).c_str());
            if(!in.text(4).empty())
            {
                talk->setTO(BString(in.text(4).c_str()), BString(in.text(5).c_str()));
            }
        }
    }},
    {"conversation_number", [] (const Values& in, Answer&) {
        if(ActiveConversation* talk = gConversationManager->getActiveConversation(in.id(0)))
        {
            talk->setDI(static_cast<int32>(in.integer(1)));
        }
    }},
    // Ships (docs/SPACE.md)
    {"station_number", [] (const Values& in, Answer& out) {
        SpaceManager::Station* station = gSpaceManager->stationById(in.id(0));
        out = static_cast<float>(station ? station->id : 0);
    }},
    {"station_planet", [] (const Values& in, Answer& out) {
        SpaceManager::Station* station = gSpaceManager->stationById(in.id(0));
        out = static_cast<float>(station ? station->planet : 0);
    }},
    // 0 he hasn't declared for his side, 1 he has, 2 it isn't his to say
    {"ship_declaration", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = static_cast<float>(player ? gSpaceManager->declaration(player) : 2);
    }},
    {"ship_declare", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gSpaceManager->declare(player);
    }},
    {"ship_distance", [] (const Values& in, Answer& out) {
        ShipObject* ship = gSpaceManager->shipOf(in.as<PlayerObject>(0));
        Object* other = in.object(1);
        out = ship && other ? glm::distance(ship->movement().place, other->getWorldPosition()) : 1000000.0f;
    }},
    {"ship_damage", [] (const Values& in, Answer& out) {
        ShipObject* ship = gSpaceManager->shipOf(in.as<PlayerObject>(0));
        out = ship ? common::shipDamagePoints(ship->body()) : 0.0f;
    }},
    {"ship_mend", [] (const Values& in, Answer&) { gSpaceManager->mend(in.as<PlayerObject>(0), in.number(1)); }},
    {"ship_land", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            gSpaceManager->land(player, static_cast<uint32>(in.integer(1)), in.text(2));
        }
    }},
    // Ships for a mission
    {"ship_of", [] (const Values& in, Answer& out) {
        ShipObject* ship = gSpaceManager->shipOf(in.as<PlayerObject>(0));
        out = ship ? ship->getId() : uint64(0);
    }},
    {"ship_missions", [] (const Values& in, Answer& out) {
        ShipObject* ship = gSpaceManager->shipOf(in.as<PlayerObject>(0));
        out = ship && ship->hasMissions();
    }},
    {"ship_call", [] (const Values& in, Answer& out) {
        if(in.id(0) && !in.as<PlayerObject>(0))
        {
            return;		// he has gone
        }
        out = gSpaceManager->callShip(in.as<PlayerObject>(0), in.text(1), glm::vec3(in.number(2), in.number(3), in.number(4)),
                                      glm::vec3(in.number(5), in.number(6), in.number(7)), in.yes(8), in.integer(9));
    }},
    {"ship_jump", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gSpaceManager->openJump(player, in.text(1), glm::vec3(in.number(2), in.number(3), in.number(4)));
    }},
    {"ship_attack", [] (const Values& in, Answer&) { gSpaceManager->orderAttack(in.id(0), in.id(1)); }},
    {"ship_taunt", [] (const Values& in, Answer&) { gSpaceManager->taunt(in.id(0), in.as<PlayerObject>(1), in.text(2), in.text(3)); }},
    {"ship_route", [] (const Values& in, Answer&) {
        std::vector<glm::vec3> route;
        for(int32_t i = 2; i < in.count(); i += 3)
        {
            route.push_back(glm::vec3(in.number(i), in.number(i + 1), in.number(i + 2)));
        }
        gSpaceManager->orderRoute(in.id(0), in.number(1), route);
    }},
    {"ship_dismiss", [] (const Values& in, Answer&) { gSpaceManager->dismissShip(in.id(0)); }},
    {"ship_called", [] (const Values& in, Answer& out) { out = gSpaceManager->isCalled(in.id(0)); }},
    {"ship_condition", [] (const Values& in, Answer& out) { out = gSpaceManager->conditionOf(in.id(0))[in.integer(1) == 1 ? 1 : 0]; }},
    {"ship_crippled", [] (const Values& in, Answer& out) { out = gSpaceManager->isCrippled(in.id(0)); }},
    {"ship_tend", [] (const Values& in, Answer&) { gSpaceManager->tendShip(in.id(0), in.yes(1), in.number(2)); }},
    {"ship_has", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gSpaceManager->hasShips(player);
    }},
    {"ship_give", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            gSpaceManager->giveShip(player, in.text(1));
        }
    }},
    // What a chassis dealer deals with, a line each: id, price, whether he may use it, name. Blueprints, or parts that were found.
    {"ship_goods", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        std::ostringstream lines;
        for(const SpaceManager::Goods& one : !player ? std::vector<SpaceManager::Goods>() : in.yes(1) ? gSpaceManager->blueprintsOf(player) : gSpaceManager->foundPartsOf(player))
        {
            lines << one.id << '\t' << one.price << '\t' << one.canUse << '\t' << one.name << '\n';
        }
        out = lines.str();
    }},
    {"ship_build", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gSpaceManager->buildShip(player, in.id(1));
    }},
    {"ship_count", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player ? gSpaceManager->countShips(player) : 0;
    }},
    // for nothing, whatever it would cost at a trainer
    {"player_teach", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        Skill* skill = gSkillManager->getSkillByName(in.text(1).c_str());
        out = player && skill && !player->checkSkill(skill->mId) && gSkillManager->learnSkill(skill->mId, player, in.yes(2));
    }},
    // The skill points that he has in skills whose names begin with one of these, and how many of those end so: "force_sensitive_ force_discipline_", "_04".
    {"player_points_in", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        std::vector<std::string> with;
        std::istringstream words(in.text(1));
        for(std::string word; words >> word; ) with.push_back(word);
        const std::string end = in.text(2);
        int32 points = 0;
        if(player)
        {
            for(Skill* skill : *player->getSkills())
            {
                const std::string name = skill->mName.getAnsi();
                if(std::any_of(with.begin(), with.end(), [&name] (const std::string& word) { return name.compare(0, word.size(), word) == 0; }))
                {
                    points += end.empty() ? static_cast<int32>(skill->mSkillPointsRequired) : name.size() > end.size() && name.compare(name.size() - end.size(), end.size(), end) == 0;
                }
            }
        }
        out = points;
    }},
    // All skills whose names begin so, the last ones first. How many they were.
    {"player_drop_skills", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const std::string with = in.text(1);
        std::vector<uint32> skills;
        if(player && !with.empty())
        {
            for(Skill* skill : *player->getSkills())
            {
                if(std::string(skill->mName.getAnsi()).compare(0, with.size(), with) == 0) skills.push_back(skill->mId);
            }
        }
        for(auto skill = skills.rbegin(); skill != skills.rend(); ++skill) gSkillManager->dropSkill(*skill, player, false);
        out = uint64(skills.size());
    }},
    // A window with a list to choose from: title, text, the lines, its two buttons. Its number;
    // the event list_answered has the line.
    {"player_list", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = uint64(0);
        if(player && player->isConnected())
        {
            BStringVector lines;
            std::istringstream text(in.text(3));
            for(std::string line; std::getline(text, line);)
            {
                lines.push_back(BString(line.c_str()));
            }
            out = uint64(gUIManager->createNewListBox(&ScriptFunctions::Instance(), "handleScriptList", BString(in.text(1).c_str()), BString(in.text(2).c_str()),
                                                      lines, player, SUI_Window_ListBox, SUI_LB_OKCANCEL, 0, 0, NULL, in.text(4), in.text(5)));
        }
    }},
    // Any of the client's scripted windows: the page, and what it looks like (UIScriptWindow). Its number; the event window_answered tells the rest.
    {"player_window", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->isConnected() ? uint64(gUIManager->createScriptWindow(&ScriptFunctions::Instance(), in.text(1), in.text(2), player)) : uint64(0);
    }},
    {"player_window_close", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        UIWindow* window = gUIManager->getUIWindow(static_cast<uint32>(in.integer(1)));
        if(player && window && window->getOwner() == player)
        {
            player->removeUIWindow(window->getId());
            gUIManager->destroyUIWindow(window->getId(), true);
        }
    }},
    // For a while: more of a stat ("attr_health") or a skill mod. Family, name, amount, seconds, icon, whether another of the family is in its
    // way (else it takes its place). False if it is.
    {"player_buff", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = false;
        if(player && !player->isDead())
        {
            Buff buff;
            buff.family = in.text(1);
            buff.same = in.yes(6) ? ::common::SameBuff::Refused : ::common::SameBuff::StrongerWins;
            buff.strength = in.integer(3);
            buff.lasts = static_cast<uint64>(in.number(4) * 1000.0f);
            buff.icon = in.text(5).empty() ? 0 : BString(in.text(5).c_str()).getCrc();
            buff.amounts[in.text(2)] = in.integer(3);
            out = player->addBuff(buff) != 0;
        }
    }},
    // Whether a buff of that family is running ("medic.attr_health").
    {"player_has_buff", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const std::string family = in.text(1);
        out = player && std::any_of(player->getBuffs().begin(), player->getBuffs().end(), [&family] (const Buff& buff) { return buff.family == family; });
    }},
    // Here and for the client only: the database has it already.
    {"player_experience_take", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gSkillManager->removeExperience(static_cast<uint32>(in.integer(1)), in.integer(2), player);
    }},
    // So much more or less of it, but not to under that ("force_rank_xp", -500, 0); nothing is said.
    {"player_experience_change", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        const uint32 type = gSkillManager->getXPTypeIdByName(in.text(1));
        if(player && type)
        {
            gSkillManager->loseExperience(player, type, -in.integer(2), in.integer(3));
        }
    }},
    // The two may attack each other for so many seconds; 0: no more.
    {"players_feud", [] (const Values& in, Answer&) {
        const uint32 seconds = static_cast<uint32>(std::max<int64>(in.integer(2), 0));
        if(!seconds)
        {
            gFeuds->end(in.id(0), in.id(1));
        }
        else if(in.as<PlayerObject>(0) && in.as<PlayerObject>(1))
        {
            gFeuds->allow(in.id(0), in.id(1), seconds);
            gFeuds->allow(in.id(1), in.id(0), seconds);
        }
    }},
    // His pets and droids go back into their devices. Whether there were any.
    {"player_companions_away", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && (!gPetManager->calledBy(player->getId()).empty() || gDroidManager->calledBy(player->getId()));
        if(out.value.integer)
        {
            gPetManager->leaves(player);
            gDroidManager->leaves(player);
        }
    }},
    // The newcomer's droid (docs/HELPER_DROID.md): a device with this name in his datapad; false: no room.
    {"helper_give", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gHelpers.give(player, in.text(1));
    }},
    {"helper_take", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            gHelpers.take(player);
        }
    }},
    // Beside him, at once; false if it can't just now.
    {"helper_come", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gHelpers.come(player);
    }},
    // The droid that stands beside him, or 0.
    {"helper_body", [] (const Values& in, Answer& out) {
        HelperObject* helper = gHelpers.calledBy(in.id(0));
        out = helper ? uint64(helper->getId()) : uint64(0);
    }},
    // His answer to the event ticket_voucher: 0 no ticket, 1 for the voucher, 2 for credits.
    {"ticket_answer", [] (const Values& in, Answer&) {
        if(PlayerObject* player = in.as<PlayerObject>(0))
        {
            gPapers.answer(player, static_cast<NewcomerPapers::Answer>(std::min(std::max(in.integer(1), 0), 2)));
        }
    }},
    {"vehicle_rent", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        Item* paper = in.as<Item>(1);
        if(player && paper)
        {
            gPapers.rent(player, paper);
        }
    }},
    // What kind of place he is in, whoever owns it: "cantina", "theater", "hospital", or nothing of these.
    {"player_place", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        Object* cell = player ? gWorldManager->getObjectById(player->getParentId()) : NULL;
        Object* building = cell ? gWorldManager->getObjectById(cell->getParentId()) : NULL;
        const std::string model = building ? building->getModelString().getAnsi() : "";
        out = std::string();
        for(const char* kind : {"cantina", "theater", "hospital"})
        {
            if(model.find(kind) != std::string::npos)
            {
                out = std::string(kind);
            }
        }
    }},
    // Whom he listens to, or watches.
    {"player_attends", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = !player ? uint64(0) : in.yes(1) ? player->getEntertainerListenToId() : player->getEntertainerWatchToId();
    }},
    // Those who perform together with him, without himself.
    {"player_band", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        std::string members;
        if(player && player->getGroupId())
        {
            for(const PlayerObject* member : gEntertainerManager->bandMembers(player))
            {
                members += member != player ? std::to_string(member->getId()) + " " : "";
            }
        }
        out = members;
    }},
    {"player_has_window", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && std::any_of(player->getUIWindowList()->begin(), player->getUIWindowList()->end(), [] (uint32 id) { return gUIManager->getUIWindow(id) != NULL; });
    }},
    // Food for so many points of the stomach; false if there is no room for it.
    {"player_eat", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->getStomach() && player->getStomach()->getFood() + in.number(1) <= player->getStomach()->getMax();
        if(out.value.integer)
        {
            player->getStomach()->add(in.number(1), 0);
        }
    }},
    {"player_heal", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(player && !player->isDead() && !player->isIncapacitated())
        {
            player->getHam()->updatePropertyValue(HamBar_Health, HamProperty_CurrentHitpoints, in.integer(1));
            player->getHam()->updatePropertyValue(HamBar_Action, HamProperty_CurrentHitpoints, in.integer(2));
            player->getHam()->updatePropertyValue(HamBar_Mind, HamProperty_CurrentHitpoints, in.integer(3));
        }
    }},
    // Out of a container of resources in the player's inventory; false if there isn't so much.
    {"resource_take", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        ResourceContainer* container = in.as<ResourceContainer>(1);
        const uint32 amount = static_cast<uint32>(in.integer(2));
        out = player && container && container->getParentId() == player->getInventory()->getId() && amount > 0 && container->getAmount() >= amount;
        if(!out.value.integer)
        {
            return;
        }
        container->setAmount(container->getAmount() - amount);
        if(container->getAmount())
        {
            gMessageLib->sendResourceContainerUpdateAmount(container, player);
            database()->executeSqlAsync(NULL, NULL, "UPDATE %s.resource_containers SET amount=%u WHERE id=%" PRIu64 "", database()->galaxy(), container->getAmount(), container->getId());
        }
        else
        {
            gContainerManager->deleteObject(container, player->getInventory());
        }
    }},
    {"player_mounted", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->checkIfMounted();
    }},
    {"player_incapacitated", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->isIncapacitated();
    }},
    // All of the Force he can have; false: he has it, or none at all.
    {"player_force_fill", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gForceManager->fill(player);
    }},
    // So much of it: false, and he is told, if he hasn't got it.
    {"player_force_pay", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gForceManager->pay(player, static_cast<int32>(in.integer(1)));
    }},
    {"player_kneeling", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->states.getPosture() == CreaturePosture_Crouched;
    }},
    // A mail from the game: its subject ("@file:key"), and the text file and key of what it says.
    {"player_mail", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(player && player->isConnected())
        {
            gMessageLib->sendGameMail(player, in.text(1), in.message(2));
        }
    }},
    // Within a town of the planet's own (not of the players'), or so near to it.
    {"player_in_town", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && gSpatialIndexManager->findRegionNear(player->getWorldPosition(), Region_City, in.number(1));
    }},
    // What he would type into the console ("/ui action questJournal").
    {"player_console", [] (const Values& in, Answer&) {
        PlayerObject* player = in.as<PlayerObject>(0);
        if(player && player->isConnected())
        {
            gMessageLib->sendExecuteConsoleCommand(player, in.text(1));
        }
    }},
    // The group with those of other planets, for the script to know who belongs together: its number, 0 for none.
    {"player_group_id", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player ? uint64(player->getGroupId()) : uint64(0);
    }},
    // From the dead, with this much of health, action and mind.
    {"player_revive", [] (const Values& in, Answer& out) {
        PlayerObject* player = in.as<PlayerObject>(0);
        out = player && player->revive(in.number(1));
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
        spawn.calm = in.yes(8);
        spawn.name = in.text(9);
        out = ScriptFunctions::Instance().createNpc(in.id(0), spawn);
    }},
    {"npc_carry", [] (const Values& in, Answer& out) {
        out = ScriptFunctions::Instance().carry(in.id(0), static_cast<uint32>(in.integer(1)), in.id(2));
    }},
    // Fights nobody and can't be attacked, but spoken to; or the other way round.
    {"npc_calm", [] (const Values& in, Answer&) {
        if(AttackableCreature* npc = in.as<AttackableCreature>(0))
        {
            npc->setCalm(in.yes(1));
        }
    }},
    {"npc_walk", [] (const Values& in, Answer&) {
        CreatureObject* npc = in.as<CreatureObject>(0);
        if(npc && !npc->isDead())
        {
            gFollowers.walk(npc, in.id(1), glm::vec3(in.number(2), in.number(3), in.number(4)), in.number(5));
        }
    }},
    {"npc_mend", [] (const Values& in, Answer&) {
        CreatureObject* npc = in.as<CreatureObject>(0);
        if(npc && !npc->isDead())
        {
            for(uint8 bar : {HamBar_Health, HamBar_Action, HamBar_Mind})
            {
                npc->getHam()->updatePropertyValue(bar, HamProperty_CurrentHitpoints, in.integer(1));
            }
        }
    }},
    {"npc_can_be_hit", [] (const Values& in, Answer&) {
        if(NPCObject* npc = in.as<NPCObject>(0))
        {
            in.yes(1) ? npc->togglePvPStateOn(CreaturePvPStatus_Attackable) : npc->togglePvPStateOff(CreaturePvPStatus_Attackable);
            for(PlayerObject* player : *npc->getRegisteredWatchers())
            {
                gMessageLib->sendUpdatePvpStatus(npc, player);
            }
        }
    }},
    // An entry of a script's own in its menu, and with the ticket droids for one player (radId_serverMenu10).
    {"object_entry", [] (const Values& in, Answer&) { setObjectEntry(in.id(0), in.text(1)); }},
    {"ticket_entry", [] (const Values& in, Answer&) { setTicketDroidEntry(in.id(0), in.text(1)); }},
    {"npc_face", [] (const Values& in, Answer&) {
        AttackableCreature* npc = in.as<AttackableCreature>(0);
        if(npc && in.object(1))
        {
            npc->faceTo(in.object(1));
        }
    }},
    {"npc_has_quest", [] (const Values& in, Answer& out) {
        NPCObject* npc = in.as<NPCObject>(0);
        out = npc && npc->hasQuestSign();
    }},
    {"npc_set_quest", [] (const Values& in, Answer&) {
        if(NPCObject* npc = in.as<NPCObject>(0))
        {
            npc->setQuestSign(in.yes(1));
        }
    }},
    {"npc_follow", [] (const Values& in, Answer& out) {
        CreatureObject* npc = in.as<CreatureObject>(0);
        out = npc && !npc->isDead() && in.as<PlayerObject>(1);
        if(out.value.integer)
        {
            gFollowers.follow(npc, in.id(1), in.id(2), in.number(3));
        }
    }},
    {"npc_stay", [] (const Values& in, Answer&) { gFollowers.stay(in.id(0), in.yes(1)); }},
    {"npc_follow_no_more", [] (const Values& in, Answer&) { gFollowers.stop(in.id(0)); }},
    {"npc_leader", [] (const Values& in, Answer& out) { out = gFollowers.leaderOf(in.id(0)); }},
    {"item_type", [] (const Values& in, Answer& out) {
        Item* item = in.as<Item>(0);
        out = item ? static_cast<int32>(item->getItemType()) : 0;
    }},
    // An entry of the item's menu that uses it (Script.OnUse).
    {"item_menu", [] (const Values& in, Answer&) { ScriptedItem::setMenuText(static_cast<uint32>(in.integer(0)), in.text(1)); }},
    // Which entry of its menu is being used, from 0.
    {"item_menu_entry", [] (const Values&, Answer& out) { out = ScriptedItem::chosenEntry(); }},
    // What it is called in the table attributes; the client shows those that aren't internal.
    {"item_value", [] (const Values& in, Answer& out) {
        Object* item = in.object(0);
        const BString name(in.text(1).c_str());
        out = item && item->hasAttribute(name) ? item->getAttribute<std::string>(name)
            : item && item->hasInternalAttribute(name) ? item->getInternalAttribute<std::string>(name) : std::string();
    }},
    // Here only: the database has it already.
    {"item_set_value", [] (const Values& in, Answer&) {
        Object* item = in.object(0);
        const BString name(in.text(1).c_str());
        if(item && item->hasAttribute(name))
        {
            item->setAttribute(name, in.text(2));
        }
        else if(item && item->hasInternalAttribute(name))
        {
            item->setInternalAttribute(name, in.text(2));
        }
        else if(item && in.yes(3))
        {
            item->addAttribute(name, in.text(2));
        }
    }},
    {"item_remove", [] (const Values& in, Answer&) {
        Item* item = in.as<Item>(0);
        TangibleObject* holder = item ? dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(item->getParentId())) : NULL;
        if(holder)
        {
            gContainerManager->deleteObject(item, holder);
        }
    }},

    // Wherever it is, also in a bank or on another planet.
    {"item_vanish", [] (const Values& in, Answer&) {
        TangibleObject* item = in.as<TangibleObject>(0);     // also a container of a resource
        TangibleObject* holder = item ? dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(item->getParentId())) : NULL;
        if(holder)
        {
            gContainerManager->deleteObject(item, holder);
            return;
        }
        std::stringstream sql;
        sql << "DELETE FROM " << database()->galaxy() << ".items WHERE id = " << in.id(0);
        database()->executeAsyncSql(sql);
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

void ScriptFunctions::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    if(window && window->getOwner())
    {
        const UIListBox* list = dynamic_cast<UIListBox*>(window);
        gScriptEngine->raiseEvent(ScriptEvent("list_answered", window->getOwner()->getId())
            .set("window", static_cast<double>(window->getId())).set("line", action == 0 ? static_cast<double>(element) : -1.0).set("ok", action == 0 || (list && list->nothingChosen()) ? 1.0 : 0.0));
    }
}

//=============================================================================

uint64 ScriptFunctions::createNpc(uint64 templateId, const Spawn& spawn)
{
    // A room that isn't there (yet): nobody.
    const CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(spawn.cell));
    if(spawn.cell && (!cell || !gWorldManager->getObjectById(cell->getParentId())))
    {
        return 0;
    }
    const uint64 id = gWorldManager->getRandomNpNpcIdSequence();
    if(id)
    {
        mSpawns[id] = spawn;
        if(spawn.owner)
        {
            mPrivate[id] = spawn.owner;
        }
        gNonPersistentNpcFactory->requestNpcObject(this, templateId, id, spawn.cell, spawn.position,
                                                   turned(spawn.facing), 0);
    }
    return id;
}

uint64 ScriptFunctions::carry(uint64 npcId, uint32 itemType, uint64 ownerId)
{
    const uint64 id = gWorldManager->getRandomNpId();
    if(id)
    {
        mCarried[id] = Carried{npcId, ownerId};
        NonPersistentItemFactory::Instance()->requestObject(this, itemType, id);
    }
    return id;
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
    if(!spawn.name.empty())
    {
        npc->setFirstName(BString(spawn.name.c_str()));
    }
    AttackableCreature* creature = dynamic_cast<AttackableCreature*>(npc);
    if(creature || dynamic_cast<AttackableStaticNpc*>(npc))
    {
        if(creature)
        {
            creature->setCalm(spawn.calm);
        }
        npc->respawn();		// into the world, and to the NPCs' AI
        if(creature)
        {
            creature->handleEvents();		// at once: a script may send it into a fight before its first turn
        }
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
