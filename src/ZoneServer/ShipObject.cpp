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

#include "ShipObject.h"

#include <cppconn/resultset.h>

#include "MessageLib/MessageLib.h"
#include "NetworkManager/MessageFactory.h"

#include "ConversationManager.h"
#include "NPCObject.h"
#include "PlayerObject.h"
#include "RadialMenu.h"
#include "ScriptedItem.h"
#include "SpaceManager.h"
#include "WorldManager.h"
#include "ZoneOpcodes.h"

using common::ShipPart;

//=============================================================================

ShipObject::ShipObject()
{
    mType = ObjType_Ship;
    mParentId = 0;
}

ShipObject::~ShipObject()
{
    if(mVoice)
    {
        gConversationManager->forget(mVoice.get());
    }
}

void ShipObject::setConversation(uint32 conversation)
{
    mVoice = makeVoice(this, conversation);
}

//=============================================================================

void ShipObject::addRow(sql::ResultSet* row)
{
    auto number = [row] (const char* column) { return static_cast<float>(row->getDouble(column)); };
    if(mChassis.empty())
    {
        mChassis	= row->getString("chassis").c_str();
        mChassisCrc	= BString(mChassis.c_str()).getCrc();
        mNameFile	= row->getString("name_file").c_str();
        mNameKey	= row->getString("name_key").c_str();
        setModelString(row->getString("model").c_str());
        mBody.maxHull = number("max_hull");
        mBody.maxMass = number("max_mass");
        mIsStarter = row->getInt("starter") != 0;
        mHasHyperdrive = row->getInt("hyperdrive") != 0;
        mHasMissions = row->getInt("missions") != 0;
        mWingSpeed = row->isNull("wing_speed") ? 0 : number("wing_speed");
        // how a hull turns and gains speed is its own, how fast it is, its engine's
        mFlight.acceleration	= number("gain");
        mFlight.braking			= number("brake");
        mFlight.turnAcceleration = glm::radians(glm::vec3(number("yaw_gain"), number("pitch_gain"), number("roll_gain")));
        mBody.hull = std::min(mBody.maxHull, number("hull"));
        mRadius = number("radius");
        mDroid = row->findColumn("droid") ? row->getUInt64("droid") : 0;
    }
    if(row->isNull("slot"))
    {
        return;	// a hull with nothing in it
    }

    const int slot = row->getInt("slot");
    ShipPart part;
    part.name		= row->getString("component").c_str();
    part.crc		= BString(part.name.c_str()).getCrc();
    part.maxArmor	= number("armor");
    part.armor		= std::min(part.maxArmor, number("armor_now"));
    part.maxHits	= number("hits");
    part.hits		= std::min(part.maxHits, number("hits_now"));
    part.energy		= number("energy");
    part.mass		= number("mass");
    part.weight		= row->isNull("hit_weight") ? 10 : row->getInt("hit_weight");
    part.targetable	= !row->isNull("targetable") && row->getInt("targetable") != 0;

    mBody.capital	= mBody.capital || slot == common::ShipSlot_Bridge;

    switch(slot)
    {
    case common::ShipSlot_Reactor:
        mBody.reactor = number("output");
        break;

    case common::ShipSlot_Engine:
        mFlight.engineSpeed			= number("speed");
        mFlight.engineTurn			= glm::vec3(number("yaw"), number("pitch"), number("roll"));
        mFlight.speed				= mFlight.engineSpeed * number("speed_share");
        mFlight.turn				= mFlight.engineTurn * glm::vec3(number("turn_share"), number("turn_share"), 1);
        if(mFlight.acceleration <= 0)
        {
            mFlight.acceleration		= number("acceleration");
            mFlight.braking				= number("braking");
            mFlight.turnAcceleration	= glm::vec3(number("yaw_acceleration"), number("pitch_acceleration"), number("roll_acceleration"));
        }
        break;

    case common::ShipSlot_Shield:
    case common::ShipSlot_Shield2:
        // a generator that is better on one side is as good as the middle of both on each ("Piloting tips for beginners", SWG wiki)
        mBody.maxShield[0]		+= (number("front") + number("back")) / 2;
        mBody.maxShield[1]		+= (number("front") + number("back")) / 2;
        mBody.shield[0]			= mBody.maxShield[0];
        mBody.shield[1]			= mBody.maxShield[1];
        mBody.shieldRecharge	+= number("recharge");
        break;

    case common::ShipSlot_Capacitor:
        mBody.maxCapacitor		= mBody.capacitor = number("store");
        mBody.capacitorRecharge	= number("recharge");
        break;

    case common::ShipSlot_DroidInterface:
        mBody.commandSpeed		= number("command_speed");
        break;

    case common::ShipSlot_Booster:
        mBody.maxBooster		= mBody.booster = number("store");
        mBody.boosterRecharge	= number("recharge");
        mBody.boosterUse		= number("consumption");
        mBody.boosterSpeed		= number("speed");
        mBody.boosterGain		= number("acceleration");
        break;

    default:
        break;
    }
    if(slot >= common::ShipSlot_Weapon0 && slot <= common::ShipSlot_Weapon7)
    {
        part.minDamage		= number("min_damage");
        part.maxDamage		= number("max_damage");
        part.onShields		= number("on_shields");
        part.onArmor		= number("on_armor");
        part.shotEnergy		= number("shot_energy");
        part.shotSeconds	= number("shot_seconds");
        part.projectile		= row->isNull("projectile") ? 0 : row->getInt("projectile");
        part.reach			= row->isNull("reach") ? 0 : number("reach");
        part.boltSpeed		= row->isNull("bolt_speed") ? 0 : number("bolt_speed");
        part.ordnance		= row->isNull("ordnance") ? 0 : row->getInt("ordnance");
        part.ammo			= row->getInt("ammo");
        part.maxAmmo		= row->getInt("ammo_most");
        part.ammoKind		= row->getInt("ammo_kind");
    }
    mBody.parts[slot] = part;
    mBody.power();
}

