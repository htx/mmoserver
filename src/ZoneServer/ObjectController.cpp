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
#include "ScriptEngine/ScriptEngine.h"
#include "CombatManager.h"
#include "EVQueueSize.h"
#include "EVCmdProperty.h"
#include "EVAbility.h"
#include "EVState.h"
#include "EVSurveySample.h"
#include "EVWeapon.h"
#include "EVPosture.h"
#include "ObjectController.h"

#include <set>
#include <algorithm>
#include "ObjectControllerOpcodes.h"
#include "ObjectControllerCommandMap.h"
#include "objcontrollercommandmessage.h"
#include "PlayerObject.h"
#include "PVHam.h"
#include "PVPosture.h"
#include "PVState.h"
#include "SpaceManager.h"
#include "StateManager.h"
#include "WorldConfig.h"
#include "WorldManager.h"
#include "SpatialIndexManager.h"

#include "MessageLib/MessageLib.h"


#ifdef ERROR
#undef ERROR
#endif

#include "Utils/logger.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/DatabaseResult.h"
#include "Common/EventDispatcher.h"
#include "NetworkManager/MessageFactory.h"
#include "NetworkManager/Message.h"
#include "Utils/clock.h"

#include "SwgProtocol/ObjectControllerEvents.h"

#include <cassert>

using ::common::IEventPtr;
using ::swg_protocol::object_controller::PostCommandEvent;
using ::swg_protocol::object_controller::PreCommandEvent;

namespace {
// How long auto-attack waits before swinging again at a target out of range.
const uint64 kOutOfRangeRetryMs = 1000;
// How many commands may wait in the queue.
const uint32 kMaxQueuedCommands = 16;
}

//=============================================================================
//
// Constructor
//
ObjectController::ObjectController()
    : mCmdMsgPool(sizeof(ObjControllerCommandMessage))
    , mDBAsyncContainerPool(sizeof(ObjControllerAsyncContainer))
    , mEventPool(sizeof(ObjControllerEvent))
    , mDatabase(gWorldManager->getDatabase())
    , mObject(NULL)
    , mCommandQueueProcessTimeLimit(5)
    , mEventQueueProcessTimeLimit(2)
    , mNextCommandExecution(0)
    , mTaskId(0)
    , mUnderrunTime(0)
    , mMovementInactivityTrigger(5)
    , mFullUpdateTrigger(0)
    , mDestroyOutOfRangeObjects(false)
    , mInUseCommandQueue(false)
    , mRemoveCommandQueue(false)
    , mUpdatingObjects(false)
{}

//=============================================================================
//
// Constructor
//

ObjectController::ObjectController(Object* object)
    : mCmdMsgPool(sizeof(ObjControllerCommandMessage))
    , mDBAsyncContainerPool(sizeof(ObjControllerAsyncContainer))
    , mEventPool(sizeof(ObjControllerEvent))
    , mDatabase(gWorldManager->getDatabase())
    , mObject(object)
    , mCommandQueueProcessTimeLimit(5)
    , mEventQueueProcessTimeLimit(2)
    , mNextCommandExecution(0)
    , mTaskId(0)
    , mUnderrunTime(0)
    , mMovementInactivityTrigger(5)
    , mFullUpdateTrigger(0)
    , mDestroyOutOfRangeObjects(false)
    , mInUseCommandQueue(false)
    , mRemoveCommandQueue(false)
    , mUpdatingObjects(false)
{}

//=============================================================================
//
// Deconstructor
//

ObjectController::~ObjectController()
{
    // Have to kill whats in there...
    mInUseCommandQueue = false;
    clearQueues();

    EnqueueValidators::iterator it = mEnqueueValidators.begin();

    while(it != mEnqueueValidators.end())
    {
        delete(*it);
        it = mEnqueueValidators.erase(it);
    }

    ProcessValidators::iterator pIt = mProcessValidators.begin();

    while(pIt != mProcessValidators.end())
    {
        delete(*pIt);
        pIt = mProcessValidators.erase(pIt);
    }
}

//=============================================================================
//
// clear queues
//

/*
void ObjectController::emptyCommandQueue()
{
    // command queue

    CommandQueue::iterator cmdIt = mCommandQueue.begin();

    while(cmdIt != mCommandQueue.end())
    {
        ObjControllerCommandMessage* cmdMsg = (*cmdIt);

            else if(PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
    {
        gMessageLib->sendCommandQueueRemove(sequence,0.0f,reply1,reply2,player);
    }

        cmdMsg->~ObjControllerCommandMessage();
        mCmdMsgPool.free(cmdMsg);

        cmdIt = mCommandQueue.erase(cmdIt);
    }
}
*/

//=============================================================================
//
// clear queues
//

void ObjectController::clearQueues()
{
    // command queue

    if (!mInUseCommandQueue)
    {
        CommandQueue::iterator cmdIt = mCommandQueue.begin();

        while(cmdIt != mCommandQueue.end())
        {
            ObjControllerCommandMessage* cmdMsg = (*cmdIt);

            cmdMsg->~ObjControllerCommandMessage();
            mCmdMsgPool.free(cmdMsg);

            cmdIt = mCommandQueue.erase(cmdIt);
        }
        mRemoveCommandQueue = false;
    }
    else
    {
        mRemoveCommandQueue = true;
    }

    // mCommandQueue.clear(); // Will not free the boost shit used (mCmdMsgPool).

    // event queue
    EventQueue::iterator eventIt = mEventQueue.begin();

    while(eventIt != mEventQueue.end())
    {
        ObjControllerEvent* event = (*eventIt);

        event->~ObjControllerEvent();
        mEventPool.free(event);

        eventIt = mEventQueue.erase(eventIt);
    }
}

