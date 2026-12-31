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

#ifndef ANH_ZONESERVER_COMBATMANAGER_H
#define ANH_ZONESERVER_COMBATMANAGER_H

#define gCombatManager	CombatManager::getSingletonPtr()

#include "Utils/bstring.h"
#include "Utils/typedefs.h"
#include "DatabaseManager/DatabaseCallback.h"
#include "Common/PetRules.h"
#include "Common/TimedStates.h"
#include "ScriptEngine/CombatRules.h"
#include "CreatureEnums.h"
#include "Ham.h"

#include <glm/glm.hpp>

#include <map>
#include <string>
#include <vector>


//=========================================================================================

class Database;
class DatabaseCallback;
class DatabaseResult;
class Weapon;
class CreatureObject;
class CMWeaponGroup;
class ObjectControllerCmdProperties;
class PlayerObject;
class AttackableCreature;
class Scout;

namespace common {
struct TrapType;
}

typedef	std::vector<CMWeaponGroup*>	WeaponGroups;

//=========================================================================================

// A row of thrown_weapons (docs/COMBAT.md, "Grenades and heavy weapons").
struct ThrownKind
{
    uint32		command = 0;		// what it is used with; 0: it is held as any weapon, and here are only its ranges
    float		idealRange = 0;
    float		maxRange = 0;
    float		radius = 0;
    int32		uses = 0;
    std::string	animation;			// "fragmentation" of the client's throw_grenade_near_fragmentation; a heavy weapon's whole
    std::string	spam;				// what the lines in the combat log begin with
    bool		everybody = false;	// needs no certificate, and brings combat experience only
};

// What the clients see of an attack on several, told in one message after the last blow.
struct ShownAttack
{
    std::string	spam;
    std::vector<std::pair<CreatureObject*, uint8> >	hits;	// whom, and what became of it (CombatManager::Defense)
};

class CombatManager : public DatabaseCallback
{
public:

    static CombatManager*	Init(Database* database);
    static CombatManager*	getSingletonPtr() {
        return mSingleton;
    }

    void					handleDatabaseJobComplete(void* ref,DatabaseResult* result);

    uint32					getDefaultAttackAnimation(uint32 weaponGroup);
    // One of the swings with a melee weapon, by where the hit lands and how hard; with
    // a ranged one its group's shot.
    uint32					getDefaultAttackAnimation(Weapon* weapon, CreatureObject* defender, const CombatOutcome& outcome);
    BString					getDefaultSpam(uint32 weaponGroup);

