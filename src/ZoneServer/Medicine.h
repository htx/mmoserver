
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

#pragma once
#include "Item.h"
#include "Common/LastingRules.h"

// Medicine a healer uses: stimpacks, wound packs, enhancements, what takes a state away, resuscitation kits, fire
// blankets, cures of poison and disease and packs against them, and what a combat medic throws at his enemies. What
// happens is MedicManager's.
class Medicine : public Item
{
    friend class ItemFactory;
public:
    virtual void	prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType,Object* srcObject);

    // A small one, for somebody near by.
    bool			isStimpack() const;
    // Combat medics throw these; an area stimpack heals everybody around the patient as well.
    bool			isRangedStimpack() const;
    bool			isAreaStimpack() const;
    // Whether it takes something off the ticks of the kind: a fire blanket, a cure. An area cure does so
    // for everybody around the healer.
    bool			cures(common::LastingKind kind) const;
    bool			isAreaCure() const;
    // Whether it makes resistant to poison or to disease.
    bool			resists(common::LastingKind kind) const;
    // The HamBar_ whose wounds it heals, -1 if it is no wound pack.
    int32			getWoundBar() const;
    // The HamBar_ that it raises for a while, -1 if it is no such pack.
    int32			getEnhancedBar() const;
    // The CreatureState it takes away, 0: none.
    uint64			getHealedState() const;
    bool			isResuscitationKit() const;
    // Whether it is thrown at enemies: poison or disease; also at everybody around the one it is thrown at.
    bool			applies(common::LastingKind kind) const;
    bool			isAreaPoison() const;

    int32			getHealthHeal() const;
    int32			getActionHeal() const;
    int32			getWoundHeal() const;
    // What it takes off the ticks of what it is against (examine_dot_cure).
    int32			getCure() const;
    // How resistant it makes, for how many seconds, and how many percent of a tick are absorbed.
    int32			getResistance() const;
    int32			getResistDuration() const;
    int32			getAbsorption() const;
    // By how much it raises the stat and for how many seconds, before skill, place and fatigue.
    int32			getEnhancement() const;
    int32			getEnhanceDuration() const;
    // What it does to an enemy: the points of a tick before skill, the seconds, its potency, the HamBar_ it goes at.
    int32			getDotPower() const;
    int32			getDotDuration() const;
    int32			getDotPotency() const;
    int32			getDotBar() const;
    // "poison_area_health_a", which can be on somebody only once.
    std::string		getDotSource() const;
    // All it heals, to tell a stronger pack from a weaker one.
    int32			getPower() const;
    // How far it can be thrown before skill, and how far around the patient it heals: metres.
    int32			getRange() const;
    int32			getArea() const;
    int32			getSkillRequired() const;
    // The skill mod that is: Combat Medicine Use for what is thrown, else Medicine Use.
    uint32			getSkillAsked() const;
    int32			getUsesRemaining() const;
    // Takes a use; the last one takes the pack, too.
    void			use(PlayerObject* player);

    Medicine(void);
    ~Medicine(void);

private:
    int32			_number(const char* attribute) const;
};
