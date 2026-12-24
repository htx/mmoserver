#!/usr/bin/env bash
#
# Builds the MMOServer on Linux using the CMake presets in CMakePresets.json.
# Run with -h for options.

set -euo pipefail

basedir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# Ubuntu 24.04 / Debian packages for the default (system packages) build.
apt_build_tools=(build-essential cmake ninja-build)
apt_libraries=(libboost-all-dev libtbb-dev libmysqlcppconn-dev libsodium-dev
    libnoise-dev libglm-dev libgtest-dev
    "libmysqlclient-dev|default-libmysqlclient-dev|libmariadb-dev" zlib1g-dev)
# Builds the scripts (docs/SCRIPTING.md). Any version from 10 on will do, from
# the packages or from Microsoft, so the command is asked, not dpkg.
apt_dotnet=dotnet-sdk-10.0
# Tools vcpkg needs to build the dependencies itself (libtirpc-dev is for
# libmysql, the autotools for libsodium).
apt_vcpkg_tools=(build-essential cmake ninja-build git curl zip unzip tar pkg-config libtirpc-dev
    autoconf autoconf-archive automake libtool)

usage() {
    cat <<EOF
Usage: $(basename "$0") [options]

Configures and builds the servers with CMake presets, then stages config/,
script/ and heightmaps/ next to the binaries in build/<preset>/bin. Zones other
than tutorial need their heightmap: --heightmaps, or tools/heightmaps/README.md.

Options:
  -c                 Clean: delete the preset's build directory first
  -r                 Release build (RelWithDebInfo) instead of Debug
  -t                 Run the unit tests after building
  --vcpkg            Build the dependencies with vcpkg instead of using system
                     packages. Uses \$VCPKG_ROOT, or clones vcpkg into build/vcpkg
  --heightmaps LIST  Download heightmaps first: a comma-separated list of planets
                     or "all" (50-90 MB each, 680 MB in all)
  --client FOLDER    Read the buildings' shapes from this client, so that walls
                     stop shots. Needed once, the folder is remembered; not at all
                     with the client's .tre files in data/client
  -h, --help         Show this help and exit
EOF
}

clean=
release=
run_tests=
use_vcpkg=
heightmaps=
client=

