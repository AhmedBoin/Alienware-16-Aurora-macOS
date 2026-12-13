#!/bin/bash
# Rebuilds the WTLWireless AirDrop (AWDL) build used in EFI/OC/Kexts/WTLWireless.kext.
# Needs Xcode Command Line Tools and git; run on macOS Tahoe (the link check reads the installed kernel collection).
#   bash extras/build/build-wtlwireless-awdl.sh [out-dir]
set -euo pipefail
OUT=${1:-$PWD/out-wtlwireless}; W=$(mktemp -d /var/tmp/wtl.XXXX)
git clone -q --branch awdl-full-test https://github.com/KSLengYu/WTLWireless "$W/src"
git -C "$W/src" checkout -q 05331d4fddd594b706f927a5b3d53a3b5c0b50f4
(cd "$W/src" && ABI=25G332 ./build.sh)   # 25G332 headers: the only Tahoe ABI with AWDL headers; tested on 25G342
mkdir -p "$OUT"; rm -rf "$OUT/WTLWireless.kext"; cp -R "$W/src/out/WTLWireless.kext" "$OUT/"
echo "built $OUT/WTLWireless.kext (copy it to EFI/OC/Kexts/; boot-arg mtkawdl=1 turns AirDrop on)"
