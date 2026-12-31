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

#include "Feuds.h"

#include <ctime>
#include <vector>

#include "PlayerObject.h"
#include "WorldManager.h"

#include "MessageLib/MessageLib.h"

Feuds* Feuds::Instance()
{
    static Feuds feuds;
    return &feuds;
}

void Feuds::show(uint64 one, uint64 other)
{
    PlayerObject* a = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(one));
    PlayerObject* b = dynamic_cast<PlayerObject*>(gWorldManager->getObjectById(other));
    if (!a || !b)
    {
        return;
    }
    if (b->isConnected() && a->getRegisteredWatchers()->count(b))
    {
        gMessageLib->sendUpdatePvpStatus(a, b);
    }
    if (a->isConnected() && b->getRegisteredWatchers()->count(a))
    {
        gMessageLib->sendUpdatePvpStatus(b, a);
    }
}

void Feuds::allow(uint64 attacker, uint64 target, uint32 seconds)
{
    const bool had = may(attacker, target);
    mUntil[std::make_pair(attacker, target)] = static_cast<int64>(time(NULL)) + seconds;
    if (!had)
    {
        show(attacker, target);
    }
}

void Feuds::end(uint64 one, uint64 other)
{
    if (mUntil.erase(std::make_pair(one, other)) + mUntil.erase(std::make_pair(other, one)))
    {
        show(one, other);
    }
}

bool Feuds::may(uint64 attacker, uint64 target) const
{
    const auto until = mUntil.find(std::make_pair(attacker, target));
    return until != mUntil.end() && until->second > static_cast<int64>(time(NULL));
}

void Feuds::process()
{
    std::vector<std::pair<uint64, uint64> > over;
    for (const auto& feud : mUntil)
    {
        if (feud.second <= static_cast<int64>(time(NULL)))
        {
            over.push_back(feud.first);
        }
    }
    for (const auto& feud : over)
    {
        mUntil.erase(feud);
        show(feud.first, feud.second);
    }
}