while [[ $# -gt 0 ]]; do
    case "$1" in
        -c) clean=1 ;;
        -r) release=1 ;;
        -t) run_tests=1 ;;
        --vcpkg) use_vcpkg=1 ;;
        --heightmaps)
            [[ $# -ge 2 ]] || { echo "error: --heightmaps needs a value" >&2; exit 2; }
            heightmaps=$2
            shift
            ;;
        --client)
            [[ $# -ge 2 ]] || { echo "error: --client needs a folder" >&2; exit 2; }
            client=$2
            [[ -d $client ]] || { echo "error: no such client folder: $client" >&2; exit 2; }
            client=$(cd "$client" && pwd)
            shift
            ;;
        -h|--help) usage; exit 0 ;;
        -[crt]?*)
            # Allow combined short flags such as -ct.
            flags=${1#-}
            shift
            set -- $(printf -- '-%s ' $(echo "$flags" | fold -w1)) "$@"
            continue
            ;;
        *) echo "error: unknown option '$1'" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

# --- Prerequisites ----------------------------------------------------------------

missing_tools=()
for tool in cmake ninja c++; do
    command -v "$tool" >/dev/null || missing_tools+=("$tool")
done

# Not through a pipe: grep -q would end apt-cache early, and pipefail make that
# a failure.
is_available() {
    [[ $(apt-cache policy "$1" 2>/dev/null) == *'Candidate: '[0-9]* ]]
}

missing_packages=()
if command -v dpkg-query >/dev/null; then
    if [[ $use_vcpkg ]]; then
        wanted=("${apt_vcpkg_tools[@]}")
    else
        wanted=("${apt_build_tools[@]}" "${apt_libraries[@]}")
    fi
    is_installed() {
        dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed"
    }
    for entry in "${wanted[@]}"; do
        IFS='|' read -r -a alternatives <<< "$entry"
        found=
        for package in "${alternatives[@]}"; do
            if is_installed "$package"; then
                found=1
                break
            fi
        done
        [[ $found ]] && continue
        # Suggest the first alternative this system's apt can install.
        suggestion=${alternatives[0]}
        for package in "${alternatives[@]}"; do
            if is_available "$package"; then
                suggestion=$package
                break
            fi
        done
        missing_packages+=("$suggestion")
    done
fi

if ! grep -qE '^[1-9][0-9]\.' <<< "$(dotnet --list-sdks 2>/dev/null)"; then
    if is_available "$apt_dotnet"; then
        missing_packages+=("$apt_dotnet")
    else
        missing_tools+=("dotnet (the .NET SDK, 10 or later: https://dotnet.microsoft.com/download)")
    fi
fi

if [[ ${#missing_packages[@]} -gt 0 ]]; then
    echo "Missing packages. Install them with:" >&2
    echo >&2
    echo "    sudo apt install ${missing_packages[*]}" >&2
    echo >&2
    exit 1
elif [[ ${#missing_tools[@]} -gt 0 ]]; then
    echo "error: required tools not found: ${missing_tools[*]}" >&2
    echo "On Debian/Ubuntu: sudo apt install ${apt_build_tools[*]} ${apt_libraries[*]//|*/} $apt_dotnet" >&2
    exit 1
fi

cmake_version=$(cmake --version | awk 'NR == 1 { print $3 }')
if ! printf '3.25\n%s\n' "$cmake_version" | sort -V -C; then
    echo "error: CMake 3.25 or newer is required for the presets (found $cmake_version)" >&2
    exit 1
fi

# --- vcpkg ------------------------------------------------------------------------

if [[ $use_vcpkg ]]; then
    if [[ -z ${VCPKG_ROOT:-} ]]; then
        export VCPKG_ROOT="$basedir/build/vcpkg"
        if [[ ! -d $VCPKG_ROOT ]]; then
            echo "Cloning vcpkg into $VCPKG_ROOT"
            git clone https://github.com/microsoft/vcpkg.git "$VCPKG_ROOT"
        fi
    fi
    if [[ ! -x $VCPKG_ROOT/vcpkg ]]; then
        "$VCPKG_ROOT/bootstrap-vcpkg.sh" -disableMetrics
    fi
    preset_prefix=linux-vcpkg
else
    preset_prefix=linux
fi

if [[ $release ]]; then
    preset=$preset_prefix-release
else
    preset=$preset_prefix-debug
fi
build_dir="$basedir/build/$preset"

# --- Heightmaps -------------------------------------------------------------------

if [[ $heightmaps ]]; then
    if [[ $heightmaps == all ]]; then
        "$basedir/tools/heightmaps/download.sh"
    else
        IFS=',' read -r -a planets <<< "$heightmaps"
        "$basedir/tools/heightmaps/download.sh" "${planets[@]}"
    fi
fi

# --- Configure, build, test -------------------------------------------------------

cd "$basedir"

if [[ $clean && -d $build_dir ]]; then
    echo "Removing $build_dir"
    rm -rf "$build_dir"
fi

cmake --preset "$preset"
cmake --build --preset "$preset"

if [[ $run_tests ]]; then
    ctest --preset "$preset"
fi

# --- Stage runtime data next to the binaries ---------------------------------------

bin_dir="$build_dir/bin"
mkdir -p "$bin_dir/config" "$bin_dir/logs"

# Keep existing configs: they hold local settings such as database passwords.
for cfg in "$basedir"/data/config/*.cfg; do
    [[ -e $bin_dir/config/$(basename "$cfg") ]] || cp "$cfg" "$bin_dir/config/"
done
# Database settings written by mmoserverdb/setup.sh install.
if [[ -f $basedir/mmoserverdb/local.cfg ]]; then
    "$basedir/mmoserverdb/setup.sh" apply-config "$bin_dir/config"
fi
# Scripts are code; always refresh them.
rm -rf "$bin_dir/script"
cp -r "$basedir/data/script" "$bin_dir/script"
# Heightmaps are large; link to them instead of copying.
if [[ -d $basedir/data/heightmaps ]]; then
    ln -sfn "$basedir/data/heightmaps" "$bin_dir/heightmaps"
fi
# So is the navigation data (the client's building layouts, from your own
# client: data/navigation/README.md). The servers do without it, so what goes
# wrong here doesn't fail the build.
python3 -I "$basedir/tools/client/navigation.py" ${client:+"$client"} ||
    echo "warning: the buildings' shapes could not be read; walls may not stop shots" >&2
if [[ -d $basedir/data/navigation ]]; then
    ln -sfn "$basedir/data/navigation" "$bin_dir/navigation"
fi

echo
echo "Build complete: $bin_dir"
