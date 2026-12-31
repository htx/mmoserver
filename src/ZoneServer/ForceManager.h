/*
---------------------------------------------------------------------------------------
This source file is part of SWG:ANH (Star Wars Galaxies - A New Hope - Server Emulator)

For more information, visit http://www.swganh.com

Copyright (c) 2006 - 2026 The SWG:ANH Team
---------------------------------------------------------------------------------------
Use of this source code is governed by the GPL v3 license that can be found
in the COPYING file or at http://www.gnu.org/licenses/gpl-3.0.html
---------------------------------------------------------------------------------------
*/

#ifndef ANH_FORCE_MANAGER_H
#define ANH_FORCE_MANAGER_H

#include <map>
#include <string>
#include <utility>
#include <vector>

#include "Buff.h"
#include "Utils/typedefs.h"

class CreatureObject;
class Database;
class ObjectControllerCmdProperties;
class PlayerObject;

// What a power does (force_powers).
struct ForcePower
{
    std::string		command, kind, target, shape, accuracy, pools, family, animation, effect;
    float			reach = 32;
    float			width = 0;
    int32			low = 0;
    int32			high = 0;
    uint32			seconds = 0;
    int32			strength = 1;
    uint32			icon = 0;
    uint64			delay = 4000;
    std::map<std::string, int32>	gives;
    struct Effect
    {
        std::string	name;
        int32		chance;
        float		seconds;
    };
    std::vector<Effect>	effects;
};

// The Force of the Jedi (docs/JEDI.md): how much of it there is and how it comes back, and their powers. What a power does is the
// database's (force_powers), what it costs too (command_table.forcecost); what can be reckoned is in Common/ForceRules.h. States, damage,
// buffs and the order of the commands are those of everybody else.
class ForceManager
{
public:
    static ForceManager* Instance() { return mSingleton; }
    static void		Init(Database* database);

    // Every command of a power. delay: the time until his next one, in ms.
    void			use(PlayerObject* jedi, uint64 targetId, const ObjectControllerCmdProperties* command, uint64* delay);
    // The Force that a special move of a lightsaber costs: takes it, or tells him that he hasn't got it, or that he wears armor.
    bool			payMove(PlayerObject* jedi, int32 cost);
    // Something that isn't a command costs some of it (tuning a crystal). False, and nothing taken: he hasn't got it.
    bool			pay(PlayerObject* jedi, int32 cost);

    // His skills are others, or he has just come: how much he can have.
    void			refresh(PlayerObject* player);
    // What comes back of it in a second.
    int32			regained(PlayerObject* player);
    // He does something, or something is done to him: he meditates no more.
    void			disturb(CreatureObject* creature);
    // A weapon has hurt him: Force Armor has taken its part, which costs.
    void			wasHit(PlayerObject* player, int32 damage);
    // Whether he can't be brought down now.
    static bool		staysUp(CreatureObject* creature);
    // He was dead and stands again by himself: nothing can be done for a minute.
    bool			isGroggy(const PlayerObject* player) const;
    void			leaves(uint64 playerId);
    // One of the Force's is over (BuffManager).
    void			buffEnded(CreatureObject* creature, const Buff& buff, BuffEnd why);
    // A holocron: fills it up. False: it is full.
    bool			fill(PlayerObject* player);

private:
    explicit ForceManager(Database* database);

    void			_attack(PlayerObject* jedi, CreatureObject* target, const ForcePower& power, const ObjectControllerCmdProperties* command);
    // One of the targets; gives how the client is to show it (CombatManager::Defense).
    uint8			_strike(PlayerObject* jedi, CreatureObject* target, const ForcePower& power, int32 cost);
    // Gives what is left of it.
    int32			_damage(PlayerObject* jedi, CreatureObject* target, const std::string& pools, int32 damage, int32 cost);
    void			_weaken(PlayerObject* jedi, CreatureObject* target, const ForcePower& power);
    bool			_buff(PlayerObject* jedi, const ForcePower& power);
    int32			_ranked(PlayerObject* jedi, ForcePower& power, int32 cost) const;
    // Gives how much Force it has cost, less than 0 if nothing could be done.
    int32			_heal(PlayerObject* jedi, PlayerObject* patient, const ForcePower& power, int32 cost);
    bool			_animal(PlayerObject* jedi, CreatureObject* target, const ForcePower& power);
    bool			_regain(PlayerObject* jedi, const ForcePower& power);
    void			_endBuffsOf(PlayerObject* player, const std::string& family);
    // Everybody the power reaches besides the target.
    std::vector<CreatureObject*>	_others(PlayerObject* jedi, CreatureObject* target, const ForcePower& power);
    bool			_process(uint64 callTime, void* ref);

    // A choke that goes on: always the same damage.
    struct Choke
    {
        uint64	attacker;
        uint64	target;
        int32	damage;
        int32	ticks;
        uint64	next;
    };
    std::vector<Choke>			mChokes;
    // A step of a weakening that is still to come.
    struct Weaken
    {
        uint64	target;
        uint64	when;
        Buff	step;
    };
    std::vector<Weaken>			mWeakens;
    struct Self
    {
        double	carry = 0;			// Force that isn't a whole tick yet
        bool	meditates = false;
        uint64	groggy = 0;			// until then
    };
    std::map<uint64, Self>		mSelves;
    // Animals that are in fear: calm until then.
    std::vector<std::pair<uint64, uint64> >	mScared;

    std::map<std::string, ForcePower>	mPowers;
    Database*					mDatabase;
    static ForceManager*		mSingleton;
};

#define gForceManager ForceManager::Instance()

#endif