//=============================================================================

void ObjectController::clearCombatQueue()
{
    if (mInUseCommandQueue)
    {
        // Mid-processing: done when the queue's pass ends.
        mClearCombatQueue = true;
        return;
    }
    mClearCombatQueue = false;

    PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
    CommandQueue::iterator cmdIt = mCommandQueue.begin();
    while (cmdIt != mCommandQueue.end())
    {
        ObjControllerCommandMessage* cmdMsg = *cmdIt;
        if (!cmdMsg->getCmdProperties() || !cmdMsg->getCmdProperties()->mAddToCombatQueue)
        {
            ++cmdIt;
            continue;
        }
        if (player && cmdMsg->getSequence())
        {
            gMessageLib->sendCommandQueueRemove(cmdMsg->getSequence(), 0.0f, 0, 0, player);
        }
        if (Message* message = cmdMsg->getData())
        {
            message->setPendingDelete(true);
        }
        cmdIt = mCommandQueue.erase(cmdIt);
        cmdMsg->~ObjControllerCommandMessage();
        mCmdMsgPool.free(cmdMsg);
    }
}

//=============================================================================
//
// process
//

bool ObjectController::process(uint64 callTime,void*)
{
    // Both, each time: who had commands waiting, or was in a fight, was never told that he may
    // heal again, for one.
    const bool commands = _processCommandQueue();
    const bool events = _processEventQueue();
    if(!commands && !events)
    {
        mTaskId = 0;
        return(false);
    }

    return(true);
}

//=============================================================================
//
// remove message from queue
//

void ObjectController::removeMsgFromCommandQueue(uint32 opcode)
{
    CommandQueue::iterator cmdIt = mCommandQueue.begin();

    while (cmdIt != mCommandQueue.end())
    {
        ObjControllerCommandMessage* cmdMsg = (*cmdIt);

        if(cmdMsg->getOpcode() == opcode)
        {
            cmdMsg->~ObjControllerCommandMessage();
            mCmdMsgPool.free(cmdMsg);
            cmdIt = mCommandQueue.erase(cmdIt);
        }
        else
            ++cmdIt;
    }
}

//======================================================================================================================
// Whether a command takes its turn (normal priority) or runs ahead of the
// others. The client marks normal ones in the sequence (bit 0x40000000), but a
// changed client could leave the mark out and fire every special at once: so of
// the combat queue's commands only those its command table has as immediate or
// front may run ahead.
namespace {
bool isNormalPriority(const ObjectControllerCmdProperties* properties, uint32 sequence)
{
    if (sequence & 0x40000000)
    {
        return true;
    }
    static const std::set<uint32> ahead = [] {
        std::set<uint32> crcs;
        for (const char* name : { "peace", "stand", "kneel", "prone", "counterattack", "combatescape" })
        {
            crcs.insert(BString(name).getCrc());
        }
        return crcs;
    }();
    return properties && properties->mAddToCombatQueue && !ahead.count(properties->mCmdCrc);
}
}

