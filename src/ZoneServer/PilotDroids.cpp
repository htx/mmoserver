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

#include "PilotDroids.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"

#include <cppconn/resultset.h>

#include "MessageLib/MessageLib.h"
#include "NetworkManager/DispatchClient.h"
#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"
#include "Utils/logger.h"

#include "ContainerManager.h"
#include "Datapad.h"
#include "DroidDevice.h"
#include "Inventory.h"
#include "PlayerObject.h"
#include "ShipObject.h"
#include "SpaceManager.h"
#include "Trade.h"
#include "UIListBox.h"
#include "UIManager.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"

using ::common::DroidProgram;
using ::common::OutOfBand;

namespace {

// Their numbers in the world; no other ids are there. A device's memory has the number after the next one.
const uint64 kFirstComputer = 5497558138880ULL;
const uint64 kFirstProgram = 6597069766656ULL;
const uint64 kMemory = 2;

const char* const kName = "droid_command_name";
const char* const kUnits = "droid_command_program_size";

void tell(PlayerObject* player, const char* file, const char* key) { gMessageLib->SendSystemMessage(OutOfBand(file, key), player); }

void sendRows(PlayerObject* player, uint64 id, const std::vector<std::pair<std::string, std::string>>& rows)
{
    if(!player->isConnected())
    {
        return;
    }
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opAttributeListMessage);
    gMessageFactory->addUint64(id);
    gMessageFactory->addUint32(static_cast<uint32>(rows.size()));
    for(const auto& row : rows)
    {
        gMessageFactory->addString(BString(row.first.c_str()));
        BString value(row.second.c_str());
        value.convert(BSTRType_Unicode16);
        gMessageFactory->addString(value);
    }
    player->getClient()->SendChannelAUnreliable(gMessageFactory->EndMessage(), player->getAccountId(), CR_Client, 9);
}

bool canAct(PlayerObject* player) { return player && player->isConnected() && !player->isDead() && !player->isIncapacitated(); }

}  // namespace

//=============================================================================

void FlightComputerCore::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    mRadialMenu = RadialMenuPtr(new RadialMenu());
    mRadialMenu->addItem(1, 0, radId_initNavicompDpad, radAction_ObjCallback, "@pet/pet_menu:init_navicomp_dpad");
    mRadialMenu->addItem(2, 0, radId_examine, radAction_Default, "");
    mRadialMenu->addItem(3, 0, radId_itemDestroy, radAction_Default, "");
}

void FlightComputerCore::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject);
    if(player && messageType == radId_initNavicompDpad)
    {
        gPilotDroids->initialize(player, this);
        return;
    }
    Item::handleObjectMenuSelect(messageType, srcObject);
}

const DroidProgram* CommandChip::program()
{
    return hasAttribute(kName) ? ::common::droidProgram(getAttribute<std::string>(kName)) : nullptr;
}

void CommandChip::nameIt()
{
    const DroidProgram* what = program();
    setNameFile(what ? "space/droid_commands" : "space/space_item");
    setName(what ? (std::string(what->name) + "_chipname").c_str() : "blank_memory_chip_n");
}

void CommandChip::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    mRadialMenu = RadialMenuPtr(new RadialMenu());
    uint8 number = 0;
    if(!program())
    {
        mRadialMenu->addItem(++number, 0, radId_itemUse, radAction_ObjCallback, "@space/space_interaction:memory_chip_program");
    }
    mRadialMenu->addItem(++number, 0, radId_examine, radAction_Default, "");
    mRadialMenu->addItem(++number, 0, radId_itemDestroy, radAction_Default, "");
}

void CommandChip::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(srcObject);
    if(player && messageType == radId_itemUse)
    {
        gPilotDroids->burn(player, this);
        return;
    }
    Item::handleObjectMenuSelect(messageType, srcObject);
}

//=============================================================================

FlightComputer::FlightComputer(uint64 nr, int level, uint64 datapad) : IntangibleObject(), mLevel(level)
{
    const std::string number = std::to_string(level);
    setId(kFirstComputer + 8 * nr);
    setParentId(datapad);
    setModelString(("object/intangible/ship/shared_navicomputer_" + number + ".iff").c_str());
    setNameFile("space/space_item");
    setName(("navicomputer_" + number + "_n").c_str());
    setDetailFile("space/space_item");
    setDetail(("navicomputer_" + number + "_d").c_str());
    setLoadState(LoadState_Loaded);
}

