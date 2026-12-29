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

#include "SpaceManager.h"

#include <algorithm>
#include <cstdio>

#include "DatabaseManager/Database.h"
#include "MessageLib/MessageLib.h"
#include "NetworkManager/Message.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include "Bank.h"
#include "Datapad.h"
#include "ObjectControllerCommandMap.h"
#include "PilotDroids.h"
#include "PlayerObject.h"
#include "ShipObject.h"
#include "SkillManager.h"

using common::DroidProgram;
using common::OutOfBand;
using common::PilotCommand;
using common::ShipBody;
using common::ShipPart;

// What a flight computer or an astromech does with a ship, and the commands of the pilots' professions (docs/SPACE_DROIDS.md). The rules are in
// Common/DroidPrograms.h and Common/PilotCommands.h.

namespace {

const char* const kSpace = "space/space_interaction";
const char* const kPilots = "space/space_pilot_command";
const std::string kEntry = "droid+";    // of the client's list of commands, before the program

const float kFriendReach = 300.0f;
const uint64 kScrambled = 30000, kScrambleAgain = 300000, kStrainAgain = 300000;
const uint64 kStrikeLasts = 300000, kRaidLasts = 180000, kHelpLeaves = 12000;
const uint64 kServiceComes = 10000, kServiceWaits = 60000;
const double kRepairPrice = 0.4;        // credits a point, as at the stations
const int kPackPrice = 500;             // a whole launcher

uint64 clockMs() { return Anh_Utils::Clock::getSingleton()->getLocalTime(); }
float chance() { return (gRandom->getRand() % 10000) / 10000.0f; }
glm::vec3 anywhere()
{
    const glm::vec3 v(chance() * 2 - 1, chance() * 2 - 1, chance() * 2 - 1);
    return glm::length(v) > 0.05f ? glm::normalize(v) : glm::vec3(1, 0, 0);
}
void tell(PlayerObject* player, const char* key, int32 number = 0) { gMessageLib->SendSystemMessage(OutOfBand(kSpace, key, 0, 0, 0, number), player); }
void tellPilot(PlayerObject* player, const char* key) { gMessageLib->SendSystemMessage(OutOfBand(kPilots, key), player); }

int seconds(uint64 until, uint64 now) { return until > now ? static_cast<int>((until - now + 999) / 1000) : 0; }

int tacticsOf(PlayerObject* player) { return player->getSkillModValue(gSkillManager->getSkillModId("pilot_special_tactics")); }

}  // namespace

//=============================================================================
//
// At a terminal
//

bool SpaceManager::handleAssociate(Object* object, Object* target, Message* message)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    unsigned long long shipId = 0, droid = 0;
    if(!player || mInSpace || sscanf(words.getAnsi(), "%llu %llu", &shipId, &droid) < 1)
    {
        return false;
    }
    ShipDevice* device = _shipToChange(player, target, shipId);
    if(!device)
    {
        return false;
    }
    ShipObject* ship = device->ship();
    if(droid)
    {
        const PilotDroids::Memory* memory = gPilotDroids->memoryOf(player, droid);
        const ShipPart* interface = ship->body().part(common::ShipSlot_DroidInterface);
        const char* why = !memory ? "not_an_astromech_for_space"
            : interface && interface->hits <= 0 ? "droid_interface_disabled_no_equip"
            : common::shipTakesAstromech(ship->chassis()) != memory->astromech ? (memory->astromech ? "need_flight_computer" : "need_astromech")
            : !player->verifyAbility(BString(("cert_droid_astromech_" + std::to_string(memory->level)).c_str()).getCrc()) ? "droid_not_certified" : nullptr;
        if(why)
        {
            tell(player, why);
            return false;
        }
        droidGone(player, droid);		// out of the other one
    }
    else if(!ship->droid())
    {
        return true;
    }
    const std::string g = mDatabase->galaxy(), owner = std::to_string(player->getId());
    if(droid)
    {
        mDatabase->executeAsyncSql("UPDATE " + g + ".ships SET droid = IF(id = " + std::to_string(shipId) + ", " + std::to_string(droid) + ", 0) WHERE owner = " + owner + " AND (id = " + std::to_string(shipId)
                                   + " OR droid = " + std::to_string(droid) + ")");
    }
    else
    {
        mDatabase->executeAsyncSql("UPDATE " + g + ".ships SET droid = 0 WHERE owner = " + owner + " AND id = " + std::to_string(shipId));
    }
    LOG(INFO) << "Player " << player->getId() << " puts droid " << droid << " into ship " << shipId;
    ship->setDroid(droid);
    gMessageLib->sendShipChange(ship, ShipChange_Droid, player);
    if(droid)
    {
        tell(player, "ship_droid_set");
        if(!ship->body().part(common::ShipSlot_DroidInterface))
        {
            tell(player, "no_droid_command_module");	// it is in, but can't do anything
        }
    }
    return true;
}

