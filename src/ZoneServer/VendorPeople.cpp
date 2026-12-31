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

#include "VendorManager.h"

#include "BuildingObject.h"
#include "CellObject.h"
#include "ContainerManager.h"
#include "EntertainerManager.h"
#include "Inventory.h"
#include "Item.h"
#include "MoodTypes.h"
#include "NPCObject.h"
#include "PlayerObject.h"
#include "SkillEnums.h"
#include "UIManager.h"
#include "UIWindow.h"
#include "Vendor.h"
#include "WorldManager.h"

#include "Common/ImageDesignRules.h"
#include "Common/ItemColors.h"
#include "Common/OutOfBand.h"
#include "DatabaseManager/DatabaseResult.h"
#include "MessageLib/MessageLib.h"
#include "Utils/clock.h"
#include "Utils/logger.h"
#include "Utils/rand.h"

#include <algorithm>
#include <ctime>

#include <cppconn/resultset.h>

#include <glm/gtc/quaternion.hpp>

// Vendors that are people, what they wear and call out, and the advertising of all of them (docs/MERCHANT.md, KNOWN_ISSUES #302).

namespace {
// How often it looks who comes near, in milliseconds.
const uint64 kBarkInterval = 1500;

// the client's slots, as item_types.equipSlots has them
const uint64 kShirt = 0x200;
const uint64 kPants = 0x18000000;
const uint64 kFeet = 0x80000000;

// skirts and dresses are for women, some shirts, too: these are worn by both
const uint64 kMale = 0x2, kFemale = 0x1;

// by the names in the templates; other peoples wear what fits humans
uint64 raceBit(const std::string& race)
{
    static const std::map<std::string, uint64> bits = {{"human", 0x4}, {"rodian", 0x8}, {"trandoshan", 0x10}, {"moncal", 0x20}, {"wookiee", 0x40}, {"bothan", 0x80}, {"twilek", 0x100},
        {"zabrak", 0x200}, {"ithorian", 0x400}, {"sullustan", 0x800}};
    auto found = bits.find(race);
    return found == bits.end() ? 0x4 : found->second;
}

// "human_male" out of "object/mobile/vendor/shared_human_male.iff"
std::string speciesOf(const std::string& model)
{
    const size_t start = model.rfind("shared_");
    const size_t end = model.rfind(".iff");
    return start == std::string::npos || end == std::string::npos || end < start + 7 ? "" : model.substr(start + 7, end - start - 7);
}

size_t anyOf(size_t count)
{
    return count ? gRandom->getRand() % count : 0;
}

uint64 now()
{
    return Anh_Utils::Clock::getSingleton()->getLocalTime();
}

void say(PlayerObject* player, const std::string& text)
{
    gMessageLib->SendSystemMessage(::common::OutOfBand("player_structure", text), player);
}
}

//=============================================================================

void VendorManager::_loadPeople()
{
    auto each = [this] (const std::string& sql, std::function<void (sql::ResultSet&)> row)
    {
        if (DatabaseResult* result = mDatabase->executePrepared(sql, DatabaseParams()))
        {
            while (result->getResultSet() && result->getResultSet()->next())
            {
                row(*result->getResultSet());
            }
            mDatabase->destroyResult(result);
        }
    };
    const std::string db = std::string(mDatabase->galaxy()) + ".";
    each("SELECT kind, name, shown FROM " + db + "vendor_barks ORDER BY kind, place", [this] (sql::ResultSet& row)
    {
        (row.getInt(1) == 1 ? mAnimations : row.getInt(1) == 2 ? mMoods : mPhrases).push_back(std::make_pair(row.getString(2).c_str(), row.getString(3).c_str()));
    });
    each("SELECT id, name FROM " + db + "moods", [this] (sql::ResultSet& row) { mMoodIds[row.getString(2).c_str()] = row.getInt(1); });
    each("SELECT category, name FROM " + db + "vendor_map_categories ORDER BY name", [this] (sql::ResultSet& row) { mMapCategories.push_back(std::make_pair(row.getInt(1), row.getString(2).c_str())); });
    each("SELECT name, value FROM " + db + "trade_settings", [this] (sql::ResultSet& row) { mSettings[row.getString(1).c_str()] = row.getInt64(2); });
    each("SELECT species, control, creation_colors FROM " + db + "image_design_controls WHERE creation_colors > 0", [this] (sql::ResultSet& row)
    {
        mColors[row.getString(1).c_str()].push_back(std::make_pair(row.getString(2).c_str(), row.getInt(3)));
    });
    each("SELECT species, template FROM " + db + "image_design_hair", [this] (sql::ResultSet& row) { mHair[row.getString(1).c_str()].push_back(row.getString(2).c_str()); });
    // plain clothes, not those of a clan or a uniform
    each("SELECT object_string, equipSlots, equipRestrictions FROM " + db + "item_types WHERE object_string REGEXP"
        " '/wearables/(shirt/shared_shirt|pants/shared_pants|skirt/shared_skirt|boots/shared_boots|shoes/shared_shoes|wookiee/shared_wke_(shirt|skirt)|ithorian/shared_ith_(shirt|pants))_s[0-9]+.iff$'"
        " AND equipSlots IN (512, 402653184, 2147483648)", [this] (sql::ResultSet& row)
    {
        mClothes.push_back(Cloth{row.getString(1).c_str(), static_cast<uint64>(row.getUInt64(2)), static_cast<uint64>(row.getUInt64(3))});
    });
    gWorldManager->getPlayerScheduler()->addTask(fastdelegate::MakeDelegate(this, &VendorManager::_bark), 7, kBarkInterval, NULL);
    LOG(INFO) << "VendorManager: " << mPhrases.size() << " phrases, " << mClothes.size() << " clothes, " << mMapCategories.size() << " categories on the map";
}

