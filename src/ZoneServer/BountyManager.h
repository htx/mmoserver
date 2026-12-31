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

#ifndef ANH_ZONESERVER_BOUNTYMANAGER_H
#define ANH_ZONESERVER_BOUNTYMANAGER_H

#include <map>
#include <string>
#include <vector>

#include <glm/glm.hpp>

#include "ObjectFactoryCallback.h"
#include "Object.h"
#include "Common/BountyRules.h"
#include "Utils/typedefs.h"

#define gBountyManager BountyManager::getSingletonPtr()

class AttackableCreature;
class CreatureObject;
class Database;
class DatabaseResult;
class Item;
class MissionObject;
class NPCObject;
class PlayerObject;

// Bounties (docs/BOUNTY_HUNTER.md): what the terminals offer, the informants, the droids that search, and the mark: where it is while nobody sees it, and
// its body when the hunter is near. The mission itself, its pay and its row are MissionManager's; what is here is in character_bounties, with all
// times in seconds since 1970, so that any planet's zone can go on with it.
class BountyManager : public ObjectFactoryCallback
{
public:
    static void				Init(Database* database);
    static BountyManager*	getSingletonPtr() { return mSingleton; }

    // --- the terminals
    static bool		isHunter(CreatureObject* player);
    // False: he gets no offers; he is told why.
    bool			mayUseTerminal(PlayerObject* player) const;
    // What such a terminal has for him now: difficulty, pay, the mark's name and looks. NULL: there are none.
    const common::BountyLevel*	offer(PlayerObject* player, MissionObject* mission) const;
    static bool		isBounty(const MissionObject* mission);
    // The one he has, or NULL. "Bounty hunters are allowed only 1 bounty mission at a time" (swganh wiki).
    static MissionObject*	bountyOf(PlayerObject* player);

    // --- the mission's life
    void	accepted(PlayerObject* player, MissionObject* mission);
    void	restored(PlayerObject* player, MissionObject* mission);
    // --- a Jedi as the mark (docs/JEDI.md, "Hunted")
    // A new list at a terminal: which Jedi are on it this time.
    void	lists(PlayerObject* player);
    // One of them for this offer; false: it is an ordinary one.
    bool	offerJedi(PlayerObject* player, MissionObject* mission);
    // This one is after that one.
    bool	hunts(const PlayerObject* hunter, const PlayerObject* jedi) const;
    // The one attacks the other: whoever is attacked by his hunter may do the same.
    void	struck(PlayerObject* attacker, PlayerObject* defender);
    // He fights with his hunter, or with his mark: nobody else may help him.
    bool	isLocked(PlayerObject* player) const;
    // A player is dead. killer: NULL if it was no player, or in a duel.
    void	killed(PlayerObject* victim, PlayerObject* killer);

    // Done, failed or given up.
    void	ended(uint64 playerId);
    // He is gone from this zone. It goes on elsewhere, or when he is back.
    void	leaves(uint64 playerId);

    // --- informants
    // True: this one is an informant, and has answered.
    bool	spokenTo(PlayerObject* player, NPCObject* npc);

    // --- droids
    RadialMenuPtr	itemMenu(PlayerObject* player, Item* item) const;
    bool			itemChosen(PlayerObject* player, Item* item, uint8 entry);
    RadialMenuPtr	probeMenu(PlayerObject* player, AttackableCreature* npc) const;
    bool			probeChosen(PlayerObject* player, AttackableCreature* npc, uint8 entry);

    // --- the mark
    // The hunter himself, and once it fights who is in his group.
    static bool		mayAttack(uint64 hunterId, PlayerObject* player);
    void			died(AttackableCreature* npc);

    void	handleObjectReady(Object* object) override;

private:
    enum Launch { Launch_None, Launch_Coming, Launch_Landed };
    enum Body { Body_Mark, Body_Probe, Body_Seeker };

    struct Bounty
    {
        uint8		number = 0;		// the mission's row
        int			tier = 1;
        bool		moves = false;
        std::string	model;
        uint64		templateId = 0;
        uint64		targetPlayer = 0;	// 0: an NPC
        int64		takenAt = 0;
        bool		signature = false;	// he has been to an informant

        uint32			planet = 0;
        common::MarkWay	way;
        bool			found = false;	// a droid or an informant has found it on this planet
        bool			hides = false;	// a hunter has come near: it stays at `place`
        glm::vec3		place = glm::vec3(0.0f);