//=============================================================================
//
// process command queue
//
bool ObjectController::_processCommandQueue()
{
    mHandlerCompleted = false;
    // init timers
    uint64	startTime		= Anh_Utils::Clock::getSingleton()->getLocalTime();
    uint64	currentTime		= startTime;
    uint64	processTime		= 0;

    // uint64 currentTime = Anh_Utils::Clock::getSingleton()->getLocalTime();

    PlayerObject* player  = dynamic_cast<PlayerObject*>(mObject);
    if (!player)
    {
        assert(false && "ObjectController::_processCommandQueue mObject is not a PlayerObject");
        return false;
    }

    // What holds the whole queue up (a delay, a dizzy fall), its attacks and
    // specials (a knockdown), and those that can't be done lying down until the
    // player is up. They wait: nothing is refused for it.
    bool delayed = false, recovering = false, lying = false;
    auto lookWhatHolds = [&] () {
        delayed = gCombatManager->isDelayed(player->getId(), currentTime);
        recovering = gCombatManager->isRecovering(player->getId(), currentTime);
        lying = player->states.checkPosture(CreaturePosture_KnockedDown);
        if (delayed || recovering || lying)
        {
            mHeldAt = currentTime;
        }
    };
    lookWhatHolds();

    // If queue empty and we are in combat, insert player initiated auto-attack when the previous command has run out it's cooldown.
    if (mCommandQueue.empty() &&  player->autoAttackEnabled() && (mNextCommandExecution <= currentTime) && !delayed && !recovering && !lying)
    {
        // Auto attack current target.
        uint64 autoTargetId = player->getCombatTargetId();
        if (autoTargetId != 0)
        {
            this->enqueueAutoAttack(autoTargetId);
        }
        else
        {
            player->disableAutoAttack();
        }
    }

    // For debug
    int16 loopCounter = 0;

    // loop until empty or our time is up
    while (!mCommandQueue.empty() && (processTime < mCommandQueueProcessTimeLimit))
    {
        mInUseCommandQueue = true;

        if (++loopCounter > 1)
        {
        }

        // The next command to run: the front one, unless it is a combat
        // command still cooling down; then the first non-combat command
        // behind it. Non-combat commands (look-ats, attribute requests...)
        // waited behind combat cooldowns before, and in a long fight the
        // queue overflowed ("Too many commands queued", KNOWN_ISSUES #5h).
        // What waits for the combat cooldown (and starts one): the combat queue's
        // normal-priority commands (see isNormalPriority). Auto-attack (sequence
        // 0) is normal. Peace ends the fight at once whatever its priority.
        auto isCombat = [] (ObjControllerCommandMessage* msg) {
            if (!msg->getCmdProperties() || !msg->getCmdProperties()->mAddToCombatQueue || msg->getOpcode() == opOCpeace)
            {
                return false;
            }
            return msg->getSequence() == 0 || isNormalPriority(msg->getCmdProperties(), msg->getSequence());
        };
        lookWhatHolds();
        auto waits = [&] (ObjControllerCommandMessage* msg) {
            if (isCombat(msg) && (mNextCommandExecution > currentTime || recovering))
            {
                return true;
            }
            const ObjectControllerCmdProperties* properties = msg->getCmdProperties();
            if (!properties || !properties->mAddToCombatQueue || msg->getOpcode() == opOCpeace)
            {
                return false;
            }
            return delayed || waitsUntilUp(properties);
        };
        CommandQueue::iterator cmdIt = std::find_if(mCommandQueue.begin(), mCommandQueue.end(),
                                                    [&waits] (ObjControllerCommandMessage* msg) { return !waits(msg); });

        if (cmdIt != mCommandQueue.end())
        {
            ObjControllerCommandMessage* cmdMsg = *cmdIt;

            if (isCombat(cmdMsg))
            {
                // Compensate combat command for any lag, i.e. command arriving late.
                // Not for the time something held the queue up.
                mUnderrunTime += (currentTime - std::max(mNextCommandExecution, std::min(mHeldAt, currentTime)));
            }

            // get the commands data
            Message*	message		= cmdMsg->getData();	// Be aware, internally created messages are NULL (auto-attack)
            uint32		command		= cmdMsg->getOpcode();
            uint64		targetId	= cmdMsg->getTargetId();
            uint32		reply1		= 0;
            uint32		reply2		= 0;
            // what the acknowledgement tells the client the command takes: its own
            // time, a combat command's cooldown when it ran, nothing when it failed
            // (the client's combat queue shows a running command that long)
            float		waitSeconds	= static_cast<float>(cmdMsg->getExecutionTime()) / 1000;

            ObjectControllerCmdProperties*	cmdProperties = cmdMsg->getCmdProperties();

            // validate if we are still able to execute
            if (cmdProperties && _validateProcessCommand(reply1,reply2,targetId,command,cmdProperties))
            {

                // Do not mess with cooldowns for non combat commands, those timer values are for preventing spam of the same message,
                // and spam preventing is not implemented yet.
                uint64 timeToNextCommand = 0;
                // An attack's cooldown comes from the combat rules (the
                // weapon's speed); other combat commands use their own.
                uint64 attackDelay = 0;
                bool outOfRangeRetry = false;

                // keep a pointer to the start
                uint16	paramsIndex = 0;
                if (message)
                {
                    paramsIndex = message->getIndex();
                }

                bool cmdExecutedOk = true;

                // Handlers parse client-supplied text (e.g. with lexical_cast);
                // malformed input must fail the command, not crash the zone.
                try
                {

                // call the proper handler
                switch(cmdProperties->mCmdGroup)
                {
                case ObjControllerCmdGroup_Common:
                {
                    // Check the new style of handlers first.
                    CommandMap::const_iterator it = gObjectControllerCommands->getCommandMap().find(command);

                    // Find the target object (if one is given) and pass it in.
                    Object* target = NULL;

                    if (targetId) {
                        target = gWorldManager->getObjectById(targetId);
                    }

                    // If a new style handler is found process it.
                    if (message && it != gObjectControllerCommands->getCommandMap().end()) {
                        // Create a pre-command processing event.
                        auto pre_event = std::make_shared<PreCommandEvent>(mObject->getId());
                        pre_event->target_id(targetId);
                        pre_event->command_crc(cmdProperties->mCmdCrc);

                        // Trigger a pre-command processing event and get the result. This allows
                        // any listeners to veto the processing of the command (such as validators).
                        // Only process the command if it passed validation.
                        if (gEventDispatcher.Deliver(pre_event).get()) {
                            ((*it).second)(mObject, target, message, cmdProperties);

                            auto post_event = std::make_shared<PostCommandEvent>(mObject->getId());
                            // Waited for, like the pre-command event: its
                            // listeners must not run alongside the main loop.
                            gEventDispatcher.Deliver(post_event).wait();
                        }
                    } else {
                        // Otherwise, process the old style handler.
                        OriginalCommandMap::iterator it = gObjControllerCmdMap.find(command);

                        if (message && it != gObjControllerCmdMap.end()) {
                            mCommandDelay = 0;
                            ((*it).second)(this, targetId, message, cmdProperties);
                            attackDelay = mCommandDelay;
                            //(this->*((*it).second))(targetId,message,cmdProperties);
                        } else {
                            DLOG(WARNING) << "ObjectController::processCommandQueue: ObjControllerCmdGroup_Common Unhandled Cmd 0"<<command<<" for "<<mObject->getId();
                            //gLogger->hexDump(message->getData(),message->getSize());
                        }
                    }
                }
                break;
                // Area attacks (command group 2: Point Blank Area, the spin
                // attacks, the cones...) are attacks too; their area or cone
                // comes from command_table.area_shape (CombatManager). They
                // fell to the default case and were dropped without a word.
                case ObjControllerCmdGroup_Area_Attack:
                case ObjControllerCmdGroup_Attack:
                {
                    // CreatureObject* creature = NULL;
                    if (targetId != 0)
                    {
                        uint32 failStatus = 0;
                        uint32 failDetail = 0;
                        cmdExecutedOk = gCombatManager->handleAttack(player, targetId, cmdProperties, &attackDelay, &failStatus, &failDetail);
                        if (cmdExecutedOk && message && command != opOCattack)
                        {
                            gScriptEngine->raiseEvent(ScriptEvent("special_used", player->getId(), targetId).set("special", std::string(cmdProperties->mCommandStr.getAnsi())));
                        }
                        if (cmdExecutedOk)
                        {
                            // An attack that happened starts (or keeps) the fight: the
                            // combat state, auto-attack. One refused (no valid target,
                            // out of range) leaves the player as it was. One that ended
                            // the fight (the last opponent fell) doesn't start it again.
                            if (!player->getDefenders()->empty())
                            {
                                gStateManager.setCurrentActionState(player, CreatureState_Combat);
                                player->enableAutoAttack();
                            }
                        }
                        if (!cmdExecutedOk && (failStatus == 4 || failStatus == CombatManager::kRefused))
                        {
                            // Out of range, or not possible just now: the swing is
                            // skipped, the fight goes on. Auto-attack keeps its target
                            // and tries again once the player has closed in; a queued
                            // special just fails.
                            if (failStatus == 4)
                            {
                                reply1 = failStatus;
                                reply2 = failDetail;
                            }
                            if (!message)
                            {
                                outOfRangeRetry = true;
                            }
                        }
                        else if (!cmdExecutedOk)
                        {
                            reply1 = failStatus;
                            reply2 = failDetail;
                            // We have lost our target. A special that failed on
                            // another leaves the fight as it is.
                            if (!message || targetId == player->getCombatTargetId())
                            {
                                player->setCombatTargetId(0);
                                player->disableAutoAttack();
                            }
                            // One that left the world doesn't keep us in combat.
                            if (!gWorldManager->getObjectById(targetId))
                            {
                                player->stopFighting(targetId);
                            }
                        }
                        else if (command != opOCvolleyfireattack)     // after a volley everybody goes on with his own
                        {
                            // All is well in la-la-land
                            // Keep track of the target we are attacking, it's not always your "look-at" target.
                            if (targetId != player->getCombatTargetId() && (targetId != 0))
                            {
                                // We have a new target
                                // new target still valid?
                                if (player->setAsActiveDefenderAndUpdateList(targetId))
                                {
                                    player->setCombatTargetId(targetId);
                                }
                                else
                                {
                                    player->disableAutoAttack();
                                    player->setCombatTargetId(0);
                                }
                            }
                            else
                            {
                                player->setCombatTargetId(targetId);
                            }
                        }
                    }
                    else
                    {
                        // nothing to attack (CEC_TargetType); a running fight goes on
                        cmdExecutedOk = false;
                        reply1 = 3;
                    }
                }
                break;

                default:
                {
					LOG(WARNING) << "ObjectController::processCommandQueue: command group " << static_cast<uint32>(cmdProperties->mCmdGroup)
					             << " not handled, command 0x" << std::hex << command << std::dec << " from " << mObject->getId();
                }
                break;
                }

                }
                catch(const std::exception& e)
                {
                    LOG(WARNING) << "ObjectController::processCommandQueue: command 0x" << std::hex << command << std::dec
                                 << " from " << mObject->getId() << " failed: " << e.what();
                    cmdExecutedOk = false;
                }

                // Do not mess with cooldowns for non combat commands...
                if (isCombat(cmdMsg))
                {
                    // Set up the cooldown time.
                    uint64 cooldown = attackDelay ? attackDelay : cmdProperties->mDefaultTime;
                    if (mUnderrunTime < cooldown)
                    {
                        timeToNextCommand = (cooldown - mUnderrunTime);
                        mUnderrunTime = 0;
                    }
                    else
                    {
                        // Compensate as much as we can.
                        timeToNextCommand = cooldown / 2;
                        mUnderrunTime -= timeToNextCommand;
                    }

                    if (cmdExecutedOk)
                    {
                        mNextCommandExecution = currentTime + timeToNextCommand;
                        waitSeconds = static_cast<float>(cooldown) / 1000;
                    }
                    else
                    {
                        // we will not spam the command queue if auto-attack is set to an invalid target.
                        // An auto-attack out of range looks again in a second.
                        mNextCommandExecution = currentTime + (outOfRangeRetry ? kOutOfRangeRetryMs : 0);
                        waitSeconds = 0;
                    }
                }

                // tell the scripts, if one is attached
                if (message && cmdProperties->mScriptHook.getLength())	// Auto-attack commands have no message body.
                {
                    BString params;
                    message->setIndex(paramsIndex);
                    message->getStringUnicode16(params);
                    params.convert(BSTRType_ANSI);
                    gScriptEngine->raiseEvent(ScriptEvent("command_used", mObject->getId())
                        .set("command", std::string(cmdProperties->mCommandStr.getAnsi()))
                        .set("parameters", std::string(params.getAnsi())));
                }
            }

            //its processed, so ack and delete it
            if (message && cmdMsg->getSequence())
            {
                if (reply1 != 0) waitSeconds = 0;
                gMessageLib->sendCommandQueueRemove(cmdMsg->getSequence(),waitSeconds,reply1,reply2,player);
            }

            // Be aware, internally created messages are NULL (auto-attack)
            if (message)
            {
                message->setPendingDelete(true);
            }
            // Remove the command from queue.
            mCommandQueue.erase(cmdIt);

            // cmdMsg->~ObjControllerCommandMessage();
            mCmdMsgPool.free(cmdMsg);
        }
        else
        {
            // Only combat commands waiting for their cooldown: handle them next cycle.
            break;
        }

        // update timers
        currentTime = Anh_Utils::Clock::getSingleton()->getLocalTime();
        processTime = currentTime - startTime;
    }

    // if we didn't manage to process all or theres an event still waiting, don't remove us from the scheduler
    // We need to keep the queue as long as we are in combat.

    mInUseCommandQueue = false;

    if (mRemoveCommandQueue)
    {
        this->clearQueues();
    }
    else if (mClearCombatQueue)
    {
        this->clearCombatQueue();
    }
    return ((!mCommandQueue.empty() ||  player->autoAttackEnabled())? true : false);
}

