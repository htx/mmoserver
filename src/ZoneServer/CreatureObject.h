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

#ifndef ANH_ZONESERVER_CREATURE_OBJECT_H
#define ANH_ZONESERVER_CREATURE_OBJECT_H

#include "Buff.h"
#include "EquipManager.h"
#include "Ham.h"
#include "MovingObject.h"
#include "SkillManager.h"
#include "CreatureEnums.h"
#include "Common/LastingRules.h"
#include <map>
#include <list>

//=============================================================================

class IncapRecoveryEvent;

//=============================================================================

typedef std::map<uint32,void*>			SkillCommandMap;
typedef std::pair<uint32,int32>			FactionPoints;
typedef std::vector<FactionPoints>		FactionList;
typedef std::vector<CreatureObject*>	CreatureList;
typedef std::list<Object*>				ObjectList;
typedef std::list<Buff>					BuffList;

//=============================================================================

static const uint64 LootedCorpseTimeout = 30*1000;


class CreatureObject : public MovingObject
{
    public:

        friend class PersistentNpcFactory;
        friend class NonPersistentNpcFactory;

        CreatureObject();
        ~CreatureObject();

        // inherited from moving object
        virtual void		updateMovementProperties();

        Ham*				getHam(){ return &mHam; }

        BString				getFirstName() const { return mFirstName; }
        void				setFirstName(BString name){ mFirstName = name; }
        BString				getLastName() const { return mLastName; }
        void				setLastName(BString name){ mLastName = name; }

        //uint32				getPosture() const { return mPosture; }
        // calls setLocomotion as well
        //void				setPosture(uint32 posture){ setLocomotionByPosture(posture); mPosture = posture; }

        //uint64				getLocomotion() const { return mLocomotion; }
        //void				setLocomotion(uint32 loco){ mLocomotion = loco ;}
        // Locomotion set only through setPosture
        //void				setLocomotionByPosture(uint32 posture);
        // Postures are NOT bitwise constants.
        // Can NOT use bitwise operation on non bitwise constants.
        // bool				checkPostures(uint8 postures) const { return((mPosture & postures) == postures); }
        //bool				checkPosture(uint32 postures) const { return (mPosture == postures); }

        // Can NOT use bitwise operation on non bitwise constants.
        // bool				checkPosturesEither(uint8 postures){ return((mPosture & postures) != 0); }

        float				getScale(){ return mScale; }
        void				setScale(float scale){ mScale = scale; }
        // Its body (creature_bodies, from the client's templates): from its
        // middle to the front and to the side, in metres.
        float				getBodyFront() const { return mBodyLength * 0.5f * mScale; }
        float				getBodySide() const { return mBodyRadius * mScale; }
        // How much further than a person's its body reaches: distances in a
        // fight count from there, not from the middle of a rancor.
        float				getBodyReach() const { return getBodyFront() > 0.75f ? getBodyFront() - 0.75f : 0.0f; }
        // The scale its model has in the client, where nothing else is set
        // (1): of a range always the same for the same creature.
        void				fitScale();
        // Droids (1), vehicles and walkers (2), which have none of the states
        // of the living (creature_bodies.machine).
        uint8				getMachine() const { return mCreoGroup == CreoGroup_Vehicle ? 2 : mMachine; }
        uint16				getCL(){ return mCL; }
        void				setCL(uint16 cl){ mCL = cl; }
        uint8				getRaceId() const { return mRaceId; }
        void				setRaced(uint8 id){ mRaceId = id; }
        BString				getSpeciesString(){ return mSpecies; }
        void				setSpeciesString(const int8* species){ mSpecies = species; }
        BString				getSpeciesGroup(){ return mSpeciesGroup; }
        void				setSpeciesGroup(const int8* speciesGroup){ mSpeciesGroup = speciesGroup; }
        //Object*			getTarget() const { return mTargetObject; }
        Object*				getTarget() const;
        // void				setTarget(Object* object){ mTargetObject = object; }
        void				setTarget(uint64 targetId){ mTargetId = targetId; }
        // uint64			getTargetId() const { return(mTargetObject != NULL) ? mTargetObject->getId():0; }
        uint64				getTargetId() const { return mTargetId; }
        uint64				getGroupId() const { return mGroupId; }
        void				setGroupId(uint64 groupId) { mGroupId = groupId; }

