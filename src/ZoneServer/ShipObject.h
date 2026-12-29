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

#ifndef ANH_ZONESERVER_SHIP_OBJECT_H
#define ANH_ZONESERVER_SHIP_OBJECT_H

#include <map>
#include <memory>
#include <string>
#include <vector>

#include "Common/ShipFlight.h"
#include "Common/ShipRules.h"

#include "IntangibleObject.h"
#include "Object.h"
#include "Terminal.h"

namespace sql { class ResultSet; }

class NPCObject;
class PlayerObject;

//=============================================================================
//
// A ship (docs/SPACE.md): in the datapad inside its control device, or out in
// space, with its pilot in it; also NPCs' ships and stations.
//
class ShipObject : public Object
{
public:
    // How it flies when all of it works.
    struct Flight
    {
        float speed = 0, acceleration = 0, braking = 0;             // m/s, m/s2
        glm::vec3 turn = glm::vec3(0), turnAcceleration = glm::vec3(0); // yaw, pitch, roll: rad/s, rad/s2
        // what the engine says by itself: the client's window shows that
        float engineSpeed = 0;
        glm::vec3 engineTurn = glm::vec3(0);
    };

    ShipObject();
    ~ShipObject();

    // What the database has of it (ships or ship_kits): every row has the ship, and one of its parts.
    void                addRow(sql::ResultSet* row);
    // As before the first: its parts were changed.
    void                clear();

    common::ShipBody&           body() { return mBody; }
    const common::ShipBody&     body() const { return mBody; }
    const std::string&  chassis() const { return mChassis; }
    uint32              chassisCrc() const { return mChassisCrc; }
    const std::string&  nameFile() const { return mNameFile; }
    const std::string&  nameKey() const { return mNameKey; }
    void                setNameKey(const std::string& file, const std::string& key) { mNameFile = file; mNameKey = key; }
    const std::string&  customName() const { return mCustomName; }
    void                setCustomName(const std::string& name) { mCustomName = name; }

    // With what is left of its engine, its booster if that burns, and its wings.
    Flight              flight() const;
    // Yaw, pitch and roll (rad/s) at the speed it has. True: it is another share of its best than before.
    bool                setSpeed(float speed);
    glm::vec3           turnNow() const;
    float               reach() const;          // its furthest weapon's
    float               radius() const { return mRadius; }
    void                setRadius(float radius) { mRadius = radius; }
    // one of the first ships: the client doesn't let anybody change its parts, and neither does the server
    bool                isStarter() const { return mIsStarter; }
    bool                hasHyperdrive() const { return mHasHyperdrive; }
    bool                hasMissions() const { return mHasMissions; }     // whether pilots' missions go on in it
    // wings that open (S-foils): few have them
    bool                hasWings() const { return mWingSpeed > 0; }
    bool                areWingsOpen() const { return mWingsOpen; }
    void                openWings(bool open) { mWingsOpen = open && hasWings(); }

    // The client counts the changes of a ship's lists and leaves out those it has had: how many there have been, after 'more' of them.
    uint32              countChanges(uint8 package, uint16 field, uint32 more) const { return mChanges[{package, field}] += more; }

    // in space: its number in the zone, for the short messages
    uint16              number() const { return mNumber; }
    void                setNumber(uint16 number) { mNumber = number; }
    // When it has come out of hyperspace (Utils/clockMs): whoever is told of it right then sees how. 0: it came another way.
    uint64              cameOutAt() const { return mCameOutAt; }
    void                comesOut(uint64 now) { mCameOutAt = now; }
    common::ShipMovement&   movement() { return mMovement; }
    PlayerObject*       pilot() const { return mPilot; }
    void                setPilot(PlayerObject* pilot) { mPilot = pilot; }
    uint64              target() const { return mTarget; }
    void                setTarget(uint64 target, uint32 slot) { mTarget = target; mTargetSlot = slot; }
    uint32              targetSlot() const { return mTargetSlot; }
    // the flight computer or astromech that is in it: a device in its owner's datapad (docs/SPACE_DROIDS.md); 0: none
    uint64              droid() const { return mDroid; }
    void                setDroid(uint64 device) { mDroid = device; }

    // who speaks for it: a station's
    NPCObject*          voice() const { return mVoice.get(); }
    void                setConversation(uint32 conversation);

    // of a zone's own: which kind, whose ("pirate")
    std::string         kind, side;

private:
    common::ShipBody    mBody;
    std::string         mChassis, mNameFile, mNameKey, mCustomName;
    uint32              mChassisCrc = 0;
    Flight              mFlight;
    float               mRadius = 8;
    bool                mIsStarter = false, mHasHyperdrive = false, mHasMissions = true, mWingsOpen = false;
    float               mWingSpeed = 0;             // its share of its speed with open wings
    float               mTurnShare = common::shipTurnShare(0);
    mutable std::map<std::pair<uint8, uint16>, uint32>  mChanges;
    uint16              mNumber = 0;
    uint64              mCameOutAt = 0;
    common::ShipMovement mMovement;
    PlayerObject*       mPilot = nullptr;
    uint64              mTarget = 0;
    uint64              mDroid = 0;
    uint32              mTargetSlot = common::ShipSlot_None;
    std::unique_ptr<NPCObject>  mVoice;
};

//=============================================================================
//
// What of a ship is in the datapad: it is used at the starship terminals.
//
class ShipDevice : public IntangibleObject
{
public:
    // 'ship' is none while it flies.
    ShipDevice(uint64 id, std::unique_ptr<ShipObject> ship);
    ~ShipDevice();

    ShipObject*         ship() { return mShip.get(); }

    // where it stands: a starport of a planet
    uint32              planet() const { return mPlanet; }
    const std::string&  port() const { return mPort; }
    void                park(uint32 planet, const std::string& port) { mPlanet = planet; mPort = port; }
    const std::string&  certificate() const { return mCertificate; }
    void                setCertificate(const std::string& name) { mCertificate = name; }

    virtual void        prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    virtual void        handleObjectMenuSelect(uint8 messageType, Object* srcObject);
    virtual void        sendAttributes(PlayerObject* playerObject);

private:
    std::unique_ptr<ShipObject> mShip;
    uint32              mPlanet = 0;
    std::string         mPort, mCertificate;
};

//=============================================================================
//
// Where one chooses a ship and launches it, in the client's own windows. They want to know where the ships stand
// (SpaceManager::tellPlaces).
//
class SpaceTerminal : public Terminal
{
public:
    virtual void        prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
};

#endif
