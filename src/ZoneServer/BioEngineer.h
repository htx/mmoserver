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


#ifndef ANH_ZONESERVER_BIOENGINEER_H
#define ANH_ZONESERVER_BIOENGINEER_H

#include "Object.h"
#include "RadialMenu.h"

#include "Common/DnaRules.h"
#include "Utils/typedefs.h"

#include <map>
#include <string>

class AttackableCreature;
class Database;
class Item;
class PlayerObject;

#define gBioEngineer BioEngineer::Instance()

//=============================================================================
//
// What bio-engineers do outside of the crafting tool (docs/BIO_ENGINEER.md): samples of creatures and of their clones, and the
// clones' deeds, which everybody can use who can have such a pet. A client only says what it would like: places, states and
// skills are looked at again when it is over.

class BioEngineer
{
public:
    static BioEngineer* Instance() { return mSingleton; }
    static void Init(Database* database);

    const common::DnaSettings&	rules() const { return mRules; }

    // What a deed makes (dna_skins).
    struct Skin
    {
        uint64	kind = 0;			// pet_kinds
        int		leastLevel = 1;
        bool	aggressive = false;
        bool	ranged = false;		// creatures of its kind attack from afar
    };
    const Skin*		skinOf(uint32 deedType) const;

    // --- samples
    // The command and the menus. The target: a creature, or a deed in his inventory.
    void			sample(PlayerObject* player, uint64 targetId);
    // Its menu with the sample, for a bio-engineer, and the milk; NULL: the client's own.
    RadialMenuPtr	creatureMenu(PlayerObject* player, AttackableCreature* creature) const;
    // Animals have; whoever else is asked for doesn't.
    bool			hasDna(uint64 kind) const { return mCreatures.count(kind) != 0; }
    // It is being sampled: nobody attacks it meanwhile.
    bool			isSampled(uint64 creatureId) const { return mSamplings.count(creatureId) != 0; }

    // --- deeds of creatures
    RadialMenuPtr	deedMenu(PlayerObject* player, Item* deed) const;
    void			deedChosen(PlayerObject* player, Item* deed, uint32 item);

private:
    explicit BioEngineer(Database* database);

    struct Sampling
    {
        uint64	player;
        uint64	ends;
        bool	isDeed;
        bool	waits;		// for the database
    };

    bool			_process(uint64 callTime, void* ref);
    const char*		_whyNot(PlayerObject* player, uint64 targetId) const;
    void			_take(PlayerObject* player, AttackableCreature* creature);
    void			_takeOfDeed(PlayerObject* player, Item* deed);
    void			_release(uint64 creatureId);
    void			_die(AttackableCreature* creature, PlayerObject* player);
    void			_deliver(uint64 playerId, int64 made, int experience);
    int				_experience(int level) const;
    void			_tame(PlayerObject* player, Item* deed);

    static BioEngineer*	mSingleton;
    Database*			mDatabase;
    common::DnaSettings	mRules;
    std::map<uint64, common::Dna>	mCreatures;		// by non_persistent_npcs
    std::map<uint32, Skin>			mSkins;			// by the deed's item type
    std::map<int, int>				mExperience;	// by level
    std::map<uint64, Sampling>		mSamplings;		// by what is sampled
    std::map<uint64, int>			mTaken;			// samples of a creature so far
};

#endif
