# Troubleshooting

**Black screen during the installer or the first boots**
- You are probably in normal mode without the NVIDIA driver. Use the stick's `config.plist` unchanged (installer mode).
- Check the BIOS: Hybrid Graphics must be **Off**.

**Boot stops at the NVIDIA / GPU stage after the driver is installed**
- In the OpenCore menu choose **"1401: Start once without NVIDIA driver"**, then remove `nvrmacpibl=1` from
  `NVRAM > Add > 7C436110-... > boot-args` in `EFI/OC/config.plist` on the internal EFI partition.
- To remove the driver completely use **"1401: Remove NVIDIA driver"**.

**Bluetooth missing (no controller, or Bluetooth will not turn on)**
- The MT7925 Bluetooth half disappears after several warm restarts. **Shut Down** fully, wait 10 seconds, power on.

**iPhone cannot find the Mac for AirDrop / copy-paste does not work**
- Wi-Fi and Bluetooth on, same Apple Account on both, Handoff on.
- `ifconfig awdl0` must exist. If not, check `mtkawdl=1` in boot-args.
- `sysctl debug.btledlfix` should show `len26=1 advsets=1 randaddr=1 resend=1`. If any is 0, macOS's `bluetoothd`
  changed. Run `python3 -I` on `btledl-check.py` from [thanhnndev/mt7925-macos](https://github.com/thanhnndev/mt7925-macos) `tools/`.

**HDMI shows nothing**
- Plug the monitor in and turn it on **before** turning the laptop on.

**No sound**
- System Settings > Sound > Output: choose **Realtek ALC236 (Internal Analog)**. macOS sometimes picks HDMI first.

**iMessage / FaceTime / iCloud refuse to sign in**
- The config still has placeholder serials. Run `python3 scripts/generate_smbios.py <path to the config.plist on the internal EFI>`, then restart.

**Wi-Fi shows only as Ethernet, or no Wi-Fi menu**
- Your macOS build is newer than the driver's allow-list (tested on 25G342). Check the
  [WTLWireless releases](https://github.com/watchthelight-labs/WTLWireless/releases). Ethernet still works meanwhile.

**Change a config setting safely**
- Mount the internal EFI partition (`sudo diskutil mount disk0s1`), edit `EFI/OC/config.plist`, then check it:
  `tools/ocvalidate/ocvalidate /Volumes/EFI/EFI/OC/config.plist` (the volume name may differ, e.g. "NO NAME").
