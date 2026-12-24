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

#include "TradeManagerHelp.h"

#include <cstring>

//=============================================================================
void CommoditiesTypeClass::InsertCommoditie(TypeListItem Commoditie)
{
    CommoditiesItemList::iterator it = mCommoditiesItemList.begin();

    bool found = false;
    while(it != mCommoditiesItemList.end())
    {
        if ((*it)->GetCrc() == Commoditie.crc )
        {
            // its already in our list
            found = true;
        }
        if (found == true) break;
        it++;
    }
    //Ok we need to enter this new one
    if (found == false)
    {
        CommoditiesItemCount  ++;
        CommoditiesItemHandler = new CommoditiesItemClass();
        CommoditiesItemHandler->AddCommoditie(Commoditie);
        mCommoditiesItemList.push_back(CommoditiesItemHandler);
    }

}

//=============================================================================
void CommoditiesTypeClass::InsertCommoditieClass(CommoditiesItemClass* CommoditiesClass)
{
    CommoditiesItemList::iterator it = mCommoditiesItemList.begin();

    bool found = false;
    while(it != mCommoditiesItemList.end())
    {
        if ((*it)->GetCrc() == CommoditiesClass->GetCrc())
        {
            // its already in our list
            found = true;
        }
        if (found == true) break;
        it++;
    }
    //Ok we need to enter this new one
    if (found == false)
    {
        CommoditiesItemCount  ++;
        mCommoditiesItemList.push_back(CommoditiesClass);
    }

}

//=============================================================================
uint32 CommoditiesClass::getCategory(uint32 crc)
{
    CommoditiesItemHash::iterator itH = mCommoditiesHashList.find(crc);
    if(itH != mCommoditiesHashList.end())
        return (*itH).second->GetCommoditie().mask;
    else
        //this happens for example for resources
        //or if there is no valid entry in the table
        return 0;
}

//=============================================================================

void CommoditiesClass::AddCommoditie(TypeListItem Commoditie)
{
    //1) for every subcategory a CommoditiesType List

    //get the crc we are using for identification
    BString crcstring = Commoditie.name;
    uint32 crc = crcstring.getCrc();

    CommoditiesItemClass* CommoditiesHashClass = new(CommoditiesItemClass);
    Commoditie.crc = crc;
    CommoditiesHashClass->setKey(crc);
    CommoditiesHashClass->AddCommoditie(Commoditie);
    mCommoditiesHashList.insert(std::make_pair(crc,CommoditiesHashClass));

    bool found = false;
    CommoditiesTypeList::iterator it = mCommoditiesTypeList.begin();

    while(it != mCommoditiesTypeList.end())
    {
        if ((*it)->GetMask() == Commoditie.mask)//SubCategory already known; perhaps new Commoditie Item
        {
            found = true;
            //inserts new Commoditie
            (*it)->InsertCommoditie(Commoditie);
        }
        if (found == true) break;//no need now to iterate further
        it++;
    }
    if (found == false) {
        // we need to enter a new CommoditieType
        CommoditiesTypeCount  ++;
        CommoditiesTypeHandler = new CommoditiesTypeClass();
        CommoditiesTypeHandler->InsertType(Commoditie.mask);
        CommoditiesTypeHandler->InsertCommoditieClass(CommoditiesHashClass);
        mCommoditiesTypeList.push_back(CommoditiesTypeHandler);
    }


}

//=============================================================================
CommoditiesClass::~CommoditiesClass()
{
    //mCommoditiesHashList.clear();

    CommoditiesTypeList::iterator it = mCommoditiesTypeList.begin();
    while(it != mCommoditiesTypeList.end())
    {
        SAFE_DELETE(*it);
        mCommoditiesTypeList.erase(it);
        it = mCommoditiesTypeList.begin();
    }

}

//=============================================================================
CommoditiesTypeClass::~CommoditiesTypeClass()
{
    CommoditiesItemList::iterator it = mCommoditiesItemList.begin();
    while(it != mCommoditiesItemList.end())
    {
        delete(*it);
        mCommoditiesItemList.erase(it);
        it = mCommoditiesItemList.begin();
    }

}