void ShipObject::clear()
{
    mBody = common::ShipBody();
    mFlight = Flight();
    mChassis.clear();
}

//=============================================================================

ShipObject::Flight ShipObject::flight() const
{
    if(mBody.disabled())
    {
        return Flight();
    }
    const float left = mBody.part(common::ShipSlot_Engine)->performance();
    Flight f = mFlight;
    // and with what a droid's program or a pilot's command does to it
    const float tuned = left * mBody.part(common::ShipSlot_Engine)->general;
    f.speed *= tuned * mBody.strain.speed;
    f.acceleration *= left * mBody.strain.speed;
    f.turn *= tuned * mBody.strain.speed;
    if(mBody.boosts)
    {
        // what a hull makes of its engine's speed it makes of the booster's, too
        const float burns = mBody.part(common::ShipSlot_Booster)->performance();
        f.speed += mBody.boosterSpeed * burns * (mFlight.engineSpeed > 0 ? mFlight.speed / mFlight.engineSpeed : 1);
        f.acceleration += mBody.boosterGain * burns;
    }
    if(mWingsOpen)
    {
        f.speed *= mWingSpeed;
    }
    return f;
}

bool ShipObject::setSpeed(float speed)
{
    const float most = flight().speed, before = mTurnShare;
    mTurnShare = common::shipTurnShare(most > 0 ? speed / most : 0, before);
    return mTurnShare != before;
}

glm::vec3 ShipObject::turnNow() const
{
    const glm::vec3 best = flight().turn;
    return glm::vec3(best.x * mTurnShare, best.y * mTurnShare, best.z);
}

float ShipObject::reach() const
{
    float furthest = 0;
    for(const auto& part : mBody.parts)
    {
        if(part.second.works() && part.second.isGun())
        {
            furthest = std::max(furthest, part.second.reach);
        }
    }
    return furthest;
}

//=============================================================================

ShipDevice::ShipDevice(uint64 id, std::unique_ptr<ShipObject> ship)
    : mShip(std::move(ship))
{
    mType = ObjType_Intangible;
    mItnoGroup = ItnoGroup_Ship;
    mId = id;
    if(mShip)
    {
        mShip->setParentId(id);
    }
}

ShipDevice::~ShipDevice()
{
}

void ShipDevice::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    mRadialMenu = std::make_shared<RadialMenu>();
    mRadialMenu->addItem(1, 0, radId_examine, radAction_Default);
    mRadialMenu->addItem(2, 0, radId_itemDestroy, radAction_Default);
}

void ShipDevice::handleObjectMenuSelect(uint8 messageType, Object* srcObject)
{
}

// Where it stands, and what is left of it.
void ShipDevice::sendAttributes(PlayerObject* playerObject)
{
    if(!playerObject->isConnected())
    {
        return;
    }

    std::vector<std::pair<std::string, std::string>> lines;
    lines.push_back({"parking_spot", mPort.empty() ? "-" : mPort});
    if(mShip)
    {
        const common::ShipBody& body = mShip->body();
        char text[64];
        snprintf(text, sizeof(text), "%.0f/%.0f", body.hull, body.maxHull);
        lines.push_back({"condition", text});
    }

    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opAttributeListMessage);
    gMessageFactory->addUint64(mId);
    gMessageFactory->addUint32(static_cast<uint32>(lines.size()));
    for(const auto& line : lines)
    {
        gMessageFactory->addString(line.first);
        gMessageFactory->addString(std::wstring(line.second.begin(), line.second.end()));
    }
    playerObject->getClient()->SendChannelA(gMessageFactory->EndMessage(), playerObject->getAccountId(), CR_Client, 9);
}

//=============================================================================

void SpaceTerminal::prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount)
{
    mRadialMenu = std::make_shared<RadialMenu>();
    mRadialMenu->addItem(1, 0, radId_itemUse, radAction_ObjCallback, "@space/space_terminal:launch_ship");
    mRadialMenu->addItem(2, 0, radId_examine, radAction_Default);
}