    // delayMs, if given, gets the time to the attacker's next attack, from
    // the combat rules (data/script/combat/rules.cs).
    // false if the attack didn't happen; then failStatus (if given) is the command queue's
    // status for it (3 no valid target, 4 out of range, 1 the attacker can't, with the
    // locomotion in failDetail) and 0 for no reason worth telling; or kRefused: not
    // now, the player has been told and the fight goes on
    static const uint32		kRefused = 0x100;
    bool					handleAttack(CreatureObject*  attacker,uint64 targetId,ObjectControllerCmdProperties* cmdProperties, uint64* delayMs = 0,
                                         uint32* failStatus = 0, uint32* failDetail = 0);
    // Intimidate, Warcry and Taunt (rules.MOVES): their HAM cost, then a roll
    // against each target. False if the move could not be used.
    bool					handleBrawlerMove(PlayerObject* attacker, uint64 targetId, ObjectControllerCmdProperties* cmdProperties);
    // A ranger's Rescue: the creatures that fight a player he doesn't fight himself turn on
    // the ranger, if one roll for all of them succeeds (rules.MOVES).
    bool					handleRescue(PlayerObject* ranger, uint64 targetId, ObjectControllerCmdProperties* cmdProperties);
    // Throws a grenade or fires a disposable heavy weapon that the player carries: `weaponId`, or the first he has learned to use (0). Takes
    // delayMs, its time. False if nothing happened.
    bool					handleThrown(PlayerObject* player, uint64 targetId, uint64 weaponId, ObjectControllerCmdProperties* cmdProperties, uint64* delayMs);
    // The metres around the target within which such a weapon hits everybody, and how often one works that doesn't say.
    const ThrownKind*		thrownKind(const Weapon* weapon) const;
    // "near", "medium" or "far": the client has a throw for each. Where one ends isn't known: reconstructed.
    static const char*		throwName(float distance) { return distance < 10 ? "near" : distance < 22 ? "medium" : "far"; }
    // It is thrown or fired from the inventory (NULL: no).
    bool					isUsedUp(const Weapon* weapon) const { const ThrownKind* kind = weapon ? thrownKind(weapon) : nullptr; return kind && kind->command; }
    // Throws a trap at an animal (docs/SCOUT.md). False if it wasn't thrown.
    bool					handleTrap(PlayerObject* player, uint64 targetId, Scout* trap, ObjectControllerCmdProperties* cmdProperties);
    bool					canFight(CreatureObject* attacker, CreatureObject* target) { return _canFight(attacker, target); }
    // Both are in combat from now on, without a blow; false if they can't be.
    bool					beginFight(CreatureObject* player, CreatureObject* target);
    bool					mayTrap(PlayerObject* player, AttackableCreature* target);
    void					springTrap(PlayerObject* player, CreatureObject* thrower, AttackableCreature* target, const common::TrapType& type, int32 skill);
    // How fast it still is: 1, less in a trap's poison, 0 when a trap holds it.
    float					speedLeft(CreatureObject* creature) const;
    // Berserk and Center of Being: the rules decide (rules.selfBuff).
    bool					handleSelfBuff(PlayerObject* player, ObjectControllerCmdProperties* cmdProperties);
    // Aim: the next ranged attack hits more easily. Takes delayMs, an attack's time.
    bool					handleAim(PlayerObject* player, uint64 targetId, ObjectControllerCmdProperties* cmdProperties, uint64* delayMs);
    // Take Cover: lies down in cover, or fails to.
    bool					handleTakeCover(PlayerObject* player, ObjectControllerCmdProperties* cmdProperties);
    // The three tumbles, by the posture (CreaturePosture) they end in. Those to
    // kneeling and prone shoot at the target too, if there is one to shoot at.
    bool					handleTumble(PlayerObject* player, uint64 targetId, uint32 posture, ObjectControllerCmdProperties* cmdProperties);
    // A player has moved: without the Sneak skill this ends its cover.
    void					playerMoved(PlayerObject* player);
    // A creature took another posture, which ended its cover or its tumbling;
    // before: the states it had.
    void					postureChanged(CreatureObject* creature, uint64 before);
    // What a command's flat HAM costs (command_table) come to for this
    // creature: those of the moves above by the rules (rules.costs), Burst Run's
    // (HamService) less what his skill and his group's leader take off, those of
    // others, which their own code charges, as they are.
    void					flatCosts(CreatureObject* creature, const ObjectControllerCmdProperties* cmdProperties, int32& health, int32& action, int32& mind);
    // Charges the creature so much, less what its stats spare it as with any move; false (nothing charged) if it can't pay.
    bool					payOrder(CreatureObject* creature, int32 health, int32 action, int32 mind);
    // A squad leader's orders (docs/SQUAD_LEADER.md): so many points of accuracy more for the next attack, whatever the weapon; and for a while
    // more accuracy and better defences.
    void					steady(CreatureObject* creature, float accuracy, float seconds);
    void					rally(CreatureObject* creature, const common::PetSettings& numbers);
    // He feigns death at the next hit, if one comes in that time; and so much more damage goes into him, as the last did.
    void					awaitHit(CreatureObject* creature, float seconds);
    void					takeMore(CreatureObject* creature, int32 damage);
    // Ends the creature's self buffs at once, without messages (cloning).
    void					clearSelfBuffs(CreatureObject* creature);
    // Ends a state of the creature before its time, with what is seen of it.
    void					endState(CreatureObject* creature, CreatureState state);
    // Takes the state off the creature again after this time.
    void					timeState(uint64 creatureId, uint64 state, uint64 durationMs);
    // Delayed (Warcry, Panic Shot, a dizzy fall): it can walk, but nothing of its
    // command queue is done. Creatures don't strike.
    bool					isDelayed(uint64 creatureId, uint64 now) const;
    // It has taken damage, which ends that.
    void					endDelay(uint64 creatureId);
    // Just knocked down: no attacks and specials yet, but it can stand up.
    bool					isRecovering(uint64 creatureId, uint64 now) const;
    // A dizzy creature changes its posture: it may fall instead (true), and is
    // delayed for this long.
    bool					dizzyFalls(CreatureObject* creature, uint64 delayMs);
    // Whether a creature is on the ground or on its knees and will get up.
    bool					waitsToStand(CreatureObject* creature);
    // The creature's states were all cleared (incapacitation, death, login):
    // forgets their timers and the bonuses that go with a state.
    void					statesCleared(uint64 creatureId);