int64 VendorManager::setting(const std::string& name, int64 otherwise) const
{
    auto found = mSettings.find(name);
    return found == mSettings.end() ? otherwise : found->second;
}

//=============================================================================
//
// "The race, gender and appearance of the vendor will be random" (guide to the merchant profession): colours and hair as in the making of characters, shirt, trousers and shoes.

common::VendorLooks VendorManager::randomLooks(const std::string& model)
{
    common::VendorLooks looks;
    const std::string species = speciesOf(model);
    const std::string race = species.substr(0, species.rfind('_'));
    const bool female = species.size() > 7 && species.compare(species.size() - 7, 7, "_female") == 0;
    if (const common::DesignHeight* height = common::FindDesignHeight(species))
    {
        looks.scale = common::DesignScale(*height, static_cast<float>(anyOf(101)) / 100.0f);
    }

    // hair of the same colour all over
    std::string hair;
    auto styles = mHair.find(species);
    if (styles != mHair.end() && !styles->second.empty())
    {
        hair = styles->second[anyOf(styles->second.size())];
    }
    common::VendorColors hairColors;
    auto colors = mColors.find(species);
    if (colors != mColors.end())
    {
        for (const auto& control : colors->second)
        {
            const IDStruct* where = gEntertainerManager->getIDAttribute(BString(control.first.c_str()).getCrc(), BString(species.c_str()).getCrc());
            if (where)
            {
                (where->hair ? hairColors : looks.body).push_back(std::make_pair(static_cast<int>(where->Atr1ID), static_cast<int>(common::StoredColor(anyOf(control.second)))));
            }
        }
    }
    if (hair.size() > 5)
    {
        // the tables have it without the "shared_" of the client's files
        const size_t slash = hair.rfind('/') + 1;
        looks.garments.push_back(common::VendorGarment{hair.compare(slash, 7, "shared_") ? hair.substr(0, slash) + "shared_" + hair.substr(slash) : hair, hairColors});
    }

    const uint64 body = raceBit(race) | (female ? kFemale : kMale);
    for (uint64 slot : {kShirt, kPants, kFeet})
    {
        std::vector<const Cloth*> fitting;
        for (const Cloth& cloth : mClothes)
        {
            const bool woman = cloth.model.find("skirt") != std::string::npos && race != "wookiee";
            if (cloth.slots == slot && (cloth.restrictions & body) == body && (female || !woman))
            {
                fitting.push_back(&cloth);
            }
        }
        if (!fitting.empty())
        {
            looks.garments.push_back(common::VendorGarment{fitting[anyOf(fitting.size())]->model, {{2, static_cast<int>(common::StoredColor(anyOf(48)))}, {1, static_cast<int>(common::StoredColor(anyOf(48)))}}});
        }
    }
    return looks;
}