//=============================================================================
//
// process event queue
//

bool ObjectController::_processEventQueue()
{
    // init timers
    uint64	startTime		= Anh_Utils::Clock::getSingleton()->getLocalTime();
    uint64	currentTime		= startTime;
    uint64	processTime		= 0;

    // loop until empty or our time is up
    while(mEventQueue.size() && processTime < mEventQueueProcessTimeLimit)
    {
        // see if we got something to execute yet
        ObjControllerEvent* event = mEventQueue.top();

        if(event && event->getExecutionTime() <= currentTime)
        {
            mEventQueue.pop();

            mObject->handleEvent(event->getEvent());

            //its processed, delete it
            event->~ObjControllerEvent();
            mEventPool.free(event);
        }
        // break out, if we dont get to execute something this frame
        else if((event->getExecutionTime() - currentTime) > (mEventQueueProcessTimeLimit - processTime))
            break;

        // update timers
        currentTime = Anh_Utils::Clock::getSingleton()->getLocalTime();
        processTime = currentTime - startTime;
    }

    // if we didn't manage to process all, don't remove us from the scheduler
    return(mEventQueue.size() ? true : false);
}

//=============================================================================
//
// enqueue message
//
// Add the command in the queue. No fancy stuff like predicting execution time etc... just add the fracking command.
//
void ObjectController::enqueueCommandMessage(Message* message)
{
	// this is required with how we are grabbing the packets
	// basically think of this as just grabbing the first uint32
	// value and throwing it away to get to the get stuff...
	message->getUint32();
    uint32	sequence		= message->getUint32();
    uint32	opcode			= message->getUint32();
    uint64	targetId		= message->getUint64();
    uint32	reply1			= 0;
    uint32	reply2			= 0;

    // the brawlers' on the ground, pilots' words in space
    if (opcode == opOCtaunt && gSpaceManager->inSpace())
    {
        opcode = opOCSpaceTaunt;
    }

    ObjectControllerCmdProperties* cmdProperties = NULL;

    if (_validateEnqueueCommand(reply1,reply2,targetId,opcode,cmdProperties))
    {
        // schedule it for immidiate execution initially
        // uint64 execTime	= Anh_Utils::Clock::getSingleton()->getLocalTime();

        // make a copy of the message, since we may need to keep it for a while
        gMessageFactory->StartMessage();
        gMessageFactory->addData(message->getData(),message->getSize());

        Message* newMessage = gMessageFactory->EndMessage();
        newMessage->setIndex(message->getIndex());

        // create the queued message, need setters since boost pool constructor templates take 3 params max

        // The cmdProperties->mDefaultTime is NOT a delay for NEXT command, it's the cooldown for THIS command.
        ObjControllerCommandMessage* cmdMsg = new(mCmdMsgPool.malloc()) ObjControllerCommandMessage(opcode,cmdProperties->mDefaultTime,targetId);
        cmdMsg->setSequence(sequence);
        cmdMsg->setData(newMessage);
        cmdMsg->setCmdProperties(cmdProperties);

        // Do we have any commands in the queue?
        if (mCommandQueue.empty())
        {
            // No, this will now become the very top command in the queue.

            // Are there any cooldown left from previous command?
            uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
            if (mNextCommandExecution <= now)
            {
                uint64 underrun = now - mNextCommandExecution;

                if (underrun <= mUnderrunTime)
                {
                    mUnderrunTime -= underrun;
                }
                else
                {
                    mUnderrunTime = 0;
                }

                // This command are to be handled as fast as possible.
                mNextCommandExecution = now;
            }
        }
        // A full queue (more than 15 commands waiting) refuses a normal-priority command
        // (one the client numbered with the normal bit): the client is told it's gone, so
        // its combat queue window drops the row. Nothing already waiting is replaced.
        if (isNormalPriority(cmdProperties, sequence))
        {
            uint32 waiting = 0;
            for (CommandQueue::iterator it = mCommandQueue.begin(); it != mCommandQueue.end(); ++it)
            {
                if ((*it)->getSequence())
                {
                    ++waiting;
                }
            }
            if (waiting >= kMaxQueuedCommands)
            {
                if (PlayerObject* player = dynamic_cast<PlayerObject*>(mObject))
                {
                    gMessageLib->sendCommandQueueRemove(sequence, 0.0f, 0, 0, player);
                }
                newMessage->setPendingDelete(true);
                cmdMsg->~ObjControllerCommandMessage();
                mCmdMsgPool.free(cmdMsg);
                return;
            }
        }

        // add it
        if ((sequence && cmdProperties->mAddToCombatQueue) || (mCommandQueue.empty()))
        {
            mCommandQueue.push_back(cmdMsg);
        }
        else
        {
            // We may have prio command already scheduled at top, and we should not reverse the order of them.
            // Plus, loop-backed admin messsages would be picked and destroyed in the wrong order.

            // Note .insert(..) may invalidate all iterators if not inserted at top or back.
            CommandQueue::iterator cmdIt = mCommandQueue.begin();
            bool inserted = false;
            while(cmdIt != mCommandQueue.end())
            {
                if ((*cmdIt)->getSequence() && (*cmdIt)->getCmdProperties()->mAddToCombatQueue)
                {
                    mCommandQueue.insert(cmdIt, cmdMsg);
                    inserted = true;
                    break;
                }
                else
                {
                    cmdIt++;
                }
            }
            if (!inserted)
            {
                mCommandQueue.push_back(cmdMsg);
            }
        }

        // add us to the scheduler, if we aren't queued already
        if(!mTaskId)
        {
            mTaskId = gWorldManager->addObjControllerToProcess(this);
        }
    }
    // not qualified for this command, so remove it
    // Internally generated commands, like auto-attack and admin commands does not have a sequence number, and should not be acked with the client.
    else
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
        if (sequence && player)
        {
            gMessageLib->sendCommandQueueRemove(sequence,0.0f,reply1,reply2,player);
        }
    }
}