void FlightComputer::prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount)
{
    mRadialMenu = RadialMenuPtr(new RadialMenu());
    // its own window
    mRadialMenu->addItem(1, 0, radId_programDroid, radAction_Default, "");
    mRadialMenu->addItem(2, 0, radId_itemDestroy, radAction_Default, "");
    mRadialMenu->addItem(3, 0, radId_examine, radAction_Default, "");
}

void FlightComputer::handleObjectMenuSelect(uint8 messageType, Object* source)
{
    if(PlayerObject* player = messageType == radId_itemDestroy ? dynamic_cast<PlayerObject*>(source) : nullptr)
    {
        gPilotDroids->destroy(player, this);
    }
}

void FlightComputer::sendAttributes(PlayerObject* player)
{
    std::vector<std::pair<std::string, std::string>> rows;
    gPilotDroids->addAttributes(player, getId(), &rows);
    sendRows(player, getId(), rows);
}

//=============================================================================

int PilotDroids::Memory::used() const
{
    int units = 0;
    for(const auto& program : programs) units += program.second->units;
    return units;
}

bool PilotDroids::Memory::has(const std::string& name) const
{
    for(const auto& program : programs)
    {
        if(name == program.second->name) return true;
    }
    return false;
}

PilotDroids* PilotDroids::Instance()
{
    static PilotDroids instance;
    return &instance;
}

const PilotDroids::Memory* PilotDroids::memoryOf(const PlayerObject* player, uint64 device) const
{
    const auto his = player ? mMemories.find(player->getId()) : mMemories.end();
    if(his == mMemories.end())
    {
        return nullptr;
    }
    const auto one = his->second.find(device);
    return one != his->second.end() ? &one->second : nullptr;
}

// It is waited for: until then nothing may happen to the thing.
uint64 PilotDroids::_ask(const std::string& call) const
{
    uint64 answer = 0;
    if(DatabaseResult* result = mDatabase->executePrepared("SET STATEMENT innodb_lock_wait_timeout = 2, lock_wait_timeout = 2 FOR SELECT " + std::string(mDatabase->galaxy()) + "." + call, {}))
    {
        if(result->getResultSet() && result->getResultSet()->next())
        {
            answer = result->getResultSet()->getUInt64(1);
        }
        mDatabase->destroyResult(result);
    }
    return answer;
}

void PilotDroids::load(PlayerObject* player)
{
    Datapad* datapad = player->getDataPad();
    if(!datapad)
    {
        return;
    }
    const uint64 playerId = player->getId();
    const std::string g = mDatabase->galaxy(), pad = std::to_string(datapad->getId());
    // a line for each program, or one without any
    mDatabase->executeAsyncSql("SELECT d.device, d.level, p.id, p.program FROM (SELECT " + std::to_string(kFirstComputer) + " + 8 * nr AS device, level FROM " + g + ".flight_computers WHERE parent = " + pad
        + " UNION ALL SELECT " + std::to_string(kFirstDroidDevice) + " + 8 * nr, 0 FROM " + g + ".droids WHERE parent = " + pad + ") d LEFT JOIN " + g + ".droid_programs p ON p.device = d.device",
        [this, playerId] (DatabaseResult* result)
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(playerId));
        Datapad* datapad = player ? player->getDataPad() : nullptr;
        std::unique_ptr<sql::ResultSet>& row = result->getResultSet();
        if(!datapad || !row)
        {
            return;
        }
        std::map<uint64, Memory>& his = mMemories[playerId];
        his.clear();
        while(row->next())
        {
            const uint64 id = row->getUInt64(1);
            int level = row->getInt(2);
            if(!level)
            {
                const DroidDevice* droid = dynamic_cast<DroidDevice*>(datapad->getDataById(id));
                level = droid && droid->type().ranged ? ::common::droidMemoryLevel(const_cast<DroidDevice*>(droid)->data().part("data_module_rating")) : 0;
                if(!level)
                {
                    continue;
                }
                his[id].astromech = true;
            }
            his[id].level = level;
            if(!row->isNull(3))
            {
                if(const DroidProgram* program = ::common::droidProgram(row->getString(4).c_str()))
                {
                    his[id].programs[kFirstProgram + row->getUInt64(3)] = program;
                }
            }
        }
        for(const auto& one : his)
        {
            if(!one.second.astromech)
            {
                FlightComputer* computer = dynamic_cast<FlightComputer*>(datapad->getDataById(one.first));
                if(!computer)
                {
                    computer = new FlightComputer((one.first - kFirstComputer) / 8, one.second.level, datapad->getId());
                    if(!datapad->addData(computer))
                    {
                        LOG(WARNING) << "No room in the datapad of " << playerId << " for a flight computer";
                        delete computer;
                        continue;
                    }
                    gWorldManager->addObject(computer, true);
                }
                gMessageLib->sendCreateInTangible(computer, datapad->getId(), player);
            }
            show(player, one.first);
        }
        gSpaceManager->programsReady(player);
    });
}

