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

#ifndef ANH_ZONESERVER_ENTERTAINERMANAGER_H
#define ANH_ZONESERVER_ENTERTAINERMANAGER_H

#include <map>
#include <memory>
#include <set>
#include <vector>
#include <list>
#include <string>

#include "Common/ImageDesignRules.h"
#include "Utils/bstring.h"
#include "DatabaseManager/DatabaseCallback.h"
#include "ImageDesign.h"
#include "ObjectFactoryCallback.h"

#define gEntertainerManager	EntertainerManager::getSingletonPtr()

//======================================================================================================================

class Message;
class Database;
class MessageDispatch;
class PlayerObject;
class CreatureObject;
class Item;
class UIWindow;
class Object;
typedef std::list<PlayerObject*>				PlayerList;

struct BuffStruct;

//======================================================================================================================


enum EMQueryType
{
    EMQuery_NULL				=	0,
    EMQuery_LoadPerformances	=	1,
    EMQuery_DenyServiceFindName	=	2,
    EMQuery_DenyServiceListNames=	3,
    EMQuery_LoadIDAttributes	=	4,
    EMQuery_StatTargets			=	6,
    EMQuery_LoadHoloEmotes		=	7,
    EMQuery_IDFinances			=	8,
    EMQuery_LoadDesignControls	=	9,
    EMQuery_LoadDesignHair		=	10,
    EMQuery_LoadStatLimits		=	11

};

//======================================================================================================================

struct PerformanceStruct
{
    int8			performanceName[32];
    uint32			instrumentAudioId;
    uint32			requiredInstrument;
    uint32			danceVisualId;
    int32			actionPointPerLoop;
    uint32			loopDuration;
    uint32			type;
    uint32			florishXpMod;
    uint32			healMindWound;
    uint32			healShockWound;
    uint32			musicVisualId;
};

//======================================================================================================================

struct IDStruct
{
    uint32			CustomizationCRC;
    uint32			SpeciesCRC;
    uint32			Atr1ID;
    int8			Atr1Name[12];
    uint32			Atr2ID;
    int8			Atr2Name[12];
    uint32			XP;
    uint8			hair;
    uint32			divider;
};

//======================================================================================================================

struct HoloStruct
{
    uint32 pCRC;
    uint32 pClientCRC;
    uint32 pId;
    uint32 pHairSkill;		// what a designer needs to sell it
    int8   pEmoteName[64];
};

//======================================================================================================================

// what a designer needs for a control of a species (image_design_controls)
struct DesignControl
{
    int8			species[33];
    int8			control[49];
    uint32			skillMod;
    uint32			skillValue;
    uint32			colors;				// in its palette, 0: a slider
    uint32			creationColors;		// all a designer without a rank has
};

// a species' hair style (image_design_hair), "" none
struct DesignHair
{
    int8			species[33];
    int8			hair[101];
    uint32			skillValue;
};

// what a species' stats may be (race)
struct RaceStats
{
    uint32				race;
    common::StatLimits	limits;
};

//======================================================================================================================

// a group's pooled healing skill mods (signed: a mod can be lowered below 0)
struct ModifierStruct
{
    int32 pHealingDanceMindMod;
    int32 pHealingDanceShockMod;
    int32 pHealingDanceWoundMod;
    int32 pHealingMusicMindMod;
    int32 pHealingMusicShockMod;
    int32 pHealingMusicWoundMod;
};


//======================================================================================================================

typedef std::map<uint64,BuffStruct*>		BuffMap;
typedef std::list<PerformanceStruct*>		PerformanceList;
typedef std::list<IDStruct*>				IdList;
typedef std::list<CreatureObject*>		AudienceList;
typedef std::list<HoloStruct*>			HoloEmoteEffects;
typedef std::vector<std::string>		DesignColumns;		// "column = value"

//======================================================================================================================

class EntertainerManagerAsyncContainer
{
public:

