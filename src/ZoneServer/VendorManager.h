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

#ifndef ANH_ZONESERVER_VENDOR_MANAGER_H
#define ANH_ZONESERVER_VENDOR_MANAGER_H

#include "ObjectFactoryCallback.h"
#include "Object.h"
#include "UICallback.h"
#include "Vendor.h"
#include "Common/VendorRules.h"
#include "DatabaseManager/Database.h"
#include "Utils/typedefs.h"

#include <map>
#include <set>
#include <string>
#include <vector>

class BuildingObject;
class HouseObject;
class PlayerObject;
class PlayerStructureTerminal;
class TangibleObject;

#define gVendorManager VendorManager::Instance()

//=============================================================================
//
// Players' vendors: making one at a house's terminal, placing, initializing,
// naming and removing it (KNOWN_ISSUES #102, #103). A client only says what it would like:
// rights, place, skill and state are looked at again with every answer. What changes
// is done by one function in the database (sf_Vendor...) and then in the zone, which
// waits for it: nobody can do anything else with the vendor meanwhile.

class VendorManager : public UICallback, public ObjectFactoryCallback
{
public:
    static VendorManager* Instance() { return mSingleton; }
    static void Init(Database* database);

    // at the house's terminal
    bool			mayCreate(PlayerObject* player, HouseObject* house) const;
    void			startCreation(PlayerObject* player, PlayerStructureTerminal* terminal);

    // the vendor's own menu; NULL leaves it to the client
    RadialMenuPtr	menuFor(PlayerObject* player, Vendor* vendor) const;
    void			menuChosen(PlayerObject* player, Vendor* vendor, uint32 item);

    // dropped or picked up
    void			transfer(PlayerObject* player, Vendor* vendor, uint64 targetId);
    // tells him why not
    bool			mayRotate(PlayerObject* player, Vendor* vendor) const;
    // pushed a little forward, up and so on: vendors aren't
    void			refuseMove(PlayerObject* player, Vendor* vendor) const;
    // the client's Destroy, which is for things in the inventory
    void			destroy(PlayerObject* player, Vendor* vendor);

    bool			isInside(BuildingObject* building) const;
    // whether he can sell, buy or fetch there now
    bool			mayTrade(PlayerObject* player, Vendor* vendor) const;
    // all of his, wherever they stand, to remove one
    void			showList(PlayerObject* player, PlayerStructureTerminal* terminal);

    // VendorPeople.cpp: the ones that are people, what they wear and call out; the planetary map
    void			arrived(Vendor* vendor);
    bool			mayDress(PlayerObject* player, Vendor* vendor) const;
    void			wear(PlayerObject* player, Vendor* vendor, TangibleObject* thing);
    common::VendorLooks	randomLooks(const std::string& model);
    // near enough, and in the same building
    bool			mayTouch(PlayerObject* player, Vendor* vendor) const;
    int64			setting(const std::string& name, int64 otherwise) const;

    virtual void	handleUIEvent(uint32 action, int32 element, BString inputStr = "", UIWindow* window = nullptr);
    // a new vendor, for its owner's inventory
    virtual void	handleObjectReady(Object* object, DispatchClient* client);

private:
    explicit VendorManager(Database* database);

    // the windows after Create Vendor: what was offered and chosen so far
    struct Creation
    {
        uint64					terminal;
        uint32					window;		// the one an answer is expected from (ui_window_types)
        std::vector<int>		kinds;
        common::VendorDesigns	designs;
        uint32					design;
    };

    // why he can't make one here and now, or empty
    std::string		_whyNotCreate(PlayerObject* player, uint64 terminalId) const;
    void			_askDesign(PlayerObject* player, Creation& creation, int kind);
    void			_askName(PlayerObject* player, Creation& creation);
    void			_create(PlayerObject* player, const Creation& creation, const std::string& name);
    void			_created(uint64 playerId, int64 outcome);