void SpaceManager::droidGone(PlayerObject* player, uint64 device)
{
    if(Flyer* flyer = _flyer(player))
    {
        if(flyer->ship->droid() == device)
        {
            flyer->ship->setDroid(0);
            _tellCrew(flyer->ship, ShipChange_Droid);
            _givePrograms(*flyer);
        }
    }
    if(Datapad* datapad = player->getDataPad())
    {
        for(IntangibleObject* data : *datapad->getData())
        {
            ShipDevice* other = dynamic_cast<ShipDevice*>(data);
            if(other && other->ship() && other->ship()->droid() == device)
            {
                other->ship()->setDroid(0);
                gMessageLib->sendShipChange(other->ship(), ShipChange_Droid, player);
            }
        }
    }
}

//=============================================================================
//
// Programs
//

PlayerObject* SpaceManager::_operatorOf(const Flyer& flyer)
{
    if(!flyer.rooms)
    {
        return _pilotOf(flyer);
    }
    const auto seat = flyer.rooms->seats.find(common::ShipSeat_Operations);
    return seat != flyer.rooms->seats.end() ? _player(seat->second) : nullptr;
}

bool SpaceManager::_mayOperate(const Flyer& flyer, const PlayerObject* player, bool anywhere)
{
    return flyer.rooms && anywhere ? _seatOf(player) != common::ShipSeat_Pilot : _operatorOf(flyer) == player;
}

void SpaceManager::programsReady(PlayerObject* player)
{
    if(Flyer* flyer = _flyer(player))
    {
        _givePrograms(*flyer);
    }
}

void SpaceManager::_givePrograms(const Flyer& flyer)
{
    if(PlayerObject* player = _operatorOf(flyer))
    {
        _setPrograms(player, &flyer);
    }
}

// They are in his list of commands as long as he can run them: the client offers what is in it.
void SpaceManager::_setPrograms(PlayerObject* player, const Flyer* flyer)
{
    std::set<std::string> before, after;
    for(const std::string& command : player->mLearnedCommands)
    {
        if(command.compare(0, kEntry.size(), kEntry) == 0) before.insert(command);
    }
    const PilotDroids::Memory* memory = flyer ? gPilotDroids->memoryOf(flyer->player, flyer->ship->droid()) : nullptr;
    if(memory)
    {
        for(const auto& program : memory->programs) after.insert(kEntry + program.second->name);
    }
    if(before == after)
    {
        return;
    }
    for(const std::string& command : before) player->mLearnedCommands.erase(command);
    player->mLearnedCommands.insert(after.begin(), after.end());
    player->prepareSkillCommands();
    gMessageLib->sendSkillCmdDeltasPLAY_9(player);
}

// After a program or a command: everything that may be different now.
void SpaceManager::_showTuning(ShipObject* ship)
{
    _tellCrew(ship, ShipChange_Tuning);
    _tellCrew(ship, ShipChange_Capacitor);
    _changed(ship, ShipChange_ShieldsMost);
    _changed(ship, ShipChange_Shields);
    _changed(ship, ShipChange_Switched);
    _changed(ship, ShipChange_Flight);
}

bool SpaceManager::handleDroid(Object* object, Message* message)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    Viewer* viewer = player ? _viewer(player) : nullptr;
    Flyer* flyer = _hostOf(player);
    if(!viewer || !flyer || flyer->isAway() || !_mayOperate(*flyer, player, true))
    {
        return false;
    }
    BString words;
    message->getStringUnicode16(words);
    words.convert(BSTRType_ANSI);
    char name[64] = "";
    if(sscanf(words.getAnsi(), "%63s", name) != 1)
    {
        return false;
    }
    std::string wanted = name;
    std::transform(wanted.begin(), wanted.end(), wanted.begin(), ::tolower);

    ShipObject* ship = flyer->ship;
    ShipBody& body = ship->body();
    const uint64 now = clockMs();
    const PilotDroids::Memory* memory = gPilotDroids->memoryOf(flyer->player, ship->droid());
    const DroidProgram* program = common::droidProgram(wanted);
    const char* why = !memory ? "droid_command_fail_no_droid"
        : !body.part(common::ShipSlot_DroidInterface) ? "droid_command_fail_no_interface"
        : !body.works(common::ShipSlot_DroidInterface) || body.strain.down ? "droid_command_fail_interface_disabled"
        : !program || !memory->has(program->name) ? "droid_command_fail_no_command" : nullptr;
    if(why)
    {
        tell(player, why);
        return false;
    }
    if(program->what == DroidProgram::Mute)
    {
        viewer->droidMuted = !viewer->droidMuted;
        tell(player, viewer->droidMuted ? "mute_droid" : "unmute_droid");
        return true;
    }
    if(viewer->droidBusyUntil > now)
    {
        tell(player, "droid_command_delay", seconds(viewer->droidBusyUntil, now));
        return false;
    }
    const common::DroidAnswer answer = common::runDroidProgram(&body, *program);
    if(!answer.refused.empty())
    {
        gMessageLib->SendSystemMessage(OutOfBand(kSpace, answer.refused.c_str(), "", "", "", "", kSpace, answer.part.c_str()), player);
        return false;
    }
    LOG(INFO) << "Player " << player->getId() << " runs " << program->name << " in ship " << ship->getId();
    viewer->droidBusyUntil = now + static_cast<uint64>(body.commandSpeed * program->busy * 1000);
    if(!viewer->droidMuted)
    {
        gMessageLib->SendSystemMessage(OutOfBand("space/droid_commands", program->text), player);
    }
    _showTuning(ship);
    return true;
}

