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
#include "ClientManager.h"
#include "ConnectionClient.h"
#include "ConnectionDispatch.h"
#include "MessageRouter.h"

#include "NetworkManager/Service.h"




#include "Common/ServerOnlyMessages.h"
#include "Utils/clock.h"
#include "Utils/logger.h"

#include "DatabaseManager/DataBinding.h"
#include "DatabaseManager/Database.h"
#include "DatabaseManager/DatabaseResult.h"

#include "NetworkManager/Message.h"
#include "NetworkManager/MessageFactory.h"
#include "NetworkManager/MessageOpcodes.h"

namespace {

const uint32 opChatNotifySceneReady = 0x75C4DD84;	// what the zones send (ZoneOpcodes.h)

}

//======================================================================================================================

ClientManager::ClientManager(Service* service, Database* database, MessageRouter* router, ConnectionDispatch* dispatch, uint32_t cluster_id) :
    mClientService(service),
    mDatabase(database),
    mMessageRouter(router),
    mConnectionDispatch(dispatch),
	mClusterId(cluster_id),
    mTellChatTime(0)
{
    // Set our member variables
    mMessageRouter->setClientManager(this);

    // Put ourselves on the callback list for this service.
    mClientService->AddNetworkCallback(this);

    // Register our opcodes
    mConnectionDispatch->RegisterMessageCallback(opClientIdMsg, this);
    mConnectionDispatch->RegisterMessageCallback(opSelectCharacter, this);
    mConnectionDispatch->RegisterMessageCallback(opClusterZoneTransferCharacter, this);
}

//======================================================================================================================

ClientManager::~ClientManager(void)
{
    // Unregister our opcodes
    mConnectionDispatch->UnregisterMessageCallback(opClientIdMsg);
    mConnectionDispatch->UnregisterMessageCallback(opSelectCharacter);
    mConnectionDispatch->UnregisterMessageCallback(opClusterZoneTransferCharacter);
}

//======================================================================================================================

void ClientManager::Process(void)
{
    if(mTellChatTime && Anh_Utils::Clock::getSingleton()->getLocalTime() >= mTellChatTime)
    {
        _tellChatServer();
    }
}

//======================================================================================================================
//
// It knows nobody yet: those who play already are told to it. In a second: if we were the ones who stood still, many of
// them are just being disconnected.
//
void ClientManager::handleChatServerUp(void)
{
    boost::recursive_mutex::scoped_lock lk(mServiceMutex);
    for(PlayerClientMap::iterator it = mPlayerClientMap.begin(); it != mPlayerClientMap.end(); ++it)
    {
        (*it).second->setKnownToChat(false);
    }

    mToldChatServer.clear();
    mTellChatTime = Anh_Utils::Clock::getSingleton()->getLocalTime() + 1000;
}

//======================================================================================================================
//
// The same it hears when somebody connects and picks a character, and (5 seconds later, when it has got the
// character's name and friends from the database) when he has loaded the scene.
//
void ClientManager::_tellChatServer(void)
{
    boost::recursive_mutex::scoped_lock lk(mServiceMutex);

    std::map<uint32,uint64> told;
    told.swap(mToldChatServer);
    const bool ready = !told.empty();

    for(PlayerClientMap::iterator it = mPlayerClientMap.begin(); it != mPlayerClientMap.end(); ++it)
    {
        ConnectionClient* client = (*it).second;
        const uint64 characterId = client->getCharacterId();

        if(ready ? !characterId || told[(*it).first] != characterId : client->isKnownToChat())
        {
            continue;
        }

        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(ready ? opChatNotifySceneReady : opClusterClientConnect);
        if(!ready)
        {
            gMessageFactory->addUint64(characterId);
            gMessageFactory->addUint32(client->getServerId() - 8);  // server ids for zones are planetId + 8;
            mToldChatServer[(*it).first] = characterId;
            client->setKnownToChat(true);
        }
        Message* message = gMessageFactory->EndMessage();
        message->setAccountId((*it).first);
        message->setDestinationId(CR_Chat);
        message->setRouted(true);
        mMessageRouter->RouteMessage(message, client);
    }

    mTellChatTime = 0;
    if(!mToldChatServer.empty())
    {
        LOG(INFO) << "Told the ChatServer about " << mToldChatServer.size() << " players";
        mTellChatTime = Anh_Utils::Clock::getSingleton()->getLocalTime() + 5000;
    }
}

