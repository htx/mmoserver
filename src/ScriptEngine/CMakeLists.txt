include(MMOServerLibrary)

AddMMOServerLibrary(ScriptEngine
    MMOSERVER_DEPS
        Utils
        Common
    LIBRARIES
        ${CMAKE_DL_LIBS}
)