//=============================================================================
//
// Pilots' commands
//

bool SpaceManager::_isAttacked(const Flyer& flyer) const
{
    const uint64 player = flyer.player->getId();
    return std::any_of(mNpcs.begin(), mNpcs.end(), [player] (const std::pair<const uint64, Npc>& n) {
        return n.second.enemy == player && !n.second.goneAt && (n.second.state == Npc::Attacks || n.second.state == Npc::Breaks);
    });
}

bool SpaceManager::_isShip(uint64 id) const
{
    return mNpcs.count(id) || std::any_of(mFlyers.begin(), mFlyers.end(), [id] (const std::pair<const uint64, Flyer>& f) { return f.second.ship->getId() == id; });
}

// The ship that he has for his target: the pilot the one of his ship, anybody else aboard his own, and the pilot's as long as he has none.
uint64 SpaceManager::_aimOf(const Flyer& flyer, const PlayerObject* player)
{
    if(_pilotOf(flyer) != player)
    {
        const uint64 own = player->getTargetId();
        if(own != flyer.ship->getId() && _isShip(own)) return own;
    }
    return flyer.ship->target();
}

bool SpaceManager::handlePilotCommand(Object* object, Object* target, const PilotCommand& command)
{
    PlayerObject* player = dynamic_cast<PlayerObject*>(object);
    Viewer* viewer = player ? _viewer(player) : nullptr;
    Flyer* flyer = _hostOf(player);
    if(!viewer || !flyer || flyer->isAway() || !_mayOperate(*flyer, player, command.what == PilotCommand::Scramble || command.what == PilotCommand::Reactor) || !player->verifyAbility(BString(command.name).getCrc()))
    {
        return false;
    }
    ShipObject* ship = flyer->ship;
    ShipBody& body = ship->body();
    const uint64 now = clockMs();
    const glm::vec3 here = ship->movement().place;
    auto refuse = [player] (const char* key) { tell(player, key); return false; };

    // the second time is his answer to what the ship that has come would cost
    const bool isService = command.what == PilotCommand::CallRepair || command.what == PilotCommand::CallReload || command.what == PilotCommand::CallBoth;
    if(isService && viewer->service.state == Help::Waits)
    {
        viewer->service.state = Help::Works;
        return true;
    }
    if(viewer->restsUntil > now)
    {
        tell(player, "pilot_command_delay");
        tell(player, viewer->restsUntil - now < 60000 ? "pilot_command_delay_bit" : "pilot_command_delay_some");
        return false;
    }

    Flyer* friendly = nullptr;
    const uint64 aimed = target && _isShip(target->getId()) ? target->getId() : _aimOf(*flyer, player);
    auto findFriend = [&] (const char* none, const char* npc, const char* enemy, const char* far) -> bool {
        auto other = std::find_if(mFlyers.begin(), mFlyers.end(), [aimed] (const std::pair<const uint64, Flyer>& f) { return f.second.ship->getId() == aimed; });
        if(!aimed || aimed == ship->getId() || (other == mFlyers.end() && !mNpcs.count(aimed)))
        {
            return refuse(none);
        }
        if(other == mFlyers.end())
        {
            return refuse(npc);
        }
        const std::string his = _sideOf(player), theirs = _sideOf(other->second.player);
        if(!other->second.canBeHit() || _mayFight(*flyer, other->second) || (!his.empty() && !theirs.empty() && his != theirs))
        {
            return refuse(enemy);
        }
        if(glm::distance(here, other->second.ship->movement().place) > kFriendReach)
        {
            return refuse(far);
        }
        friendly = &other->second;
        return true;
    };

    // what speaks against it
    switch(command.what)
    {
    case PilotCommand::Scramble:
        if(viewer->scrambleAgainAt > now) return refuse("iff_spoofed_already");
        if(!_isAttacked(*flyer)) return refuse("iff_spoof_dont_bother");
        break;

    case PilotCommand::Shields:
    case PilotCommand::Weapons:
    case PilotCommand::Thrust:
    case PilotCommand::Reactor:
        // several at the operations station can make one last longer, not stronger
        if(viewer->strainAgainAt > now || flyer->isDown || (flyer->strainUntil && flyer->strain != command.what))
        {
            return refuse(command.what == PilotCommand::Shields ? "already_emerg_shlds" : command.what == PilotCommand::Weapons ? "already_emerg_wpn" : command.what == PilotCommand::Thrust ? "already_emerg_engines"
                                                                                                                                                          : "reactor_pumped_already");
        }
        if(body.disabled()) return refuse("systems_not_ready");
        if(command.what == PilotCommand::Reactor && body.part(common::ShipSlot_Reactor)->general > 1) return refuse("aborting_reactor_pump");
        break;

    case PilotCommand::RepairOther:
        if(!findFriend("vrepairo_repair_target_invalid", "vrepairo_cant_repair_npc", "repairo_cant_heal_enemy", "repairo_out_of_range")) return false;
        if(glm::length(ship->movement().velocity) > 2 || glm::length(friendly->ship->movement().velocity) > 2 || friendly->ship->areWingsOpen())
        {
            tellPilot(player, "cannot_repair_other_must_shutdown");
            return false;
        }
        break;

    case PilotCommand::JumpStart:
        if(body.disabled()) return refuse("jstart_systems_disabled");
        if(!body.part(common::ShipSlot_Shield)) return refuse("jstart_no_shield");
        if(!findFriend("jstart_no_target", "jstart_cant_repair_npc", "jstart_cant_heal_enemy", "jstart_out_of_range")) return false;
        if(!friendly->ship->body().works(common::ShipSlot_Shield)) return refuse("jstart_target_no_shield");
        if(body.capacitor < body.mostCapacitor() / 2) return refuse("jstart_not_charged");
        break;

    case PilotCommand::Pulse:
        if(flyer->pulseAt) return refuse("epulse_already");
        if(body.disabled()) return refuse("epulse_systems_disabled");
        if(body.capacitor < body.mostCapacitor() / 2) return refuse("epulse_not_charged");
        if(command.rank < 3)
        {
            bool friends = false;
            _forEachShip([&] (ShipObject* other) {
                const Orders* orders = _ordersOf(other->getId());
                const Flyer* his = other->pilot() ? _flyer(other->pilot()) : nullptr;
                const bool isFriend = (his && !_mayFight(*flyer, *his)) || (orders && orders->ward);
                friends = friends || (other != ship && isFriend && glm::distance(here, other->movement().place) < 200.0f + 100 * command.rank);
            });
            if(friends) return refuse("epulse_not_enemy");
        }
        break;

    case PilotCommand::Bombers:
    {
        if(viewer->strike.state != Help::None) return refuse("already_bmbr_strike");
        if(body.disabled()) return refuse("systems_disabled_strike_pack");
        const auto npc = mNpcs.find(aimed);
        if(npc == mNpcs.end())
        {
            if(std::any_of(mFlyers.begin(), mFlyers.end(), [aimed] (const std::pair<const uint64, Flyer>& f) { return f.second.ship->getId() == aimed; }))
            {
                tellPilot(player, "bomberstrike_not_at_player");
                return false;
            }
        }
        if(npc == mNpcs.end() || npc->second.goneAt || npc->second.ship->side == "imperial" || (npc->second.orders && npc->second.orders->ward))
        {
            tell(player, "bomber_not_enemy_1");
            return refuse("bomber_not_enemy_2");
        }
        break;
    }

    case PilotCommand::Pirates:
        if(viewer->raid.state != Help::None) return refuse("already_pirate_raid");
        if(body.disabled()) return refuse("systems_disabled_pirate_raid");
        break;

    case PilotCommand::NebulaBlast:
        if(flyer->blastAt) return refuse("nblast_already");
        if(body.disabled()) return refuse("nblast_systems_disabled");
        if(!_isInNebula(here)) return refuse("nblast_no_nebula");
        if(body.capacitor < body.mostCapacitor() / 2) return refuse("nblast_not_ready");
        break;

    case PilotCommand::CallRepair:
    case PilotCommand::CallReload:
    case PilotCommand::CallBoth:
        if(!_callService(*viewer, *flyer, command.what != PilotCommand::CallReload, command.what != PilotCommand::CallRepair))
        {
            return false;
        }
        viewer->restsUntil = now + common::pilotRest();
        return true;

    case PilotCommand::Repair:
        break;
    }

    // whether it works
    const float well = common::tryPilotCommand(tacticsOf(player), command.rank, chance());
    const bool works = well >= 0, badly = well <= common::kBadMiss;
    LOG(INFO) << "Player " << player->getId() << " tries " << command.name << ": " << well;
    if(command.what == PilotCommand::Repair || command.what == PilotCommand::RepairOther)
    {
        const bool isHis = command.what == PilotCommand::Repair;
        ShipObject* mended = isHis ? ship : friendly->ship;
        if(!common::shareDamage(&mended->body(), &body, well))
        {
            return refuse(isHis ? "vampiric_repair_useless_abort" : "vampiric_other_repair_useless_abort");
        }
        if(isHis)
        {
            tell(player, "vampiric_repair");
            tell(player, "vampiric_repair2");
        }
        else
        {
            tell(player, "vampiric_repair_other_underway");
            _tellCrew(*friendly, OutOfBand(kPilots, "vampiric_repair_other_underway_recipient"));
        }
        tell(player, common::sharedDamageText(well));
        for(ShipObject* changed : {ship, mended})
        {
            _changed(changed, ShipChange_Damage);
            _changed(changed, ShipChange_Flight);
        }
        viewer->restsUntil = now + common::pilotRest();
        return true;
    }
    viewer->restsUntil = now + common::pilotRest();
    switch(command.what)
    {
    case PilotCommand::Scramble:
        viewer->scrambleAgainAt = now + kScrambleAgain;
        if(!works) return refuse("iff_spoofing_unsuccessful");
        flyer->scrambledUntil = now + kScrambled;
        for(auto& one : mNpcs)
        {
            Npc& npc = one.second;
            if(npc.enemy == flyer->player->getId() && (npc.state == Npc::Attacks || npc.state == Npc::Breaks))
            {
                npc.enemy = 0;
                npc.lockedSince = 0;
                npc.state = npc.haunt ? Npc::Returns : Npc::Roams;
                npc.until = 0;
            }
        }
        tell(player, "iff_spoofed");
        break;

    case PilotCommand::Shields:
    case PilotCommand::Weapons:
    case PilotCommand::Thrust:
    case PilotCommand::Reactor:
        viewer->strainAgainAt = now + kStrainAgain;
        tell(player, command.what == PilotCommand::Shields ? "emergency_shields" : command.what == PilotCommand::Weapons ? "emergency_weapons" : command.what == PilotCommand::Thrust ? "emergency_thrust" : "do_reactor_pump_one");
        if(!works)
        {
            _shutDown(*flyer, badly);
            break;
        }
        if(command.what == PilotCommand::Reactor)
        {
            tell(player, "do_reactor_pump_two");
        }
        _strain(*flyer, command.what, std::max(now, flyer->strainUntil) + common::pilotStrainLasts(well));
        break;

    case PilotCommand::JumpStart:
    {
        tell(player, "jstart_beginning");
        if(!works)
        {
            if(!badly) return refuse("jstart_failure");
            tell(player, "jstart_big_failure");
            tell(player, "jstart_big_failure2");
            for(auto& p : body.parts) p.second.hits = std::max(std::min(1.0f, p.second.hits), p.second.hits - p.second.maxHits * 0.1f);
            _changed(ship, ShipChange_Damage);
            _changed(ship, ShipChange_Flight);
            return false;
        }
        common::jumpStart(&body, &friendly->ship->body(), command.rank);
        _tellCrew(ship, ShipChange_Capacitor);
        _changed(ship, ShipChange_Shields);
        _changed(friendly->ship, ShipChange_Shields);
        _tellCrew(*friendly, OutOfBand(kSpace, "jstart_recipient_alert", 0, 0, player->getId()));
        break;
    }

    case PilotCommand::Pulse:
        if(!works && !badly) return refuse("energy_pulse_failure");
        tell(player, "epulse_firing");
        flyer->pulse = works ? command.rank : -command.rank;
        flyer->pulseAt = now + 2000;
        flyer->pulseBy = player->getId();
        break;

    case PilotCommand::Bombers:
    {
        if(!works) return refuse("bomberstrike_bad_skillcheck");
        const char* const bombers[] = {"imp_tie_bomber_tier2", "imp_tie_bomber_tier2", "imp_tie_bomber_tier3"};
        const char* const fighters[] = {"imp_tie_fighter_tier2", "imp_tie_fighter_tier3", "imp_tie_fighter_tier4"};
        Help& help = viewer->strike = Help();
        const glm::vec3 from = here - common::noseOf(ship->movement().rotation) * 900.0f;
        for(int i = 0; i < 2 * command.rank; ++i)
        {
            const bool bomber = i < command.rank;
            const uint64 id = _callHelp(player, (bomber ? bombers : fighters)[command.rank - 1], from + anywhere() * 120.0f, here, false);
            if(!id) continue;
            orderAttack(id, aimed);
            help.ships.push_back(id);
            if(bomber) help.bombers.insert(id);
        }
        if(help.ships.empty()) return refuse("bomberstrike_none_available");
        help.state = Help::Comes;
        help.target = aimed;
        help.until = now + kStrikeLasts;
        tell(player, "calling_bomberstrike");
        break;
    }

    case PilotCommand::Pirates:
    {
        std::vector<const std::string*> kits;
        for(const auto& haunt : mHaunts)
        {
            const auto kind = mKinds.find(haunt->kit);
            if(kind != mKinds.end() && kind->second.enemy == "all" && kind->second.side != "rebel" && kind->second.side != "imperial") kits.push_back(&haunt->kit);
        }
        if(kits.empty())
        {
            tellPilot(player, "pirateraid_none_available");
            return false;
        }
        if(!works) return refuse("none_around_pirate_raid");
        Help& help = viewer->raid = Help();
        const std::string kit = *kits[gRandom->getRand() % kits.size()];
        const glm::vec3 from = here + anywhere() * 1500.0f;
        for(int i = 0; i < (command.rank == 1 ? 3 : 5); ++i)
        {
            if(const uint64 id = _callHelp(player, kit, from + anywhere() * 150.0f, here, false)) help.ships.push_back(id);
        }
        help.state = Help::Works;
        help.until = now + kRaidLasts;
        tell(player, "calling_pirate_raid");
        break;
    }

    case PilotCommand::NebulaBlast:
        tell(player, "nblast_calling");
        flyer->blast = well;
        flyer->blastAt = now + 4000;
        flyer->blastBy = player->getId();
        break;

    default:
        break;
    }
    return true;
}