//======================================================================================================================

void ClientManager::SendMessageToClient(Message* message)
{

	// We're headed to the client, don't use the routing header.
    message->setRouted(false);

    // Find our client from the accountId.
    boost::recursive_mutex::scoped_lock lk(mServiceMutex);

    PlayerClientMap::iterator iter = mPlayerClientMap.find(message->getAccountId());
	
    // If we found the client, send the data.
    if (iter != mPlayerClientMap.end())
    {
        ConnectionClient* client = (*iter).second;
		
		//unlock here sendchannel is getting the mSessionMutex we dont want to spend time waiting to synchronize mutexes
		lk.unlock();

        client->SendChannelA(message, message->getPriority(), message->getFastpath());
    }
    else
    {
        //happens when the client logs out
        gMessageFactory->DestroyMessage(message);
    }
}

//======================================================================================================================
//
// handleserverdown
//

void ClientManager::handleServerDown(uint32 serverId)
{
    // disconnect all clients that were on this server, if its a zone
    if(serverId >= 8)
    {
        boost::recursive_mutex::scoped_lock lk(mServiceMutex);

        PlayerClientMap::iterator it = mPlayerClientMap.begin();

        while(it != mPlayerClientMap.end())
        {
            ConnectionClient* client = (*it).second;

            if(client->getServerId() == serverId)
            {
                client->Disconnect(0);
            }

            ++it;
        }
    }

}

//======================================================================================================================

NetworkClient* ClientManager::handleSessionConnect(Session* session, Service* service)
{
    // Create a new client for the network.
    ConnectionClient* newClient = new ConnectionClient();

    return reinterpret_cast<NetworkClient*>(newClient);
}

//======================================================================================================================

void ClientManager::handleSessionDisconnect(NetworkClient* client)
{
    ConnectionClient* connClient = reinterpret_cast<ConnectionClient*>(client);

    // Taken over by a newer connection of the same account, which already
    // told the other servers; just free it.
    if (connClient->isReplaced())
    {
        delete connClient;
        return;
    }

    // Only the account's current connection speaks for it. A connection that
    // was refused (or never finished logging in) must not log the account
    // out or disconnect its real session on the other servers.
    boost::recursive_mutex::scoped_lock lk(mServiceMutex);
    PlayerClientMap::iterator iter = mPlayerClientMap.find(connClient->getAccountId());

    if(iter == mPlayerClientMap.end() || (*iter).second != connClient)
    {
        // Refused (ended): nothing refers to it any more. Otherwise its login
        // query is still running; mark it ended so the result frees it.
        if (connClient->getState() == CCState_End)
        {
            delete connClient;
        }
        else
        {
            connClient->setState(CCState_End);
        }
        return;
    }

    mPlayerClientMap.erase(iter);
    lk.unlock();

    _notifyClientDisconnected(connClient);

    // Update the account record that the account is logged out.
    mDatabase->executeProcedureAsync(0, 0, "CALL %s.sp_AccountStatusUpdate(%u, %u);",mDatabase->galaxy(), 0, connClient->getAccountId());

    delete connClient;
}

//======================================================================================================================
//
// Tell the chat server and the client's zone that the account disconnected.
//

void ClientManager::_notifyClientDisconnected(ConnectionClient* connClient)
{
    Message* message;

    // Create a ClusterClientDisconnect message and send it to the servers
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opClusterClientDisconnect);
    gMessageFactory->addUint32(0);                        // Reason: Disconnected
    message = gMessageFactory->EndMessage();

    message->setAccountId(connClient->getAccountId());
    message->setDestinationId(CR_Chat);  // chat server
    message->setRouted(true);
    mMessageRouter->RouteMessage(message, connClient);

    // Create a ClusterClientDisconnect message and send it to the servers
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opClusterClientDisconnect);
    gMessageFactory->addUint32(0);                        // Reason: Disconnected
    message = gMessageFactory->EndMessage();

    message->setAccountId(connClient->getAccountId());
    message->setDestinationId(static_cast<uint8>(connClient->getServerId()));  // zone server
    message->setRouted(true);
    mMessageRouter->RouteMessage(message, connClient);
}


