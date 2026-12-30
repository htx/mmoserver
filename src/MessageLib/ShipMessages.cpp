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

#include "MessageLib.h"
#include "ZoneServer/GuildManager.h"

#include <cstring>
#include <string>

#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"

#include "ZoneServer/CellObject.h"
#include "ZoneServer/ObjectControllerOpcodes.h"
#include "ZoneServer/PlayerObject.h"
#include "ZoneServer/ShipObject.h"
#include "ZoneServer/ZoneOpcodes.h"

// The ship object and what is said about ships in space: docs/SPACE.md has the layouts. Three numbers for turning are pitch, yaw, roll in the
// ship's packages, but yaw, pitch, roll in its movements (measured with the client).

namespace {

// A baseline's or a delta's data, which has to be complete before its size is known.
class Body
{
public:
    template <typename T> Body& add(T value)
    {
        mData.append(reinterpret_cast<const char*>(&value), sizeof(T));
        return *this;
    }
    Body& text(const std::string& value)
    {
        add<uint16>(static_cast<uint16>(value.size()));
        mData += value;
        return *this;
    }
    // Pre-CU names have no letters outside of Latin 1.
    Body& wide(const std::string& value)
    {
        add<uint32>(static_cast<uint32>(value.size()));
        for (unsigned char c : value) add<uint16>(c);
        return *this;
    }
    // A list by slot, which is one of the fields of a package: how many, how often it has changed, and for each 0, slot, value.
    template <typename Get> Body& slots(const ShipObject& ship, uint8 package, uint16 field, Get get, bool isChange = false)
    {
        uint32 count = 0;
        for (const auto& p : ship.body().parts) count += get(p.first, p.second, nullptr);
        const uint32 before = ship.countChanges(package, field, 0);
        add<uint32>(count).add<uint32>(ship.countChanges(package, field, isChange ? count : before < count ? count - before : 0));
        for (const auto& p : ship.body().parts)
        {
            char bytes[4];
            if (get(p.first, p.second, bytes))
            {
                add<uint8>(0).add<int32>(p.first);
                mData.append(bytes, 4);
            }
        }
        return *this;
    }
    // The change of such a list: the entry of a slot is gone.
    Body& gone(const ShipObject& ship, uint8 package, uint16 field, int slot)
    {
        return add<uint16>(field).add<uint32>(1).add<uint32>(ship.countChanges(package, field, 1)).add<uint8>(1).add<int32>(slot).add<uint32>(0);
    }
    template <typename Get> Body& change(const ShipObject& ship, uint8 package, uint16 field, Get get)
    {
        return add<uint16>(field).slots(ship, package, field, get, true);
    }
    Body& empty() { return add<uint32>(0).add<uint32>(0); }

    const std::string& data() const { return mData; }

private:
    std::string mData;
};

template <typename T> bool give(char* bytes, T value)
{
    static_assert(sizeof(T) == 4, "four bytes for each");
    if (bytes) std::memcpy(bytes, &value, 4);
    return true;
}

bool isWeapon(int slot) { return slot >= common::ShipSlot_Weapon0 && slot <= common::ShipSlot_Weapon7; }

// bit 0: works not at all, bit 2: it is on
uint32 flagsOf(const ShipObject& ship, int slot, const common::ShipPart& part)
{
    return (part.works() || part.maxHits <= 0 ? 0 : 1) | (slot == common::ShipSlot_Booster && ship.body().boosts ? 4 : 0);
}

// what is in a launcher: now, at most, which kind
uint32 ammunition(const common::ShipPart& part, uint16 field) { return static_cast<uint32>(field == 14 ? part.ammo : field == 15 ? part.maxAmmo : part.ammoKind); }

const std::string kNoSide;

// the client's "conversable" among an object's options: it can be hailed
const uint32 kConversable = 0x8;
// and that its wings are open
const uint32 kWingsOpen = 0x4000;
uint32 conditionOf(const ShipObject& ship) { return (ship.voice() ? kConversable | 1 : 1) | (ship.areWingsOpen() ? kWingsOpen : 0); }

}  // namespace