    EntertainerManagerAsyncContainer(EMQueryType qt,DispatchClient* client);
    ~EntertainerManagerAsyncContainer();

    EMQueryType			mQueryType;
    DispatchClient*		mClient;

    PlayerObject*		performer = nullptr;
    PlayerObject*		customer = nullptr;
    BString				outCastName;
    int32				amountcash = 0;
    int32				amountbank = 0;
    std::unique_ptr<ImageDesign>	design;
    uint64				statPlayer = 0;			// whose targets for a stat migration are asked for
    bool				tellStats = false;		// and whether his client wants to know them
};

//======================================================================================================================

class EntertainerManager : public DatabaseCallback, public ObjectFactoryCallback
{
public:
    //System

    static EntertainerManager*	getSingletonPtr() {
        return mSingleton;
    }
    static EntertainerManager*	Init(Database* database,MessageDispatch* dispatch);

    ~EntertainerManager();

    void					Shutdown();

    virtual void			handleDatabaseJobComplete(void* ref,DatabaseResult* result);
    void					handleObjectReady(Object* object,DispatchClient* client);

    //=========================================================
    //=========================================================
    //get db data
    IDStruct*				getIDAttribute(uint32 CustomizationCRC,uint32 SpeciesCRC);
    HoloStruct*				getHoloEmoteByClientCRC(uint32 crc);
    HoloStruct*				getHoloEmoteByCRC(uint32 crc);
    HoloStruct*				getHoloEmoteIdbyName(BString name);
    PerformanceStruct*		getPerformance(BString performance);
    PerformanceStruct*		getPerformance(BString performance,uint32 type);
    const PerformanceStruct*	songByAudio(uint32 audioId) const;

    //=========================================================
    //=========================================================
    // Entertainer

    //Music
    // announce: "music_start_self" (band starts and joins send their own messages)
    void					startMusicPerformance(PlayerObject* pEntertainer,BString performance, bool announce = true);
    void					changeMusic(PlayerObject* entertainer,BString performance);

    // /listen, /stoplistening (target null: stop); out of range
    void					stopListening(PlayerObject* audience,bool ooRange = false);
    void					startListening(PlayerObject* audience, Object* target);

    // an omni box / nalargon from the inventory: a copy placed at the player's feet (or the
    // copy already placed: played)
    void					useInstrument(PlayerObject* pPlayerObject, Item* pItem);
    // a placed instrument's radial Use: the songs known for it
    void					usePlacedInstrument(PlayerObject* entertainer, Item* usedInstrument);

    bool					handleStartBandDanceIndividual(PlayerObject* performer, BString performance);
    uint64					gettargetedInstrument(PlayerObject* entertainer);
    bool					checkInstrumentSkillbyType(PlayerObject* entertainer,uint32 instrumentType);
    bool					checkInstrumentSkill(PlayerObject* entertainer,uint64 instrumentID);

    //Dance
    void					startDancePerformance(PlayerObject* mPerformer,BString performance);
    void					changeDance(PlayerObject* entertainer,BString performance);

    // /watch, /stopwatching (target null: stop); out of range
    void					stopWatching(PlayerObject* audience,bool ooRange = false);
    void					startWatching(PlayerObject* audience, Object* target);

    //Audience
    // a player leaving the world: out of the audiences it's in, quietly
    void					leaveAudience(PlayerObject* audience);
    void					endWatching(PlayerObject* audience, bool applyBuff);
    void					endListening(PlayerObject* audience, bool applyBuff);
    void					updateEntertainedMood(PlayerObject* audience);
    void					applyAudienceBuff(PlayerObject* entertainer, PlayerObject* audience, bool music);
    void					startAudienceBuff(PlayerObject* entertainer, PlayerObject* audience, bool music);
    bool					receivesBuff(PlayerObject* entertainer, PlayerObject* audience);
    void					setPerformanceBuffTarget(PlayerObject* entertainer, PlayerObject* target);
    // a heal tick's amounts healed (for the healing experience)
    struct HealedAmounts { uint32 mind = 0; uint32 secondary = 0; uint32 fatigue = 0; };
    HealedAmounts			healMind(CreatureObject* creature, float woundHeal, float fatigueHeal);
    bool					checkAudience(PlayerObject* entertainer,CreatureObject* audience);
    void					addAudience(PlayerObject* entertainer,CreatureObject* audience);
    void					toggleOutcastId(PlayerObject* entertainer,uint64 outCastId, BString outCastName);
    void					verifyOutcastName(PlayerObject* entertainer,BString outCastName);
    void					removeAudience(PlayerObject* entertainer,CreatureObject* mAudience);

