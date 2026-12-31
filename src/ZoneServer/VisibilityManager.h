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

#ifndef ANH_ZONESERVER_VISIBILITYMANAGER_H
#define ANH_ZONESERVER_VISIBILITYMANAGER_H

#include <map>
#include <string>
#include <vector>

#include "Common/VisibilityRules.h"
#include "Utils/typedefs.h"

class Database;
class DatabaseResult;
class PlayerObject;

// A Jedi that hunters can know of, as the database has him: of every zone, at most some seconds old.
struct JediMark
{
    uint64		id = 0;
    uint32		account = 0;
    std::string	name;
    std::string	side;			// "imperial", "rebel" or something else
    std::string	model;
    double		visibility = 0;
    int			points = 0;		// skill points in what is a Jedi's
    int			rank = -1;		// in his council; -1: he is in none
    uint32		planet = 0;
    float		x = 0;
    float		z = 0;
    bool		online = false;
    int64		huntedAt = 0;	// when a hunter has had him last
    int			hunters = 0;	// how many are after him
};

// Who shows himself as a Jedi, and to how many (docs/JEDI.md, "Seen as a Jedi"). While he is in this zone what is here counts; the table jedi_visibility has it for
// the others, with his place.
class VisibilityManager
{
public:
    enum Action { Saber, Fight, Power };

    static VisibilityManager* Instance() { return mSingleton; }
    static void		Init(Database* database);

    // He does something by which one knows a Jedi.
    void			seen(PlayerObject* jedi, Action action);
    double			of(const PlayerObject* jedi) const;
    void			arrives(PlayerObject* player);
    void			leaves(uint64 playerId);
    // A hunter has had him: he is forgotten, and for some days not worth much.
    void			hunted(PlayerObject* jedi);

    // NULL: nobody that hunters know of. What it points to is good until the next second.
    const JediMark*	mark(uint64 playerId) const;
    const std::map<uint64, JediMark>&	marks() const { return mMarks; }
    // The marks have been read since this zone runs.
    bool			knowsMarks() const { return mKnows; }
    const common::VisibilityRules&		rules() const { return mRules; }
    // Any of jedi_settings, as they were a minute ago.
    double			setting(const std::string& name, double otherwise) const;

private:
    explicit VisibilityManager(Database* database);

    struct Self
    {
        double	value = 0;
        int64	at = 0;
        bool	known = false;		// what the database had is in it
    };

    bool			_process(uint64 callTime, void* ref);
    void			_readRules();
    void			_readMarks();
    void			_marks(DatabaseResult* result);
    void			_save(const PlayerObject* player, const Self& self, bool here);
    static bool		_counts(PlayerObject* jedi, class Object* viewer);

    std::map<uint64, Self>		mSelves;
    std::map<uint64, JediMark>	mMarks;
    common::VisibilityRules		mRules;
    std::map<std::string, double>	mSettings;
    Database*					mDatabase;
    int							mSeconds = 0;
    bool						mKnows = false;
    static VisibilityManager*	mSingleton;
};

#define gVisibilityManager VisibilityManager::Instance()

#endif
