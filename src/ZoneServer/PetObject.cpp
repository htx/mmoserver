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

#include "PetObject.h"

#include "PetDevice.h"
#include "PetManager.h"
#include "PlayerObject.h"
#include "WorldManager.h"

#include "Common/ItemColors.h"
#include "MessageLib/MessageLib.h"

#include <algorithm>
#include <cmath>

namespace {
const uint8 kStats[] = { HamBar_Strength, HamBar_Constitution, HamBar_Quickness, HamBar_Stamina, HamBar_Focus, HamBar_Willpower };
const float kMeleeReach = 4.0f;
}

//=============================================================================

PetObject::PetObject(PetDevice* device, uint64 owner) : CompanionObject(device, owner)
{
    const PetKind& kind = device->kind();
    setSpeciesGroup("mob/creature_names");
    setSpeciesString(kind.species.c_str());
    mMachine = kind.machine ? 1 : 0;
    mBodyRadius = kind.bodyRadius;
    mBodyLength = kind.bodyLength;
    mFastest = kind.speed;
}

float PetObject::beside() const
{
    return static_cast<float>(gPetManager->rules()["beside_metres"]);
}

void PetObject::fitOut(const PetKind& kind, const PetData& data, const PetFigures& figures)
{
    steps = figures.steps;
    setFirstName(gPetManager->nameOf(kind, data).c_str());
    // the body with a saddle is also the one with colours
    const bool colored = figures.colors[0] >= 0 || figures.colors[1] >= 0;
    setModelString(data.mount || colored ? ("object/mobile/shared_" + kind.device + ".iff").c_str() : kind.model.c_str());
    if (colored)
    {
        const uint16_t shown[] = {0, static_cast<uint16_t>(figures.colors[1] < 0 ? 0 : common::StoredColor(figures.colors[1])),
            static_cast<uint16_t>(figures.colors[0] < 0 ? 0 : common::StoredColor(figures.colors[0]))};
        setCustomizationStr(common::CustomizationText(shown, 3).c_str());
    }
    mSaddled = data.mount;
    setTypeOptions(_idleOptions());
    mScale = static_cast<float>(figures.size);
    setCL(static_cast<uint16>(figures.level));

    for (int i = 0; i < 3; ++i)
    {
        const uint8 bar = kMainPoolBars[i];
        const int pool = std::max(1, static_cast<int>(figures.pools[i] * common::VitalityFactor(data.vitality)));
        mHam.setPropertyValue(bar, HamProperty_BaseHitpoints, pool);
        mHam.setPropertyValue(bar, HamProperty_MaxHitpoints, pool);
        mHam.setPropertyValue(bar, HamProperty_CurrentHitpoints, pool);
    }
    for (size_t i = 0; i < sizeof(kStats); ++i)
    {
        const int stat = std::max(1, figures.stats[i]);
        mHam.setPropertyValue(kStats[i], HamProperty_BaseHitpoints, stat);
        mHam.setPropertyValue(kStats[i], HamProperty_MaxHitpoints, stat);
        mHam.setPropertyValue(kStats[i], HamProperty_CurrentHitpoints, stat);
    }
    mHam.calcAllModifiedHitPoints();

    mFights = figures.maxDamage > 0;
    mMinDamage = figures.minDamage + mRage;
    mMaxDamage = figures.maxDamage + mRage;
    mAttackSpeed = static_cast<int64>(figures.seconds * 1000.0);
    mIsKiller = figures.killer;
    mStalkerSpeed = std::max(6.0f, std::min(kind.speed, 10.0f));
    for (const auto& line : figures.lines)
    {
        if (!hasAttribute(line.first.c_str()))
        {
            addAttribute(line.first.c_str(), line.second);
        }
        else
        {
            setAttribute(line.first.c_str(), line.second);
        }
    }
    setRanged(figures.ranged && data.ranged, figures.reach);
}

void PetObject::setRanged(bool ranged, float reach)
{
    _setRanged(ranged, ranged ? reach : kMeleeReach);
}

void PetObject::rage(int32 more)
{
    mMinDamage += more - mRage;
    mMaxDamage += more - mRage;
    mRage = more;
}

void PetObject::rest(bool sits)
{
    states.setPosture(sits ? CreaturePosture_Sitting : CreaturePosture_LyingDown);
    gMessageLib->sendPostureUpdate(this);
}

void PetObject::standUp()
{
    if (states.getPosture() == CreaturePosture_Sitting || states.getPosture() == CreaturePosture_LyingDown)
    {
        states.setPosture(CreaturePosture_Upright);
        gMessageLib->sendPostureUpdate(this);
    }
}

void PetObject::_down(uint64 by)
{
    gPetManager->down(this, by);
}

void PetObject::handleEvents(void)
{
    if (!rider)
    {
        CompanionObject::handleEvents();
    }
}

void PetObject::prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(creature))
    {
        mRadialMenu = gPetManager->bodyMenu(player, this);
    }
}

void PetObject::handleObjectMenuSelect(uint8 messageType, Object* source)
{
    if (PlayerObject* player = dynamic_cast<PlayerObject*>(source))
    {
        gPetManager->bodyChosen(player, this, messageType);
    }
}

void PetObject::sendAttributes(PlayerObject* player)
{
    gPetManager->sendBodyAttributes(player, this);
}