        int64		probeDue = 0;		// 0: no probe is under way
        bool		probeLost = false;
        int64		seekerDue = 0;
        bool		seekerLost = false;
        bool		seekerStays = false;	// goes on reporting
        int			seekerLeft = 0;
        bool		seekerFirst = true;

        // --- not saved
        uint64		missionId = 0;
        Launch		launch = Launch_None;
        int64		launchAt = 0;
        int			counted = 0;
        double		probeQuality = 0;
        glm::vec3	landing = glm::vec3(0.0f);
        uint64		probe = 0;
        uint64		body = 0;
        bool		fought = false;	// it has, since it appeared
        int64		seenAt = 0;
        std::map<uint64, bool>	shown;	// who has been shown whether he can attack it
    };
    struct Coming
    {
        uint64		hunter;
        Body		what;
        glm::vec3	place;
    };
    struct MarkKind
    {
        uint64	templateId;
        int		level;
    };
    struct Looks
    {
        std::string	model;
        int			tier;		// 0: any
    };

    explicit BountyManager(Database* database);

    bool	_process(uint64 callTime, void* ref);
    // False: he has none any more.
    void	_go(PlayerObject* player, Bounty& bounty, int64 now);
    void	_goLaunch(PlayerObject* player, Bounty& bounty, int64 now);
    void	_goProbe(PlayerObject* player, Bounty& bounty, int64 now);
    void	_goSeeker(PlayerObject* player, Bounty& bounty, int64 now);
    void	_goMark(PlayerObject* player, Bounty& bounty, int64 now);
    // The Jedi he is after: where he is now, or that it is over. False: it is.
    bool	_goJedi(PlayerObject* player, Bounty& bounty);
    void	_fails(PlayerObject* hunter);
    void	_goBody(PlayerObject* player, Bounty& bounty, AttackableCreature* body, int64 now);

    bool	_useProbe(PlayerObject* player, Bounty& bounty, Item* item);
    bool	_useSeeker(PlayerObject* player, Bounty& bounty, Item* item, bool stays);
    void	_transmit(PlayerObject* player, Bounty& bounty, AttackableCreature* npc);

    // On another planet, any place there.
    void	_settle(Bounty& bounty, uint32 planet) const;
    // It has been found: when it runs, and where to.
    void	_startsToRun(Bounty& bounty, int64 now) const;
    // Now it hides, somewhere near.
    void	_hide(PlayerObject* player, Bounty& bounty, int64 now) const;
    glm::vec3	_where(const Bounty& bounty, int64 now) const;
    // A Jedi that isn't in the game.
    bool	_offline(const Bounty& bounty) const;
    // Where one can stand, at most so far from there; false: there is no such place.
    bool	_spotNear(const glm::vec3& around, float least, float most, glm::vec3* spot) const;
    void	_showWaypoint(PlayerObject* player, Bounty& bounty, int64 now) const;
    // Its id, 0: none.
    uint64	_spawn(uint64 hunter, Body what, uint64 templateId, const glm::vec3& place);
    void	_removeBody(Bounty& bounty);
    void	_removeProbe(Bounty& bounty);
    void	_save(uint64 playerId, const Bounty& bounty) const;
    void	_loaded(uint64 playerId, DatabaseResult* result);
    Bounty*	_bounty(PlayerObject* player);
    int		_boxes(CreatureObject* player) const;
    const MarkKind*	_kindFor(int level) const;

    static BountyManager*	mSingleton;
    Database*				mDatabase;
    common::BountySettings	mRules;
    std::vector<common::BountyLevel>	mLevels;
    std::vector<MarkKind>	mKinds;
    std::vector<Looks>		mLooks;
    std::map<uint32, std::vector<glm::vec3> >	mPlaces;	// by planet: where marks are found
    std::map<uint32, std::vector<glm::vec3> >	mTowns;		// and where they run to
    std::map<uint64, Bounty>	mBounties;		// by hunter
    std::map<uint64, std::vector<uint64> >	mListed;	// by hunter: the Jedi of the list he looks at that have no offer yet
    std::map<uint64, uint64>	mOffered;		// by the offer's id: the Jedi it is for
    std::map<uint64, Coming>	mComing;		// by the new object's id
    std::map<uint64, int64>		mRises;			// seekers that take off then
    std::map<uint64, int64>		mGoes;			// seekers and probes on their way up: when they are gone
};

#endif
