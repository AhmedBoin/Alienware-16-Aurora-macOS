#!/bin/bash
# Rebuilds BtLeDlFix 1.4.0 the way thanhnndev/mt7925-macos scripts/build.sh does. Needs Xcode Command Line Tools and git.
#   bash extras/build/build-btledlfix.sh [out-dir]
set -euo pipefail
OUT=${1:-$PWD/out-btledlfix}; W=$(mktemp -d /var/tmp/btledl.XXXX)
git clone -q https://github.com/thanhnndev/mt7925-macos "$W/src"
git clone -q --depth 1 https://github.com/acidanthera/MacKernelSDK "$W/sdk"
git clone -q --depth 1 --branch 1.7.2 https://github.com/acidanthera/Lilu "$W/lilu"
S="$W/src/kexts/BtLeDlFix"; L="$W/lilu/Lilu"; K="$OUT/BtLeDlFix.kext"; rm -rf "$K"; mkdir -p "$K/Contents/MacOS" "$W/obj"
COMMON=(-arch x86_64 -mmacosx-version-min=12.0 -O2 -fno-omit-frame-pointer -mkernel -fno-builtin -fno-stack-protector -nostdlib -nostdlibinc -ffreestanding -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT "-I$W/sdk/Headers")
CXX=(-std=c++17 -fapple-kext -fno-exceptions -fno-rtti -DPRODUCT_NAME=BtLeDlFix -DMODULE_VERSION=1.4.0 -DLILU_KEXT "-I$L")
MIN=$(otool -l "$(xcrun --show-sdk-path)/usr/lib/libkmodc++.a" 2>/dev/null | awk '/minos/ {print $2; exit}'); MIN=${MIN:-12.0}
cp "$S/Info.plist" "$K/Contents/Info.plist"
clang++ "${COMMON[@]}" "${CXX[@]}" -c "$S/BtLeDlFix.cpp" -o "$W/obj/main.o"
clang++ "${COMMON[@]}" "${CXX[@]}" -c "$L/Library/plugin_start.cpp" -o "$W/obj/start.o"
clang "${COMMON[@]}" -c "$S/kmod_info.c" -o "$W/obj/kmod.o"
clang++ -arch x86_64 -mmacosx-version-min="$MIN" -nostdlib -Xlinker -kext -Xlinker -no_data_const -L"$W/sdk/Library/x86_64" \
  -lkmodc++ -lkmod -lcc_kext "$W/obj/main.o" "$W/obj/start.o" "$W/obj/kmod.o" -o "$K/Contents/MacOS/BtLeDlFix"
python3 -I "$W/src/tools/btledl-check.py" /usr/sbin/bluetoothd || true
echo "built $K"
