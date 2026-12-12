# Android 14 GKI 6.1 Kernel for Nubia RedMagic 9 Pro (`NX769J`)

> **Status: Experimental — Compiled & ABI-Verified in CI; Untested on Physical Hardware**
>
> This repository builds a **pure GKI 2.0 `android14-6.1`** kernel (`4K` pages, `Header v4`) with **KernelSU-Next** and **SUSFS `v2.4.0`** for the **Nubia RedMagic 9 Pro (`NX769J` / `NX769S`, Qualcomm SM8650 `pineapple` / `tiro`)**. Compilation and zero-drift KMI/ABI parity pass in CI, while physical hardware boot verification on stock RedMagic OS has not yet been performed. Back up your stock `boot_a` and `boot_b` partitions before flashing.

[![Build NX769J GKI 6.1 Kernel](https://github.com/Only7rb-coder/android_kernel_nubia_NX769J_KernelSU-Next_SUSFS/actions/workflows/build.yml/badge.svg)](https://github.com/Only7rb-coder/android_kernel_nubia_NX769J_KernelSU-Next_SUSFS/actions/workflows/build.yml)
![License: GPL-2.0](https://img.shields.io/badge/License-GPL--2.0--only-blue.svg)
![Target: NX769J](https://img.shields.io/badge/Device-RedMagic%209%20Pro%20(NX769J)-red.svg)
![Kernel: android14-6.1](https://img.shields.io/badge/GKI-android14--6.1%20(4K)-green.svg)

---

## Hardware & Firmware Baseline

| Property | Verified Value |
| :--- | :--- |
| **Device** | Nubia RedMagic 9 Pro (`NX769J`) / RedMagic 9S Pro (`NX769S`) |
| **SoC / Platform** | Qualcomm Snapdragon 8 Gen 3 (`SM8650`, `pineapple` / `tiro`) |
| **GKI Family** | `android14-6.1` (`4K` page size, `CONFIG_ARM64_4K_PAGES=y`) |
| **Stock GKI Baseline** | `6.1.25-android14-11-g71b43c3e005a-ab10734328` (`android14-6.1-2023-07_r7`, commit `71b43c3e005a`) |
| **ABI Oracle** | `android/abi_gki_aarch64.stg` (KMI generation `11`) |
| **Boot Partition** | `boot_a` / `boot_b` — `100,663,296` bytes (`96 MiB`), Boot Header `v4`, pure uncompressed `Image` (no ramdisk) |
| **Untouched Partitions** | `init_boot` (`8 MiB`), `vendor_boot` (`96 MiB`), `dtbo` (`24 MiB`), `recovery` (`100 MiB`), `super` (`12 GiB`) |
| **Toolchain** | AOSP Prebuilt Clang / LLD via Google Kleaf (`--config=fast`, ThinLTO) |

---

## Pinned Component Revisions

All external components are pinned to exact commit SHAs for reproducible builds:

| Component | Repository & Branch | Pinned Commit | Notes |
| :--- | :--- | :--- | :--- |
| **AOSP GKI Kernel** | `android.googlesource.com/kernel/common` (`common-android14-6.1-2023-07`) | `android14-6.1-2023-07_r7` (`71b43c3e005a`) | Exact `6.1.25-android14-11` stock baseline |
| **KernelSU-Next** | `pershoot/KernelSU-Next` (`dev-susfs`) | `9629ddc1f957` | Post-`v3.4.2` with SUSFS v2.4.0 hooks; `KERNEL_SU_UAPI_VERSION=5` for official Manager `v3.4.2` |
| **SUSFS** | `simonpunk/susfs4ksu` (`gki-android14-6.1`) | `84b95fd9aa1e` (`v2.4.0`) | Plus 2 audited coexistence cherry-picks (`6387756d`, `161c058f`) from `pershoot/susfs4ksu` |
| **AnyKernel3 Core** | `osm0sis/AnyKernel3` | Vendored core tools (`ak3-core.sh`, `magiskboot`) | Slot-aware, strict `6.1.*` check, automatic stock `boot` backup |

---

## Architecture & Design Principles

1. **Zero-Drift KMI / ABI Parity (`scripts/abi_gate.sh`):** Every build checks `Module.symvers` against AOSP's `android/abi_gki_aarch64.stg`. Any missing exported symbol or CRC mismatch fails the build immediately, protecting stock Nubia SM8650 `vendor_boot` and `vendor_dlkm` `.ko` modules (Wi-Fi, display, cooling fan, touch triggers, modem, audio).
2. **Inline-Hook KernelSU-Next + SUSFS:** `CONFIG_KSU=y` with `CONFIG_KSU_SUSFS=y` and `CONFIG_KSU_SUSFS_SUS_SU=y` disables runtime kprobes (`CONFIG_KPROBES` not needed for syscall hooks) and compiles hooks statically without mutating exported kernel struct layouts.
3. **Transparent Kernel Configuration:** `/proc/config.gz` (`CONFIG_IKCONFIG_PROC=y`) remains authentic and un-spoofed. NoMount and third-party stealth/evasion patches are intentionally excluded.
4. **Hardened Kernel Hygiene (`patches/harden_kernel.py`):** Fixes uninitialized locals, `strscpy` truncation hazards, missing `rcu_read_lock` guards, and pointer checks introduced by out-of-tree patches without weakening SELinux or disabling Android security mitigations.
5. **Strict Device Isolation:** Both `scripts/setup.sh` and `scripts/build.sh` reject non-`NX769J`/`NX769S` targets, and `anykernel3/anykernel.sh` aborts if the running kernel is not `6.1.x`.

---

## Quick Start (Local Build)

Requirements: Ubuntu 22.04/24.04 x86_64, `>= 60 GB` free disk space, `>= 16 GB` RAM + swap, and standard host build tools (`bc bison build-essential curl flex git jq libelf-dev libssl-dev lz4 perl python3 zip`).

```bash
git clone https://github.com/Only7rb-coder/android_kernel_nubia_NX769J_KernelSU-Next_SUSFS.git
cd android_kernel_nubia_NX769J_KernelSU-Next_SUSFS

# 1. Static validation
./scripts/verify.sh --static

# 2. Full reproducible build (sync -> patch -> Kleaf ThinLTO compile -> ABI gate -> package)
./scripts/build.sh --device NX769J --patch-level 2023-07 --variant ksun-susfs

# Optional: build Vanilla GKI (no KernelSU-Next / SUSFS) for A/B diagnostics
./scripts/build.sh --device NX769J --patch-level 2023-07 --variant vanilla --skip-sync

# Clean dist/ (add --all to also remove work/)
./scripts/clean.sh
```

Outputs are placed in `./dist/`:
- `AK3_NX769J_Android14_<ver>_KSUN_SUSFS.zip` — AnyKernel3 flashable installer (recommended)
- `boot_NX769J_Android14_<ver>_KSUN_SUSFS.img` — Pure GKI v4 `boot.img` (`96 MiB`, AVB hash footer)
- `Image_NX769J_<ver>_KSUN_SUSFS.gz` — Compressed ARM64 kernel `Image`
- `build-reports/abi-gate.txt` — Zero-drift ABI verification report
- `SHA256SUMS.txt` — Cryptographic checksums for all packaged outputs

---

## Flashing & Recovery Summary

> **Never flash a `boot` image or AnyKernel3 zip onto `init_boot`, `vendor_boot`, or `dtbo`.** On Android 14 GKI 2.0 (SM8650), `boot` contains only the uncompressed kernel `Image`; ramdisk lives in `init_boot` and vendor DTB/modules live in `vendor_boot`.

1. Verify `uname -r` on your NX769J reports `6.1.x-android14-11-...`.
2. Back up your stock `boot_a` and `boot_b` images to a PC before flashing.
3. Flash `AK3_NX769J_*.zip` via custom recovery or Kernel Flasher (also automatically writes a stock `boot` backup to `/sdcard/Download` before flashing).
4. **Recovery if bootloop occurs:** Reboot to bootloader (`adb reboot bootloader` or hardware keys) and restore your stock image:
   ```bash
   fastboot flash boot_a stock_boot_a.img   # match your active slot
   fastboot reboot
   ```

Detailed guides:
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — SM8650 GKI 2.0 partition map, Kleaf pipeline, and KMI architecture
- [docs/BUILD.md](docs/BUILD.md) — Local & GitHub Actions build options, caching, and overrides
- [docs/FLASHING.md](docs/FLASHING.md) — Step-by-step backup, flashing, verification, and slot recovery
- [docs/SUSFS.md](docs/SUSFS.md) — Technical SUSFS v2.4.0 hook inventory and scope notice

---

## Status & Known Limitations

- **Compilation Status:** Built and verified via GitHub Actions CI (`android14-6.1-2023-07_r7`, `6.1.25-android14-11`).
- **ABI Gate Status:** Enforced zero-drift (`0` missing symbols, `0` CRC mismatches) against `android/abi_gki_aarch64.stg`.
- **Hardware Testing Status:** **Untested on physical NX769J hardware.** Hardware features (display, Wi-Fi, 5G modem, cooling fan, shoulder triggers, fingerprint, charging, audio) depend on stock vendor `.ko` modules loading cleanly against KMI `android14-11` and must be confirmed on device before any `Stable` designation.
- **Target Alignment:** Default `2023-07` (`6.1.25`) matches the verified RedMagic 9 Pro stock Android 14 firmware baseline. If your firmware runs a newer `android14-6.1` security patch level, select the matching `--patch-level` in `workflow_dispatch` or `scripts/build.sh`.

---

## License & Upstream Credits

This repository is licensed under the **GNU General Public License v2.0 (`GPL-2.0-only`)** — see [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for complete copyright notices and upstream attributions (Linux Kernel, AOSP Common Kernel & Kleaf, KernelSU-Next, SUSFS, AnyKernel3, and WildKernels patch helpers).
