#!/usr/bin/env python3
"""Give the OpenCore config this laptop's own Mac identity (serial, board serial, UUID, ROM).

The config in this repo ships with OpenCore's placeholder values. macOS installs and runs with them, but iCloud,
iMessage, FaceTime and AirDrop need a unique identity. This script runs OpenCore's macserial for MacBookPro16,2 and
writes new values into the config. It does nothing if the config already has real values (use --force to replace).

Usage:  python3 scripts/generate_smbios.py [path/to/config.plist] [--force]
Keep the generated values private and reuse the same config after a reinstall, so Apple services see the same Mac.
"""
import os
import platform
import plistlib
import secrets
import subprocess
import sys
import uuid

MODEL = "MacBookPro16,2"
PLACEHOLDER_SERIAL = "W00000000001"


def macserial_path(repo):
    d = os.path.join(repo, "tools", "macserial")
    name = {"Windows": "macserial.exe", "Darwin": "macserial", "Linux": "macserial.linux"}.get(platform.system())
    if not name:
        sys.exit("unsupported system: " + platform.system())
    p = os.path.join(d, name)
    if platform.system() != "Windows":
        os.chmod(p, 0o755)
    return p


def main():
    repo = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    force = "--force" in sys.argv
    cfg = args[0] if args else os.path.join(repo, "EFI", "OC", "config.plist")
    with open(cfg, "rb") as f:
        c = plistlib.load(f)
    g = c["PlatformInfo"]["Generic"]
    if g.get("SystemSerialNumber") != PLACEHOLDER_SERIAL and not force:
        print("This config already has a serial number; nothing changed (use --force to replace it).")
        return
    out = subprocess.run([macserial_path(repo), "-m", MODEL, "-g", "-n", "1"], capture_output=True, text=True, check=True).stdout
    line = [l for l in out.splitlines() if "|" in l][0]
    serial, mlb = [x.strip() for x in line.split("|")[:2]]
    g["SystemProductName"] = MODEL
    g["SystemSerialNumber"] = serial
    g["MLB"] = mlb
    g["SystemUUID"] = str(uuid.uuid4()).upper()
    rom = bytearray(secrets.token_bytes(6))
    rom[0] = (rom[0] & 0xFC) | 0x02  # locally administered, unicast
    g["ROM"] = bytes(rom)
    with open(cfg, "wb") as f:
        plistlib.dump(c, f)
    print("New Mac identity written to", cfg)
    print("  Model:", MODEL, " Serial:", serial)
    print("Optional: check https://checkcoverage.apple.com - the serial should NOT be valid (not a real Mac's).")


if __name__ == "__main__":
    main()