//======================================================================================================================

void ClientManager::handleSessionMessage(NetworkClient* client, Message* message)
{
    ConnectionClient* connClient = reinterpret_cast<ConnectionClient*>(client);

    // A packet may carry a routing header, but only the servers have use for
    // one. A client doesn't choose where its message goes nor whom it is from.
    message->setRouted(false);
    message->setDestinationId(0);
    message->setAccountId(connClient->getAccountId());

    message->ResetIndex();
    uint32 opcode = message->getUint32();

    if (common::IsServerOnlyMessage(opcode))
    {
        LOG(WARNING) << "Dropped a message only the servers send, from account " << connClient->getAccountId()
                     << " on server " << connClient->getServerId() << ": 0x" << std::hex << opcode << std::dec;
        gMessageFactory->DestroyMessage(message);
        return;
    }

    // Who hasn't been let in yet speaks for nobody.
    if (opcode != opClientIdMsg && connClient->getState() != CCSTATE_AllowedChars)
    {
        LOG(INFO) << "Dropped a message sent before its account " << connClient->getAccountId() << " was let in: 0x" << std::hex << opcode << std::dec;
        gMessageFactory->DestroyMessage(message);
        return;
    }

    // Dispatch this message to the router
    mMessageRouter->RouteMessage(message, connClient);
}

//======================================================================================================================

void ClientManager::handleDispatchMessage(uint32 opcode, Message* message, ConnectionClient* client)
{
    switch(opcode)
    {
    case opClientIdMsg:
    {
        _processClientIdMsg(client, message);
        break;
    }
    case opSelectCharacter:
    {
        _processSelectCharacter(client, message);
        break;
    }
    case opClusterZoneTransferCharacter:
    {
        _processClusterZoneTransferCharacter(client, message);
        break;
    }
    }
}


//======================================================================================================================
void ClientManager::handleDatabaseJobComplete(void* ref, DatabaseResult* result)
{
    // This assumes only authentication calls are async right now.  Will change as needed.
    ConnectionClient* client = reinterpret_cast<ConnectionClient*>(ref);

    // The client disconnected while its query ran; its session is gone.
    if (client->getState() == CCState_End)
    {
        delete client;
        return;
    }

    switch (client->getState())
    {
    case CCSTATE_QueryAuth:
    {
        _handleQueryAuth(client, result);
        break;
    }
    default:
        break;
    }
}


//======================================================================================================================
void ClientManager::_processClientIdMsg(ConnectionClient* client, Message* message)
{
    // We only need the account data that is at the end of the message.
    message->getUint32();  // unknown.
    uint32 dataSize = message->getUint32();
    message->setIndex(message->getIndex() + (uint16)dataSize - 20);

    // the key the LoginServer gave out for this login, and whose it is
    char key[33];
    for (int i = 0; i < 16; ++i)
    {
        snprintf(key + i * 2, 3, "%02x", message->getUint8());
    }
    uint32 accountId = message->getUint32();

    // A connection stays with the account it came with. One that changed it
    // threw the other account's player out and spoke for them, and left its
    // first account pointing at nothing once it closed. It asks once: the
    // answer to a second question could find the connection gone.
    if (client->getAccountId())
    {
        LOG(WARNING) << "Refused account " << accountId << " on the connection of account " << client->getAccountId();
        return;
    }

    client->setAccountId(accountId);

    _processAllowedChars(this, client, key);
}

