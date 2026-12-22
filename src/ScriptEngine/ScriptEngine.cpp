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

#include "ScriptEngine.h"

#include "Utils/clock.h"

ScriptEngine* ScriptEngine::mSingleton = nullptr;

ScriptEngine* ScriptEngine::Init()
{
    if(!mSingleton)
    {
        mSingleton = new ScriptEngine();
    }
    return mSingleton;
}

void ScriptEngine::raiseEvent(const ScriptEvent& event)
{
    std::lock_guard<std::mutex> lock(mEventMutex);
    mPendingEvents.push_back(event);
}

void ScriptEngine::process()
{
    std::vector<ScriptEvent> events;
    {
        std::lock_guard<std::mutex> lock(mEventMutex);
        events.swap(mPendingEvents);
    }
    // Events raised while these are delivered wait for the next pass.
    for(const ScriptEvent& event : events)
    {
        mDotNet.event(event);
    }
    mDotNet.tick(Anh_Utils::Clock::getSingleton()->getLocalTime());
}

void ScriptEngine::shutdown()
{
    mDotNet.stop();
}
