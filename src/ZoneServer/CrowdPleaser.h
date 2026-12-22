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

#ifndef ANH_ZONESERVER_CROWD_PLEASER_H
#define ANH_ZONESERVER_CROWD_PLEASER_H

#include "ObjectFactoryCallback.h"
#include "Utils/typedefs.h"

#include <map>
#include <set>
#include <string>
#include <vector>
#include <glm/glm.hpp>

#include "Common/OutOfBand.h"

class CreatureObject;
class Database;
class Item;
class NPCObject;
class PlayerObject;

#define gCrowdPleaser CrowdPleaser::Instance()

//=============================================================================
//
// The theater managers' quest (docs/CROWD_PLEASER.md, migration 128): an
// audition, then three times promotion among the players and a show in the
// guild theater, as a dancer or as a musician, and the scroll with a dance or
// a song at the end. How far a character is, is kept for each art.

class CrowdPleaser : public ObjectFactoryCallback
{
public:
    enum Art
    {
        Art_Dance = 0,
        Art_Music = 1
    };

    // A series: Step_Offer to Step_Played repeat for each of the three shows
    // (show * 10 + the step).
    enum Step
    {
        Step_None = 0,
        Step_Audition = 1,		// to be done
        Step_Passed = 2,		// the manager has not heard yet
        Step_Offer = 0,			// + 10, 20, 30: promotion is next
        Step_Promoting = 1,
        Step_Buzz = 2,			// enough people; the manager has not said so yet
        Step_Ready = 3,			// for the show
        Step_Played = 4,		// the manager has not paid yet
        Step_Done = 40
    };

    static CrowdPleaser* Instance() { return mSingleton; }
    static void Init(Database* database);

    // At the login: how far they are, and the commands they have learned.
    void	loadPlayer(PlayerObject* player);

    // The manager's talk (TheaterManager): the page it begins with, whether
    // an answer is offered, what an answer leads to.
    uint32	greeting(PlayerObject* player, NPCObject* manager);
    bool	knowsArt(PlayerObject* player, Art art) const;
    void	choose(PlayerObject* player, Art art);
    uint32	startAudition(PlayerObject* player, NPCObject* manager, uint32 page);
    void	startPromotion(PlayerObject* player);
    uint32	startShow(PlayerObject* player, NPCObject* manager, uint32 page);
    uint32	another(PlayerObject* player);
    void	chooseOther(PlayerObject* player);

    // One of the audience is spoken to: it says what it hopes for. False:
    // the NPC is none of theirs.
    bool	talkTo(PlayerObject* player, NPCObject* npc);

    // What performers do (EntertainerManager): a dance or song begun or
    // changed to, a flourish, somebody watching or listening from now on.
    void	performing(PlayerObject* performer, bool music, const std::string& name);
    void	flourished(PlayerObject* performer, uint32 flourish);
    void	entertained(PlayerObject* performer, PlayerObject* audience, bool music);

    // The scrolls.
    bool	isScroll(uint32 itemType) const { return mScrolls.count(itemType) != 0; }
    void	useScroll(PlayerObject* player, Item* scroll);

    // Every second.
    void	update(void);

    virtual void	handleObjectReady(Object* object);

private:
    explicit CrowdPleaser(Database* database);

    struct Track
    {
        uint32				step = Step_None;
        uint64				waitUntil = 0;		// seconds since 1970
        std::set<uint64>	entertained;
    };
    struct Progress
    {
        bool	loaded = false;
        Track	tracks[2];
    };
    struct Show
    {
        uint32	people;
        uint32	wait;
        uint32	length;
        uint32	audience;
        uint32	payment;
    };
    struct Seat
    {
        uint64		id;
        bool		judge;
        std::string	line;			// quest/crowd_pleaser/audience
        std::string	about;			// the dance, song or flourish in it
    };
    // An audition or a show in one of the theaters. Times in ms.
    struct Stage
    {
        uint64		player = 0;
        Art			art = Art_Dance;
        uint32		show = 0;			// 0: the audition
        enum Phase { Waiting, Running, Over } phase = Waiting;
        uint64		begins = 0;
        uint64		ends = 0;			// the show; the step of the audition; when all leave
        uint32		told = 0;			// seconds left, as last told
        std::vector<Seat>	seats;

        // the audition: the instruction they are at (1-6), 0 between two
        uint32		instruction = 0;
        uint32		nextInstruction = 0;
        uint64		nextAt = 0;
        std::string	pieces[2];
        uint32		flourishes[4] = {};

        // the show
        std::string	liked, disliked;
        uint32		likedFlourish[2] = {};
        uint32		dislikedFlourish[2] = {};
        int32		mood = 0;
        std::set<std::string>	shown;
        std::vector<uint32>		lastFlourishes;
        uint64		lastPerformed = 0;	// performing at all
        uint64		lastNews = 0;		// something other than the same dance going on
        uint64		moodToldAt = 0;
    };

    Progress*	_progress(PlayerObject* player);
    int32		_active(const Progress& progress) const;	// the art of the series they are in, -1 none
    void		_save(PlayerObject* player, Art art, const Track& track);
    std::vector<std::string>	_repertoire(PlayerObject* player, Art art) const;
    uint64		_theater(CreatureObject* who) const;		// the building they are in
    void		_begin(PlayerObject* player, uint64 theater, Art art, uint32 show);
    bool		_onStage(PlayerObject* player, uint64 theater) const;
    void		_run(uint64 theater, Stage& stage, uint64 now);
    void		_instruct(Stage& stage, PlayerObject* player, uint64 now);
    void		_followed(Stage& stage, PlayerObject* player, uint64 now);
    void		_please(Stage& stage, PlayerObject* player, int32 change);
    void		_fail(Stage& stage, PlayerObject* player, const char* why, uint64 now);
    void		_succeed(Stage& stage, PlayerObject* player, uint64 now);
    void		_tell(PlayerObject* player, const char* message, int32 number = 0, const std::string& text = "") const;
    void		_pay(PlayerObject* player, uint32 show);

    static CrowdPleaser*		mSingleton;
    Database*					mDatabase;
    Show						mShows[4] = {};
    std::vector<uint64>			mJudges;		// NPC templates
    std::vector<uint64>			mCrowd;
    struct Chair
    {
        glm::vec3	place;
        float		facing;
    };
    std::vector<Chair>			mChairs;		// the nearest to the stage first
    std::map<uint32, std::vector<std::pair<std::string, uint32> > >	mScrolls;	// item type: commands, the skill they take
    std::map<uint64, Progress>	mPlayers;
    std::map<uint64, Stage>		mStages;		// by the theater's building
};

//=============================================================================

#endif