        uint16*				getCustomization(){ return &mCustomization[0]; }
        void				setCustomization(uint8 index, uint16 val){ mCustomization[index] = val; }
        BString				getCustomizationStr(){ return mCustomizationStr; }
        void				setCustomizationStr(const int8* customization){ mCustomizationStr = customization; }

        //we need to reference hair outside of the equipmanager as the hairslot can be occupied by helmets
        Object*				getHair(){ return mHair; }
        void				setHair(Object* hair){ mHair = hair; }

        CreatureGroup		getCreoGroup(){ return mCreoGroup; }
        void				setCreoGroup(CreatureGroup group){ mCreoGroup = group; }

        uint8				getMoodId() const { return mMoodId; }
        void				setMoodId(uint8 id){ mMoodId = id; }

        // skills
        void				addSkill(Skill* skill){ mSkills.push_back(skill); }
        bool				removeSkill(Skill* skill);

        //whether we have a certain skill as found in skillenums.h SMSkillType or the skills table
        bool				checkSkill(uint32 skillId);
        uint32				getSkillPointsLeft();
        SkillList*			getSkills(){ return &mSkills; }
        SkillModsList*		getSkillMods(){ return &mSkillMods; }
        SkillCommandList*	getSkillCommands(){ return &mSkillCommands; }

        //the values of a skillmod with the skillmod as in skillenums.h SMSkillMod
        int32				getSkillModValue(uint32 modId);
        uint32				getSkillUpdateCounter(){ return mSkillUpdateCounter; }
        void				setSkillUpdateCounter(uint32 count){ mSkillUpdateCounter = count; }
        uint32				getAndIncrementSkillUpdateCounter(){ mSkillUpdateCounter++; return mSkillUpdateCounter; }
        uint32				getAndIncrementSkillModUpdateCounter(uint32 amount){ mSkillModUpdateCounter+=amount; return mSkillModUpdateCounter; }
        void				prepareSkillMods();
        void				prepareSkillCommands();
        bool				verifyAbility(uint32 abilityCRC);

        SkillModsList::iterator	findSkillMod(uint32 modId);

        // what buffs add to the skill mods, by id; the values above have it in them
        const std::map<uint32, int32>&	getSkillBonuses() const { return mSkillBonuses; }
        // The same for what he wears and holds (EquipManager::updateWorn). Beside what buffs add: only that goes over the combat
        // rules' limits.
        void				setWornMods(const std::map<uint32, int32>& mods, bool sendUpdate);
        // All that isn't learned: buffs and what is worn.
        int32				getAddedSkillMod(uint32 modId) const;

        // equipped objects
        EquipManager*		getEquipManager(){ return &mEquipManager; }

        // pvp status

        CreaturePvPStatus	getPvPStatus(){ return mPvPStatus; }
        void				setPvPStatus(CreaturePvPStatus status){ mPvPStatus = status; }
        void				togglePvPStateOn(CreaturePvPStatus state){ mPvPStatus = (CreaturePvPStatus)(mPvPStatus | state); }
        void				togglePvPStateOff(CreaturePvPStatus state){ mPvPStatus = (CreaturePvPStatus)(mPvPStatus & ~state); }
        void				togglePvPState(CreaturePvPStatus state){ mPvPStatus = (CreaturePvPStatus)(mPvPStatus ^ state); }
        bool				checkPvPState(CreaturePvPStatus state){ return((CreaturePvPStatus)(mPvPStatus & state) == state); }
        
        // Whether a player may attack it. masterId: whose pet or droid it is, 0: nobody's.
        virtual bool		attackableFor(PlayerObject* attacker){ return checkPvPState(CreaturePvPStatus_Attackable); }
        virtual uint64		masterId() const { return 0; }

        // ONLY SWITCH STATES THROUGH THE STATE MANAGER!
        struct STATES
        {
            uint32_t          posture;
            uint32_t          locomotion;
            uint64_t          action;
            bool              blockPosture;
            bool              blockAction;
            bool              blockLocomotion;

