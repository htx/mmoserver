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

#include "ObjectController.h"
#include "ObjectControllerOpcodes.h"
#include "ObjectControllerCommandMap.h"
#include "PlayerObject.h"
#include "MessageLib/MessageLib.h"

#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"
#include "DatabaseManager/DataBinding.h"

//#include "NetworkManager/Message.h"
//#include "NetworkManager/MessageFactory.h"

//=============================================================================
//
// database callback
//
void ObjectController::handleDatabaseJobComplete(void* ref,DatabaseResult* result)
{
    ObjControllerAsyncContainer* asyncContainer = reinterpret_cast<ObjControllerAsyncContainer*>(ref);

    // A prepared statement that failed (logged) has no result.
    if (!result)
    {
        mDBAsyncContainerPool.free(asyncContainer);
        return;
    }

    switch(asyncContainer->mQueryType)
    {
    case OCQuery_FindFriend:
    {
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint64,0,8);

        uint64	ret		= 0;
        uint64	count	= result->getRowCount();

        result->getNextRow(binding,&ret);

        mDatabase->destroyDataBinding(binding);
        if(count == 0)
            ret = 0;

        _handleFindFriendDBReply(ret,asyncContainer->mString);

    }
    break;

    case OCQuery_AddFriend:
    {
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32,0,4);

        uint32	ret		= 0;
        //uint64	count	= result->getRowCount();

        result->getNextRow(binding,&ret);

        mDatabase->destroyDataBinding(binding);

        _handleAddFriendDBReply(ret,asyncContainer->mString);
    }
    break;

    case OCQuery_RemoveFriend:
    {
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32,0,4);

        uint32	ret		= 0;
        //uint64	count	= result->getRowCount();

        result->getNextRow(binding,&ret);

        mDatabase->destroyDataBinding(binding);

        _handleRemoveFriendDBReply(ret,asyncContainer->mString);
    }
    break;

    case OCQuery_AddIgnore:
    {
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32,0,4);

        uint32	ret		= 0;
        //uint64	count	= result->getRowCount();

        result->getNextRow(binding,&ret);

        mDatabase->destroyDataBinding(binding);

        _handleAddIgnoreDBReply(ret,asyncContainer->mString);
    }
    break;

    case OCQuery_RemoveIgnore:
    {
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32,0,4);

        uint32	ret		= 0;
        //uint64	count	= result->getRowCount();

        result->getNextRow(binding,&ret);

        mDatabase->destroyDataBinding(binding);

        _handleRemoveIgnoreDBReply(ret,asyncContainer->mString);
    }
    break;

    default:
    {
    }
    break;
    }

    mDBAsyncContainerPool.free(asyncContainer);
}



//=============================================================================