void PilotDroids::show(PlayerObject* player, uint64 device)
{
    const Memory* memory = memoryOf(player, device);
    if(!memory || !player->isConnected())
    {
        return;
    }
    TangibleObject pad;
    pad.setId(device + kMemory);
    pad.setParentId(device);
    pad.setModelString(("object/tangible/datapad/shared_droid_datapad_" + std::to_string(memory->level) + ".iff").c_str());
    pad.setNameFile("item_n");
    pad.setName("datapad");
    gMessageLib->sendCreateObjectByCRC(&pad, player, false);
    gMessageLib->sendContainmentMessage(pad.getId(), device, 4, player);
    gMessageLib->sendBaselinesTANO_3(&pad, player);
    gMessageLib->sendBaselinesTANO_6(&pad, player);
    gMessageLib->sendEndBaselines(pad.getId(), player);
    for(const auto& program : memory->programs) _showProgram(player, device, program.first, *program.second);
}

void PilotDroids::_showProgram(PlayerObject* player, uint64 device, uint64 id, const DroidProgram& program)
{
    IntangibleObject object;
    object.setId(id);
    object.setModelString("object/intangible/data_item/shared_droid_command.iff");
    object.setNameFile("space/droid_commands");
    object.setName((std::string(program.name) + "_chipname").c_str());
    gMessageLib->sendCreateInTangible(&object, device + kMemory, player);
}

void PilotDroids::forget(PlayerObject* player, uint64 device, bool forGood)
{
    const std::string g = mDatabase->galaxy(), id = std::to_string(device);
    if(player)
    {
        gSpaceManager->droidGone(player, device);
        const auto his = mMemories.find(player->getId());
        if(his != mMemories.end())
        {
            his->second.erase(device);
        }
    }
    mDatabase->executeAsyncSql("UPDATE " + g + ".ships SET droid = 0 WHERE droid = " + id);
    if(forGood)
    {
        mDatabase->executeAsyncSql("DELETE FROM " + g + ".droid_programs WHERE device = " + id);
    }
}

//=============================================================================

void PilotDroids::initialize(PlayerObject* player, FlightComputerCore* core)
{
    Inventory* inventory = player->getInventory();
    Datapad* datapad = player->getDataPad();
    if(!canAct(player) || !inventory || !datapad || core->getParentId() != inventory->getId() || player->getTrade()->isOffered(core))
    {
        return;
    }
    for(const auto& one : mMemories[player->getId()])
    {
        if(!one.second.astromech)
        {
            for(const char* key : {"already_active_navicomp", "already_active_navicomp2", "already_active_navicomp3"}) tell(player, "space/space_interaction", key);
            return;
        }
    }
    const int level = core->level();
    const uint64 nr = _ask("sf_FlightComputerMake(" + std::to_string(core->getId()) + ", " + std::to_string(inventory->getId()) + ", " + std::to_string(datapad->getId()) + ", " + std::to_string(level) + ")");
    if(!nr)
    {
        tell(player, "space/space_interaction", "failed_to_create_controller");
        return;
    }
    FlightComputer* computer = new FlightComputer(nr, level, datapad->getId());
    LOG(INFO) << "Player " << player->getId() << " has the flight computer " << computer->getId() << " of level " << level << " now";
    gContainerManager->removeObject(core, inventory);
    gWorldManager->destroyObject(core);
    if(!datapad->addData(computer))
    {
        delete computer;	// it is there when he has made room
        return;
    }
    gWorldManager->addObject(computer, true);
    mMemories[player->getId()][computer->getId()].level = level;
    gMessageLib->sendCreateInTangible(computer, datapad->getId(), player);
    show(player, computer->getId());
    tell(player, "pet/pet_menu", "device_added");
}

