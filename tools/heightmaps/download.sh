#!/usr/bin/env bash
#
# Downloads planet heightmaps into data/heightmaps/<planet>.swhf.
#
# They are assets of this repository's 0.7.0 release, 50-90 MB per planet, and
# are checked against tools/heightmaps/SHA256SUMS. (Before Dec 2026: the .hmpw
# files of swganh/mmoserver v0.6.0.) A file that is there already is kept, also
# one of your own bake; -f replaces it if it isn't the release's.
#
# Usage: tools/heightmaps/download.sh [-f] [planet ...]    (no planets: all)

set -euo pipefail

# HEIGHTMAPS_URL: a mirror
base_url=${HEIGHTMAPS_URL:-https://github.com/htx/mmoserver/releases/download/0.7.0}
script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
project_dir=$(cd "$script_dir/../.." && pwd)
checksums="$script_dir/SHA256SUMS"
dest="$project_dir/data/heightmaps"

force=
planets=()
for arg in "$@"; do
    case "$arg" in
        -f|--force) force=1 ;;
        -*) echo "usage: tools/heightmaps/download.sh [-f] [planet ...]" >&2; exit 2 ;;
        *) planets+=("$arg") ;;
    esac
done

for tool in curl sha256sum; do
    if ! command -v "$tool" >/dev/null; then
        echo "error: '$tool' is required (Debian/Ubuntu: sudo apt install curl coreutils)" >&2
        exit 1
    fi
done

mapfile -t all_planets < <(awk '{ sub(/\.swhf$/, "", $2); print $2 }' "$checksums")
[[ ${#planets[@]} -eq 0 ]] && planets=("${all_planets[@]}")

expected_of() { awk -v f="$1.swhf" '$2 == f { print $1 }' "$checksums"; }
actual_of() { sha256sum "$1" | awk '{ print $1 }'; }

for planet in "${planets[@]}"; do
    if [[ -z $(expected_of "$planet") ]]; then
        echo "error: unknown planet '$planet' (known: ${all_planets[*]})" >&2
        exit 1
    fi
done

mkdir -p "$dest"
# Work inside the destination so the final mv is atomic: an interrupted run
# never leaves a partial file behind that a later run would keep, and a
# running zone keeps the file it has open.
tmp=$(mktemp -d "$dest/.download.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

for planet in "${planets[@]}"; do
    file=$planet.swhf
    expected=$(expected_of "$planet")

    if [[ -f $dest/$file ]]; then
        if [[ $(actual_of "$dest/$file") == "$expected" ]]; then
            echo "$planet: already present, skipping"
            continue
        elif [[ ! $force ]]; then
            echo "$planet: present, but not the release's file: kept (-f replaces it)"
            continue
        fi
    fi

    echo "$planet: downloading $file"
    curl --fail --location --proto-redir '=https' --tlsv1.2 --retry 3 \
        --output "$tmp/$file" "$base_url/$file"

    actual=$(actual_of "$tmp/$file")
    if [[ $actual != "$expected" ]]; then
        echo "error: $file checksum mismatch (expected $expected, got $actual)" >&2
        exit 1
    fi

    chmod 644 "$tmp/$file"
    mv -f "$tmp/$file" "$dest/$file"
    echo "$planet: ok"
done
