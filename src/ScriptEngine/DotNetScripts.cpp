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

#include "DotNetScripts.h"
#include "MedicineRules.h"
#include "ScriptEvent.h"

#include <algorithm>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <vector>

#ifdef _WIN32
#include <windows.h>
#else
#include <dlfcn.h>
#endif

#ifdef ERROR
#undef ERROR
#endif

#include "Utils/logger.h"

namespace fs = std::filesystem;

namespace {

// The part of .NET's hosting interface used here (its hostfxr.h and
// coreclr_delegates.h). Declared here so that the server builds without .NET.
#ifdef _WIN32
typedef wchar_t HostChar;
#define HOST_CALL __cdecl
#define DELEGATE_CALL __stdcall
#define HOST_TEXT(text) L##text
const char* const kLibrary = "hostfxr.dll";
#else
typedef char HostChar;
#define HOST_CALL
#define DELEGATE_CALL
#define HOST_TEXT(text) text
#ifdef __APPLE__
const char* const kLibrary = "libhostfxr.dylib";
#else
const char* const kLibrary = "libhostfxr.so";
#endif
#endif

struct HostParameters
{
    size_t          size;
    const HostChar* hostPath;
    const HostChar* dotnetRoot;
};

typedef void    (HOST_CALL *ErrorWriter)(const HostChar* message);
typedef ErrorWriter (HOST_CALL *SetErrorWriter)(ErrorWriter writer);
typedef int32_t (HOST_CALL *Initialize)(const HostChar* config, const HostParameters* parameters, void** context);
typedef int32_t (HOST_CALL *GetDelegate)(void* context, int type, void** delegate);
typedef int32_t (HOST_CALL *Close)(void* context);
typedef int     (DELEGATE_CALL *LoadAssembly)(const HostChar* assembly, const HostChar* type, const HostChar* method,
        const HostChar* delegateType, void* reserved, void** function);
typedef int32_t (*StartScripts)(const char* directory, const DotNetZoneApi* zone, DotNetScriptsApi* scripts);

const int kLoadAssemblyAndGetFunctionPointer = 5;
const int kOldest = 10;     // Mmo.Scripting's TargetFramework (Directory.Build.props); server.sh, server.ps1
const HostChar* const kUnmanagedCallersOnly = reinterpret_cast<const HostChar*>(-1);

void HOST_CALL hostError(const HostChar* message)
{
    LOG(ERR) << ".NET: " << fs::path(message).string();
}

void* openLibrary(const fs::path& file)
{
#ifdef _WIN32
    return reinterpret_cast<void*>(LoadLibraryW(file.c_str()));
#else
    return dlopen(file.c_str(), RTLD_LAZY | RTLD_LOCAL);
#endif
}

template<typename Function>
bool symbol(void* library, const char* name, Function& function)
{
#ifdef _WIN32
    function = reinterpret_cast<Function>(reinterpret_cast<void*>(GetProcAddress(reinterpret_cast<HMODULE>(library), name)));
#else
    function = reinterpret_cast<Function>(dlsym(library, name));
#endif
    return function != nullptr;
}

// "10.0.3" as numbers, to compare; a preview is before its release.
std::vector<int> versionOf(const std::string& name)
{
    std::vector<int> version;
    size_t at = 0;
    while(at < name.size() && std::isdigit(static_cast<unsigned char>(name[at])))
    {
        size_t length = 0;
        version.push_back(std::stoi(name.substr(at), &length));
        at += length;
        if(at >= name.size() || name[at] != '.')
        {
            break;
        }
        ++at;
    }
    version.push_back(name.find('-') == std::string::npos ? 1 : 0);
    return version;
}

// Where .NET can be, the likeliest first: as its own programs look for it.
std::vector<fs::path> dotnetRoots()
{
    std::vector<fs::path> roots;
    if(const char* root = std::getenv("DOTNET_ROOT"))
    {
        roots.push_back(root);
    }
#ifdef _WIN32
    if(const char* programs = std::getenv("ProgramFiles"))
    {
        roots.push_back(fs::path(programs) / "dotnet");
    }
#else
    for(const char* file : {"/etc/dotnet/install_location_x64", "/etc/dotnet/install_location_arm64", "/etc/dotnet/install_location"})
    {
        std::ifstream location(file);
        std::string root;
        if(std::getline(location, root) && !root.empty())
        {
            roots.push_back(root);
        }
    }
    for(const char* root : {"/usr/share/dotnet", "/usr/lib/dotnet", "/usr/lib64/dotnet", "/usr/local/share/dotnet"})
    {
        roots.push_back(root);
    }
    if(const char* home = std::getenv("HOME"))
    {
        roots.push_back(fs::path(home) / ".dotnet");
    }
#endif
    return roots;
}

bool findHost(fs::path& root, fs::path& library)
{
    for(const fs::path& candidate : dotnetRoots())
    {
        std::error_code error;
        std::vector<int> best;
        for(const fs::directory_entry& entry : fs::directory_iterator(candidate / "host" / "fxr", error))
        {
            const std::vector<int> version = versionOf(entry.path().filename().string());
            if(version[0] >= kOldest && fs::exists(entry.path() / kLibrary, error) && (best.empty() || best < version))
            {
                best = version;
                library = entry.path() / kLibrary;
            }
        }
        if(!best.empty())
        {
            root = candidate;
            return true;
        }
    }
    return false;
}

}

//======================================================================================================================

