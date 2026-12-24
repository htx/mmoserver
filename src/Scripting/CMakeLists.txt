# The scripts (C#, docs/SCRIPTING.md): what they are written against
# (Mmo.Scripting, here) and the scripts themselves (data/script). A zone does
# not run without them, so the build needs the .NET SDK.
#
#   cmake --build build/linux-debug --target csharp_scripts
#
# builds the scripts alone; running zones take them over.

find_program(DOTNET_EXECUTABLE dotnet HINTS ENV DOTNET_ROOT)
if(DOTNET_EXECUTABLE)
    execute_process(COMMAND ${DOTNET_EXECUTABLE} --list-sdks OUTPUT_VARIABLE _sdks ERROR_QUIET)
endif()
if(NOT _sdks MATCHES "(^|\n)[1-9][0-9]\\.")
    message(FATAL_ERROR "The scripts need the .NET SDK, 10 or later (Debian/Ubuntu: dotnet-sdk-10.0, Windows: winget install Microsoft.DotNet.SDK.10)")
endif()

# No MSBuild or compiler processes left running after a build.
set(_dotnet ${CMAKE_COMMAND} -E env DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 ${DOTNET_EXECUTABLE} build)
set(_flags -c Release -v quiet -nodeReuse:false -p:UseSharedCompilation=false)
set(_stage "${PROJECT_BINARY_DIR}/dotnet-stage")
# Beside the servers: bin/, or bin/<config>/ in a Visual Studio solution.
set(_bin "${CMAKE_RUNTIME_OUTPUT_DIRECTORY}")
get_property(_multi_config GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(_multi_config)
    string(APPEND _stage "/$<CONFIG>")
    string(APPEND _bin "/$<CONFIG>")
endif()

function(add_csharp target project from to name)
    cmake_parse_arguments(PARSE_ARGV 5 CS "" "" "SOURCES;AFTER")
    add_custom_command(OUTPUT "${_stage}/${target}.stamp"
        COMMAND ${_dotnet} "${project}" ${_flags} -o "${_stage}/${from}"
        COMMAND ${CMAKE_COMMAND} "-DFROM=${_stage}/${from}" "-DTO=${_bin}/${to}" -DNAME=${name} -P "${PROJECT_SOURCE_DIR}/tools/cmake/StageDotNet.cmake"
        COMMAND ${CMAKE_COMMAND} -E touch "${_stage}/${target}.stamp"
        DEPENDS "${project}" ${CS_SOURCES} "${PROJECT_SOURCE_DIR}/Directory.Build.props"
            "${PROJECT_SOURCE_DIR}/tools/cmake/StageDotNet.cmake" ${CS_AFTER}
        COMMENT "Building ${to} (C#)"
        VERBATIM)
    add_custom_target(${target} ALL DEPENDS "${_stage}/${target}.stamp")
endfunction()

file(GLOB _host CONFIGURE_DEPENDS *.cs)
file(GLOB_RECURSE _scripts CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/data/script/*.cs")
file(GLOB _tests CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/src/ScriptEngine/testdata/csharp/*.cs")
file(GLOB _tested CONFIGURE_DEPENDS "${PROJECT_SOURCE_DIR}/data/script/combat/*.cs" "${PROJECT_SOURCE_DIR}/data/script/medicine/*.cs" "${PROJECT_SOURCE_DIR}/data/script/tutorial/*.cs")
list(APPEND _tests ${_tested})

add_csharp(csharp_host "${CMAKE_CURRENT_SOURCE_DIR}/Mmo.Scripting.csproj" host dotnet Mmo.Scripting SOURCES ${_host})
add_csharp(csharp_scripts "${PROJECT_SOURCE_DIR}/data/script/Scripts.csproj" scripts dotnet/scripts Scripts
    SOURCES ${_scripts} AFTER "${_stage}/csharp_host.stamp")
add_dependencies(csharp_scripts csharp_host)
# The scripts of dotnet_scripts_unittest.cc. After the others: they share the
# build files of Mmo.Scripting.
add_csharp(csharp_test_scripts "${PROJECT_SOURCE_DIR}/src/ScriptEngine/testdata/csharp/TestScripts.csproj" test-scripts dotnet/test/scripts Scripts
    SOURCES ${_tests} AFTER "${_stage}/csharp_scripts.stamp")
add_dependencies(csharp_test_scripts csharp_scripts)

install(DIRECTORY "${_bin}/dotnet" DESTINATION bin PATTERN test EXCLUDE)