            void            blockLayers() { blockPosture = true; blockAction = true; blockLocomotion = true; }
            void            unblock() { blockPosture = false; blockAction = false; blockLocomotion = false; }
            // posture states
            uint32_t        getPosture() { return posture; } 
            // On a chair one only sits: the state goes with the posture, whoever changes it.
            void            setPosture(uint32_t pos) {
                posture = pos;
                if (pos != CreaturePosture_Sitting) toggleActionOff(CreatureState_SittingOnChair);
            }
            bool			checkPosture(uint32_t pos) const { return (posture == pos); }
            // locomotion states
            uint32_t        getLocomotion() { return locomotion; }
            void            setLocomotion(uint32_t loco) { locomotion = loco; }
            bool			checkLocomotion(uint32_t loco) const { return (locomotion == loco); }
            // action states
            uint64_t        getAction(){return action;}
            void            toggleActionOn(CreatureState state){ action = action | state; }
            void            toggleActionOff(CreatureState state){ action = action & ~ state; }
            bool            checkState(CreatureState state){ return ((action & state) == state); }
            bool            checkStates(uint64_t states){ return ((action & states) == states); }
            bool            checkStatesEither(uint64_t states){ return ((action & states) != 0); }
            // clear states, do not call directly
            void            clearAllStates() { action = CreatureState_ClearState;}
        } states;

        // factions
        BString				getFaction(){ return mFaction; }
        void				setFaction(const int8* faction){ mFaction = faction; }
        uint8				getFactionRank(){ return mFactionRank; }
        void				setFactionRank(uint8 rank){ mFactionRank = rank; }
        FactionList*		getFactionList(){ return &mFactionList; }
        int32				getFactionPointsByFactionId(uint32 id);
        bool				updateFactionPoints(uint32 factionId,int32 value);

        // language
        uint32				getLanguage() const { return mLanguage; }
        void				setLanguage(uint32 language){ mLanguage = language; }

        //entertaining
        void*				getPerformance(){return mPerformance;}
        void				setPerformance(void* performance){mPerformance = performance;}
        uint64				getEntertainerListenToId(){return mEntertainerListenToId;}
        void				setEntertainerListenToId(uint64 listenToId){mEntertainerListenToId= listenToId;}


        // /stopmusic: the song's outro plays (music flourish -1) before the performance ends
        bool				isPerformingOutro() const { return mPerformingOutro; }
        // in a /stopband outro: 0 not, 1 the one who stopped the band, 2 another band member
        uint8				getBandStopRole() const { return mBandStopRole; }
        void				setBandStopRole(uint8 role) { mBandStopRole = role; }
        void				setPerformingOutro(bool outro){ mPerformingOutro = outro; }

        float				getLastEntertainerXP(){mLastEntertainerXP --; if (mLastEntertainerXP <= 0){mLastEntertainerXP = 0;} return mLastEntertainerXP;}
        void				setLastEntertainerXP(float lastEntertainerXP){mLastEntertainerXP = lastEntertainerXP;}

        bool				handlePerformanceTick(uint64 time,void* ref);
        bool				handleImagedesignerTimeOut(uint64 time,void* ref);

        PerformingState		getPerformingState() const { return mPendingPerform; }
        void				setPerformingState(PerformingState state){ mPendingPerform = state; }

        uint32				getPerformanceId(){ return mPerformanceId; }
        void				setPerformanceId(uint32 Id){ mPerformanceId = Id; }

        BString				getCurrentAnimation(){ return mCurrentAnimation; }
        void				setCurrentAnimation(BString state){ mCurrentAnimation = state; }

        // How it stands there, if its mood doesn't say so: the client's animation tables have moods without a number ("themepark_sy_snootles"). Empty: its mood.
        const std::string&	getAnimationMood() const { return mAnimationMood; }
        void				setAnimationMood(const std::string& mood) { mAnimationMood = mood; }

        bool				isStationary(){ return mStationary; }
        void				setStationary(bool val){ mStationary = val; }

        uint32				UpdatePerformanceCounter();


