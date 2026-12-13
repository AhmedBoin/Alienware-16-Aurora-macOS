#!/bin/bash
# Makes the macOS Tahoe installer USB for the Alienware 16 Aurora (AC16250) on a Mac (or an existing Hackintosh).
#
# Before running: format a USB stick (16 GB or more) in Disk Utility as "MS-DOS (FAT)" with scheme "GUID Partition Map".
# Run from the repo folder:   bash scripts/make-usb-mac.sh /Volumes/<USB name>
#
# It copies the OpenCore EFI to the stick, gives it a new Mac identity, downloads macOS Tahoe recovery from Apple
# (about 1 GB) and copies this repo to the stick for the steps after installing. Nothing on the stick is erased.
set -euo pipefail
REPO=$(cd "$(dirname "$0")/.." && pwd)
USB=${1:-}
[ -n "$USB" ] && [ -d "$USB" ] || { echo "usage: bash scripts/make-usb-mac.sh /Volumes/<USB name>"; ls /Volumes; exit 1; }
FS=$(diskutil info "$USB" | awk -F': *' '/File System Personality/{print $2}')
case "$FS" in *FAT*|*MS-DOS*) ;; *) echo "STOP: $USB is '$FS', not FAT32. Erase it in Disk Utility as MS-DOS (FAT) first."; exit 1;; esac
if [ -d "$USB/EFI" ]; then
  read -r -p "$USB/EFI already exists. Replace it? (y/n) " a; [ "$a" = y ] || exit 1; rm -rf "$USB/EFI"
fi
echo "1/4 Copying OpenCore EFI..."
cp -RX "$REPO/EFI" "$USB/EFI"
echo "2/4 Creating this laptop's Mac identity (serial number)..."
python3 -I "$REPO/scripts/generate_smbios.py" "$USB/EFI/OC/config.plist"
echo "3/4 Downloading macOS Tahoe recovery from Apple (about 1 GB)..."
python3 -I "$REPO/tools/macrecovery/macrecovery.py" -b Mac-CFF7D910A743CAAF -m 00000000000000000 -os latest \
  -o "$USB/com.apple.recovery.boot" download
echo "4/4 Copying this repo to the stick (needed after installing)..."
rm -rf "$USB/AC16250-macOS"; mkdir "$USB/AC16250-macOS"
for f in "$REPO"/* "$REPO"/.gitignore; do [ -e "$f" ] && cp -RX "$f" "$USB/AC16250-macOS/"; done
find "$USB" -name '._*' -delete 2>/dev/null || true
echo; echo "Done. The USB stick is ready. Next: README, Step 3 (BIOS settings) and Step 4 (boot and install)."
