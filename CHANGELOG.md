# Changelog

All notable changes to `android_kernel_nubia_NX769J_KernelSU-Next_SUSFS` are documented here.

## [v0.1.0-alpha.1] — Initial Experimental Release

### Added
- Independent Android 14 GKI 6.1 (`android14-6.1`) build system targeting Nubia RedMagic 9 Pro (`NX769J` / `NX769S`, SM8650 `pineapple` / `tiro`).
- Pinned stock GKI baseline `android14-6.1-2023-07_r7` (`6.1.25-android14-11-g71b43c3e005a-ab10734328`).
- KernelSU-Next (`pershoot/KernelSU-Next@9629ddc1f957`, `dev-susfs`) with `KERNEL_SU_UAPI_VERSION=5` compatibility for official Manager `v3.4.2`.
- SUSFS `v2.4.0` (`simonpunk/susfs4ksu@84b95fd9aa1e`, `gki-android14-6.1`) with coexistence cherry-picks (`6387756d`, `161c058f`) and early-6.1 sublevel compatibility helpers (`susfs_idmap_compat.py`, `fs/proc/base.c` context includes, `susfs_fdinfo_fanotify_arity.py`).
- Static hardening script (`patches/harden_kernel.py`) and SELinux visibility fix (`patches/fix_selinux_hide.py`).
- Strict zero-drift KMI/ABI gate (`scripts/abi_gate.sh`) against `android/abi_gki_aarch64.stg`.
- Pure GKI Header v4 `boot.img` packer (`scripts/mkbootimg_v4.py`, `96 MiB` AVB hash footer) and slot-aware AnyKernel3 installer (`anykernel3/anykernel.sh`) with automatic stock `boot` backup and strict `6.1.*` kernel guard.
- Independent GitHub Actions CI/CD workflow (`.github/workflows/build.yml`) with Bazel cache management and automated GitHub Pre-release publication.
- Complete documentation (`README.md`, `THIRD_PARTY_NOTICES.md`, `docs/{ARCHITECTURE,BUILD,FLASHING,SUSFS}.md`).

### Status
- **Build:** Automated in GitHub Actions CI.
- **Hardware:** Experimental / untested on physical NX769J hardware.