// He has just been hired and has no looks yet.
void VendorManager::_dress(Vendor* vendor)
{
    if (!vendor->isPerson() || !vendor->getLooks().garments.empty() || !vendor->getLooks().body.empty())
    {
        return;
    }
    vendor->setLooks(randomLooks(vendor->getModelString().getAnsi()));
    mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".vendors SET looks = ? WHERE id = ? AND looks IS NULL",
        {common::LooksText(vendor->getLooks()), std::to_string(vendor->getId())}, [] (DatabaseResult*) {});
}

//=============================================================================
//
// "You can now give items and clothing to most of your NPC vendors ... When you give the clothing to the vendor it will wear it, replacing the clothes it is wearing at the time.
// Once you give an item or clothing to the vendor you cannot retrieve it." With Hiring IV.

bool VendorManager::mayDress(PlayerObject* player, Vendor* vendor) const
{
    return vendor->isPerson() && vendor->getOwner() == player->getId() && player->checkSkill(SMSkill_Merchant_Hiring_4) && (vendor->getState() == VendorState_Placed || vendor->getState() == VendorState_Initialized);
}

std::string VendorManager::_whyNotWear(Vendor* vendor, TangibleObject* thing) const
{
    Item* item = dynamic_cast<Item*>(thing);
    const std::string model = item ? item->getModelString().getAnsi() : "";
    if (model.find("/wearables/") == std::string::npos || !item->getEquipSlotMask())
    {
        return "He can't wear that.";
    }
    const std::string species = speciesOf(vendor->getModelString().getAnsi());
    const bool female = species.size() > 7 && species.compare(species.size() - 7, 7, "_female") == 0;
    const uint64 body = raceBit(species.substr(0, species.rfind('_'))) | (female ? kFemale : kMale);
    if (item->getEquipRestrictions() && (item->getEquipRestrictions() & body) != body)
    {
        return "That doesn't fit.";
    }
    return item->getObjects()->empty() ? "" : "There is something in it.";
}

void VendorManager::wear(PlayerObject* player, Vendor* vendor, TangibleObject* thing)
{
    if (!mayDress(player, vendor))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("container_error_message", "container08"), player);
        return;
    }
    if (!mayTouch(player, vendor))
    {
        gMessageLib->SendSystemMessage(::common::OutOfBand("system_msg", "out_of_range"), player);
        return;
    }
    const std::string refusal = !thing || thing->getParentId() != player->getInventory()->getId() || player->getTrade()->isOffered(thing) ? "It has to be in your inventory." : _whyNotWear(vendor, thing);
    if (!refusal.empty())
    {
        gMessageLib->SendSystemMessage(std::wstring(refusal.begin(), refusal.end()), player);
        return;
    }

    // what was in the same place before is gone
    common::VendorLooks looks = vendor->getLooks();
    const uint64 slots = thing->getEquipSlotMask();
    looks.garments.erase(std::remove_if(looks.garments.begin(), looks.garments.end(), [this, slots] (const common::VendorGarment& worn) { return (_slotsOf(worn.model) & slots) != 0; }), looks.garments.end());
    common::VendorGarment garment;
    garment.model = thing->getModelString().getAnsi();
    for (int variable : {1, 2, 29, 49})
    {
        if (thing->getCustomization(static_cast<uint8>(variable)))
        {
            garment.colors.push_back(std::make_pair(variable, static_cast<int>(thing->getCustomization(static_cast<uint8>(variable)))));
        }
    }
    looks.garments.push_back(garment);
    const int64 outcome = _ask("sf_VendorWear", vendor->getId(), player, {std::to_string(thing->getId()), common::LooksText(looks)});
    if (outcome != 1)
    {
        gMessageLib->SendSystemMessage(L"Nothing has been changed. Please try again later.", player);
        return;
    }
    gContainerManager->removeObject(thing, player->getInventory());
    gWorldManager->destroyObject(thing);
    vendor->setLooks(looks);
    _showAgain(vendor);
}

uint64 VendorManager::_slotsOf(const std::string& model)
{
    auto known = mSlots.find(model);
    if (known != mSlots.end())
    {
        return known->second;
    }
    uint64& slots = mSlots[model];
    if (DatabaseResult* result = mDatabase->executePrepared(std::string("SELECT equipSlots FROM ") + mDatabase->galaxy() + ".item_types WHERE object_string = ? LIMIT 1", {model}))
    {
        if (result->getResultSet() && result->getResultSet()->next())
        {
            slots = result->getResultSet()->getUInt64(1);
        }
        mDatabase->destroyResult(result);
    }
    return slots;
}

