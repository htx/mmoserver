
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

#include <functional>
#include <string>
#include <vector>
#include "Common/HealingOrder.h"
#include "ScriptEngine/MedicineRules.h"
#include "Utils/typedefs.h"

#define gMedicManager MedicManager::getSingletonPtr()

class Medicine;
class MessageDispatch;
class ObjectControllerCmdProperties;
class CreatureObject;
class PlayerObject;
#include "Object.h"

class RadialMenu;

// Healing (docs/MEDICINE.md): who may be treated, with which medicine, where and when. How
// much it heals, what it costs and how long the next one waits is in
// data/script/medicine/rules.cs.
class MedicManager
{
public:
    ~MedicManager();

    static MedicManager*	getSingletonPtr() {
        return mSingleton;
    }
    static MedicManager*	Init(MessageDispatch* dispatch)
    {
        if(!mInsFlag)
        {
            mSingleton = new MedicManager(dispatch);
            mInsFlag = true;
            return mSingleton;
        } else {
            return mSingleton;
        }
    }

    MedicineRules& rules() { return mRules; }

    // The commands. Each returns the ms until the healer may do the next of its kind, 0 if
    // nothing was healed; then nothing was used up either, and he has been told why.
    uint64 healDamage(PlayerObject* medic, Treatment treatment, const ObjectControllerCmdProperties* command, const common::HealingOrder& order, Medicine* clicked = nullptr);
    uint64 healWound(PlayerObject* medic, Treatment treatment, const ObjectControllerCmdProperties* command, const common::HealingOrder& order, Medicine* clicked = nullptr);
    uint64 healMind(PlayerObject* medic, const ObjectControllerCmdProperties* command, const common::HealingOrder& order);
    uint64 firstAid(PlayerObject* medic, const ObjectControllerCmdProperties* command, const common::HealingOrder& order);
    // /extinguishFire, /curePoison, /cureDisease.
    uint64 cure(PlayerObject* medic, common::LastingKind kind, const ObjectControllerCmdProperties* command, const common::HealingOrder& order, Medicine* clicked = nullptr);
    // /healEnhance: one of the six stats raised, or resistance to poison or disease.
    uint64 enhance(PlayerObject* medic, const ObjectControllerCmdProperties* command, const common::HealingOrder& order, Medicine* clicked = nullptr);
    uint64 healState(PlayerObject* medic, const ObjectControllerCmdProperties* command, const common::HealingOrder& order, Medicine* clicked = nullptr);
    uint64 revive(PlayerObject* medic, const ObjectControllerCmdProperties* command, const common::HealingOrder& order, Medicine* clicked = nullptr);
    // /applyPoison and /applyDisease, at whoever the medic may fight.
    uint64 apply(PlayerObject* medic, common::LastingKind kind, const ObjectControllerCmdProperties* command, const common::HealingOrder& order, Medicine* clicked = nullptr);
    // /dragIncapacitatedPlayer: whoever lies there comes to where the medic stands.
    // Whether somebody may help this one who isn't in a fight he mustn't mix in; tells him why not.
    bool mayHelp(PlayerObject* healer, PlayerObject* patient) { return _mayHelp(healer, patient, true); }
    bool drag(PlayerObject* medic, const ObjectControllerCmdProperties* command, const common::HealingOrder& order);
    bool diagnose(PlayerObject* medic, PlayerObject* patient);

    // "Use", "Use on Self" and "Use on Other" in a medicine's menu.
    void usePack(PlayerObject* medic, Medicine* pack, const common::HealingOrder& order);

    // What a medic can do for somebody, in that one's menu. last: the number of the last entry.
    void addRadials(PlayerObject* medic, CreatureObject* patient, RadialMenu* radial, uint8& last);
    // The menu of a creature that lives with what a combat medic can do to it; `menu` as it was if there is nothing.
    RadialMenuPtr creatureMenu(PlayerObject* medic, CreatureObject* creature, RadialMenuPtr menu);
    // One of these was chosen; false if it is something else.
    bool treat(PlayerObject* medic, CreatureObject* patient, uint8 entry);

    // The end of a search: whether he has found something.
    bool forage(PlayerObject* player);

private:
    static MedicManager*	mSingleton;
    static bool				mInsFlag;
    MessageDispatch*		Dispatch;
    MedicineRules			mRules;

    MedicManager(MessageDispatch* dispatch);

    // Whom a command is for: the one named, else the target, else (nobody who can be healed is
    // targeted) the healer himself. NULL: the one named can't be treated, and the healer knows.
    PlayerObject* _patient(PlayerObject* medic, const common::HealingOrder& order, const char* notFound);
    CreatureObject* _patientOrPet(PlayerObject* medic, const common::HealingOrder& order, const char* notFound);
    // The order's target, or the healer's if it has none. NULL: that is no player.
    PlayerObject* _targeted(PlayerObject* medic, const common::HealingOrder& order);
    // The one a first name in the order means. NULL: nobody like that is near by.
    PlayerObject* _named(PlayerObject* medic, const common::HealingOrder& order);
    CreatureObject* _fallen(PlayerObject* medic, const common::HealingOrder& order);
    // Whether they are in a group, or the patient has given his consent.
    bool _hasLeave(PlayerObject* medic, PlayerObject* patient);
    // NULL, or the text for the healer why not (table healing).
    const char* _mayNotHelp(PlayerObject* medic, PlayerObject* patient);
    bool _mayHelp(PlayerObject* medic, PlayerObject* patient, bool named);
    // The same as for the command: not while he lies there, and so on.
    bool _mayAct(PlayerObject* medic, const ObjectControllerCmdProperties* command) const;
    // How far his hands reach, in metres, and how far he can throw this.
    double _reach() const;
    double _throws(PlayerObject* medic, const Medicine* pack);
    // Near enough, and in sight; tells him if not.
    bool _reaches(PlayerObject* medic, CreatureObject* patient, double range);
    // Who else an area stimpack on the patient heals: everybody within its area the healer may treat.
    std::vector<PlayerObject*> _around(PlayerObject* medic, CreatureObject* patient, double area);
    // How good the place the healer stands in is for wounds, 0: not at all.
    double _placeRating(PlayerObject* medic);
    double _placeAround(PlayerObject* medic);

    // The strongest medicine in the inventory that will do and that he has the skill for. tooDifficult:
    // the easiest of those he hasn't the skill for, if there is one.
    Medicine* _findPack(PlayerObject* medic, const std::function<bool(const Medicine*)>& willDo, Medicine*& tooDifficult);
    // A stimpack for somebody that far away. NULL: he has none, and has been told.
    Medicine* _findStimpack(PlayerObject* medic, double distance);
    void _tellNoPack(PlayerObject* medic, const Medicine* tooDifficult);

    bool _pay(PlayerObject* medic, Treatment treatment);
    // The event creature_healed, for whoever was helped by somebody else.
    static void				_tellScripts(PlayerObject* medic, CreatureObject* patient);
    // Below 0: there are no rules.
    int32 _heals(CreatureObject* patient, Treatment treatment, int32 power, int32 skill, double place);
    // Tells the patient how much his battle fatigue takes away.
    void _tellFatigue(PlayerObject* medic, CreatureObject* patient);
    // Heals the damage of one, tells both and gets him up if he can. What was healed.
    int32 _healDamageOf(PlayerObject* medic, CreatureObject* patient, Treatment treatment, int32 health, int32 action);
    void _experience(PlayerObject* medic, Treatment treatment, int32 healed);
    uint64 _startWait(PlayerObject* medic, Treatment treatment);
};
