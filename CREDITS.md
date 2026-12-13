# Credits and licences

This repo only puts together other people's work. Every component keeps its own licence. Full licence texts are in
[`licenses/`](licenses/). Nothing here is from Apple, Dell or NVIDIA. The macOS recovery image is downloaded from Apple
by OpenCore's `macrecovery.py`, and NVIDIA's GPU firmware is downloaded from NVIDIA by the NullMoth installer.

| Component | Version | Author / source | Licence |
|---|---|---|---|
| OpenCore (`OpenCore.efi`, `BOOTx64.efi`, `OpenHfsPlus`, `OpenRuntime`, `ResetNvramEntry`, `macserial`, `ocvalidate`, `macrecovery`) | 1.0.9 release | [acidanthera/OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) | BSD-3-Clause |
| Lilu, VirtualSMC (+SMCBatteryManager, SMCProcessor), RestrictEvents, BrightnessKeys, BlueToolFixup (BrcmPatchRAM), VoodooPS2Controller, ECEnabler | see `EFI/OC/Kexts` | [acidanthera](https://github.com/acidanthera), [1Revenger1/ECEnabler](https://github.com/1Revenger1/ECEnabler) | BSD-3-Clause |
| AMFIPass | 1.4.1 | [dhinakg](https://github.com/dhinakg) (from OCLP) | see upstream |
| USBToolBox + UTBDefault | 1.2.0 | [USBToolBox/kext](https://github.com/USBToolBox/kext) | MIT |
| VoodooI2C, VoodooI2CHID | 2.9.1 | [VoodooI2C/VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) | GPL-2.0 |
| RealtekRTL8111 | 2.4.2 | [Mieze/RTL8111_driver_for_OS_X](https://github.com/Mieze/RTL8111_driver_for_OS_X) | GPL-2.0 (see upstream) |
| XHCI-unsupported | 0.9.2 | [RehabMan/OS-X-USB-Inject-All](https://github.com/RehabMan/OS-X-USB-Inject-All) | see upstream |
| **WTLWireless** (MT7925 Wi-Fi + Bluetooth firmware loader), **AirDrop/AWDL build** | 0.15.5 + AWDL, commit `05331d4` | [watchthelight-labs/WTLWireless](https://github.com/watchthelight-labs/WTLWireless); AWDL by [KSLengYu/WTLWireless](https://github.com/KSLengYu/WTLWireless) (`awdl-full-test`, PR #17) | ISC; parts BSD-3-Clause-Clear; MediaTek firmware under `licenses/LICENCE.mediatek` |
| **WTLLegionBtFix** (`LegionBtFix.kext`) | 0.3.0 | [watchthelight-labs](https://github.com/watchthelight-labs) | GPL-2.0 |
| **BtLeDlFix** | 1.4.0 | [thanhnndev/mt7925-macos](https://github.com/thanhnndev/mt7925-macos) `kexts/BtLeDlFix` | BSD-3-Clause-Clear |
| **NullMoth NVIDIA driver** (downloaded by `post-install.sh`), `NullMothSafe.efi`, `NMKbdBacklight.kext` | 3.4.1 | [nullmoth/nvidia-macos-driver](https://github.com/nullmoth/nvidia-macos-driver) | PolyForm Noncommercial 1.0.0 |
| ACPI tables (`EFI/OC/ACPI/SSDT-*.aml`) | — | Dortania/acidanthera samples adapted for this laptop | BSD-3-Clause |

Required Notice: Copyright (c) 2026 NullMoth Systems (https://nullmothsystems.com)

The NullMoth parts may only be used and shared **non-commercially** (see `licenses/NullMoth-LICENSE-PolyForm-Noncommercial-1.0.0.txt`).
GPL-2.0 components are unmodified upstream binaries. Their source is at the linked repositories.
The two locally built kexts (WTLWireless AWDL build and BtLeDlFix) can be rebuilt from source with [`docs/BUILDING.md`](docs/BUILDING.md).