void PilotDroids::destroy(PlayerObject* player, FlightComputer* computer)
{
    if(!canAct(player) || !player->getDataPad() || player->getDataPad()->getDataById(computer->getId()) != computer)
    {
        return;
    }
    if(gSpaceManager->inSpace())
    {
        gMessageLib->SendSystemMessage(L"Not in space.", player);	// the client has no words for it
        return;
    }
    const uint64 id = computer->getId();
    LOG(INFO) << "Player " << player->getId() << " destroys the flight computer " << id;
    forget(player, id, true);
    mDatabase->executeAsyncSql(std::string("DELETE FROM ") + mDatabase->galaxy() + ".flight_computers WHERE nr = " + std::to_string((id - kFirstComputer) / 8));
    gMessageLib->sendDestroyObject(id, player);
    gWorldManager->destroyObject(computer);
}

//=============================================================================

std::vector<const DroidProgram*> PilotDroids::known(PlayerObject* player)
{
    std::vector<const DroidProgram*> programs;
    for(const DroidProgram& program : ::common::droidPrograms())
    {
        if(player->verifyAbility(BString(program.name).getCrc()))
        {
            programs.push_back(&program);
        }
    }
    return programs;
}

// In his inventory, or in something he carries there.
CommandChip* PilotDroids::_chip(PlayerObject* player, uint64 id) const
{
    CommandChip* chip = dynamic_cast<CommandChip*>(gWorldManager->getObjectById(id));
    Inventory* inventory = player->getInventory();
    if(!chip || !inventory || player->getTrade()->isOffered(chip))
    {
        return nullptr;
    }
    uint64 parent = chip->getParentId();
    for(int deep = 0; deep < 4 && parent; ++deep)
    {
        if(parent == inventory->getId())
        {
            return chip;
        }
        Object* around = gWorldManager->getObjectById(parent);
        parent = around ? around->getParentId() : 0;
    }
    return nullptr;
}

void PilotDroids::handleProgramming(PlayerObject* player, Message* message)
{
    std::vector<std::string> names;
    std::vector<uint64> chips, unwanted;
    auto left = [message] () { return message->getSize() - message->getIndex(); };
    auto count = [&] () -> uint32 { return left() >= 4 ? message->getUint32() : 0; };
    for(uint32 n = std::min<uint32>(count(), 64); n && left() >= 2; --n)
    {
        BString name;
        message->getStringAnsi(name);
        names.push_back(name.getAnsi());
    }
    for(std::vector<uint64>* list : {&chips, &unwanted})
    {
        for(uint32 n = std::min<uint32>(count(), 64); n && left() >= 8; --n) list->push_back(message->getUint64());
    }
    const uint64 device = left() >= 8 ? message->getUint64() : 0;

    const auto his = mMemories.find(player->getId());
    if(!canAct(player) || gSpaceManager->inSpace() || his == mMemories.end() || !his->second.count(device) || !player->getDataPad() || !player->getDataPad()->getDataById(device))
    {
        LOG(WARNING) << "Player " << player->getId() << " can't program " << device;
        return;
    }
    Memory& memory = his->second[device];

    for(uint64 id : unwanted)
    {
        if(memory.programs.erase(id))
        {
            // at once: the same one may be loaded again below
            if(DatabaseResult* result = mDatabase->executePrepared(std::string("DELETE FROM ") + mDatabase->galaxy() + ".droid_programs WHERE id = ?", {std::to_string(id - kFirstProgram)}))
            {
                mDatabase->destroyResult(result);
            }
            gMessageLib->sendDestroyObject(id, player);
        }
    }

    auto put = [&] (const DroidProgram& program, CommandChip* chip) {
        if(memory.has(program.name))
        {
            tell(player, "space/droid_commands", "droid_command_programmed_already");
            return;
        }
        if(memory.used() + program.units > ::common::droidMemory(memory.level))
        {
            tell(player, "space/droid_commands", "droid_command_not_enough_room");
            return;
        }
        const uint64 nr = _ask("sf_DroidProgramLoad(" + std::to_string(device) + ", '" + program.name + "', " + std::to_string(chip ? chip->getId() : 0) + ", " + std::to_string(chip ? chip->getParentId() : 0) + ")");
        if(!nr)
        {
            gMessageLib->SendSystemMessage(L"Nothing has been changed. Please try again later.", player);
            return;
        }
        LOG(INFO) << "Player " << player->getId() << " loads " << program.name << (chip ? " from a chip" : "") << " into " << device;
        if(chip)
        {
            if(Object* around = gWorldManager->getObjectById(chip->getParentId()))
            {
                gContainerManager->removeObject(chip, around);
            }
            gWorldManager->destroyObject(chip);
        }
        memory.programs[kFirstProgram + nr] = &program;
        _showProgram(player, device, kFirstProgram + nr, program);
        tell(player, "space/droid_commands", memory.astromech ? "droid_command_programmed" : "droid_command_programmed_flightcomputer");
    };
    for(const std::string& name : names)
    {
        const DroidProgram* program = ::common::droidProgram(name);
        if(program && player->verifyAbility(BString(program->name).getCrc()))
        {
            put(*program, nullptr);
        }
    }
    for(uint64 id : chips)
    {
        CommandChip* chip = _chip(player, id);
        if(const DroidProgram* program = chip ? chip->program() : nullptr)
        {
            put(*program, chip);
        }
    }
}