//=============================================================================

void SpaceManager::_strain(Flyer& flyer, PilotCommand::What what, uint64 until)
{
    flyer.strain = what;
    flyer.strainUntil = until;
    flyer.isDown = false;
    ShipBody& body = flyer.ship->body();
    body.strain = common::pilotStrain(what);
    body.power();
    _showTuning(flyer.ship);
}

void SpaceManager::_shutDown(Flyer& flyer, bool badly)
{
    flyer.isDown = true;
    flyer.strainUntil = clockMs() + (badly ? 30000 : 10000);
    ShipBody& body = flyer.ship->body();
    body.strain = ShipBody::Strain();
    body.strain.down = true;
    body.power();
    if(body.boosts)
    {
        _setBooster(flyer, false);
    }
    _tellCrew(flyer, OutOfBand(kSpace, "scramming_reactor"));
    _showTuning(flyer.ship);
}

uint64 SpaceManager::_callHelp(PlayerObject* player, const std::string& kit, const glm::vec3& place, const glm::vec3& to, bool ward)
{
    const uint64 id = callShip(player, kit, place, to, ward, 0);
    if(Orders* orders = id ? _ordersOf(id) : nullptr)
    {
        orders->isMissions = false;
    }
    return id;
}

void SpaceManager::_sendAway(Help& help, uint64 now)
{
    for(uint64 id : help.ships)
    {
        if(Orders* orders = _ordersOf(id))
        {
            orders->prey = orders->hunts = 0;
            const auto npc = mNpcs.find(id);
            const glm::vec3 here = npc != mNpcs.end() ? npc->second.ship->movement().place : orders->place;
            if(npc != mNpcs.end())
            {
                npc->second.enemy = npc->second.foe = 0;
                npc->second.state = Npc::Roams;
            }
            orderRoute(id, 1, {here + anywhere() * 3000.0f});
        }
    }
    help.state = Help::Leaves;
    help.until = now + kHelpLeaves;
}