//======================================================================================================================
void ClientManager::_processSelectCharacter(ConnectionClient* client, Message* message)
{
    uint64 characterId = message->getUint64();

    // Only one of the account's own. The zone loads whatever it is told: somebody else's
    // character was in the world twice, and the zone crashed when one of them left.
    DatabaseResult* result = mDatabase->executeSynchSql("SELECT planet_id FROM %s.characters WHERE id=%" PRIu64 " AND account_id=%u AND archived=0;",
        mDatabase->galaxy(), characterId, client->getAccountId());

    uint32 serverId = 0;
    const bool found = result && result->getRowCount();
    if (found)
    {
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32, 0, 4);
        result->getNextRow(binding, &serverId);
        mDatabase->destroyDataBinding(binding);
    }
    if (result)
    {
        mDatabase->destroyResult(result);
    }

    if (!found)
    {
        LOG(WARNING) << "Refused character " << characterId << " to account " << client->getAccountId();
        return;
    }

    // Out in space, but nobody runs that zone any more, or no ship of his is there: back to the starport he came from.
    // Two statements, as the function changes the table that the first one reads.
    result = mDatabase->executeSynchSql("SELECT p.planet_id FROM %s.planet p WHERE p.planet_id = %u AND LEFT(p.name, 6) = 'space_'"
        " AND (%u OR NOT EXISTS (SELECT 1 FROM %s.ships s WHERE s.owner = %" PRIu64 " AND s.flies = p.planet_id));",
        mDatabase->galaxy(), serverId, mMessageRouter->serverIsThere(serverId + 8) ? 0 : 1, mDatabase->galaxy(), characterId);
    const bool stranded = result && result->getRowCount();
    if (result)
    {
        mDatabase->destroyResult(result);
    }
    result = stranded ? mDatabase->executeSynchSql("SELECT %s.sf_ShipComeHome(%" PRIu64 ");", mDatabase->galaxy(), characterId) : nullptr;
    if (result && result->getRowCount())
    {
        LOG(WARNING) << "Character " << characterId << " comes home from space zone " << serverId;
        DataBinding* binding = mDatabase->createDataBinding(1);
        binding->addField(DFT_uint32, 0, 4);
        result->getNextRow(binding, &serverId);
        mDatabase->destroyDataBinding(binding);
    }
    if (result)
    {
        mDatabase->destroyResult(result);
    }

    client->setServerId(serverId + 8);  // server ids for zones are planetId + 8;
    client->setCharacterId(characterId);

    // send an opClusterClientConnect message to zone server.
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opClusterClientConnect);
    gMessageFactory->addUint64(characterId);
    Message* zoneMessage = gMessageFactory->EndMessage();

    // This one goes to the ZoneServer the client is currently on.
    zoneMessage->setAccountId(client->getAccountId());
    zoneMessage->setDestinationId(static_cast<uint8>(serverId + 8));
    zoneMessage->setRouted(true);
    mMessageRouter->RouteMessage(zoneMessage, client);

    // send an opClusterClientConnect message to chat server.
    gMessageFactory->StartMessage();
    gMessageFactory->addUint32(opClusterClientConnect);
    gMessageFactory->addUint64(characterId);
    gMessageFactory->addUint32(serverId);
    Message* chatMessage = gMessageFactory->EndMessage();

    // This one goes to the ChatServer
    chatMessage->setAccountId(client->getAccountId());
    chatMessage->setDestinationId(CR_Chat);
    chatMessage->setRouted(true);
    client->setKnownToChat(true);
    mMessageRouter->RouteMessage(chatMessage, client);

    // Now send the SelectCharacter message off to the zone server.
    gMessageFactory->StartMessage();
    gMessageFactory->addData(message->getData(), message->getSize());
    Message* selectMessage = gMessageFactory->EndMessage();

    selectMessage->setAccountId(client->getAccountId());
    selectMessage->setDestinationId(static_cast<uint8>(serverId + 8));
    selectMessage->setRouted(true);
    mMessageRouter->RouteMessage(selectMessage, client);
}


