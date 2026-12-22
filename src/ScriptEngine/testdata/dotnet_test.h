// The .NET runtime of the tests, with testdata/csharp built to
// dotnet/test/scripts: one for the whole run, a process can have only one.

#ifndef ANH_SCRIPTENGINE_TESTDATA_DOTNET_TEST_H
#define ANH_SCRIPTENGINE_TESTDATA_DOTNET_TEST_H

#include <filesystem>
#include <random>
#include <string>
#include <vector>

#include "ScriptEngine/DotNetScripts.h"
#include "ScriptEngine/ScriptEvent.h"

namespace dotnet_test {

inline std::vector<ScriptEvent> raised;
inline std::vector<std::string> messages, errors;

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
    zone.find = [] (const char* name) { return std::string(name) == "tell_all" ? 0 : -1; };
    zone.call = [] (int32_t, const DotNetValue* values, int32_t count, DotNetValue*) {
        if (count == 1 && values[0].text) messages.push_back(values[0].text);
        return 1;
    };
    return scripts().start(directory().string(), zone);
}

}

#endif
