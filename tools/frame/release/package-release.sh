#!/usr/bin/env bash
# Builds the Steam Frame install ZIP for a release.
#
#   tools/frame/release/package-release.sh [VERSION]      (default 0.1.0)
#
# Builds the VR package with tools/frame/build-linux-arm64.sh (needs the local ARM64 image
# described in tools/frame/README.md), unless SONICR_PACKAGE_DIR names an already built VR
# package folder (one with sonicr, lib/, BUILD-METADATA.txt) from the same source revision.
# The ZIP is for players who don't have that image: it holds the built VR game, so they
# only run the installer.
# Output goes to build/frame-linux-aarch64/release/.
set -euo pipefail

repo="$(cd "$(dirname "$0")/../../.." && pwd)"
version="${1:-0.1.0}"
name="SonicR-v${version}-SteamFrame"
out="$repo/build/frame-linux-aarch64/release"
pkg="${SONICR_PACKAGE_DIR:-$repo/build/frame-linux-aarch64/package/sonic-r-frame-native}"

if [[ -z "${SONICR_PACKAGE_DIR:-}" ]]; then
	SONICR_VR=1 "$repo/tools/frame/build-linux-arm64.sh"
fi
[[ -x "$pkg/sonicr" ]] || { echo "no built package at $pkg" >&2; exit 1; }
grep -q '^sonicr_vr=1' "$pkg/BUILD-METADATA.txt" || { echo "the package isn't the VR build" >&2; exit 1; }

rm -rf "$out/$name" "$out/$name-install.zip"
mkdir -p "$out/$name/steam"
cp -a "$pkg" "$out/$name/sonic-r"
# The launcher in the repo is newer than the one in an older built package.
cp "$repo/tools/frame/run-sonicr" "$out/$name/sonic-r/run-sonicr"
(cd "$out/$name/sonic-r" && h="$(shasum -a 256 run-sonicr | awk '{print $1}')" \
	&& sed -i.bak "s|^[0-9a-f]\{64\}  \./run-sonicr\$|$h  ./run-sonicr|" MANIFEST.sha256 && rm MANIFEST.sha256.bak \
	&& shasum -a 256 -c MANIFEST.sha256 > /dev/null)
cp "$repo/tools/frame/release/install-sonicr.sh" "$out/$name/"
cp "$repo/tools/frame/release/steam/steam_shortcut.py" "$out/$name/steam/"
cp "$repo/LICENSE" "$out/$name/LICENSE.txt"
cp "$repo/tools/frame/release/README.txt" "$out/$name/README.txt"
chmod +x "$out/$name/install-sonicr.sh"

# Nothing from the game itself goes in the ZIP.
if find "$out/$name" -type f \( -iname '*.bit' -o -iname '*.son' -o -iname '*.256' -o -iname '*.bin' \) | grep -q .; then
	echo "game data found in the package" >&2; exit 1
fi

(cd "$out" && zip -qr -X "$name-install.zip" "$name")
(cd "$out" && shasum -a 256 "$name-install.zip" > SHA256SUMS)
ls -la "$out"
