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

#ifndef ANH_LIGHTSABER_H
#define ANH_LIGHTSABER_H

#include "Utils/typedefs.h"

class Item;
class Object;
class PlayerObject;
class Weapon;

// What is special about the lightsabers a Jedi makes (docs/JEDI.md): the crystals in them. On the server a crystal lies in the saber itself, as in a bag. For
// the client a saber has a slot, with an inventory of its own in it that holds the crystals: that one is made up here, its number is the saber's with a mark.
namespace lightsaber
{

// One that has room for crystals.
bool		isCrafted(const Object* object);
bool		isCrystal(Item* item);

// The number of the inventory that a client sees in a saber; for everything else the number itself.
uint64		shown(uint64 id);
// The other way round, for what a client says.
uint64		real(uint64 id);
// The inventory, after its saber (MessageLib::sendCreateTano).
void		sendInventory(const Object* saber, PlayerObject* target);
// Opens it for him.
void		open(PlayerObject* player, Weapon* saber);

// Whether he can hold it: it is his own, and has a colour. Tells him why not.
bool		mayWield(PlayerObject* player, Weapon* saber);
// Whether something can be put in or taken out now; tells him why not.
bool		mayChange(PlayerObject* player, const Object* saber);
bool		takes(PlayerObject* player, Object* saber, Object* thing);
// Other crystals are in it: what it is worth with them, and the colour of its blade.
void		refit(Object* saber);
// Its blade, when it comes from the database.
void		setBlade(Weapon* saber);
// He has just made it.
void		made(PlayerObject* jedi, Item* saber);
// It is taken to pieces: the crystals come back.
void		dismantle(PlayerObject* player, Weapon* saber);

} // namespace lightsaber

#endif