//======================================================================================================================

void MessageLib::_sendShip(uint32 opcode, const ShipObject* ship, uint8 package, const std::string& data, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opcode);
    mMessageFactory->addUint64(ship->getId());
    mMessageFactory->addUint32(opSHIP);
    mMessageFactory->addUint8(package);
    mMessageFactory->addUint32(static_cast<uint32>(data.size()));
    mMessageFactory->addData(reinterpret_cast<const uint8_t*>(data.data()), static_cast<uint16>(data.size()));
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

//======================================================================================================================
//
// What everybody sees of it: 11 fields of a thing, 11 of a ship.
//
namespace {
std::string shipCommon(const ShipObject& ship)
{
    const common::ShipBody& b = ship.body();
    Body d;
    d.add<uint16>(22);
    d.add<float>(1).text(ship.nameFile()).add<uint32>(0).text(ship.nameKey()).wide(ship.customName());
    d.add<uint32>(1).text("").empty();
    d.add<uint32>(conditionOf(ship)).add<uint32>(0).add<uint32>(0).add<uint32>(100).add<uint8>(1);

    d.add<float>(1.1f);     // how much it slides in turns
    d.add<float>(b.hull).add<float>(b.maxHull).add<uint32>(ship.chassisCrc());
    d.slots(ship, 3, 15, [] (int, const common::ShipPart& p, char* to) { return give(to, p.maxArmor); });
    d.slots(ship, 3, 16, [] (int, const common::ShipPart& p, char* to) { return give(to, p.armor); });
    d.slots(ship, 3, 17, [] (int, const common::ShipPart& p, char* to) { return give(to, p.hits); });
    d.slots(ship, 3, 18, [] (int, const common::ShipPart& p, char* to) { return give(to, p.maxHits); });
    d.slots(ship, 3, 19, [&ship] (int slot, const common::ShipPart& p, char* to) { return give(to, flagsOf(ship, slot, p)); });
    d.add<float>(b.maxShield[0]).add<float>(b.maxShield[1]);
    return d.data();
}

// How it moves, what is in it: 2 fields of a thing, 21 of a ship.
std::string shipShared(const ShipObject& ship)
{
    const common::ShipBody& b = ship.body();
    const ShipObject::Flight f = ship.flight();
    Body d;
    d.add<uint16>(23);
    d.add<uint32>(0x6E).empty();
    d.add<uint16>(ship.number());
    d.add<float>(f.acceleration).add<float>(f.braking);
    d.add<float>(f.turnAcceleration.y).add<float>(f.turnAcceleration.x).add<float>(f.turnAcceleration.z);
    const glm::vec3 turn = ship.turnNow();
    d.add<float>(turn.y).add<float>(turn.x).add<float>(turn.z);
    d.add<float>(f.speed);
    d.add<uint64>(ship.target()).add<uint32>(ship.targetSlot());

    // the parts that can be aimed at: how many bytes, how many bits, the bits
    uint32 bits = 0, count = 0;
    for (const auto& p : b.parts)
    {
        if (p.second.targetable && p.second.works())
        {
            bits |= 1u << p.first;
            count = p.first + 1;
        }
    }
    const uint32 bytes = (count + 7) / 8;
    d.add<uint32>(bytes).add<uint32>(count);
    for (uint32 i = 0; i < bytes; ++i) d.add<uint8>(static_cast<uint8>(bits >> (8 * i)));

    d.slots(ship, 6, 15, [] (int, const common::ShipPart& p, char* to) { return give(to, p.crc); });
    d.text(kNoSide).text(ship.kind).text(kNoSide).text(ship.side);
    d.add<float>(b.shield[0]).add<float>(b.shield[1]);
    d.add<uint32>(ship.pilot() ? gGuildManager->guildIdOf(ship.pilot()->getId()) : 0);
    return d.data();
}

// For the owner: what the parts need and do.
std::string shipOwner(const ShipObject& ship)
{
    const common::ShipBody& b = ship.body();
    const ShipObject::Flight f = ship.flight();
    Body d;
    d.add<uint16>(41);
    d.add<uint32>(0).add<uint32>(0);
    d.slots(ship, 1, 2, [&b] (int slot, const common::ShipPart& p, char* to) { return give(to, b.generalOf(slot, p)); });
    d.slots(ship, 1, 3, [&b] (int slot, const common::ShipPart& p, char* to) { return give(to, b.economyOf(slot, p)); });
    d.slots(ship, 1, 4, [] (int, const common::ShipPart& p, char* to) { return give(to, p.energy); });
    d.slots(ship, 1, 5, [] (int, const common::ShipPart& p, char* to) { return give(to, p.mass); });
    d.slots(ship, 1, 6, [] (int, const common::ShipPart&, char* to) { return give(to, uint32(0)); });
    d.empty();
    d.slots(ship, 1, 8, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.maxDamage); });
    d.slots(ship, 1, 9, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.minDamage); });
    d.slots(ship, 1, 10, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.onShields); });
    d.slots(ship, 1, 11, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.onArmor); });
    d.slots(ship, 1, 12, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.shotEnergy); });
    d.slots(ship, 1, 13, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.shotSeconds); });
    for (uint16 i = 14; i < 17; ++i)    // ammunition: now, most, which kind
    {
        d.slots(ship, 1, i, [i] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, ammunition(p, i)); });
    }
    d.add<float>(b.maxMass).add<float>(b.shieldRecharge).add<float>(b.maxCapacitor).add<float>(b.capacitorRecharge);
    d.add<float>(f.acceleration).add<float>(f.braking);
    d.add<float>(f.turnAcceleration.y).add<float>(f.turnAcceleration.x).add<float>(f.turnAcceleration.z);
    d.add<float>(f.engineTurn.y).add<float>(f.engineTurn.x).add<float>(f.engineTurn.z);
    d.add<float>(f.engineSpeed);
    d.add<float>(b.reactor);
    d.add<float>(b.maxBooster).add<float>(b.boosterRecharge).add<float>(b.boosterUse).add<float>(b.boosterGain).add<float>(b.boosterSpeed).add<float>(b.commandSpeed);
    // the flight computer or astromech in it, and the cargo: 4 numbers
    d.add<uint64>(ship.droid());
    for (int i = 0; i < 4; ++i) d.add<uint32>(0);
    return d.data();
}