    // The combat rules script, shared with NpcManager.
    CombatRules&			rules() { return mRules; }

    // An attack as the rules see it, from the zone's objects.
    CombatSide				buildSide(CreatureObject* creature);
    CombatWeapon			buildWeapon(Weapon* weapon);
    // Whether the player has a skill that teaches the use of this weapon
    // (weapon_certificates), or needs none for it.
    bool					isCertified(PlayerObject* player, Weapon* weapon) const;
    // The metres between two, from body to body and not from the middle: the
    // middle of a krayt dragon is 11 m from its jaws.
    static float			betweenBodies(const CreatureObject* one, const CreatureObject* other);

    // Tells the player's client the range data of the weapon in hand, for
    // the target window's accuracy display.
    void					sendWeaponRanges(PlayerObject* player);

    // The kind of experience (SMXpType) a kill with this weapon gives.
    static uint32			experienceType(Weapon* weapon);

    // Applies a hit's damage to the pools the rules chose, or to one pool. A player
    // who did it gets that share of the experience, of this kind (experienceType).
    void					applyDamage(CreatureObject* defender, const CombatOutcome& outcome, uint64 playerId = 0, uint32 xpType = 0);
    void					applyDamage(CreatureObject* defender, const std::string& pool, int32 damage, uint64 playerId = 0, uint32 xpType = 0);
    // A piece of armor, not a robe: then the Force and the moves of a lightsaber don't come (docs/JEDI.md).
    static bool				wearsArmor(PlayerObject* player);

    // What became of an attack, by the numbers of the CombatAction message.
    enum Defense : uint8
    {
        Defense_Miss = 0,
        Defense_Hit = 1,
        Defense_Block = 2,
        Defense_Evade = 3,
        Defense_Counterattack = 5
    };
    static Defense			defenseOf(const CombatOutcome& outcome);
    static bool				doesDamage(Defense defense) { return defense == Defense_Hit || defense == Defense_Block; }
    // The text over the defender's head and the lines in the combat log; spam: what
    // the attack's lines begin with ("melee" for "melee_hit").
    void					tellOutcome(CreatureObject* attacker, CreatureObject* defender, const CombatOutcome& outcome, BString spam);
    // The damage of a hit before the armour took its part, for the combat log.
    static int32			beforeArmor(const CombatOutcome& outcome);
    // Tells a player what its armour kept out of a hit.
    void					tellArmor(CreatureObject* defender, const CombatOutcome& outcome);
    // Applies the effects that landed, and tells of those that didn't; timed
    // states are removed again later. Before the hit's damage.
    void					applyEffects(CreatureObject* attacker, CreatureObject* defender, const CombatOutcome& outcome);
    // The effects that would do nothing to this creature now: it is under them
    // already, had them a short while ago, or never takes them.
    std::vector<std::string>	futileEffects(CreatureObject* defender);
    // The wounds, battle fatigue, bleeding and fire a hit leaves; a dodged or
    // countered one has only the last two. What they drain counts as the
    // player's damage too, for that kind of experience.
    void					applyWounds(CreatureObject* attacker, CreatureObject* defender, const CombatOutcome& outcome, uint32 xpType = 0);
    // Battle fatigue; fractions add up until whole.
    void					addFatigue(CreatureObject* creature, float fatigue);
    // The Wookiees' roar, with this chance to intimidate everyone around he may fight;
    // false if there is nobody.
    bool					roar(PlayerObject* player, float chance);

