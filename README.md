# macOS Tahoe on the Alienware 16 Aurora (AC16250)

A ready OpenCore EFI and step-by-step guide to install **macOS 26 Tahoe** on the **Alienware 16 Aurora AC16250**
(Intel Core 200H series + NVIDIA RTX 50 Laptop + MediaTek MT7925), with graphics acceleration, Wi-Fi, Bluetooth,
AirDrop, sound and brightness working.

Author: **Mohamed A.Taha**

> Unofficial hobby project, not affiliated with Apple, Dell or NVIDIA. Back up your data first. You install it at your own risk.
> Tested on one AC16250 (Core 7 240H, RTX 5060, MT7925) with macOS Tahoe **26.7.3 (25G342)**. Other CPU/GPU/Wi-Fi
> options of this model are untested.

## What works
✅ NVIDIA graphics with Metal (RTX 5060) · ✅ brightness keys · ✅ Wi-Fi (native menu) · ✅ AirDrop and iPhone copy-paste ·
✅ Bluetooth, iPhone calls, Messages, Handoff · ✅ speakers, mic, headphones · ✅ HDMI video and sound · ✅ touchpad gestures ·
✅ keyboard and keyboard light · ✅ webcam · ✅ battery and charging · ✅ all USB ports · ✅ Ethernet

## Known issues
- **No sleep.** The firmware has no S3 sleep, and the NVIDIA driver leaves the screen black after waking
  ([nullmoth #617](https://github.com/nullmoth/nvidia-macos-driver/issues/617)). `post-install.sh` turns full sleep off.
  Screen sleep still works.
- **HDMI works only if the screen is connected before turning the laptop on.** USB-C video does not work.
- **Bluetooth can disappear after several restarts.** Use **Shut Down** instead of Restart, then turn it on again.
- **macOS updates can break Wi-Fi, Bluetooth and AirDrop** until their drivers are updated. Check the projects in
  [CREDITS.md](CREDITS.md) before updating. The recovery download gives you the newest Tahoe Apple offers, which may
  be newer than the tested 26.7.3.

## You need
- An Alienware 16 Aurora **AC16250** and its charger
- A USB stick of 16 GB or more (it is not erased by the scripts, but you format it in Step 1)
- Internet. An **Ethernet cable** helps, since Ethernet works from the first boot
- Windows (the laptop's own) or a Mac to prepare the stick. On Windows: **Python 3** from
  [python.org](https://www.python.org/downloads/) (tick "Add python.exe to PATH")
- Free disk space for macOS (100 GB or more recommended)

## Step 1. Format the USB stick as FAT32
- **Windows:** sticks up to 32 GB: File Explorer > right-click the stick > Format > FAT32. Bigger sticks: use
  [Rufus](https://rufus.ie) with "Boot selection: Non bootable", "File system: FAT32".
- **Mac:** Disk Utility > the stick > Erase > Format **MS-DOS (FAT)**, Scheme **GUID Partition Map**.

## Step 2. Make the installer stick
Download this repo (green **Code** button > Download ZIP, then unzip), open the folder, then:
- **Windows** (PowerShell in the repo folder):
  ```
  powershell -ExecutionPolicy Bypass -File scripts\make-usb-windows.ps1
  ```
- **Mac:**
  ```
  bash scripts/make-usb-mac.sh /Volumes/<USB name>
  ```
The script copies the EFI, creates a unique Mac serial for your laptop, downloads macOS Tahoe recovery from Apple
(about 1 GB) and copies this repo to the stick as `AC16250-macOS` for Step 6.

## Step 3. BIOS settings
Restart and press **F2**:
- **Hybrid Graphics: Off**, so the NVIDIA GPU drives the built-in screen. Required.
- **Secure Boot: Off**.
- Storage mode **AHCI/NVMe**, not RAID / Intel VMD. If Windows is installed in RAID mode, look up how to switch it safely
  first, or Windows will not start.

## Step 4. Make space for macOS (if you keep Windows)
Windows > Disk Management > right-click the Windows partition > **Shrink Volume**, and leave the space **unallocated**.

## Step 5. Install macOS
1. Plug in the stick, power on, press **F12**, choose the USB stick (UEFI).
2. In the OpenCore menu choose the **macOS Base System / recovery** entry. Text scrolls by (verbose mode); that is normal.
3. **Disk Utility** > View > Show All Devices. Format the free space (or a partition you made) as **APFS**, name it e.g. `macOS`.
   Do not erase the whole disk if you keep Windows.
4. Close Disk Utility > **Reinstall macOS Tahoe** > choose the `macOS` volume. The laptop restarts several times.
   Each time, choose **macOS Installer** in the OpenCore menu, and at the end your `macOS` volume. This takes 30–60 minutes.
5. Finish the macOS setup assistant. You can skip the Apple Account until Step 6 is done.

The screen runs at basic resolution until Step 6. That is expected.

## Step 6. After installing (once)
Connect Ethernet (or Wi-Fi in the menu bar), open **Terminal** and run:
```
sudo bash /Volumes/<USB name>/AC16250-macOS/post-install/post-install.sh
```
The script:
- copies OpenCore to the laptop's internal EFI partition (Windows' boot files are left alone), so the stick is no longer needed
- downloads and installs the **NullMoth NVIDIA driver** (graphics, brightness, HDMI) and its sound driver
- switches the boot config from installer mode to normal mode
- turns full sleep off

Then:
1. **BIOS boot entry** (first time only): F2 > Boot Configuration > **Add Boot Option**. Choose the internal disk's EFI
   partition and the file `\EFI\OC\OpenCore.efi`, name it `macOS`, and move it to the top. OpenCore's menu then lets
   you choose macOS or Windows at every start.
2. Allow the extensions in **System Settings > Privacy & Security** if macOS asks.
3. **Shut Down** fully, wait 10 seconds, turn the laptop on.

Check: **About This Mac** shows the RTX 5060 and Metal. The brightness keys, Wi-Fi menu, Bluetooth and sound work.
Now sign in with your Apple Account for iCloud, iMessage and AirDrop.

Optional: `bash extras/trackpad-and-pointer.sh` sets three-finger drag, double-tap-and-drag and a larger pointer.

## Repo layout
| Path | What |
|---|---|
| `EFI/` | OpenCore 1.0.9 EFI for this laptop (installer mode, placeholder serials) |
| `scripts/` | `make-usb-windows.ps1`, `make-usb-mac.sh`, `generate_smbios.py` |
| `post-install/post-install.sh` | Step 6 |
| `tools/` | OpenCore's `macserial`, `ocvalidate` (macOS/Windows/Linux) and `macrecovery` |
| `extras/` | Optional settings; scripts to rebuild the two locally built kexts |
| `docs/` | [Hardware and boot-args](docs/HARDWARE.md), [Troubleshooting](docs/TROUBLESHOOTING.md), [Building](docs/BUILDING.md) |
| `licenses/`, `CREDITS.md` | Who made each part and under which licence |

## Privacy
The serial numbers made in Step 2 are yours. Do not post your `config.plist` publicly. Keep a copy of your EFI
folder: reusing it after a reinstall keeps iMessage and iCloud recognising the same Mac.

## Credits
Everything here is the work of the OpenCore/acidanthera, NullMoth, watchthelight-labs, KSLengYu, thanhnndev, VoodooI2C
and USBToolBox projects. See [CREDITS.md](CREDITS.md). The NullMoth parts are licensed for **non-commercial** use only.