// And what changes while it flies.
std::string shipPilot(const ShipObject& ship)
{
    const common::ShipBody& b = ship.body();
    Body d;
    d.add<uint16>(6);
    d.add<float>(b.mass()).add<float>(1).add<float>(b.capacitor).add<float>(b.booster);
    d.empty().empty();
    return d.data();
}
}  // namespace

//======================================================================================================================

void MessageLib::sendCreateShip(ShipObject* ship, uint64 containerId, uint32 slot, PlayerObject* target, bool owner, const std::vector<CellObject*>& rooms, bool hyperspace)
{
    if (!_checkPlayer(target))
    {
        return;
    }
    sendCreateObjectByCRC(ship, target, false, hyperspace);
    _sendShip(opBaselinesMessage, ship, 3, shipCommon(*ship), target);
    _sendShip(opBaselinesMessage, ship, 6, shipShared(*ship), target);
    if (owner)
    {
        _sendShip(opBaselinesMessage, ship, 1, shipOwner(*ship), target);
        _sendShip(opBaselinesMessage, ship, 4, shipPilot(*ship), target);
        const std::string nothing(2, '\0');
        _sendShip(opBaselinesMessage, ship, 8, nothing, target);
        _sendShip(opBaselinesMessage, ship, 9, nothing, target);
    }
    if (containerId)
    {
        sendContainmentMessage(ship->getId(), containerId, slot, target);
    }
    // The client puts the rooms together when the ship is complete, and falls over if one is missing then.
    uint32 number = 0;
    for (CellObject* room : rooms) sendShipRoom(room, ++number, target);
    sendEndBaselines(ship->getId(), target);
}