    bool					checkDenyServiceList(PlayerObject* audience, PlayerObject* entertainer);
    void					showOutcastList(PlayerObject* entertainer);



    bool					handlePerformanceTick(CreatureObject* mObject);
    void					stopEntertaining(PlayerObject* entertainer);
    void					grantXP(PlayerObject* entertainer);
    void					heal(PlayerObject* entertainer);
    void					buff(PlayerObject* entertainer);
    ModifierStruct			getGroupHealSkillValues(PlayerObject* entertainer);

    void					CheckDistances(PlayerObject* entertainer);
    void					flourish(PlayerObject* entertainer, uint32 mFlourishId);

    // The band:
    // the player's group's members on this zone (just the player when ungrouped),
    // within range metres when range > 0. Any member may lead a command.
    PlayerList				bandMembers(PlayerObject* player, float range = 0.0f);
    // a band member other than the player playing music (not in its outro); NULL if none
    PlayerObject*			bandMusician(PlayerObject* player);
    bool					knowsSong(PlayerObject* player, const BString& song);
    bool					knowsDance(PlayerObject* player, const BString& dance);
    // the song's outro (music flourish -1), the performance ends 15 s later
    void					startMusicOutro(PlayerObject* musician);
    // /startband, /stopband, /bandflourish, /changebandmusic (the PreCU client's band
    // commands; /bandSolo and /bandPause came later)
    void					startBand(PlayerObject* issuer, BString song);
    void					stopBand(PlayerObject* issuer);
    void					bandFlourish(PlayerObject* issuer, uint32 flourishId, const BString& instrument);
    void					changeBandMusic(PlayerObject* issuer, BString song);
    // /startmusic while the band plays: the band's song
    bool					joinBand(PlayerObject* musician);
    // joined a group while playing music: a band playing another song stops it
    void					checkBandOnGroupJoin(PlayerObject* player);
    // the performance commands with their argument (startMusic, changeMusic, startDance,
    // changeDance; /startBand and /changeBandMusic are startBand and
    // changeBandMusic): the command handlers and the selection lists run them. No argument:
    // the selection list.
    void					cmdStartMusic(PlayerObject* performer, BString song);
    void					cmdChangeMusic(PlayerObject* performer, BString song);
    void					cmdStartDance(PlayerObject* performer, BString dance);
    void					cmdChangeDance(PlayerObject* performer, BString dance);
    // the selection lists: the songs known for the instrument in hand / the dances known;
    // false if there are none
    bool					showSongList(PlayerObject* player, bool band, bool change);
    bool					showDanceList(PlayerObject* player, bool change);
    // a list's pick (OK with a row): the command that opened it with that song or dance
    void					performanceSelected(PlayerObject* player, UIWindow* window, int32 element);
    // the musician plays this instrument (its template name starts with it); "" any
    bool					playsInstrument(PlayerObject* musician, const BString& instrument);
    static bool				isInstrumentName(const BString& instrument);
    //=========================================================
    //=========================================================
    // Imagedesigner
    // Sessions: the two in one, what each of them may say in it, and every way out of it.
    // Clients name ids, amounts, skills and changes; all of it is checked here.
    void					startImageDesign(PlayerObject* designer, PlayerObject* customer);
    void					changeImageDesign(PlayerObject* sender, const ImageDesignChange& change);
    void					cancelImageDesign(PlayerObject* sender, uint64 designerId, uint64 customerId);
    // the player leaves: the other one's window closes; tellPlayer: his own, too
    void					leaveImageDesign(PlayerObject* player, bool tellPlayer = false);
    bool					handleImagedesignTimeOut(CreatureObject* designer);
    // the database is at work on a payment from or to the player
    bool					isPayingImageDesign(uint64 playerId) const { return mDesignPayments.count(playerId) != 0; }

