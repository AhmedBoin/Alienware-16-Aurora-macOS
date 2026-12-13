#!/bin/bash
# Run once in the newly installed macOS Tahoe, from the USB stick:
#     sudo bash /Volumes/<USB>/AC16250-macOS/post-install/post-install.sh
#
# 1. Copies OpenCore (EFI/OC) from the USB stick to the laptop's internal EFI partition, so the laptop boots without
#    the stick. Windows' boot files (EFI/Microsoft, EFI/Boot) are not touched. An existing EFI/OC is backed up first.
# 2. Downloads and installs the NullMoth NVIDIA driver 3.4.1 (graphics acceleration, brightness, HDMI, and the
#    NMXAudio sound driver for speakers, microphone, headphones and HDMI audio). Needs internet (Ethernet works).
# 3. Switches the internal config (and the stick's) from "installer" to "normal" mode for the NVIDIA driver.
# 4. Turns off full system sleep (this laptop has no S3 sleep; see README "Known issues").
#
# Options: --no-efi (skip 1), --no-nvidia (skip 2 and 3), --keep-sleep (skip 4)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); REPO=$(cd "$HERE/.." && pwd)
OCV="$REPO/tools/ocvalidate/ocvalidate"; chmod +x "$OCV" "$REPO/tools/macserial/macserial" 2>/dev/null || true
NM_URL="https://github.com/nullmoth/nvidia-macos-driver/releases/download/v3.4.1/nullmoth-nvidia-3.4.1.tar.gz"
NM_SHA="10919508bb2e3927e638f90b7b9e95af4aff96107fbd0821dea4c68866d55e2e"
DO_EFI=1; DO_NV=1; DO_SLEEP=1
for a in "$@"; do case "$a" in --no-efi) DO_EFI=0;; --no-nvidia) DO_NV=0;; --keep-sleep) DO_SLEEP=0;; *) echo "unknown option $a"; exit 2;; esac; done
[ "$(id -u)" = 0 ] || { echo "Run with sudo: sudo bash $0"; exit 1; }
[ "$(sw_vers -productVersion | cut -d. -f1)" = 26 ] || { echo "STOP: this is for macOS 26 Tahoe"; exit 1; }
say() { printf '\n== %s\n' "$*"; }

# The stick's EFI (it has this laptop's generated identity) or, when run from a repo copy, the repo's EFI.
if [ -f "$REPO/../EFI/OC/config.plist" ]; then SRC_EFI=$(cd "$REPO/../EFI" && pwd); else SRC_EFI="$REPO/EFI"; fi
if grep -q '<string>W00000000001</string>' "$SRC_EFI/OC/config.plist"; then
  say "No Mac identity in $SRC_EFI yet - creating one"; python3 -I "$REPO/scripts/generate_smbios.py" "$SRC_EFI/OC/config.plist"
fi

# finish_config <config.plist>: normal mode once the NVIDIA driver is installed (block the boot framebuffer driver
# so NVRMFB gets display index 0, and stop parking the driver)
finish_config() {
  local c="$1"; cp -p "$c" "$c.before-post-install-$(date +%Y%m%d-%H%M%S)"
  /usr/bin/python3 -I - "$c" <<'PY'
import plistlib, sys
p = sys.argv[1]; c = plistlib.load(open(p, 'rb'))
for b in c['Kernel']['Block']:
    if b.get('Identifier') == 'com.apple.iokit.IONDRVSupport': b['Enabled'] = True
G = '7C436110-AB2A-4BBB-A880-FE41995C9F82'
c['NVRAM']['Add'][G]['boot-args'] = ' '.join(a for a in c['NVRAM']['Add'][G]['boot-args'].split() if a != '-nvoff')
plistlib.dump(c, open(p, 'wb'))
PY
  "$OCV" "$c" | tail -1
}

if [ $DO_EFI = 1 ]; then
  say "1. OpenCore to the internal EFI partition"
  STORE=$(diskutil info / | awk -F': *' '/APFS Physical Store/{print $2}'); [ -n "$STORE" ] || STORE=$(diskutil info / | awk -F': *' '/Part of Whole/{print $2}')
  WHOLE=$(diskutil info "$STORE" | awk -F': *' '/Part of Whole/{print $2}')
  ESP=$(diskutil list "$WHOLE" | awk '$2=="EFI"{print $NF; exit}')
  [ -n "$ESP" ] || { echo "STOP: no EFI partition found on $WHOLE"; exit 1; }
  diskutil mount "$ESP" >/dev/null; MP=$(diskutil info "$ESP" | awk -F': *' '/Mount Point/{print $2}')
  echo "internal EFI partition: $ESP at $MP"
  mkdir -p "$MP/EFI"
  if [ -d "$MP/EFI/OC" ]; then
    BK="/Users/Shared/OpenCore-backup-$(date +%Y%m%d-%H%M%S)"; cp -RX "$MP/EFI/OC" "$BK"; rm -rf "$MP/EFI/OC"; echo "old EFI/OC backed up to $BK"
  fi
  NEED=$(du -sk "$SRC_EFI/OC" | cut -f1); FREE=$(df -k "$MP" | awk 'NR==2{print $4}')
  [ "$FREE" -gt $((NEED + 2048)) ] || { echo "STOP: not enough space on $ESP (${FREE} KB free, ${NEED} KB needed)"; exit 1; }
  cp -RX "$SRC_EFI/OC" "$MP/EFI/OC"; find "$MP/EFI/OC" -name '._*' -delete 2>/dev/null || true
  "$OCV" "$MP/EFI/OC/config.plist" | tail -1
  INTERNAL_CFG="$MP/EFI/OC/config.plist"
fi

if [ $DO_NV = 1 ]; then
  say "2. NullMoth NVIDIA driver 3.4.1 (downloads about 190 MB, then NVIDIA's firmware package)"
  T=$(mktemp -d /var/tmp/nullmoth.XXXX)
  curl -fL --retry 3 -o "$T/nm.tar.gz" "$NM_URL"
  echo "$NM_SHA  $T/nm.tar.gz" | shasum -a 256 -c - || { echo "STOP: download does not match the pinned SHA-256"; exit 1; }
  mkdir "$T/x"; tar -xzf "$T/nm.tar.gz" -C "$T/x"
  PK=$(dirname "$(find "$T/x" -maxdepth 3 -name install.sh -type f | head -1)")
  [ -f "$PK/install.sh" ] || { echo "STOP: install.sh not found in the package"; exit 1; }
  /bin/bash "$PK/install.sh" --payload "$PK"
  say "3. Boot config to normal mode"
  [ -n "${INTERNAL_CFG:-}" ] && finish_config "$INTERNAL_CFG"
  [ -f "$REPO/../EFI/OC/config.plist" ] && finish_config "$(cd "$REPO/../EFI/OC" && pwd)/config.plist"
fi

if [ $DO_SLEEP = 1 ]; then
  say "4. Full sleep off (screen sleep stays on)"
  pmset -a disablesleep 1 sleep 0 hibernatemode 0 standby 0; pmset -a displaysleep 5
fi

say "Done"
cat <<'MSG'
Next:
  1. If this is the first time: in the BIOS (F2) add a boot option for the internal disk with the file
     \EFI\OC\OpenCore.efi, name it "macOS", and move it to the top (README, Step 6).
  2. If macOS asks, allow the extensions in System Settings > Privacy & Security.
  3. Shut Down fully (not Restart), wait 10 seconds, turn the laptop on.
MSG