//======================================================================================================================
//
// Changes. 'what' is a ShipChange.
//
void MessageLib::sendShipChange(ShipObject* ship, ShipChange what, const PlayerObject* target) const
{
    const common::ShipBody& b = ship->body();
    Body d;
    uint8 package = 6;
    switch (what)
    {
    case ShipChange_Target:
        d.add<uint16>(2).add<uint16>(12).add<uint64>(ship->target()).add<uint16>(13).add<uint32>(ship->targetSlot());
        break;

    case ShipChange_Shields:
        d.add<uint16>(2).add<uint16>(20).add<float>(b.shield[0]).add<uint16>(21).add<float>(b.shield[1]);
        break;

    case ShipChange_Flight:
    {
        const ShipObject::Flight f = ship->flight();
        d.add<uint16>(9);
        const glm::vec3 turn = ship->turnNow();
        const float all[] = {f.acceleration, f.braking, f.turnAcceleration.y, f.turnAcceleration.x, f.turnAcceleration.z, turn.y, turn.x, turn.z, f.speed};
        for (uint16 i = 0; i < 9; ++i) d.add<uint16>(3 + i).add<float>(all[i]);
        break;
    }

    case ShipChange_Turn:
    {
        const glm::vec3 turn = ship->turnNow();
        d.add<uint16>(2).add<uint16>(8).add<float>(turn.y).add<uint16>(9).add<float>(turn.x);
        break;
    }

    case ShipChange_Damage:
        package = 3;
        d.add<uint16>(4);
        d.add<uint16>(12).add<float>(b.hull);
        d.change(*ship, 3, 16, [] (int, const common::ShipPart& p, char* to) { return give(to, p.armor); });
        d.change(*ship, 3, 17, [] (int, const common::ShipPart& p, char* to) { return give(to, p.hits); });
        d.change(*ship, 3, 19, [ship] (int s, const common::ShipPart& p, char* to) { return give(to, flagsOf(*ship, s, p)); });
        break;

    case ShipChange_Switched:
        package = 3;
        d.add<uint16>(1);
        d.change(*ship, 3, 19, [ship] (int s, const common::ShipPart& p, char* to) { return give(to, flagsOf(*ship, s, p)); });
        break;

    case ShipChange_Wings:
        package = 3;
        d.add<uint16>(1).add<uint16>(6).add<uint32>(conditionOf(*ship));
        break;

    case ShipChange_Booster:
        package = 4;
        d.add<uint16>(1).add<uint16>(3).add<float>(b.booster);
        break;

    case ShipChange_Ammunition:
        package = 1;
        d.add<uint16>(1);
        d.change(*ship, 1, 14, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, ammunition(p, 14)); });
        break;

    case ShipChange_ShieldsMost:
        package = 3;
        d.add<uint16>(2).add<uint16>(20).add<float>(b.maxShield[0]).add<uint16>(21).add<float>(b.maxShield[1]);
        break;

    case ShipChange_Tuning:
        package = 1;
        d.add<uint16>(2);
        d.change(*ship, 1, 2, [&body = ship->body()] (int slot, const common::ShipPart& p, char* to) { return give(to, body.generalOf(slot, p)); });
        d.change(*ship, 1, 3, [&body = ship->body()] (int slot, const common::ShipPart& p, char* to) { return give(to, body.economyOf(slot, p)); });
        break;

    case ShipChange_Droid:
        package = 1;
        d.add<uint16>(1).add<uint16>(37).add<uint64>(ship->droid());
        break;

    case ShipChange_Guild:
        d.add<uint16>(1).add<uint16>(22).add<uint32>(ship->pilot() ? gGuildManager->guildIdOf(ship->pilot()->getId()) : 0);
        break;

    case ShipChange_Capacitor:
        package = 4;
        d.add<uint16>(1).add<uint16>(2).add<float>(b.capacitor);
        break;
    }
    _sendShip(opDeltasMessage, ship, package, d.data(), target);
}