    // designer: NULL if he is gone
    void					commitIdChanges(PlayerObject* customer,PlayerObject* designer, const ImageDesign& design);
    uint32					commitIdAttribute(PlayerObject* customer, BString attribute, float value, DesignColumns& columns);
    uint32					commitIdColor(PlayerObject* customer, BString attribute, uint16 value, DesignColumns& columns);
    uint32					commitIdheight(PlayerObject* customer, float value, DesignColumns& columns);
    bool					applyHoloEmote(PlayerObject* customer,BString holoEmote);
    bool					applyHair(PlayerObject* customer,BString hair,DesignColumns& columns);

    // The targets of a stat migration, from the database to the player's Ham; what he has if
    // he has set none. tell: his client's window asked for them.
    void					loadStatTargets(PlayerObject* player, bool tell);
    bool					mayHaveStats(PlayerObject* player, const common::Stats& targets) const;
    bool					migrateStats(PlayerObject* player, const common::Stats& targets);

private:

    EntertainerManager(Database* database,MessageDispatch* dispatch);

    // the instrument in hand, else the targeted one (a placed omni box / nalargon only its
    // owner's); 0 if none
    uint64					getInstrument(PlayerObject* entertainer);
    // the instrument a musician plays while performing (the one it started on), else getInstrument
    uint64					playedInstrument(PlayerObject* entertainer);
    bool					approachInstrument(PlayerObject* entertainer, uint64 instrumentId);
    // a placed instrument's song list (useInstrument / usePlacedInstrument)
    void					playPlacedInstrument(PlayerObject* entertainer);

    // the band's dancers start the leader's dance together (startBand with a dance)
    void					_handleCompleteStartBand(PlayerObject* performer, BString dataStr);


    ImageDesign*			_findImageDesign(PlayerObject* player);
    ImageDesign				_endImageDesign(uint64 designerId);
    void					_takeDesignerChange(ImageDesign& design, PlayerObject* designer, PlayerObject* customer, const ImageDesignChange& change);
    bool					_mayCompleteImageDesign(const ImageDesign& design, PlayerObject* designer, PlayerObject* customer);
    bool					_mayMigrateStats(const ImageDesign& design, PlayerObject* designer, PlayerObject* customer);
    void					_payImageDesign(const ImageDesign& design, PlayerObject* designer, PlayerObject* customer);
    void					_imageDesignPaid(EntertainerManagerAsyncContainer* asyncContainer, bool paid);
    void					_completeImageDesign(ImageDesign& design, PlayerObject* designer, PlayerObject* customer);
    void					_statTargetsLoaded(const EntertainerManagerAsyncContainer* asyncContainer, const common::Stats* targets);

    static EntertainerManager*	mSingleton;
    static bool					mInsFlag;

    Database*					mDatabase;
    MessageDispatch*			mMessageDispatch;

    PerformanceList				mPerformanceList;
    IdList						mIDList;
    HoloEmoteEffects			mHoloList;

    // the open image designs by their designer
    std::map<uint64,ImageDesign>	mImageDesigns;
    // both sides of every payment the database has not answered
    std::multiset<uint64>			mDesignPayments;
    // by species ("human_male") and control, and by species and template
    std::map<std::pair<std::string,std::string>,DesignControl>	mDesignControls;
    std::map<std::pair<std::string,std::string>,uint32>			mDesignHair;
    std::map<uint32,common::StatLimits>	mStatLimits;		// by race
};

#endif

