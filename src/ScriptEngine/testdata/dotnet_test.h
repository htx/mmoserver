// The .NET runtime of the tests, with testdata/csharp built to
// dotnet/test/scripts: one for the whole run, a process can have only one.

#ifndef ANH_SCRIPTENGINE_TESTDATA_DOTNET_TEST_H
#define ANH_SCRIPTENGINE_TESTDATA_DOTNET_TEST_H

#include <algorithm>
#include <filesystem>
#include <functional>
#include <random>
#include <string>
#include <vector>

#include "ScriptEngine/DotNetScripts.h"
#include "ScriptEngine/ScriptEvent.h"

namespace dotnet_test {

inline std::vector<ScriptEvent> raised;
inline std::vector<std::string> messages, errors;

// What else the zone can do, if a test takes the calls.
inline const std::string functions[] = {
    "tell_all", "database", "query", "object_exists", "player_room", "player_pay", "player_experience", "player_experience_room", "player_standing_add", "player_standing_room",
    "player_badge", "player_learn", "player_item_ready", "player_journal", "player_journal_task", "player_tell_message",
    "player_standing", "player_side", "player_has_skill", "player_has", "player_on_leave", "player_waypoint_remove", "players", "object_parent", "object_place", "object_world", "item_vanish", "keep_clear", "ground_height", "player_waypoint", "clear_ground"
};
inline std::function<void(const std::string& function, const DotNetValue* values, int32_t count, DotNetValue* answer)> called;

inline DotNetScripts& scripts() {
    static DotNetScripts instance;
    return instance;
}

// A copy for each process: the tests run side by side, and one touches it.
struct Directory {
    std::filesystem::path path;
    ~Directory() {
        std::error_code error;      // Windows keeps the loaded one
        if (!path.empty()) std::filesystem::remove_all(path, error);
    }
};

inline std::filesystem::path& directory() {
    static Directory instance;
    return instance.path;
}

// False if the scripts were not built, or the runtime does not start.
inline bool ready() {
    namespace fs = std::filesystem;
    if (scripts().started() || !fs::exists("dotnet/test/scripts/Scripts.dll")) {
        return scripts().started();
    }
    directory() = fs::temp_directory_path() / ("dotnet_scripts_" + std::to_string(std::random_device()()));
    fs::create_directories(directory() / "scripts");
    for (const char* file : {"Mmo.Scripting.dll", "Mmo.Scripting.pdb", "Mmo.Scripting.runtimeconfig.json"}) {
        fs::copy_file(fs::path("dotnet") / file, directory() / file);
    }
    for (const char* file : {"Scripts.dll", "Scripts.pdb"}) {
        fs::copy_file(fs::path("dotnet/test/scripts") / file, directory() / "scripts" / file);
    }
    DotNetZoneApi zone = {};
    zone.planetId = 8;
    zone.planet = "tatooine";
    zone.log = [] (int32_t level, const char* text) { if (level == 2) errors.push_back(text); };
    zone.raiseEvent = [] (const DotNetEventData* event) { raised.push_back(DotNetScripts::toEvent(*event)); };
    // The zone's functions: only what the tests use.
    zone.find = [] (const char* name) {
        const auto at = std::find(std::begin(functions), std::end(functions), std::string(name));
        return at == std::end(functions) ? -1 : static_cast<int32_t>(at - std::begin(functions));
    };
    zone.call = [] (int32_t function, const DotNetValue* values, int32_t count, DotNetValue* answer) {
        if (function == 0) {
            if (count == 1 && values[0].text) messages.push_back(values[0].text);
        } else if (called) {
            called(functions[function], values, count, answer);
        }
        return 1;
    };
    return scripts().start(directory().string(), zone);
}

}

#endif