        ObjectIDList*		getDefenders(){ return &mDefenders; }
        void				addDefender(uint64 defenderId);
        void				removeAllDefender(void);
        // out of every fight (incapacitated, dead), see the .cpp
        void				leaveCombat(bool updatePvp);

        void				removeDefenderAndUpdateList(uint64 defenderId);
        bool				setAsActiveDefenderAndUpdateList(uint64 defenderId);

        void				clearDefenders();
        bool				checkDefenderList(uint64 defenderId);

        uint32				getLastMoveTick(){ return mLastMoveTick; }
        void				setLastMoveTick(uint32 tick){ mLastMoveTick = tick; }

        bool				getReady(){ return mReady; }
        void				setReady(bool b){ mReady = b; }

        uint32				getRaceGenderMask(){ return mRaceGenderMask; }
        void				setRaceGenderMask(uint32 mask){ mRaceGenderMask = mask; }

        void				buildCustomization(uint16 customization[]);

        // called to initialize the mask after the object is loaded
        void				updateRaceGenderMask(bool female);

        // incapacitation
        virtual void		incap();
        // Up again before the time is over, if none of the pools is empty any more. The
        // timer that still runs is no concern of the next incapacitation (onIncapRecovery).
        virtual bool		wakeUp();
        // Who did it damage last: after the third incapacitation that is who killed it.
        void				setLastHitBy(uint64 id){ mLastHitBy = id; }
        // killerId: who dealt the killing blow, when known (0 otherwise).
        void				die(uint64 killerId = 0);
        // Who feigns it is left alone like the others, and can do as little.
        bool				isIncapacitated(){ return(states.posture == CreaturePosture_Incapacitated || feigns()); }
        bool				feigns(){ return(states.posture == CreaturePosture_KnockedDown && states.checkState(CreatureState_FeignDeath)); }
        bool				isDead(){ return(states.posture == CreaturePosture_Dead); }

        // nr of current incaps until death, base values are retrieved through world config
        uint8				getIncapCount(){ return mIncapCount; }
        void				setIncapCount(uint8 count){ mIncapCount = count; }
        void				resetIncapCount(){ mIncapCount = 0; }

        // current incap time
        uint64				getCurrentIncapTime(){ return mCurrentIncapTime; }
        void				setCurrentIncapTime(uint64 incapTime){ mCurrentIncapTime = incapTime; }
        uint64				getFirstIncapTime(){ return mFirstIncapTime; }
        void				setFirstIncapTime(uint64 incapTime){ mFirstIncapTime = incapTime; }

        // new event helper functions
        void                creaturePostureUpdate();
        void                creatureLocomotionUpdate();
        void                creatureActionStateUpdate();
        // event functions
        void				onIncapRecovery(const IncapRecoveryEvent* event);

        virtual void		prepareCustomRadialMenu(CreatureObject* creatureObject, uint8 itemCount);
        virtual void		ResetRadialMenu(){mRadialMenu.reset();RadialMenu* radial	= NULL;RadialMenuPtr radialPtr(radial);	mRadialMenu = radialPtr;}

        void				makePeaceWithDefender(uint64 targetId);
        uint64				getNearestDefender(void);
        uint64				getNearestAttackingDefender(void);

        virtual void		inPeace(void) { }
        virtual void		killEvent(void) { }
        virtual void		respawn(void) { }

        
        // flow control vars
        uint64				mTargetId;
        uint32				mDefenderUpdateCounter;
        uint32				mSkillCmdUpdateCounter = 0;
        uint32				mSkillModUpdateCounter;


    private:

        // What it gives of stats and skill mods begins (1) or ends (-1).
        typedef std::map<std::string, common::MaximumChange>	AmountChanges;
        void				_changeAmounts(const AmountChanges& changes);
        void				_changeMaxima(const AmountChanges& changes, bool sendUpdate);
        void				_buffEnded(const Buff& buff, BuffEnd why);
        void				_moveDowner(Buff& buff, uint64 now);
        void				_beSick();
        void				_showBuff(uint32 icon);
        void				_countSkillBonuses();
        void				_skillModsChanged(bool sendUpdate);

    protected:

        BuffList			mBuffList;
        common::LastingList	mLasting;
        FactionList			mFactionList;
        ObjectIDList		mDefenders;
        uint64				mLastHitBy = 0;
        SkillCommandMap		mSkillCommandMap;
        SkillCommandList	mSkillCommands;
        SkillList			mSkills;
        SkillModsList		mSkillMods;
        std::map<uint32, int32>	mSkillBonuses;
        std::map<uint32, int32>	mWornMods;
        EquipManager		mEquipManager;
        Ham					mHam;
        BString				mCurrentAnimation;
        std::string			mAnimationMood;
        BString				mCustomizationStr;
        BString				mFaction;
        BString				mFirstName;
        BString				mLastName;
        BString				mSpecies;
        BString				mSpeciesGroup;

        //reference Hair here so it is not lost when we put on a helmet that occupies the equipslot!!!
        //on unequipping the helmet and on logout we use this reference to destroy the hair!!!!!
        Object*				mHair;
        void*				mPerformance;

        CreatureGroup		mCreoGroup;
        CreaturePvPStatus	mPvPStatus;
        bool				mPerformingOutro = false;
        uint8				mBandStopRole = 0;
        PerformingState		mPendingPerform;

        uint64				mCurrentIncapTime;
        uint64				mIncapEnds = 0;		// ms, Clock local time
        uint64				mEntertainerListenToId;
        uint64				mFirstIncapTime;
        uint64				mGroupId;
    
        uint64				mState = 0; //char states like peace, combat etc
        float				mLastEntertainerXP;
        float				mScale;
        float				mScaleMin = 1.0f, mScaleMax = 1.0f;
        float				mBodyRadius = 0.5f, mBodyLength = 1.5f;	// at scale 1: a person's
        uint8				mMachine = 0;
        uint32				mLanguage;
        uint32				mLastMoveTick;
        uint32				mPerformanceCounter;
        uint32				mPerformanceId;
        uint32				mRaceGenderMask;
        uint32				mSkillUpdateCounter;
        uint16				mCL;
        uint16				mCustomization[0xFF];
        uint8				mFactionRank;
        uint8				mIncapCount;
        uint8				mMoodId;
        uint32				mPosture = 0;
        uint64				mLocomotion = 0;
        uint8				mRaceId = 0;
        bool				mReady;
        bool				mStationary = false;			 //sets the stationary flag in the tano3 so better move it there
        // entertaining

        virtual void	handleObjectMenuSelect(uint8 messageType,Object* srcObject);

    public:

        // Buffs. Whether addBuff would take it now: one of its family may be in its way.
        bool				takesBuff(const Buff& buff) const;
        // Its id, or 0 if it is refused.
        uint64				addBuff(Buff buff);
        void				endBuff(uint64 id, BuffEnd why);
        // All of one family, without waiting for their time.
        void				endBuffsOf(const std::string& family);
        void				endAllBuffs(BuffEnd why);
        // It ends, or its downer goes on; unless something else has become of it since.
        void				buffIsDue(uint64 id, uint64 due);
        // While a player was loading nobody would have found him.
        void				scheduleBuffs();
        const BuffList&		getBuffs() const { return mBuffList; }
        // What it bleeds, burns, is poisoned or diseased by (LastingManager).
        common::LastingList&	getLasting() { return mLasting; }
        const common::LastingList&	getLasting() const { return mLasting; }
        // What the buffs running give of something together ("mitigate_damage").
        int32				getBuffAmount(const std::string& name) const;
        // The same, and those that only work a number of times have worked once more.
        int32				useBuffs(const std::string& name);
        // The client forgets its icons with every scene.
        void				showBuffs();
        // Those a player had when he left, before anybody sees him: first all of them,
        // then the ones that are over by now.
        void				restoreBuff(const Buff& buff);
        void				buffsRestored(const std::vector<uint64>& over);
        // By the names of the stats: what is kept back of a pool after a downer (Ham::getOwed).
        std::map<std::string, int32>	getOwed() const;
        void				setOwed(const std::map<std::string, int32>& owed);

        //CreatureObject::STATES  states;
};

//=============================================================================

#endif