// Who has called them leaves: nobody would send them away any more.
void SpaceManager::_dismissHelp(Viewer& viewer)
{
    for(Help* help : {&viewer.strike, &viewer.raid, &viewer.service})
    {
        for(uint64 id : help->ships) dismissShip(id);
        *help = Help();
    }
}

// The bolt goes nowhere and hits them all: each by what its side is turned to him.
void SpaceManager::_pulse(Flyer& flyer)
{
    ShipObject* ship = flyer.ship;
    const int rank = std::abs(flyer.pulse);
    const bool backfires = flyer.pulse < 0;
    PlayerObject* player = _player(flyer.pulseBy);
    flyer.pulseAt = 0;
    if(ship->body().disabled() || flyer.isAway())
    {
        return;
    }
    const common::PilotPulse pulse = common::makePulse(&ship->body(), rank);
    _tellCrew(ship, ShipChange_Capacitor);
    _changed(ship, ShipChange_Shields);
    Shot shot;
    shot.shooter = ship->getId();
    shot.player = flyer.pulseBy;
    shot.weapon.minDamage = shot.weapon.maxDamage = pulse.damage;
    shot.weapon.onShields = shot.weapon.onArmor = 1;
    shot.aimedAt = common::ShipSlot_None;
    const glm::vec3 here = ship->movement().place;
    if(backfires)
    {
        if(player) tell(player, "energy_pulse_big_failure");
        shot.velocity = anywhere();
        shot.player = 0;
        shot.weapon.minDamage = shot.weapon.maxDamage = pulse.damage / 2;
        _hit(ship, shot);
        return;
    }
    flyer.safeUntil = 0;
    std::vector<ShipObject*> near;
    for(auto& f : mFlyers)
    {
        ShipObject* other = f.second.ship;
        if(_canBeHitBy(f.second, ship->getId()) && !other->body().destroyed() && glm::distance(here, other->movement().place) < pulse.reach + other->radius()) near.push_back(other);
    }
    for(auto& one : mNpcs)
    {
        ShipObject* other = one.second.ship;
        const bool ward = one.second.orders && one.second.orders->ward;
        if(!one.second.goneAt && (!ward || pulse.hitsFriends) && glm::distance(here, other->movement().place) < pulse.reach + other->radius()) near.push_back(other);
    }
    for(ShipObject* other : near)
    {
        shot.velocity = other->movement().place - here;
        shot.velocity = glm::length(shot.velocity) > 0.1f ? glm::normalize(shot.velocity) : anywhere();
        if(pulse.hitsParts && !other->body().parts.empty())
        {
            shot.aimedAt = std::next(other->body().parts.begin(), gRandom->getRand() % other->body().parts.size())->first;
        }
        _hit(other, shot);
    }
    LOG(INFO) << "The pulse of ship " << ship->getId() << " has " << pulse.damage << " points and hits " << near.size();
}