//======================================================================================================================
//
// Something was put into a slot of a ship in the datapad, or taken out: all that depends on it. The lists are sent whole, the
// one of the parts' names only what has changed. An entry that is gone is named first, by itself.
//
void MessageLib::sendShipPart(const ShipObject* ship, int slot, const PlayerObject* target) const
{
    const common::ShipBody& b = ship->body();
    const ShipObject::Flight f = ship->flight();
    const glm::vec3 turn = ship->turnNow();
    const common::ShipPart* part = b.part(slot);
    const bool weapon = isWeapon(slot);
    auto send = [&] (uint8 package, const Body& d) { _sendShip(opDeltasMessage, ship, package, d.data(), target); };

    if (!part)
    {
        Body common, owner;
        common.add<uint16>(5);
        for (uint16 field = 15; field <= 19; ++field) common.gone(*ship, 3, field, slot);
        send(3, common);
        owner.add<uint16>(weapon ? 14 : 5);
        for (uint16 field = 2; field <= 6; ++field) owner.gone(*ship, 1, field, slot);
        for (uint16 field = 8; weapon && field <= 16; ++field) owner.gone(*ship, 1, field, slot);
        send(1, owner);
    }

    Body common;
    common.add<uint16>(9).add<uint16>(12).add<float>(b.hull).add<uint16>(13).add<float>(b.maxHull);
    common.change(*ship, 3, 15, [] (int, const common::ShipPart& p, char* to) { return give(to, p.maxArmor); });
    common.change(*ship, 3, 16, [] (int, const common::ShipPart& p, char* to) { return give(to, p.armor); });
    common.change(*ship, 3, 17, [] (int, const common::ShipPart& p, char* to) { return give(to, p.hits); });
    common.change(*ship, 3, 18, [] (int, const common::ShipPart& p, char* to) { return give(to, p.maxHits); });
    common.change(*ship, 3, 19, [ship] (int s, const common::ShipPart& p, char* to) { return give(to, flagsOf(*ship, s, p)); });
    common.add<uint16>(20).add<float>(b.maxShield[0]).add<uint16>(21).add<float>(b.maxShield[1]);
    send(3, common);

    Body shared;
    shared.add<uint16>(12);
    const float flight[] = {f.acceleration, f.braking, f.turnAcceleration.y, f.turnAcceleration.x, f.turnAcceleration.z, turn.y, turn.x, turn.z, f.speed};
    for (uint16 i = 0; i < 9; ++i) shared.add<uint16>(3 + i).add<float>(flight[i]);
    shared.add<uint16>(15).add<uint32>(1).add<uint32>(ship->countChanges(6, 15, 1)).add<uint8>(part ? 0 : 1).add<int32>(slot).add<uint32>(part ? part->crc : 0);
    shared.add<uint16>(20).add<float>(b.shield[0]).add<uint16>(21).add<float>(b.shield[1]);
    send(6, shared);

    Body owner;
    owner.add<uint16>(weapon ? 32 : 23);
    owner.change(*ship, 1, 2, [&body = ship->body()] (int slot, const common::ShipPart& p, char* to) { return give(to, body.generalOf(slot, p)); });
    owner.change(*ship, 1, 3, [&body = ship->body()] (int slot, const common::ShipPart& p, char* to) { return give(to, body.economyOf(slot, p)); });
    owner.change(*ship, 1, 4, [] (int, const common::ShipPart& p, char* to) { return give(to, p.energy); });
    owner.change(*ship, 1, 5, [] (int, const common::ShipPart& p, char* to) { return give(to, p.mass); });
    if (weapon)
    {
        owner.change(*ship, 1, 8, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.maxDamage); });
        owner.change(*ship, 1, 9, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.minDamage); });
        owner.change(*ship, 1, 10, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.onShields); });
        owner.change(*ship, 1, 11, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.onArmor); });
        owner.change(*ship, 1, 12, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.shotEnergy); });
        owner.change(*ship, 1, 13, [] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, p.shotSeconds); });
        for (uint16 field = 14; field <= 16; ++field)
        {
            owner.change(*ship, 1, field, [field] (int s, const common::ShipPart& p, char* to) { return isWeapon(s) && give(to, ammunition(p, field)); });
        }
    }
    const float numbers[] = {b.shieldRecharge, b.maxCapacitor, b.capacitorRecharge, f.acceleration, f.braking, f.turnAcceleration.y, f.turnAcceleration.x, f.turnAcceleration.z,
                             f.engineTurn.y, f.engineTurn.x, f.engineTurn.z, f.engineSpeed};
    for (uint16 i = 0; i < 12; ++i) owner.add<uint16>(18 + i).add<float>(numbers[i]);
    owner.add<uint16>(30).add<float>(b.reactor);
    const float booster[] = {b.maxBooster, b.boosterRecharge, b.boosterUse, b.boosterGain, b.boosterSpeed, b.commandSpeed};
    for (uint16 i = 0; i < 6; ++i) owner.add<uint16>(31 + i).add<float>(booster[i]);
    send(1, owner);

    Body pilot;
    pilot.add<uint16>(3).add<uint16>(0).add<float>(b.mass()).add<uint16>(2).add<float>(b.capacitor).add<uint16>(3).add<float>(b.booster);
    send(4, pilot);
}

