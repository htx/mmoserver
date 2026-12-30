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

#ifndef ANH_ZONESERVER_PETOBJECT_H
#define ANH_ZONESERVER_PETOBJECT_H

#include "CompanionObject.h"
#include "PetData.h"

class PetDevice;

// What a pet is like now: its kind, what is its own, and how far it has grown.
struct PetFigures
{
    int			steps = 0;			// of growing
    int			level = 1;
    int			adultLevel = 1;
    bool		aggressive = false;
    int			pools[3] = {1, 1, 1};	// health, action and mind, without what vitality takes
    int			dependable = 0;		// a clone's dependability
    int			colors[2] = {-1, -1};	// a clone's; -1: as it is
    int			stats[6] = {};		// strength, constitution, quickness, stamina, focus, willpower
    int			minDamage = 0;
    int			maxDamage = 0;
    int			toHit = 0;
    double		seconds = 2.0;		// between two attacks
    double		size = 1.0;
    bool		killer = false;
    bool		ranged = false;		// can attack from afar
    float		reach = 4.0f;
    PetLines	lines;				// as they are shown, and as the combat rules read them
};

// A pet that has been called (docs/PETS.md). The PetManager thinks for it.
class PetObject : public CompanionObject
{
public:
    PetObject(PetDevice* device, uint64 owner);
    virtual ~PetObject() {}

    void			fitOut(const PetKind& kind, const PetData& data, const PetFigures& figures);

    virtual void	prepareCustomRadialMenu(CreatureObject* creature, uint8 itemCount);
    virtual void	handleObjectMenuSelect(uint8 messageType, Object* source);
    virtual void	sendAttributes(PlayerObject* player);
    virtual void	ResetRadialMenu() { mRadialMenu.reset(); }

    virtual void	handleEvents(void);
    virtual bool	isPrey() const { return !rider; }
    virtual float	fastest() const { return mFastest; }
    virtual float	beside() const;

    void			setRanged(bool ranged, float reach);
    // So much more damage, 0: no more.
    void			rage(int32 more);
    // It sits or lies down, and gets up again.
    void			rest(bool sits);
    void			standUp();

    // --- what the manager keeps about it while it is out
    int				steps = -1;				// that it is fitted out for
    uint64			rider = 0;
    float			runs = 0;				// with its rider, metres a second
    uint64			fedAt = 0;				// the last time it had food made for it
    uint64			complainsAt = 0;		// the next time
    uint64			tricksAt = 0;
    uint64			boldAt = 0;				// it can be emboldened again
    uint64			rageEnds = 0;

protected:
    virtual void	_down(uint64 by);
    // The client puts a saddle on what has this.
    virtual uint32	_idleOptions() const { return mSaddled ? 0x1000 : 0; }

private:
    bool			mSaddled = false;
    int32			mRage = 0;
    float			mFastest = 0.0f;
};

#endif