// Who sees him gets him anew, with what he wears now.
void VendorManager::_showAgain(Vendor* vendor)
{
    const PlayerObjectSet watchers = *vendor->getRegisteredWatchers();
    PlayerObjectSet others = *vendor->getRegisteredStaticWatchers();
    others.insert(watchers.begin(), watchers.end());
    for (PlayerObject* watcher : others)
    {
        gMessageLib->sendDestroyObject(vendor->getId(), watcher);
        gSpatialIndexManager->sendCreateTangible(vendor, watcher, false);
    }
}

// what of his inventory a vendor could wear
void VendorManager::_askGarment(PlayerObject* player, Vendor* vendor)
{
    BStringVector rows;
    std::vector<uint64>& things = mGarments[player->getId()];
    things.clear();
    for (uint64 id : *player->getInventory()->getObjects())
    {
        TangibleObject* thing = dynamic_cast<TangibleObject*>(gWorldManager->getObjectById(id));
        if (thing && _whyNotWear(vendor, thing).empty())
        {
            const BString custom = thing->getCustomName();
            rows.push_back(custom.getLength() ? custom : BString(("@" + std::string(thing->getNameFile().getAnsi()) + ":" + thing->getName().getAnsi()).c_str()));
            things.push_back(id);
        }
    }
    if (things.empty())
    {
        gMessageLib->SendSystemMessage(L"You have nothing with you that he could wear.", player);
        return;
    }
    mAbout[std::make_pair(player->getId(), SUI_Window_Vendor_Wear)] = vendor->getId();
    gUIManager->createNewListBox(this, "vendorWear", "@player_structure:customize_vendor", "Choose what your vendor puts on. You can't have it back, and what it replaces is lost.", rows, player,
        SUI_Window_Vendor_Wear, SUI_LB_OKCANCEL, vendor->getId(), 16.0f);
}

//=============================================================================
//
// Ad barking (swganh wiki, "Ad Barking (Game Mechanics)"): "The vendor will detect and autoface the first player entering within a 8 meter range from it and issue the animation and
// dialogue ... approximately every 1 minute and 15 seconds, and only if a player is entering".

bool VendorManager::_bark(uint64 callTime, void* ref)
{
    const float range = static_cast<float>(setting("vendor_bark_metres", 8));
    std::vector<uint64> gone;
    for (uint64 id : mBarkers)
    {
        Vendor* vendor = dynamic_cast<Vendor*>(gWorldManager->getObjectById(id));
        CellObject* cell = vendor ? dynamic_cast<CellObject*>(gWorldManager->getObjectById(vendor->getParentId())) : NULL;
        BuildingObject* building = cell ? dynamic_cast<BuildingObject*>(gWorldManager->getObjectById(cell->getParentId())) : NULL;
        if (!building || vendor->bark.phrase.empty())
        {
            gone.push_back(id);
            continue;
        }
        std::set<uint64> near;
        PlayerObject* first = NULL;
        for (Object* child : building->getAllCellChilds())
        {
            PlayerObject* player = child->getType() == ObjType_Player ? static_cast<PlayerObject*>(child) : NULL;
            if (player && player->isConnected() && glm::distance(player->mPosition, vendor->mPosition) <= range)
            {
                near.insert(player->getId());
                first = !first && !vendor->near.count(player->getId()) ? player : first;
            }
        }
        vendor->near.swap(near);
        if (first && (!vendor->barkedAt || now() >= vendor->barkedAt + setting("vendor_bark_seconds", 75) * 1000))
        {
            vendor->barkedAt = now();
            _call(vendor, first);
        }
    }
    for (uint64 id : gone)
    {
        mBarkers.erase(id);
    }
    return true;
}

