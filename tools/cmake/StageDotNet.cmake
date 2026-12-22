# Puts built C# assemblies where the zones load them from:
#
#   cmake -DFROM=<dir> -DTO=<dir> -DNAME=<assembly> -P StageDotNet.cmake
#
# Each changed file is written beside the old one and takes its name then: a
# running zone has the old Mmo.Scripting.dll mapped into memory, and writing
# into that file would crash it.

file(MAKE_DIRECTORY "${TO}")
file(GLOB _files "${FROM}/${NAME}.dll" "${FROM}/${NAME}.pdb" "${FROM}/${NAME}.runtimeconfig.json")
if(NOT _files)
    message(FATAL_ERROR "StageDotNet: no ${NAME} in ${FROM}")
endif()
# Symbols first: a zone looks at the assembly to see that there is a new one.
list(SORT _files ORDER DESCENDING)
foreach(_file IN LISTS _files)
    get_filename_component(_name "${_file}" NAME)
    execute_process(COMMAND ${CMAKE_COMMAND} -E compare_files "${_file}" "${TO}/${_name}"
        RESULT_VARIABLE _different OUTPUT_QUIET ERROR_QUIET)
    if(_different)
        execute_process(COMMAND ${CMAKE_COMMAND} -E copy "${_file}" "${TO}/${_name}.new" COMMAND_ERROR_IS_FATAL ANY)
        file(RENAME "${TO}/${_name}.new" "${TO}/${_name}")
    endif()
endforeach()
