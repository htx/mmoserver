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

#ifndef ANH_SCRIPTENGINE_SCRIPTENGINE_H
#define ANH_SCRIPTENGINE_SCRIPTENGINE_H

#include "DotNetScripts.h"
#include "ScriptEvent.h"

#include <mutex>
#include <vector>

#define	 gScriptEngine	ScriptEngine::getSingletonPtr()

//======================================================================================================================
//
// The zone's scripts (C#, docs/SCRIPTING.md): what happens in the zone goes to
// them, and they go on, once in each pass of the main loop.

class ScriptEngine
{
public:

    static ScriptEngine*	getSingletonPtr() { return mSingleton; }
    static ScriptEngine*	Init();

    // Queue an event for the scripts; delivered by the next process().
    // Safe to call from anywhere in the zone, including from a script.
    void					raiseEvent(const ScriptEvent& event);
    void					process();
    void					shutdown();

    DotNetScripts&			dotNet() { return mDotNet; }

private:

    ScriptEngine() {}

    static ScriptEngine*		mSingleton;

    std::mutex					mEventMutex;
    std::vector<ScriptEvent>	mPendingEvents;
    DotNetScripts				mDotNet;
};

#endif