void VendorManager::_call(Vendor* vendor, PlayerObject* customer)
{
    CreatureObject* body = vendor->shownAs();
    CellObject* cell = dynamic_cast<CellObject*>(gWorldManager->getObjectById(vendor->getParentId()));
    Object* building = cell ? gWorldManager->getObjectById(cell->getParentId()) : NULL;
    if (!body || !building)
    {
        return;
    }
    // he is in no list of the zone's: whom he speaks to is found by where his house stands
    body->setGridBucket(building->getGridBucket());
    const glm::vec3 there = customer->mPosition - vendor->mPosition;
    if (glm::length(glm::vec2(there.x, there.z)) > 0.1f)
    {
        body->mDirection = glm::angleAxis(std::atan2(there.x, there.z), glm::vec3(0.0f, 1.0f, 0.0f));
    }
    PlayerObjectSet watchers = *vendor->getRegisteredWatchers();
    const PlayerObjectSet& others = *vendor->getRegisteredStaticWatchers();
    watchers.insert(others.begin(), others.end());
    for (PlayerObject* watcher : watchers)
    {
        if (watcher->isConnected())
        {
            gMessageLib->sendUpdateTransformMessageWithParent(body, watcher);
            gMessageLib->sendCreatureAnimation(body, vendor->bark.animation, watcher);
        }
    }
    auto mood = mMoodIds.find(vendor->bark.mood);
    const MoodType tone = static_cast<MoodType>(mood == mMoodIds.end() ? 0 : mood->second);
    if (vendor->bark.phrase == "custom")
    {
        gMessageLib->SendSpatialChat(body, std::wstring(vendor->bark.text.begin(), vendor->bark.text.end()), NULL, customer->getId(), 0x32, kSocialChatNone, tone);
        return;
    }
    // the client puts in the name and the race: %NT and %RT are those of the target
    ::common::ProsePackage words("player_structure", "areabark_" + vendor->bark.phrase);
    words.tt_object_id = customer->getId();
    gMessageLib->SendSpatialChat(body, ::common::OutOfBand(words), NULL, customer->getId(), 0x32, kSocialChatNone, tone);
}

// "Ad barking is set up through using 4 windows": animation, mood, phrase and, with Advertising II, words of one's own.
void VendorManager::_askBark(PlayerObject* player, Vendor* vendor, uint32 window)
{
    BStringVector rows;
    const NamedRows& choices = window == SUI_Window_Vendor_Animation ? mAnimations : window == SUI_Window_Vendor_Mood ? mMoods : mPhrases;
    for (const auto& one : choices)
    {
        rows.push_back(one.second.c_str());
    }
    if (window == SUI_Window_Vendor_Phrase && player->checkSkill(SMSkill_Merchant_Advertising_2))
    {
        rows.push_back("Custom Advertisement");
    }
    mAbout[std::make_pair(player->getId(), window)] = vendor->getId();
    if (window == SUI_Window_Vendor_BarkText)
    {
        gUIManager->createNewInputBox(this, "vendorBark", "@player_structure:vendor_strcats_t", "Enter the advertisement of your vendor, up to 128 characters.", BStringVector(), player,
            SUI_IB_NODROPDOWN_OKCANCEL, SUI_Window_Vendor_BarkText, 128);
        return;
    }
    const char* key = window == SUI_Window_Vendor_Animation ? "vendor_anim" : window == SUI_Window_Vendor_Mood ? "vendor_moods" : "vendor_strcats";
    gUIManager->createNewListBox(this, "vendorBark", (std::string("@player_structure:") + key + "_t").c_str(), (std::string("@player_structure:") + key + "_d").c_str(), rows, player,
        static_cast<ui_window_types>(window), SUI_LB_OKCANCEL, vendor->getId(), 16.0f);
}