    ~CombatManager();

private:

    CombatManager(Database* database);

    // bool					_verifyCombatState(CreatureObject* attacker,CreatureObject* defender);
    bool					_verifyCombatState(CreatureObject* attacker, uint64 defenderId);

    // secondary: another target of an area or cone special, which costs and
    // delays nothing more. Returns 0 hit, 1 miss, kNotPaid if the attacker
    // could not pay for the special.
    static const uint8		kNotPaid = 2;
    uint8					_executeAttack(CreatureObject* attacker,CreatureObject* defender,ObjectControllerCmdProperties *cmdProperties,Weapon* weapon, uint64* delayMs, bool secondary = false,
                                           ShownAttack* shown = nullptr);
    // Whether it can be used up here and now; tells him if not.
    bool					_mayUse(PlayerObject* player, Weapon* weapon, uint32 command);
    // The thrower stands in the blast of his own grenade.
    void					_hurtThrower(PlayerObject* player, Weapon* weapon, ObjectControllerCmdProperties* cmdProperties);
    // One use less, and gone after the last.
    void					_useUp(PlayerObject* player, Weapon* weapon, int32 left);
    float					_setting(const char* name) const;
    // An area or cone special also hits every other target it reaches.
    void					_attackArea(CreatureObject* attacker, CreatureObject* defender, ObjectControllerCmdProperties* cmdProperties, Weapon* weapon);
    // The posture a special leaves the attacker in (Dive Shot: prone...).
    void					_setAttackerEndPosture(CreatureObject* attacker, ObjectControllerCmdProperties* cmdProperties);
    // Whether the attacker may fight this creature: alive, and an attackable
    // creature or a player duelling the attacker.
    bool					_canFight(CreatureObject* attacker, CreatureObject* target);
    // The attack as the rules see it: the sides, the weapon and the command.
    CombatAttack			_buildAttack(CreatureObject* attacker, CreatureObject* defender, ObjectControllerCmdProperties* cmdProperties, Weapon* weapon);
    // The rules for what a player does by itself: itself and what it holds.
    CombatAttack			_ownMove(PlayerObject* player);
    // What tells a player why nothing happens: always for a special; auto-attack
    // tries again every second, so for that every ten seconds only.
    void					_tellWhy(CreatureObject* attacker, ObjectControllerCmdProperties* cmdProperties, const char* text, uint64 told);
    // Whether the attacker can see the target (Sight); if not, he is told.
    bool					_seesTarget(CreatureObject* attacker, CreatureObject* target, ObjectControllerCmdProperties* cmdProperties);
    // Whether the attacker lies too close to the defender to shoot.
    bool					_tooClose(CreatureObject* attacker, CreatureObject* defender, ObjectControllerCmdProperties* cmdProperties, Weapon* weapon);
    // Brings it to standing, kneeling or prone; false if it isn't in that posture then.
    static bool				_takePosture(CreatureObject* creature, uint32 posture);
    void					_setBuff(uint64 creatureId, const std::string& name, float strength, float seconds, uint64 weaponId = 0);
    void					_dropBuff(uint64 creatureId, const std::string& name);
    // Its strength, 0 if it hasn't got it.
    float					_buff(uint64 creatureId, const std::string& name) const;
    // What a trap that works does to this one animal; false if it had all of that already.
    bool					_trap(PlayerObject* player, AttackableCreature* creature, const common::TrapType& trap, double chance);
    // A ranged attack has used up its aim.
    void					_endAim(CreatureObject* attacker, Weapon* weapon);
    void					_leaveCover(CreatureObject* creature);
    void					_feigns(PlayerObject* player, int32 damage);
    void					_damagePools(CreatureObject* defender, MainPools damage, uint64 playerId, uint32 xpType);
    // Charges a special's HAM costs; false (nothing charged) if the attacker
    // cannot pay them.
    bool					_payCosts(CreatureObject* attacker, const CombatAttack& attack);
    // Takes a rider off the mount.
    static void				_dismount(CreatureObject* creature);
    void					_knockDown(CreatureObject* attacker, CreatureObject* defender, uint64 durationMs);
    void					_changePosture(CreatureObject* attacker, CreatureObject* defender, bool down, uint64 durationMs);
    // Delays the defender; false if it was a short while ago. pseudoState says
    // what ends it: kDelayed or kHeldUp.
    bool					_delay(CreatureObject* attacker, CreatureObject* defender, uint64 durationMs, uint64 pseudoState);
    // Whether it can't have this effect at all (droids, vehicles, walkers, lairs).
    static bool				_isImmune(CreatureObject* defender, const std::string& effect);
    // How long after a knockdown, a posture change or a delay there is no other.
    uint64					_effectRest();
    // Scheduler callback: removes timed states whose time is up.
    bool					_expireStates(uint64 callTime, void* ref);