//======================================================================================================================
//
// Where the ships stand that somebody has, for the list at a starship terminal.
//
void MessageLib::sendShipPlaces(uint64 terminalId, const std::string& here, const std::vector<std::pair<uint64, std::string>>& ships, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opObjControllerMessage);
    mMessageFactory->addUint32(0x0000000B);
    mMessageFactory->addUint32(opShipPlaces);
    mMessageFactory->addUint64(target->getId());
    mMessageFactory->addUint32(0);
    // a list of things and places: the terminal's own is the first
    mMessageFactory->addUint32(static_cast<uint32>(ships.size() + 1));
    mMessageFactory->addUint64(terminalId);
    mMessageFactory->addString(here);
    for (const auto& ship : ships)
    {
        mMessageFactory->addUint64(ship.first);
        mMessageFactory->addString(ship.second);
    }
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

//======================================================================================================================

// On the way into hyperspace, in the player's name: where the ship has to turn to ("space_naboo" and the point), and, when it goes, where it will come out.
void MessageLib::sendHyperspace(const std::string& scene, const glm::vec3& place, bool goes, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opObjControllerMessage);
    mMessageFactory->addUint32(0x0000000B);
    mMessageFactory->addUint32(goes ? opAboutToHyperspace : opHyperspaceOrient);
    mMessageFactory->addUint64(target->getId());
    mMessageFactory->addUint32(0);
    mMessageFactory->addString(scene);
    for (float v : {place.x, place.y, place.z}) mMessageFactory->addFloat(v);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

//======================================================================================================================

// One of the rooms of a ship.
void MessageLib::sendShipRoom(CellObject* cell, uint32 number, PlayerObject* target)
{
    if (!_checkPlayer(target))
    {
        return;
    }
    sendCreateObjectByCRC(cell, target, false);
    sendContainmentMessage(cell->getId(), cell->getParentId(), 0xffffffff, target);
    sendBaselinesSCLT_3(cell, number, target);
    sendBaselinesSCLT_6(cell, target);
    sendUpdateCellPermissionMessage(cell, 1, target);
    sendEndBaselines(cell->getId(), target);
}