//=============================================================================
//
// enqueue an internal created message (autoattack)
//
//

void ObjectController::enqueueAutoAttack(uint64 targetId)
{
    if (mCommandQueue.empty())
    {
        uint32 sequence = 0;
        uint32 opcode = opOCattack;

        CreatureObject* creature = dynamic_cast<CreatureObject*>(mObject);
        if (!creature)
        {
            assert(false && "ObjectController::enqueueAutoAttack mObject is not a CreatureObject");
        }
        // Nobody attacks lying on the ground; auto-attack stays on until it can.
        else if (creature->states.checkPosture(CreaturePosture_KnockedDown))
        {
            return;
        }

        uint32	reply1 = 0;
        uint32	reply2 = 0;

        ObjectControllerCmdProperties* cmdProperties = NULL;


        if (_validateEnqueueCommand(reply1,reply2,targetId,opcode,cmdProperties))
        {
            ObjControllerCommandMessage* cmdMsg = new(mCmdMsgPool.malloc()) ObjControllerCommandMessage(opcode, cmdProperties->mDefaultTime, targetId);
            cmdMsg->setSequence(sequence);
            cmdMsg->setData(NULL);
            cmdMsg->setCmdProperties(cmdProperties);

            // Are there any cooldown left from previous command?
            uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
            if (mNextCommandExecution <= now)
            {
                uint64 underrun = now - mNextCommandExecution;

                if (underrun <= mUnderrunTime)
                {
                    mUnderrunTime -= underrun;
                }
                else
                {
                    mUnderrunTime = 0;
                }

                // This command are to be handled as fast as possible.
                mNextCommandExecution = now;
            }

            // add it
            mCommandQueue.push_front(cmdMsg);

            // add us to the scheduler, if we aren't queued already
            if(!mTaskId)
            {
                mTaskId = gWorldManager->addObjControllerToProcess(this);
            }
        }
        // not qualified for this command
        else
        {
            PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
            if (player)
            {
                player->disableAutoAttack();
                DLOG(INFO) << "ObjectController::enqueueAutoAttack() Error adding command.";
            }
        }
    }

}