    common::TimedStates		mTimedStates;	// ms, Clock local time
    // Self buffs (berserk, Center of Being, aiming, tumbling) and when they end.
    struct TimedBuff
    {
        uint64		creatureId;
        std::string	name;
        float		strength;
        uint64		expires;	// ms, Clock local time
        uint64		weaponId = 0;	// the only weapon it counts with, 0: any
    };
    std::vector<TimedBuff>	mBuffs;
    // Where players took cover: the cell and the place in it.
    std::map<uint64, std::pair<uint64, glm::vec3> >	mCoverSpots;
    // Each player's battle fatigue not yet whole (the rules give fractions).
    std::map<uint64, float>	mFatigueCarry;
    // Charges a command's flat HAM costs; false (nothing charged) if the
    // creature cannot pay them.
    bool					_payFlatCosts(CreatureObject* creature, ObjectControllerCmdProperties* cmdProperties);
    bool					_pay(CreatureObject* creature, int32 health, int32 action, int32 mind);

    // TimedStates that are no states of the creature: when it stands up again...
    static const uint64		kStandUp = 0;
    // ...how long it is delayed, until it takes damage or whatever happens, or
    // recovers from a knockdown...
    static const uint64		kDelayed = 1ull << 56;
    static const uint64		kHeldUp = 1ull << 57;
    static const uint64		kRecovering = 1ull << 58;
    // ...how long it isn't told again that it lies too close to shoot, or can't
    // see its target...
    static const uint64		kToldTooClose = 1ull << 59;
    static const uint64		kToldUnseen = 1ull << 55;
    // ...and how long it can't be knocked down, brought to another posture or
    // delayed again.
    static const uint64		kKnockdownRest = 1ull << 60;
    static const uint64		kPostureRest = 1ull << 61;
    static const uint64		kDelayRest = 1ull << 62;
    void					_timeStandUp(CreatureObject* creature, uint64 when);
    void					_standUp(CreatureObject* creature);

    static bool				mInsFlag;
    static CombatManager*	mSingleton;
    Database*				mDatabase;
    WeaponGroups			mWeaponGroups;
    // The damage type of each weapon model, for weapons that don't say (NPCs').
    std::map<std::string, std::string>	mDamageTypes;
    // By item type; and the two settings that go with them.
    std::map<uint32, ThrownKind>	mThrownKinds;
    std::map<std::string, float>	mThrownSettings;
    // The skills that teach the use of a weapon, by its item type. A weapon without
    // any is for everybody.
    std::map<uint32, std::vector<uint32> >	mCertificates;
    CombatRules				mRules;
};

//=========================================================================================

#endif


