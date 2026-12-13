# Hardware and how each part works

Tested unit: Alienware 16 Aurora **AC16250**, Intel Core 7 240H, 32 GB RAM, NVIDIA RTX 5060 Laptop, MediaTek MT7925
Wi-Fi 7 / Bluetooth, 1 TB NVMe. SMBIOS **MacBookPro16,2**. macOS Tahoe **26.7.3 (25G342)**, OpenCore 1.0.9.

| Part | Device | Driver | Status |
|---|---|---|---|
| Graphics | NVIDIA RTX 5060 Laptop (10DE:2D19) drives the built-in screen and HDMI | NullMoth 3.4.1 (installed by `post-install.sh`) | Works: Metal 4, full resolution |
| Brightness | eDP panel, PWM backlight | NullMoth with boot-arg `nvrmacpibl=1` | Works: keys and slider |
| Intel graphics | 8086:A7AB | none | Not supported, not needed (BIOS Hybrid Graphics off) |
| Wi-Fi | MediaTek MT7925 (14C3:7925) | WTLWireless 0.15.5 AWDL build, `mtkfe=native mtknativeif=1` | Works: macOS Wi-Fi menu |
| AirDrop, Universal Clipboard | AWDL over the MT7925 | same driver, `mtkawdl=1` + BtLeDlFix | Works both ways with iPhone |
| Bluetooth | MT7925 USB 0489:E139 | WTLWirelessBt + BlueToolFixup + LegionBtFix + BtLeDlFix | Works: iPhone calls, Messages, Handoff |
| Ethernet | Realtek RTL8111 (10EC:8168) | RealtekRTL8111 | Works out of the box |
| Speakers, mic, headphones | Intel HDA 8086:51CA, Realtek ALC236 | NullMoth NMXAudio (Tahoe has no AppleHDA) | Works |
| HDMI audio | NVIDIA 10DE:22EB | NMXAudio | Works |
| HDMI video | NVIDIA | NullMoth | Works only if the screen is plugged in **before** boot |
| USB-C video | — | — | Does not work |
| Touchpad | I2C HID on 8086:51E8 | VoodooI2C + VoodooI2CHID | Works: precision touchpad, gestures |
| Keyboard, keyboard light | PS/2 | VoodooPS2Controller | Works |
| Webcam | USB 0BDA:5590 (UVC) | macOS | Works |
| Battery, charger | ACPI BAT0 / AC | ECEnabler + SMCBatteryManager | Works |
| CPU sensors | — | SMCProcessor | Works |
| USB ports | 8086:51ED + 8086:A71E | USBToolBox + UTBDefault | All physical ports work |
| SSD | NVMe | macOS | Works (NVMeFix left out on purpose) |
| Sleep | firmware has no S3 | — | **Off** (see README, Known issues) |

The other Intel chips that have no macOS driver (thermal, GNA, ISH, ME, SPI, SMBus, LPC) are not used by macOS and
cause no problems.

## Boot-args and what they are for
| Boot-arg | Purpose |
|---|---|
| `-v debug=0x100 keepsyms=1` | Verbose boot text and readable panics. Remove from `boot-args` once everything works if you want the Apple logo. |
| `-allow3d -disablegfxfirmware -igfxdvmt nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth` | NullMoth NVIDIA driver settings |
| `amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0` | Needed by the NullMoth driver (with SIP `csr-active-config` = `43 0A 00 00`) |
| `nvrmacpibl=1` | Built-in screen brightness through the firmware backlight path. If a boot ever stops at the GPU stage, remove it first. |
| `-nvoff` | **Installer mode only**: parks the NVIDIA driver. `post-install.sh` removes it. |
| `mtkfe=native mtknativeif=1` | MT7925 shows as real Wi-Fi in the macOS menu |
| `mtkawdl=1` | AirDrop / AWDL on the MT7925 |
| `-vi2c-force-polling` | Touchpad |
| `nmkbl=1` | NullMoth keyboard backlight helper |

## Installer mode vs normal mode
`EFI/OC/config.plist` ships in **installer mode**:
- `Kernel > Block > com.apple.iokit.IONDRVSupport` is **disabled**, so the firmware framebuffer gives you a screen
  while the NVIDIA driver is not installed.
- `-nvoff` is in boot-args.
- `ResizeGpuBars = -1` and `ResizeAppleGpuBars = 0`. NullMoth measured that the installer freezes with a full GPU BAR.

`post-install.sh` switches to **normal mode** after installing the NVIDIA driver: the Block entry is enabled (so the
NVIDIA framebuffer gets display index 0) and `-nvoff` is removed. If you ever reinstall macOS, use installer mode again.

## Kexts
Everything in `EFI/OC/Kexts` is loaded only on macOS 25 (Tahoe) where it is build-specific (WTLWireless, LegionBtFix,
BtLeDlFix have `MinKernel 25.0.0`, `MaxKernel 25.99.99`).
