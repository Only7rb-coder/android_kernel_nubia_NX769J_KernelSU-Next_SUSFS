# Third-Party Notices and License Attributions

This project distributes build scripts, kernel configuration fragments, patch helpers, and an AnyKernel3 installer template under the **GNU General Public License v2.0 (`GPL-2.0-only`)** to remain fully compliant with the Linux kernel license. All upstream components fetched or vendored retain their original copyright holders and licenses.

---

## 1. Linux Kernel & Android Common Kernel (GKI `android14-6.1`)
- **Upstream:** https://android.googlesource.com/kernel/common (`common-android14-6.1-2023-07`, tag `android14-6.1-2023-07_r7`)
- **Build System:** Google Kleaf (`https://android.googlesource.com/kernel/build`)
- **License:** `GPL-2.0-only` (Linux kernel) / `Apache-2.0` (Kleaf / AOSP build tooling)

## 2. KernelSU-Next
- **Upstream:** https://github.com/KernelSU-Next/KernelSU-Next and https://github.com/pershoot/KernelSU-Next (`dev-susfs` branch, pinned commit `9629ddc1f9575f8bf3e46608e6228ca161b0ded4`)
- **Authors:** KernelSU-Next maintainers, tiann (KernelSU), and pershoot (SUSFS integration branch)
- **License:** `GPL-2.0-only` (kernel driver) / `GPL-3.0` (userspace manager, distributed separately)

## 3. SUSFS for KernelSU (`susfs4ksu`)
- **Upstream:** https://gitlab.com/simonpunk/susfs4ksu (`gki-android14-6.1`, pinned commit `84b95fd9aa1e653a8a876ccfb7ef47cff4e47586`, `v2.4.0`) and coexistence patches from https://gitlab.com/pershoot/susfs4ksu (`6387756d64b3ab9ececefc4523627a9ee05a7519`, `161c058fed5544a6573d87124f346dadd5c4962d`)
- **Author:** simonpunk
- **License:** `GPL-2.0-only`

## 4. AnyKernel3
- **Upstream:** https://github.com/osm0sis/AnyKernel3
- **Author:** Chris Renshaw (`osm0sis`)
- **Vendored Files:** `anykernel3/tools/ak3-core.sh`, `anykernel3/tools/magiskboot`, `anykernel3/META-INF/com/google/android/update-binary`
- **License:** `GPL-3.0-or-later` / `GPL-2.0` compatible installer tooling (magiskboot from Magisk, `GPL-3.0`)

## 5. GKI Fragment & Patch Compatibility Helpers
- **Reference:** WildKernels `GKI_KernelSU_SUSFS` (`https://github.com/WildKernels/GKI_KernelSU_SUSFS`)
- **Files:** `patches/append_fragment.py`, `patches/verify_fragment.py`, `patches/susfs_guard_priority_helpers.py`, `patches/susfs_idmap_compat.py`, `patches/susfs_restore_context.py`, `patches/susfs_fdinfo_fanotify_arity.py`, `patches/fix_selinux_hide.py`
- **License:** `GPL-2.0-only`

## 6. Device Partition Reference
- **Reference:** `nubia-sm8650-devs/android_device_nubia_sm8650-common` (`BoardConfigCommon.mk`) for verified SM8650 / `NX769J` partition sizes and boot header parameters.