//=============================================================================

void ObjectController::enqueueOwnCommand(uint32 opcode, uint64 targetId, const std::string& parameters)
{
    if (std::any_of(mCommandQueue.begin(), mCommandQueue.end(),
        [opcode] (ObjControllerCommandMessage* waiting) { return waiting->getOpcode() == opcode; }))
    {
        return;
    }
    BString text(parameters.c_str());
    text.convert(BSTRType_Unicode16);

    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(0);		// tick count
    gMessageFactory->addUint32(0);		// no sequence: it isn't acknowledged
    gMessageFactory->addUint32(opcode);
    gMessageFactory->addUint64(targetId);
    gMessageFactory->addString(text);
    Message* message = gMessageFactory->EndMessage();
    enqueueCommandMessage(message);		// makes a copy
    message->setPendingDelete(true);
}

//=============================================================================
//
// add an event
//

void ObjectController::addEvent(Anh_Utils::Event* event,uint64 timeDelta)
{
    ObjControllerEvent* ocEvent = new(mEventPool.malloc()) ObjControllerEvent(Anh_Utils::Clock::getSingleton()->getLocalTime() + timeDelta,event);

    // add it
    mEventQueue.push(ocEvent);

    // add us to the scheduler, if we aren't queued already
    if(!mTaskId)
    {
        mTaskId = gWorldManager->addObjControllerToProcess(this);
    }
}

//=============================================================================
//
// remove command message
//

void ObjectController::removeCommandMessage(Message* message)
{
    // skip tickcount
    // please note that sometimes messages did not seem to be deleted
    // this *might* have been due to the command having had no sequence ???
    message->getUint32();
    message->setPendingDelete(true);

    // pass sequence
    removeMsgFromCommandQueueBySequence(message->getUint32());
}

//=============================================================================
//
// remove a cmd queue message by its sequence given
//
// Note by Eru:
// if a command already have been executed, you can not remove the cooldown for that command. And you should not expect to find the already executed command still in the queue.
// if a command has not ben exected yet (waiting in queue), there is no delay set for THAT command, thus no cooldown time to remove.
// Just remove the command!


