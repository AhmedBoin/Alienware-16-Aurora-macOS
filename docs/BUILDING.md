# Rebuilding the two locally built kexts

Every other kext is an unmodified upstream release. These two were compiled from source because no release has them yet.

## WTLWireless with AirDrop (AWDL)
- Source: [KSLengYu/WTLWireless](https://github.com/KSLengYu/WTLWireless), branch `awdl-full-test`, commit `05331d4`.
  Upstream PR: watchthelight-labs/WTLWireless#17.
- Build on macOS Tahoe: `bash extras/build/build-wtlwireless-awdl.sh`
- Built with `ABI=25G332`. That is the only Tahoe build with AWDL headers, and it works on 25G342 (the build's link check
  passed against the 25G342 kernel collection).
- When the official WTLWireless release ships AWDL, use it instead (same file name `WTLWireless.kext`, keep `mtkawdl=1`).

## BtLeDlFix 1.4.0
- Source: [thanhnndev/mt7925-macos](https://github.com/thanhnndev/mt7925-macos) `kexts/BtLeDlFix`.
- Build: `bash extras/build/build-btledlfix.sh` (Lilu 1.7.2 headers, acidanthera MacKernelSDK).
- It patches `/usr/sbin/bluetoothd` in memory by byte pattern. After a macOS update, the script's last step
  (`btledl-check.py`) tells you whether all four macOS 26 patterns still match.