void PilotDroids::burn(PlayerObject* player, CommandChip* chip)
{
    if(!canAct(player) || _chip(player, chip->getId()) != chip || chip->program())
    {
        return;
    }
    const std::vector<const DroidProgram*> programs = known(player);
    if(programs.empty())
    {
        tell(player, "space/space_interaction", "no_droid_commands");
        return;
    }
    BStringVector lines;
    for(const DroidProgram* program : programs) lines.push_back(BString((std::string("@space/droid_commands:") + program->name).c_str()));
    mBurning[player->getId()] = chip->getId();
    gUIManager->createNewListBox(this, "handleListBox", "@space/space_interaction:memory_chip_program", "@space/droid_commands:droid_program_prompt", lines, player, SUI_Window_ListBox, SUI_LB_OKCANCEL);
}

void PilotDroids::handleUIEvent(uint32 action, int32 element, BString inputStr, UIWindow* window)
{
    PlayerObject* player = window ? window->getOwner() : nullptr;
    const auto burning = player ? mBurning.find(player->getId()) : mBurning.end();
    if(burning == mBurning.end())
    {
        return;
    }
    CommandChip* chip = _chip(player, burning->second);
    mBurning.erase(burning);
    const std::vector<const DroidProgram*> programs = known(player);
    if(action || !canAct(player) || !chip || chip->program() || element < 0 || element >= static_cast<int32>(programs.size()))
    {
        return;
    }
    chip->addAttributeIncDB(kName, programs[element]->name);
    chip->addAttributeIncDB(kUnits, std::to_string(programs[element]->units));
    chip->nameIt();
    chip->ResetRadialMenu();
    LOG(INFO) << "Player " << player->getId() << " burns " << programs[element]->name << " into chip " << chip->getId();
    gMessageLib->sendDestroyObject(chip->getId(), player);
    gMessageLib->sendCreateTano(chip, player);
}

//=============================================================================

bool PilotDroids::sendProgramAttributes(PlayerObject* player, uint64 id) const
{
    const auto his = mMemories.find(player->getId());
    if(id < kFirstProgram || his == mMemories.end())
    {
        return false;
    }
    for(const auto& memory : his->second)
    {
        const auto program = memory.second.programs.find(id);
        if(program != memory.second.programs.end())
        {
            sendRows(player, id, {{kName, program->second->name}, {kUnits, std::to_string(program->second->units)}});
            return true;
        }
    }
    return false;
}

void PilotDroids::addAttributes(PlayerObject* player, uint64 device, std::vector<std::pair<std::string, std::string>>* rows) const
{
    const Memory* memory = memoryOf(player, device);
    if(!memory)
    {
        return;
    }
    rows->push_back({"droid_program_expended_memory", std::to_string(memory->used()) + "/" + std::to_string(::common::droidMemory(memory->level))});
    // a line for each: the client looks a value with an @ up as a whole
    for(const auto& program : memory->programs)
    {
        rows->push_back({"droid_program_loaded", "@space/droid_commands:" + std::string(program.second->name)});
    }
}
