# Locates the third-party libraries and exposes each one as an imported target.
#
# Two setups are supported without any -D flags:
#   * System packages (Debian/Ubuntu apt, see README), found through the
#     packages' own CMake configs or the standard CMake find modules.
#   * vcpkg manifest mode (vcpkg.json), found
#     through the configs vcpkg installs.
#
# Targets provided for the rest of the build:
#   mmo::boost   mmo::glm   mmo::mysql   mmo::noise
#   TBB::tbb   ZLIB::ZLIB GTest::gtest_main

include_guard(GLOBAL)

# CMake 3.30+ removed the FindBoost module; always use Boost's own config.
if(POLICY CMP0167)
    cmake_policy(SET CMP0167 NEW)
endif()

find_package(Threads REQUIRED)

# --- Boost ---------------------------------------------------------------------
# date_time, system and the other libraries used here are header-only in the
# supported Boost versions; only these need linking.
find_package(Boost 1.70 CONFIG REQUIRED COMPONENTS log program_options regex thread)

add_library(mmo_boost INTERFACE)
add_library(mmo::boost ALIAS mmo_boost)
target_link_libraries(mmo_boost INTERFACE
    Boost::log Boost::program_options Boost::regex Boost::thread Threads::Threads)
if(TARGET Boost::headers)
    target_link_libraries(mmo_boost INTERFACE Boost::headers)
endif()
target_compile_definitions(mmo_boost INTERFACE BOOST_ALL_NO_LIB)
# Boost.Log changes its ABI namespace when linked as a shared library, and
# not every Boost config sets this define for its consumers.
get_target_property(_mmo_boost_log_type Boost::log TYPE)
if(_mmo_boost_log_type STREQUAL "SHARED_LIBRARY")
    target_compile_definitions(mmo_boost INTERFACE BOOST_LOG_DYN_LINK)
endif()

# --- TBB, zlib, GoogleTest -----------------------------------------------------
find_package(TBB CONFIG REQUIRED)
find_package(ZLIB REQUIRED)
find_package(GTest REQUIRED)

# --- GLM -----------------------------------------------------------------------
find_package(glm CONFIG REQUIRED)
add_library(mmo_glm INTERFACE)
add_library(mmo::glm ALIAS mmo_glm)
target_link_libraries(mmo_glm INTERFACE glm::glm)
# The code uses gtx extensions, which GLM >= 0.9.9 only enables on request.
target_compile_definitions(mmo_glm INTERFACE GLM_ENABLE_EXPERIMENTAL)

# --- libnoise ------------------------------------------------------------------
# The code includes <noise/noise.h>. vcpkg installs the headers that way,
# Debian/Ubuntu install them under include/libnoise instead.
add_library(mmo_noise INTERFACE)
add_library(mmo::noise ALIAS mmo_noise)
find_package(unofficial-noise CONFIG QUIET)
if(TARGET unofficial::noise::noise-static)
    target_link_libraries(mmo_noise INTERFACE unofficial::noise::noise-static)
elseif(TARGET unofficial::noise::noise)
    target_link_libraries(mmo_noise INTERFACE unofficial::noise::noise)
else()
    find_library(NOISE_LIBRARY NAMES noise libnoise)
    find_path(NOISE_INCLUDE_DIR noise/noise.h)
    if(NOT NOISE_INCLUDE_DIR)
        find_path(LIBNOISE_INCLUDE_DIR libnoise/noise.h)
        if(LIBNOISE_INCLUDE_DIR)
            # Forward <noise/X.h> to <libnoise/X.h>. The real headers include
            # their own siblings with relative paths, so only the top level
            # needs forwarders.
            set(NOISE_INCLUDE_DIR "${PROJECT_BINARY_DIR}/compat/noise-include")
            file(GLOB _mmo_noise_headers RELATIVE "${LIBNOISE_INCLUDE_DIR}/libnoise"
                "${LIBNOISE_INCLUDE_DIR}/libnoise/*.h")
            foreach(_header IN LISTS _mmo_noise_headers)
                file(CONFIGURE OUTPUT "${NOISE_INCLUDE_DIR}/noise/${_header}"
                    CONTENT "#include <libnoise/${_header}>\n")
            endforeach()
        endif()
    endif()
    if(NOT NOISE_LIBRARY OR NOT NOISE_INCLUDE_DIR)
        message(FATAL_ERROR "libnoise not found (Debian/Ubuntu: libnoise-dev)")
    endif()
    target_include_directories(mmo_noise INTERFACE ${NOISE_INCLUDE_DIR})
    target_link_libraries(mmo_noise INTERFACE ${NOISE_LIBRARY})
endif()

# --- MySQL Connector/C++ (legacy JDBC-style API) --------------------------------
# The code includes <mysql_driver.h> and <cppconn/...>. Debian/Ubuntu install
# them directly in include/, vcpkg in include/jdbc/ (and its target only
# exports include/).
add_library(mmo_mysql INTERFACE)
add_library(mmo::mysql ALIAS mmo_mysql)
find_package(unofficial-mysql-connector-cpp CONFIG QUIET)
find_path(MYSQLCPPCONN_INCLUDE_DIR mysql_driver.h PATH_SUFFIXES jdbc)
if(TARGET unofficial::mysql-connector-cpp::connector-jdbc)
    set(_mmo_mysql_library unofficial::mysql-connector-cpp::connector-jdbc)
else()
    find_library(MYSQLCPPCONN_LIBRARY NAMES mysqlcppconn)
    set(_mmo_mysql_library ${MYSQLCPPCONN_LIBRARY})
endif()
if(NOT MYSQLCPPCONN_INCLUDE_DIR OR NOT _mmo_mysql_library)
    message(FATAL_ERROR "MySQL Connector/C++ (legacy API) not found (Debian/Ubuntu: libmysqlcppconn-dev)")
endif()
target_include_directories(mmo_mysql INTERFACE ${MYSQLCPPCONN_INCLUDE_DIR})
target_link_libraries(mmo_mysql INTERFACE ${_mmo_mysql_library})

# --- libsodium (account password hashing: Argon2id) ------------------------------
add_library(mmo_sodium INTERFACE)
add_library(mmo::sodium ALIAS mmo_sodium)
find_package(unofficial-sodium CONFIG QUIET)
if(TARGET unofficial-sodium::sodium)
    target_link_libraries(mmo_sodium INTERFACE unofficial-sodium::sodium)
else()
    find_path(SODIUM_INCLUDE_DIR sodium.h)
    find_library(SODIUM_LIBRARY NAMES sodium libsodium)
    if(NOT SODIUM_INCLUDE_DIR OR NOT SODIUM_LIBRARY)
        message(FATAL_ERROR "libsodium not found (Debian/Ubuntu: libsodium-dev)")
    endif()
    target_include_directories(mmo_sodium INTERFACE ${SODIUM_INCLUDE_DIR})
    target_link_libraries(mmo_sodium INTERFACE ${SODIUM_LIBRARY})
endif()