void ObjectController::removeMsgFromCommandQueueBySequence(uint32 sequence)
{
    // sanity check
    if (!sequence)
    {
        DLOG(INFO) << "ObjectController::removeMsgFromCommandQueueBySequence No sequence!!!!";
        return;
    }

    CommandQueue::iterator cmdIt = mCommandQueue.begin();

    while(cmdIt != mCommandQueue.end())
    {
        if((*cmdIt)->getSequence() == sequence)
        {
            ObjControllerCommandMessage* msg = (*cmdIt);

            // delete it
            msg->~ObjControllerCommandMessage();
            mCmdMsgPool.free(msg);

            mCommandQueue.erase(cmdIt);
            break;
        }
        ++cmdIt;
    }
}

//=============================================================================
//
// checks if a command is allowed to be executed
// sets the according error replies
//

bool ObjectController::_validateEnqueueCommand(uint32 &reply1,uint32 &reply2,uint64 targetId,uint32 opcode,ObjectControllerCmdProperties*& cmdProperties)
{
    EnqueueValidators::iterator it = mEnqueueValidators.begin();

    while(it != mEnqueueValidators.end())
    {
        PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
        if(this->getCommandQueue()->size() >= COMMAND_QUEUE_MAX_SIZE)
        {
            // What filled the queue (KNOWN_ISSUES #5h): how many are combat
            // commands, the front one, and how long until it may run.
            uint32 combatCommands = 0;
            for (ObjControllerCommandMessage* queued : mCommandQueue)
            {
                if (queued->getCmdProperties() && queued->getCmdProperties()->mAddToCombatQueue)
                {
                    ++combatCommands;
                }
            }
            uint64 now = Anh_Utils::Clock::getSingleton()->getLocalTime();
            ObjControllerCommandMessage* front = mCommandQueue.front();
            LOG(WARNING) << "Command queue full for " << mObject->getId() << ": " << mCommandQueue.size()
                         << " queued, " << combatCommands << " combat; front 0x" << std::hex << front->getOpcode() << std::dec
                         << " (sequence " << front->getSequence() << "), next combat command in "
                         << ((mNextCommandExecution > now) ? (mNextCommandExecution - now) : 0) << " ms"
                         << (mTaskId ? "" : ", queue NOT scheduled") << "; dropping 0x" << std::hex << opcode << std::dec;
            gMessageLib->SendSystemMessage(::common::OutOfBand("client", "too_many_commands_queued_generic"),player);
            return(false);
        }
        if(!((*it)->validate(reply1,reply2,targetId,opcode,cmdProperties)))
        {
            LOG(INFO) << "Command 0x" << std::hex << opcode << std::dec << " from " << mObject->getId()
                      << " on " << targetId << " refused when queued (validator " << (it - mEnqueueValidators.begin())
                      << ", replies " << reply1 << "/" << reply2 << ")";
            if(opcode == opOCRequestCraftingSession)
            {
                gMessageLib->sendCraftAcknowledge(opCraftCancelResponse,0,0,player);
            }
            // we still failed the check but we're not sending anything back
            // send this generic message
            if((reply1 == 0 && reply2 == 0))
                gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), player);
            return(false);
        }

        ++it;
    }

    return(true);
}

//=============================================================================
//
// checks if a command is allowed to be executed
// sets the according error replies
//

bool ObjectController::_validateProcessCommand(uint32 &reply1,uint32 &reply2,uint64 targetId,uint32 opcode,ObjectControllerCmdProperties*& cmdProperties)
{
    // Something both sides of a trade have agreed on and that is being handed
    // over: it can't be used, moved, split or destroyed any more.
    PlayerObject* trader = dynamic_cast<PlayerObject*>(mObject);
    if(targetId && trader && trader->getTrade()->isHeld(gWorldManager->getObjectById(targetId)))
    {
        LOG(INFO) << "Command 0x" << std::hex << opcode << std::dec << " from " << mObject->getId()
                  << " on " << targetId << " refused: it is being traded";
        gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), trader);
        return(false);
    }

    ProcessValidators::iterator it = mProcessValidators.begin();

    while(it != mProcessValidators.end())
    {
        if(!((*it)->validate(reply1,reply2,targetId,opcode,cmdProperties)))
        {
            LOG(INFO) << "Command 0x" << std::hex << opcode << std::dec << " from " << mObject->getId()
                      << " on " << targetId << " refused when run (validator " << (it - mProcessValidators.begin())
                      << ", replies " << reply1 << "/" << reply2 << ")";
            PlayerObject* player = dynamic_cast<PlayerObject*>(mObject);
            if(opcode == opOCRequestCraftingSession)
            {
                gMessageLib->sendCraftAcknowledge(opCraftCancelResponse,0,0,player);
            }
            // we still failed the check but we're not sending anything back
            // send this generic message
            // (the HAM check tells the player itself)
            if(! (reply1 && reply2) && !dynamic_cast<PVHam*>(*it))
                gMessageLib->SendSystemMessage(::common::OutOfBand("error_message", "wrong_state"), player);
            return(false);
        }

        ++it;
    }

    return(true);
}

//=============================================================================
//
// setup enqueue cmd validators
// make sure to keep the order sane
// http://wiki.swganh.org/index.php/CommandQueueRemove_(00000117)