void MessageLib::sendShipInvitation(uint32 opcode, uint64 who, bool yes, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opObjControllerMessage);
    mMessageFactory->addUint32(0x0000000B);
    mMessageFactory->addUint32(opcode);
    mMessageFactory->addUint64(target->getId());
    mMessageFactory->addUint32(0);
    mMessageFactory->addUint64(who);
    if (opcode == opShipInviteAnswered)
    {
        mMessageFactory->addUint8(yes ? 1 : 0);
    }
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

void MessageLib::sendPermissionList(const std::vector<std::string>& names, const std::string& list, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opSendPermissionList);
    mMessageFactory->addUint32(static_cast<uint32>(names.size()));
    for (const std::string& name : names)
    {
        mMessageFactory->addString(std::wstring(name.begin(), name.end()));
    }
    mMessageFactory->addUint32(0);
    mMessageFactory->addString(std::wstring(list.begin(), list.end()));
    mMessageFactory->addUint32(0);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

//======================================================================================================================

void MessageLib::sendShipMovement(const common::ShipMovement& movement, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    uint8 bytes[common::ShipMovement::kSize];
    movement.write(bytes);
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opShipUpdateTransformMessage);
    mMessageFactory->addData(bytes, sizeof(bytes));
    target->getClient()->SendChannelAUnreliable(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 8);
}

void MessageLib::sendShipBolt(const common::ShipBolt& bolt, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    uint8 bytes[common::ShipBolt::kSize];
    bolt.write(bytes);
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opCreateProjectileMessage);
    mMessageFactory->addData(bytes, sizeof(bytes));
    target->getClient()->SendChannelAUnreliable(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 8);
}

// 'from' is where it came from, seen from the ship.
void MessageLib::sendShipHit(uint64 shipId, const common::ShipHitEffect& effect, const glm::vec3& from, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opObjControllerMessage);
    mMessageFactory->addUint32(0x0000001B);
    mMessageFactory->addUint32(opShipHit);
    mMessageFactory->addUint64(shipId);
    mMessageFactory->addUint32(0);
    for (float v : {from.x, from.y, from.z}) mMessageFactory->addFloat(v);
    mMessageFactory->addUint32(effect.what);
    mMessageFactory->addFloat(effect.now);
    mMessageFactory->addFloat(effect.before);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

// Who has hit the ship that he is in, where in space, and with how many points before shields and armour have taken theirs. The Publish 14 client flashes red, lets the
// attacker blink on its radar and begins with the music for a fight.
void MessageLib::sendShipDamage(uint64 shipId, uint64 attacker, const glm::vec3& place, float damage, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opObjControllerMessage);
    mMessageFactory->addUint32(0x0000001B);
    mMessageFactory->addUint32(opShipDamage);
    mMessageFactory->addUint64(shipId);
    mMessageFactory->addUint32(0);
    mMessageFactory->addUint64(attacker);
    for (float v : {place.x, place.y, place.z, damage}) mMessageFactory->addFloat(v);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

// A lightning in a nebula, of the client's own table: from when until when, by the zone's clock.
void MessageLib::sendNebulaLightning(uint16 number, uint32 nebula, uint32 begins, uint32 ends, const glm::vec3& from, const glm::vec3& to, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opCreateNebulaLightningMessage);
    mMessageFactory->addUint16(number);
    mMessageFactory->addUint32(nebula);
    mMessageFactory->addUint32(begins);
    mMessageFactory->addUint32(ends);
    for (float v : {from.x, from.y, from.z, to.x, to.y, to.z}) mMessageFactory->addFloat(v);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