//=============================================================================
//
// What goes on by itself
//

void SpaceManager::_pilots(uint64 now)
{
    for(auto& f : mFlyers)
    {
        Flyer& flyer = f.second;
        if(flyer.pulseAt && flyer.pulseAt <= now)
        {
            _pulse(flyer);
        }
        if(flyer.blastAt && flyer.blastAt <= now)
        {
            _nebulaBlast(flyer);
        }
        if(flyer.rooms && !flyer.isAway())
        {
            _inside(flyer, now);
        }
        if(flyer.strainUntil && flyer.strainUntil <= now)
        {
            const bool down = flyer.isDown, pumped = !down && flyer.strain == PilotCommand::Reactor;
            flyer.strainUntil = 0;
            flyer.isDown = false;
            flyer.ship->body().strain = ShipBody::Strain();
            flyer.ship->body().power();
            _showTuning(flyer.ship);
            for(const char* key : {down ? "beginning_reactor_restart" : pumped ? "reactor_normalizing" : "emergency_reset", down ? "emergency_reset" : pumped ? "reactor_stabilized" : ""})
            {
                if(*key) _tellCrew(flyer, OutOfBand(kSpace, key));
            }
        }
    }
    std::vector<Viewer*> viewers;
    _forEachViewer([&viewers] (Viewer& viewer) { viewers.push_back(&viewer); });
    for(Viewer* viewer : viewers)
    {
        if(viewer->droidBusyUntil && viewer->droidBusyUntil <= now)
        {
            viewer->droidBusyUntil = 0;
            if(!viewer->droidMuted)
            {
                tell(viewer->player, "droid_delay_ready");
            }
        }
        if(viewer->restsUntil && viewer->restsUntil <= now)
        {
            viewer->restsUntil = 0;
            tell(viewer->player, "pilot_command_timer_compelete");
        }
        Flyer* flyer = _hostOf(viewer->player);
        if(!flyer)
        {
            continue;
        }
        for(Help* help : {&viewer->strike, &viewer->raid, &viewer->service})
        {
            if(help->state == Help::None || help->looksAt > now)
            {
                continue;
            }
            help->looksAt = now + 1000;
            if(help->state == Help::Leaves)
            {
                if(help->until <= now)
                {
                    for(uint64 id : help->ships) dismissShip(id);
                    *help = Help();
                }
                continue;
            }
            if(help == &viewer->strike) _strike(*viewer, now);
            else if(help == &viewer->raid) _raid(*viewer, *flyer, now);
            else _service(*viewer, *flyer, now);
        }
    }
}