bool DotNetScripts::start(const std::string& directory, DotNetZoneApi zone)
{
    std::error_code error;
    const fs::path base = fs::absolute(directory, error);
    const fs::path assembly = base / "Mmo.Scripting.dll";
    if(!fs::exists(assembly, error))
    {
        LOG(ERR) << "No scripts: they were not built (" << assembly.string() << ")";
        return false;
    }
    fs::path root, file;
    if(!findHost(root, file))
    {
        LOG(ERR) << "No scripts: the .NET runtime, 10 or later, is not installed here (docs/SCRIPTING.md)";
        return false;
    }

    void* library = openLibrary(file);
    SetErrorWriter setErrorWriter;
    Initialize initialize;
    GetDelegate getDelegate;
    Close close;
    if(!library || !symbol(library, "hostfxr_set_error_writer", setErrorWriter)
            || !symbol(library, "hostfxr_initialize_for_runtime_config", initialize)
            || !symbol(library, "hostfxr_get_runtime_delegate", getDelegate) || !symbol(library, "hostfxr_close", close))
    {
        LOG(ERR) << "No scripts: " << file.string() << " cannot be used";
        return false;
    }

    setErrorWriter(hostError);
    const fs::path config = base / "Mmo.Scripting.runtimeconfig.json";
    const HostParameters parameters = {sizeof(HostParameters), assembly.c_str(), root.c_str()};
    void* context = nullptr;
    LoadAssembly load = nullptr;
    StartScripts startScripts = nullptr;
    int32_t result = initialize(config.c_str(), &parameters, &context);
    if(result >= 0 && context)
    {
        result = getDelegate(context, kLoadAssemblyAndGetFunctionPointer, reinterpret_cast<void**>(&load));
    }
    if(context)
    {
        close(context);
    }
    if(result >= 0 && load)
    {
        result = load(assembly.c_str(), HOST_TEXT("Mmo.Scripting.Exports, Mmo.Scripting"), HOST_TEXT("Start"),
                kUnmanagedCallersOnly, nullptr, reinterpret_cast<void**>(&startScripts));
    }
    if(result < 0 || !startScripts)
    {
        LOG(ERR) << "No scripts: .NET in " << root.string() << " did not start (0x" << std::hex << result << std::dec
                 << ")";
        return false;
    }

    mPlanet = zone.planet ? zone.planet : "";
    zone.planet = mPlanet.c_str();
    zone.size = sizeof(DotNetZoneApi);
    DotNetScriptsApi scripts = {};
    scripts.size = sizeof(DotNetScriptsApi);
    scripts.combat.attackSize = sizeof(DotNetAttack);
    scripts.combat.outcomeSize = sizeof(DotNetOutcome);
    scripts.medicine.mealSize = sizeof(DotNetMeal);
    scripts.medicine.healingSize = sizeof(Healing);
    if(startScripts(base.string().c_str(), &zone, &scripts) != 0)
    {
        LOG(ERR) << "No scripts: " << assembly.string() << " is of another version than this server";
        return false;
    }
    mScripts = scripts;
    LOG(INFO) << "Scripts ready (.NET in " << root.string() << ")";
    return true;
}

//======================================================================================================================

bool DotNetScripts::run(const std::string& path)
{
    return mScripts.run && mScripts.run(path.c_str()) != 0;
}

//======================================================================================================================

void DotNetScripts::event(const ScriptEvent& event)
{
    if(!mScripts.event)
    {
        return;
    }
    std::vector<DotNetEventField> fields;
    fields.reserve(event.numbers.size() + event.strings.size());
    for(const auto& field : event.numbers)
    {
        fields.push_back({field.first.c_str(), nullptr, field.second});
    }
    for(const auto& field : event.strings)
    {
        fields.push_back({field.first.c_str(), field.second.c_str(), 0});
    }
    const DotNetEventData data = {event.name.c_str(), event.subject, event.source, fields.data(), static_cast<int32_t>(fields.size())};
    mScripts.event(&data);
}

//======================================================================================================================

ScriptEvent DotNetScripts::toEvent(const DotNetEventData& data)
{
    ScriptEvent event(data.name, data.subject, data.source);
    for(int32_t i = 0; i < data.count; ++i)
    {
        const DotNetEventField& field = data.fields[i];
        if(field.text)
        {
            event.set(field.key, std::string(field.text));
        }
        else
        {
            event.set(field.key, field.number);
        }
    }
    return event;
}

//======================================================================================================================

void DotNetScripts::tick(uint64_t now)
{
    if(mScripts.tick)
    {
        mScripts.tick(now);
    }
}

//======================================================================================================================

bool DotNetScripts::ask(ScriptQuestion question, std::initializer_list<uint64_t> values, int64_t& answer)
{
    return mScripts.ask && mScripts.ask(static_cast<int32_t>(question), values.begin(), static_cast<int32_t>(values.size()), &answer) != 0;
}

//======================================================================================================================

void DotNetScripts::rows(uint64_t query, int32_t columns, const std::vector<const char*>& cells)
{
    if(mScripts.rows)
    {
        mScripts.rows(query, columns, columns > 0 ? static_cast<int32_t>(cells.size()) / columns : 0, cells.data());
    }
}

//======================================================================================================================

// The scripts end; the runtime stays until the process does.
void DotNetScripts::stop()
{
    if(mScripts.stop)
    {
        mScripts.stop();
    }
    mScripts = DotNetScriptsApi();
}