//======================================================================================================================
void ClientManager::_processClusterZoneTransferCharacter(ConnectionClient* client, Message* message)
{
    uint64 characterId = message->getUint64();
    uint32 newPlanetId = message->getUint32();
    uint32 oldServerId = 0;

    // Update our client
    boost::recursive_mutex::scoped_lock lk(mServiceMutex);
    PlayerClientMap::iterator iter;
    iter = mPlayerClientMap.find(message->getAccountId());
    if (iter != mPlayerClientMap.end())
    {
        ConnectionClient* connClient = (*iter).second;

        oldServerId = connClient->getServerId();
        connClient->setServerId(newPlanetId + 8);

        // send an opClusterClientDisconnnect message to the old zone server.
        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(opClusterClientDisconnect);
        gMessageFactory->addUint32(1);                        // Reason: Zone transfer
        Message* oldZoneMessage = gMessageFactory->EndMessage();

        // This one goes to
        oldZoneMessage->setAccountId(connClient->getAccountId());
        oldZoneMessage->setDestinationId(static_cast<uint8>(oldServerId));        // zoneIds are planetIds + 8
        oldZoneMessage->setRouted(true);
        mMessageRouter->RouteMessage(oldZoneMessage, client);


        // send an opClusterClientConnect message to the new zone server.
        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(opClusterClientConnect);
        Message* newZoneMessage = gMessageFactory->EndMessage();

        // This one goes to
        newZoneMessage->setAccountId(connClient->getAccountId());
        newZoneMessage->setDestinationId(static_cast<uint8>(newPlanetId + 8));   // zoneIds are planetIds + 8
        newZoneMessage->setRouted(true);
        mMessageRouter->RouteMessage(newZoneMessage, client);

        // send an opSelectCharacter message to the new zone server.
        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(opSelectCharacter);
        gMessageFactory->addUint64(characterId);
        newZoneMessage = gMessageFactory->EndMessage();

        // This one goes to
        newZoneMessage->setAccountId(connClient->getAccountId());
        newZoneMessage->setDestinationId(static_cast<uint8>(newPlanetId + 8));   // zoneIds are planetIds + 8
        newZoneMessage->setRouted(true);
        mMessageRouter->RouteMessage(newZoneMessage, client);

        // notify the chatserver
        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(opClusterZoneTransferCharacter);
        gMessageFactory->addUint32(newPlanetId);
        newZoneMessage = gMessageFactory->EndMessage();

        newZoneMessage->setAccountId(message->getAccountId());
        newZoneMessage->setDestinationId(CR_Chat);
        newZoneMessage->setRouted(true);
        mMessageRouter->RouteMessage(newZoneMessage,client);
    }
    else
    {
        // client may have disconnected right in the middle of the transfer
        LOG(WARNING) << "Client not found during zone transfer.\n";
    }
}