void SpaceManager::_strike(Viewer& viewer, uint64 now)
{
    Help& help = viewer.strike;
    if(help.state == Help::Comes && mNpcs.count(help.ships.front()))
    {
        help.state = Help::Works;
        tell(viewer.player, "bombers_arriving");
    }
    const size_t all = help.ships.size() + help.lost;
    for(auto ship = help.ships.begin(); ship != help.ships.end();)
    {
        if(isCalled(*ship))
        {
            ++ship;
            continue;
        }
        tell(viewer.player, help.bombers.count(*ship) ? "strike_bomber_destroyed" : "escort_ship_destroyed");
        ++help.lost;
        ship = help.ships.erase(ship);
    }
    const auto target = mNpcs.find(help.target);
    const bool done = target == mNpcs.end() || target->second.goneAt;
    if(done || help.lost * 2 >= all || help.until <= now)
    {
        tell(viewer.player, done ? "bombers_mission_complete" : help.until <= now ? "strikeforce_withdrawing" : "bombers_evacuating");
        _sendAway(help, now);
    }
}

// They go for whoever attacks him, and for himself when there is nobody else.
void SpaceManager::_raid(Viewer& viewer, Flyer& flyer, uint64 now)
{
    Help& help = viewer.raid;
    help.looksAt = now + 4000;
    help.ships.erase(std::remove_if(help.ships.begin(), help.ships.end(), [this] (uint64 id) { return !isCalled(id); }), help.ships.end());
    if(help.ships.empty())
    {
        help = Help();
        return;
    }
    if(help.until <= now)
    {
        _sendAway(help, now);
        return;
    }
    for(uint64 id : help.ships)
    {
        const auto pirate = mNpcs.find(id);
        const Orders* orders = _ordersOf(id);
        if(pirate == mNpcs.end() || !orders || (orders->prey && isCalled(orders->prey)))
        {
            continue;
        }
        uint64 prey = 0;
        float distance = 3000;
        for(const auto& one : mNpcs)
        {
            const bool other = std::find(help.ships.begin(), help.ships.end(), one.first) == help.ships.end();
            const float to = glm::distance(one.second.ship->movement().place, pirate->second.ship->movement().place);
            if(other && !one.second.goneAt && one.second.enemy == flyer.player->getId() && to < distance)
            {
                prey = one.first;
                distance = to;
            }
        }
        if(prey || orders->hunts != flyer.player->getId())
        {
            orderAttack(id, prey ? prey : flyer.player->getId());
        }
    }
}