void VendorManager::_barkChosen(PlayerObject* player, Vendor* vendor, uint32 window, int32 element, const std::string& typed)
{
    Vendor::Bark& bark = mBarks[player->getId()];
    auto chosen = [element] (const NamedRows& rows) { return element >= 0 && element < static_cast<int32>(rows.size()) ? rows[element].first : std::string(); };
    if (window == SUI_Window_Vendor_Animation)
    {
        bark = Vendor::Bark();
        bark.animation = chosen(mAnimations);
        if (!bark.animation.empty())
        {
            _askBark(player, vendor, SUI_Window_Vendor_Mood);
        }
        return;
    }
    if (window == SUI_Window_Vendor_Mood)
    {
        bark.mood = chosen(mMoods);
        if (!bark.mood.empty() && !bark.animation.empty())
        {
            _askBark(player, vendor, SUI_Window_Vendor_Phrase);
        }
        return;
    }
    if (window == SUI_Window_Vendor_Phrase)
    {
        if (element == static_cast<int32>(mPhrases.size()) && player->checkSkill(SMSkill_Merchant_Advertising_2))
        {
            _askBark(player, vendor, SUI_Window_Vendor_BarkText);
            return;
        }
        bark.phrase = chosen(mPhrases);
    }
    else
    {
        // printable letters only: the client takes the rest for its own signs
        std::string text;
        for (char letter : typed.substr(0, 128))
        {
            if (static_cast<unsigned char>(letter) >= 0x20 && static_cast<unsigned char>(letter) < 0x7F && letter != '\\')
            {
                text += letter;
            }
        }
        if (text.find_first_not_of(' ') == std::string::npos)
        {
            return;
        }
        if (common::IsObscene(text, mRefusedWords))
        {
            say(player, "obscene");
            _askBark(player, vendor, SUI_Window_Vendor_BarkText);
            return;
        }
        bark.phrase = "custom";
        bark.text = text;
    }
    if (bark.phrase.empty() || bark.mood.empty() || bark.animation.empty() || !player->checkSkill(SMSkill_Merchant_Advertising_1))
    {
        return;
    }
    vendor->bark = bark;
    mBarks.erase(player->getId());
    mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".vendors SET bark_on = 1, bark_animation = ?, bark_mood = ?, bark_phrase = ?, bark_text = ? WHERE id = ? AND owner_id = ?",
        {vendor->bark.animation, vendor->bark.mood, vendor->bark.phrase, vendor->bark.text, std::to_string(vendor->getId()), std::to_string(player->getId())}, [] (DatabaseResult*) {});
    mBarkers.insert(vendor->getId());
    say(player, "areabarks_enabled");
    // "Once a phrase is selected, the npc will then execute its animation and speech so that the owner can see the effect."
    vendor->near.insert(player->getId());
    vendor->barkedAt = now();
    _call(vendor, player);
}

void VendorManager::_silence(PlayerObject* player, Vendor* vendor)
{
    vendor->bark = Vendor::Bark();
    mBarkers.erase(vendor->getId());
    mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".vendors SET bark_on = 0 WHERE id = ?", {std::to_string(vendor->getId())}, [] (DatabaseResult*) {});
    say(player, "areabarks_disabled");
}

// It has just been loaded, or put down.
void VendorManager::arrived(Vendor* vendor)
{
    _dress(vendor);
    if (!vendor->bark.phrase.empty() && vendor->isPerson() && vendor->getState() == VendorState_Initialized)
    {
        mBarkers.insert(vendor->getId());
    }
}

//=============================================================================
//
// The planetary map ("Place your vendor on the Global Map for an additional fee ... You can only have one category per vendor, but you can re-register once per day"), with
// Advertising III, and whether the bazaar terminals find what it has.

void VendorManager::_askCategory(PlayerObject* player, Vendor* vendor)
{
    BStringVector rows;
    for (const auto& one : mMapCategories)
    {
        rows.push_back(("@map_loc_cat_n:vendor_" + one.second).c_str());
    }
    mAbout[std::make_pair(player->getId(), SUI_Window_Vendor_Category)] = vendor->getId();
    gUIManager->createNewListBox(this, "vendorCategory", "@player_structure:vendor_mapcat_t", "@player_structure:vendor_mapcat_d", rows, player, SUI_Window_Vendor_Category, SUI_LB_OKCANCEL, vendor->getId(), 16.0f);
}

void VendorManager::_putOnMap(PlayerObject* player, Vendor* vendor, int32 category)
{
    const int64 outcome = _ask("sf_VendorMap", vendor->getId(), player, {std::to_string(category), std::to_string(static_cast<int64>(time(NULL)))});
    if (outcome == -3)
    {
        gMessageLib->SendSystemMessage(L"You can register a vendor only once a day.", player);
        return;
    }
    if (outcome != 1)
    {
        gMessageLib->SendSystemMessage(L"Nothing has been changed. Please try again later.", player);
        return;
    }
    vendor->mapCategory = category;
    say(player, category ? "register_vendor_not" : "unregister_vendor_not");
}

void VendorManager::_setSearchable(PlayerObject* player, Vendor* vendor, bool on)
{
    vendor->searchable = on;
    mDatabase->executePreparedAsync(std::string("UPDATE ") + mDatabase->galaxy() + ".vendors SET searchable = ? WHERE id = ? AND owner_id = ?",
        {on ? "1" : "0", std::to_string(vendor->getId()), std::to_string(player->getId())}, [] (DatabaseResult*) {});
    say(player, on ? "vendor_search_enabled" : "vendor_search_disabled");
}