//======================================================================================================================
void ClientManager::_handleQueryAuth(ConnectionClient* client, DatabaseResult* result)
{
    struct AccountState {
        uint32 authenticated;
        uint32 loggedIn;
        uint32 charsAllowed;
        uint32 currentChars;
    } account = {0, 0, 0, 0};

    if (result && result->getRowCount())
    {
        DataBinding* binding = mDatabase->createDataBinding(4);
        binding->addField(DFT_uint32, offsetof(AccountState, authenticated), 4, 0);
        binding->addField(DFT_uint32, offsetof(AccountState, loggedIn), 4, 1);
        binding->addField(DFT_uint32, offsetof(AccountState, charsAllowed), 4, 2);
        binding->addField(DFT_uint32, offsetof(AccountState, currentChars), 4, 3);
        result->getNextRow(binding, &account);
        mDatabase->destroyDataBinding(binding);
    }
    else
    {
        LOG(WARNING) << "Refusing account " << client->getAccountId() << ": no such account, or not with the key of its last login";
        client->setState(CCState_End);
        client->Disconnect(10);
        return;
    }

    if (!account.authenticated)
    {
        LOG(WARNING) << "Refusing account " << client->getAccountId() << ": not logged in to the LoginServer";
        client->setState(CCState_End);
        client->Disconnect(10);
        return;
    }

    if (account.loggedIn && account.loggedIn != mClusterId)
    {
        LOG(WARNING) << "Refusing account " << client->getAccountId() << ": logged in on galaxy " << account.loggedIn;
        client->setState(CCState_End);
        client->Disconnect(10);
        return;
    }

    client->setCharsAllowed(account.charsAllowed);
    client->setCurrentChars(account.currentChars);

    // Still connected here, usually a client that went away without the
    // server noticing yet (up to the session timeout). The new connection
    // takes over: the old one is logged out on the other servers (its
    // character goes link-dead, as on any disconnect) and dropped.
    {
        boost::recursive_mutex::scoped_lock lk(mServiceMutex);
        PlayerClientMap::iterator iter = mPlayerClientMap.find(client->getAccountId());
        if (iter != mPlayerClientMap.end() && (*iter).second != client)
        {
            ConnectionClient* previous = (*iter).second;
            mPlayerClientMap.erase(iter);
            lk.unlock();

            LOG(INFO) << "Account " << client->getAccountId() << " connected again; replacing its previous connection";
            _notifyClientDisconnected(previous);
            previous->setReplaced();
            previous->Disconnect(10);
        }
    }

    {
        // Update the account record that it is now logged in and last login date.
        mDatabase->executeProcedureAsync(0, 0, "CALL %s.sp_AccountStatusUpdate(%u, %u);", mDatabase->galaxy(), mClusterId, client->getAccountId());

        // finally add them to our accountId map.
        boost::recursive_mutex::scoped_lock lk(mServiceMutex);
        mPlayerClientMap.insert(std::make_pair(client->getAccountId(), client));
        client->setState(CCSTATE_AllowedChars);
        lk.unlock();

        // send an opClusterClientConnect message to admin server.
        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(opClusterClientConnect);
        gMessageFactory->addUint64(0);        //We don't have a characterId yet.
        Message* adminMessage = gMessageFactory->EndMessage();

        // This one goes to the AdminServer
        adminMessage->setAccountId(client->getAccountId());
        adminMessage->setDestinationId(CR_Chat);
        adminMessage->setRouted(true);
        client->setKnownToChat(true);
        mMessageRouter->RouteMessage(adminMessage, client);

        gMessageFactory->StartMessage();
        gMessageFactory->addUint32(opClientPermissionsMessage);
        gMessageFactory->addUint8(1);             // Galaxy Available

        // Checks the Clients Characters allowed against how many they have and sends the flag accordingly for char creation Also checks Unlimited Char Creation
        if (client->getCharsAllowed() > client->getCurrentChars() && client->getCharsAllowed() != 0) {
            gMessageFactory->addUint8(1);             // Character creation allowed
            gMessageFactory->addUint8(0);             // Unlimited Character Creation Flag DISABLED
        }
        else if(client->getCharsAllowed() < client->getCurrentChars() && client->getCharsAllowed() != 0) {
            gMessageFactory->addUint8(0);             // Character creation disabled
            gMessageFactory->addUint8(0);             // Unlimited Character Creation Flag DISABLED
        }
        else if(client->getCharsAllowed() == 0) {
            gMessageFactory->addUint8(1);             // Character creation allowed
            gMessageFactory->addUint8(1);             // Unlimited Character Creation Flag DISABLED
        }
        else {
            gMessageFactory->addUint8(0);             // Character creation disabled
            gMessageFactory->addUint8(0);             // Unlimited Character Creation Flag DISABLED
        }
        Message* message = gMessageFactory->EndMessage();

        // Send our message to the client.
        client->SendChannelA(message, 4, false);
    }
}

//======================================================================================================================
void ClientManager::_processAllowedChars(DatabaseCallback* callback,ConnectionClient* client, const char* key)
{
    // One query for everything the login check needs, so the answers can't
    // arrive out of order. Characters are counted as the character list
    // shows them (with an appearance), so hidden half-created characters
    // don't use up a slot.
    client->setState(CCSTATE_QueryAuth);
    mDatabase->executeSqlAsync(this, client,
        "SELECT a.account_authenticated, a.account_loggedin, a.account_characters_allowed,"
        " (SELECT COUNT(*) FROM %s.characters c INNER JOIN %s.character_appearance ap ON (ap.character_id = c.id)"
        "   WHERE c.account_id = a.account_id AND c.archived = 0)"
        " FROM %s.account a WHERE a.account_id = %u AND a.account_login_key = '%s';",
        mDatabase->galaxy(), mDatabase->galaxy(), mDatabase->galaxy(), client->getAccountId(), key);
}


