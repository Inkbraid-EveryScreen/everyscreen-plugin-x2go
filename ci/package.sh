#!/usr/bin/env bash
# Puts the plugin folder together for a release zip or a CI artifact:
#
#   ci/package.sh <build dir> <vcpkg triplet dir> <output dir>
#
# <output dir>/x2go/ gets the exe, the files EveryScreen reads and the licence
# of every library built into the exe. The vcpkg triplet dir (for example
# build/vcpkg_installed/x64-windows-static) has the licences of the
# libraries vcpkg built: libssh2, OpenSSL and zlib.
set -euo pipefail

if [ $# -ne 3 ]; then
    echo "usage: $0 <build dir> <vcpkg triplet dir> <output dir>" >&2
    exit 2
fi
build=$1
libs=$2
out=$3
root=$(cd "$(dirname "$0")/.." && pwd)
dest="$out/x2go"

rm -rf "$dest"
mkdir -p "$dest/licenses"
cp "$build/everyscreen-x2go.exe" "$dest/"
for f in plugin.json icon.png LICENSE README.md CHANGELOG.md; do cp "$root/$f" "$dest/"; done

# json.hpp also contains code by other authors under the same MIT terms;
# their copyright lines stand only in json.hpp.
{
    cat "$root/third_party/nlohmann/LICENSE.MIT"
    cat <<'EOF'

nlohmann/json contains code by other authors, under the MIT licence above:

- the UTF-8 decoder by Björn Hoehrmann:
  Copyright (c) 2008-2009 Björn Hoehrmann <bjoern@hoehrmann.de>
- the Grisu2 algorithm by Florian Loitsch, slightly modified:
  Copyright (c) 2009 Florian Loitsch <https://florian.loitsch.com/>
- Hedley by Evan Nemerson:
  Copyright (c) 2016-2021 Evan Nemerson <evan@nemerson.com>
EOF
} > "$dest/licenses/nlohmann-json.txt"
# libssh2's licence file is its COPYING only; the notices of the code from
# other projects in libssh2 are in ci/licenses/.
cp "$root/ci/licenses/libssh2-parts.txt" "$dest/licenses/"
# Each library vcpkg built, including the ones those need, installs its
# licence as share/<port>/copyright.
ports=0
for f in "$libs"/share/*/copyright; do
    [ -f "$f" ] || continue
    port=$(basename "$(dirname "$f")")
    cp "$f" "$dest/licenses/$port.txt"
    ports=$((ports + 1))
done
if [ "$ports" -eq 0 ]; then
    echo "no licences under $libs/share" >&2
    exit 1
fi

echo "packaged $dest:"
(cd "$dest" && find . -type f | sort)