    void			_place(PlayerObject* player, Vendor* vendor);
    void			_pickUp(PlayerObject* player, Vendor* vendor);
    void			_initialize(PlayerObject* player, Vendor* vendor);
    void			_showStatus(PlayerObject* player, Vendor* vendor);
    void			_askCredits(PlayerObject* player, Vendor* vendor, bool pay);
    void			_moveCredits(PlayerObject* player, Vendor* vendor, bool pay, const std::string& typed);
    int64			_poolAfter(uint64 vendorId, const std::string& request);
    void			_readCredits(PlayerObject* player);
    void			_rename(PlayerObject* player, Vendor* vendor, const std::string& name);
    void			_remove(PlayerObject* player, Vendor* vendor);
    int64			_removeById(PlayerObject* player, uint64 vendorId, bool goodsWait);
    void			_takeAway(Vendor* vendor);
    bool			_lookForRemoved(uint64 callTime, void* ref);
    void			_askRemove(PlayerObject* player, Vendor* vendor);
    void			_askNewName(PlayerObject* player, Vendor* vendor);

    typedef std::vector<std::pair<std::string, std::string> >	NamedRows;	// name, and as a list shows it
    void			_loadPeople();
    void			_dress(Vendor* vendor);
    std::string		_whyNotWear(Vendor* vendor, TangibleObject* thing) const;
    uint64			_slotsOf(const std::string& model);
    void			_showAgain(Vendor* vendor);
    void			_askGarment(PlayerObject* player, Vendor* vendor);
    bool			_bark(uint64 callTime, void* ref);
    void			_call(Vendor* vendor, PlayerObject* customer);
    void			_askBark(PlayerObject* player, Vendor* vendor, uint32 window);
    void			_barkChosen(PlayerObject* player, Vendor* vendor, uint32 window, int32 element, const std::string& typed);
    void			_silence(PlayerObject* player, Vendor* vendor);
    void			_askCategory(PlayerObject* player, Vendor* vendor);
    void			_putOnMap(PlayerObject* player, Vendor* vendor, int32 category);
    void			_setSearchable(PlayerObject* player, Vendor* vendor, bool on);
    void			_askSex(PlayerObject* player, Creation& creation);

    // empty, or the client's text that says what is wrong with it
    std::string		_readName(BString typed, std::string& name) const;
    int64			_ask(const std::string& function, uint64 vendorId, PlayerObject* player, const DatabaseParams& more = DatabaseParams());

    static VendorManager*		mSingleton;
    Database*					mDatabase;
    uint32						mRequests;		// payments so far
    common::VendorDesigns		mDesigns;		// from vendor_designs
    std::set<std::string>		mRefusedWords;	// from name_profane
    std::map<uint64, Creation>	mCreations;		// by player
    std::set<uint64>			mCreating;		// players for whom the database is making one
    // the vendors in an open list, in its order, by player
    struct Listed
    {
        uint64	id;
        bool	banned;		// its owner, from the house it stands in
    };
    std::map<uint64, std::vector<Listed> >	mLists;
    std::map<uint64, Listed>				mRemoveFar;	// the one of the list he is asked about, by player
    // which vendor an open window is about, by player and window (ui_window_types)
    std::map<std::pair<uint64, uint32>, uint64>	mAbout;

    NamedRows								mAnimations, mMoods, mPhrases;	// vendor_barks
    std::map<std::string, int32>			mMoodIds;
    std::vector<std::pair<int32, std::string> >	mMapCategories;
    std::map<std::string, int64>			mSettings;		// trade_settings
    std::map<std::string, std::vector<std::pair<std::string, int32> > >	mColors;	// by species: image designers' controls, and how many colours a new character can have
    std::map<std::string, std::vector<std::string> >	mHair;	// by species
    struct Cloth
    {
        std::string	model;
        uint64		slots, restrictions;
    };
    std::vector<Cloth>						mClothes;
    std::map<std::string, uint64>			mSlots;			// by model: what else takes the same place
    std::set<uint64>						mBarkers;		// the vendors that call out
    std::map<uint64, Vendor::Bark>			mBarks;			// what somebody has chosen so far
    std::map<uint64, std::vector<uint64> >	mGarments;		// the things in an open list, by player
};

#endif