bool SpaceManager::_callService(Viewer& viewer, Flyer& flyer, bool mends, bool reloads)
{
    PlayerObject* player = viewer.player;
    if(flyer.rooms)
    {
        tellPilot(player, "spacerepair_no_pob");
        return false;
    }
    const char* why = viewer.service.state != Help::None ? "repair_otw" : flyer.ship->body().disabled() ? "systems_disabled_repair_abort"
        : _isAttacked(flyer) ? "unable_to_call_repairship" : glm::length(flyer.ship->movement().velocity) > 2 ? "cant_be_moving" : nullptr;
    if(why)
    {
        tell(player, why);
        return false;
    }
    viewer.service = Help();
    viewer.service.state = Help::Comes;
    viewer.service.until = clockMs() + kServiceComes;
    viewer.service.mends = mends;
    viewer.service.reloads = reloads;
    tell(player, "calling_repair_ship");
    return true;
}

void SpaceManager::_service(Viewer& viewer, Flyer& flyer, uint64 now)
{
    Help& help = viewer.service;
    PlayerObject* player = viewer.player;
    ShipObject* ship = flyer.ship;
    ShipBody& body = ship->body();
    if(flyer.isAway() || _isAttacked(flyer))
    {
        if(!help.ships.empty())
        {
            tellPilot(player, "spacerepair_attack");
        }
        _sendAway(help, now);
        return;
    }
    if(help.state == Help::Comes)
    {
        if(help.until > now)
        {
            return;
        }
        const glm::vec3 here = ship->movement().place;
        if(help.ships.empty())
        {
            const glm::vec3 from = anywhere();
            const uint64 id = _callHelp(player, "reb_freightermedium_tier1", here + from * 600.0f, here, true);
            if(!id)
            {
                tellPilot(player, "spacerepair_no_station");
                help = Help();
                return;
            }
            orderRoute(id, 1, {here + from * 130.0f});
            help.ships.push_back(id);
            tell(player, "repair_arrive_hyperspace");
            return;
        }
        const auto npc = mNpcs.find(help.ships.front());
        if(npc == mNpcs.end() || glm::distance(npc->second.ship->movement().place, here) > 280)
        {
            if(help.until + 60000 < now)
            {
                _sendAway(help, now);
            }
            return;
        }

        // half of what is broken; launchers that are half empty
        const int repairs = help.mends ? static_cast<int>(common::shipDamagePoints(body) / 2 * kRepairPrice) : 0;
        int packs = 0;
        for(const auto& p : body.parts) packs += help.reloads && p.second.maxAmmo > 0 && p.second.ammo * 2 <= p.second.maxAmmo ? kPackPrice : 0;
        help.price = repairs + packs;
        if(!help.price)
        {
            tellPilot(player, help.mends ? "spacerepair_unnecessary" : "spacerepair_no_reload_needed");
            _sendAway(help, now);
            return;
        }
        tellPilot(player, "inspacerepair_service_fee");
        // the client has no words for the sum
        gMessageLib->SendSystemMessage(L"That would be " + std::to_wstring(help.price) + L" credits.", player);
        tellPilot(player, "spacereload_confirm_instructions");
        if(help.reloads)
        {
            tellPilot(player, "inspacereload_notice");
        }
        help.state = Help::Waits;
        help.until = now + kServiceWaits;
        return;
    }
    if(help.state == Help::Waits)
    {
        if(help.until <= now)
        {
            _sendAway(help, now);
        }
        return;
    }

    Bank* bank = dynamic_cast<Bank*>(player->getEquipManager()->getEquippedObject(CreatureEquipSlot_Bank));
    if(!bank || bank->credits() < help.price || !bank->updateCredits(-help.price))
    {
        tellPilot(player, help.mends && help.reloads ? "spacerepair_not_enough_repair_rearm" : help.mends ? "spacerepair_not_enough_money_repair" : "spacerepair_not_enough_money_rearm");
        _sendAway(help, now);
        return;
    }
    if(help.mends)
    {
        auto mend = [] (float* what, float most) { *what += (most - *what) / 2; };
        mend(&body.hull, body.maxHull);
        for(auto& p : body.parts)
        {
            mend(&p.second.hits, p.second.maxHits);
            mend(&p.second.armor, p.second.maxArmor);
        }
        body.power();
        _changed(ship, ShipChange_Damage);
        _changed(ship, ShipChange_Flight);
        tell(player, "complete_repair");
    }
    if(help.reloads)
    {
        for(auto& p : body.parts)
        {
            if(p.second.maxAmmo > 0 && p.second.ammo * 2 <= p.second.maxAmmo) p.second.ammo = std::max(p.second.ammo, p.second.maxAmmo * 9 / 10);
        }
        _tellCrew(ship, ShipChange_Ammunition);
    }
    LOG(INFO) << "Player " << player->getId() << " pays " << help.price << " credits for a repair ship";
    _saveShip(flyer);
    _sendAway(help, now);
}