void ObjectController::initEnqueueValidators()
{
    //mEnqueueValidators.push_back(new EVQueueSize(this));
    mEnqueueValidators.push_back(new EVCmdProperty(this));

    switch(mObject->getType())
    {
    case ObjType_Player:
    {
        //mEnqueueValidators.push_back(new EVSurveySample(this));
    }
    case ObjType_NPC:
    case ObjType_Creature:
    {
        mEnqueueValidators.push_back(new EVPosture(this));
        mEnqueueValidators.push_back(new EVAbility(this));
        mEnqueueValidators.push_back(new EVState(this));
        mEnqueueValidators.push_back(new EVWeapon(this));
        //mEnqueueValidators.push_back(new EVTarget(this));
    }
    break;

    default:
        break;
    }
}

//=============================================================================
//
// setup process cmd validators
// make sure to keep the order sane
//

void ObjectController::initProcessValidators()
{
    switch(mObject->getType())
    {
    case ObjType_Player:
    case ObjType_NPC:
    case ObjType_Creature:
    {
        mProcessValidators.push_back(new PVPosture(this));
        mProcessValidators.push_back(new PVHam(this));
        mProcessValidators.push_back(new PVState(this));
    }
    break;

    default:
        break;
    }
}

//=============================================================================

bool ObjectController::waitsUntilUp(const ObjectControllerCmdProperties* cmdProperties) const
{
    const PlayerObject* player = dynamic_cast<const PlayerObject*>(mObject);
    return player && player->states.checkPosture(CreaturePosture_KnockedDown)
        && cmdProperties->mAddToCombatQueue && cmdProperties->mCmdCrc != opOCpeace
        && !(cmdProperties->mPostureMask & (1ull << CreaturePosture_KnockedDown));
}

uint32	ObjectController::getLowestCommonBit(uint64 playerMask, uint64 cmdPropertiesMask)
{
    const uint64 common = playerMask & cmdPropertiesMask;
    for (uint32 i = 0; i < 64; ++i) {
        if ((common >> i) & 1) {
            return i;
        }
    }
    return 0;
}
//=============================================================================
uint32 ObjectController::getLocoValidator(uint64 locomotion)
{
    // this is needed because of how SOE does their locomotion validation message
    uint32 locoValidator = 0;
    switch(locomotion)
    {
        case CreatureLocomotion_Standing: locoValidator = kLocoValidStanding; break;
        case CreatureLocomotion_Sneaking: locoValidator = kLocoValidSneaking; break;
        case CreatureLocomotion_Walking: locoValidator = kLocoValidWalking; break;
        case CreatureLocomotion_Running: locoValidator = kLocoValidRunning; break;
        case CreatureLocomotion_Kneeling: locoValidator = kLocoValidKneeling; break;
        case CreatureLocomotion_CrouchSneaking: locoValidator = kLocoValidCrouchWalking; break;
        case CreatureLocomotion_CrouchWalking: locoValidator = kLocoValidProne; break;
        case CreatureLocomotion_Prone: locoValidator = kLocoValidProne; break;
        case CreatureLocomotion_Crawling: locoValidator = kLocoValidCrawling; break;
        case CreatureLocomotion_ClimbingStationary: locoValidator = kLocoValidClimbingStationary; break;
        case CreatureLocomotion_Climbing: locoValidator = kLocoValidClimbing; break;
        case CreatureLocomotion_Hovering: locoValidator = kLocoValidHovering; break;
        case CreatureLocomotion_Flying: locoValidator = kLocoValidFlying; break;
        case CreatureLocomotion_LyingDown: locoValidator = kLocoValidLyingDown; break;
        case CreatureLocomotion_Sitting: locoValidator = kLocoValidSitting; break;
        case CreatureLocomotion_SkillAnimating: locoValidator = kLocoValidSkillAnimating; break;
        case CreatureLocomotion_DrivingVehicle: locoValidator = kLocoValidDrivingVehicle; break;
        case CreatureLocomotion_RidingCreature: locoValidator = kLocoValidRidingCreature; break;
        case CreatureLocomotion_KnockedDown: locoValidator = kLocoValidKnockedDown; break;
        case CreatureLocomotion_Incapacitated: locoValidator = kLocoValidIncapacitated; break;
        case CreatureLocomotion_Dead: locoValidator = kLocoValidDead; break;
        case CreatureLocomotion_Blocking: locoValidator = kLocoValidBlocking; break;
    }

    return locoValidator;
}

//======================================================================

uint32 ObjectController::getPostureValidator(uint64 posture)
{
	uint32 postureValidator = 0;
	switch(posture)
	{
		case CreaturePosture_Sitting: postureValidator = kLocoValidSitting; break;
		case CreaturePosture_Prone: postureValidator = kLocoValidProne; break;
		case CreaturePosture_Crouched: postureValidator = kLocoValidKneeling; break;
		case CreaturePosture_Upright: postureValidator = kLocoValidStanding; break;
		case CreaturePosture_KnockedDown: postureValidator = kLocoValidKnockedDown; break;
		case CreaturePosture_Incapacitated: postureValidator = kLocoValidIncapacitated; break;
		case CreaturePosture_Dead: postureValidator = kLocoValidDead; break;
		case CreaturePosture_LyingDown: postureValidator = kLocoValidLyingDown; break;
		case CreaturePosture_SkillAnimating: postureValidator = kLocoValidSkillAnimating; break;
		case CreaturePosture_DrivingVehicle: postureValidator = kLocoValidDrivingVehicle; break;
		case CreaturePosture_RidingCreature: postureValidator = kLocoValidRidingCreature; break;
	}
	return postureValidator;
}