// It has hit a ship.
void MessageLib::sendLightningHit(uint64 shipId, uint16 number, bool back, float damage, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opObjControllerMessage);
    mMessageFactory->addUint32(0x0000001B);
    mMessageFactory->addUint32(opLightningHit);
    mMessageFactory->addUint64(shipId);
    mMessageFactory->addUint32(0);
    mMessageFactory->addUint16(number);
    mMessageFactory->addUint8(back ? 1 : 0);
    mMessageFactory->addFloat(damage);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

// A missile is on its way: the clients fly it themselves, for so many seconds.
void MessageLib::sendMissile(uint32 id, uint64 shooter, uint64 at, const glm::vec3& from, const glm::vec3& to, uint32 seconds, const common::ShipPart& launcher, int weapon, int aimedAt, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opCreateMissileMessage);
    mMessageFactory->addUint32(id);
    mMessageFactory->addUint64(shooter);
    mMessageFactory->addUint64(at);
    for (float v : {from.x, from.y, from.z, to.x, to.y, to.z}) mMessageFactory->addFloat(v);
    mMessageFactory->addUint32(seconds);
    mMessageFactory->addUint32(static_cast<uint32>(launcher.ammoKind));
    mMessageFactory->addUint32(static_cast<uint32>(weapon));
    mMessageFactory->addUint32(static_cast<uint32>(aimedAt));
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

// What became of one: with countermeasures the ship that has thrown them and their kind, otherwise 0 for both.
void MessageLib::sendMissileEnd(uint32 id, uint64 shipId, uint32 countermeasure, ShipMissileEnd what, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opUpdateMissileMessage);
    mMessageFactory->addUint32(id);
    mMessageFactory->addUint64(shipId);
    mMessageFactory->addUint32(countermeasure);
    mMessageFactory->addUint32(what);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

void MessageLib::sendDestroyShip(uint64 shipId, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opDestroyShipMessage);
    mMessageFactory->addUint64(shipId);
    mMessageFactory->addFloat(1);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

// Somebody calls out to him from a ship: the words, and what whoever says them looks like: the crc of a model, or 0 for the ship itself. The Publish 14 client shows both in the
// window in which it talks to stations.
void MessageLib::sendTaunt(uint64 shipId, const common::OutOfBand& words, uint32 looks, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    const common::ByteBuffer* text = words.Pack();
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opTauntMessage);
    mMessageFactory->addUint64(shipId);
    mMessageFactory->addData(text->data(), text->size());
    mMessageFactory->addUint32(looks);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

// bit 0: can be attacked, bit 1: attacks, bit 2: its pilot has declared for his side, bit 5: an enemy
void MessageLib::sendShipStatus(uint64 shipId, uint32 status, const PlayerObject* target, const std::string& side) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opUpdatePvpStatusMessage);
    mMessageFactory->addUint32(status);
    mMessageFactory->addUint32(side.empty() ? 0 : BString(side.c_str()).getCrc());
    mMessageFactory->addUint64(shipId);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}

//======================================================================================================================
//
// Puts something of the player's own (himself, his ship) where the server wants it. He has to
// acknowledge it (opTeleportAck) before his own movement counts again.
//
void MessageLib::sendPlace(uint64 objectId, uint32 counter, const glm::quat& rotation, const glm::vec3& place, const PlayerObject* target) const
{
    if (!_checkPlayer(target))
    {
        return;
    }
    mMessageFactory->StartMessage();
    mMessageFactory->addUint32(opObjControllerMessage);
    mMessageFactory->addUint32(0x0000000B);
    mMessageFactory->addUint32(opDataTransform);
    mMessageFactory->addUint64(objectId);
    mMessageFactory->addUint32(0);
    mMessageFactory->addUint32(counter);
    for (float v : {rotation.x, rotation.y, rotation.z, rotation.w, place.x, place.y, place.z}) mMessageFactory->addFloat(v);
    mMessageFactory->addUint32(0);
    target->getClient()->SendChannelA(mMessageFactory->EndMessage(), target->getAccountId(), CR_Client, 5);
}
