# NX769J Kernel Architecture (`SM8650` / `android14-6.1`)

## 1. Android 14 GKI 2.0 Partition Separation

On Nubia RedMagic 9 Pro (`NX769J`, Qualcomm Snapdragon 8 Gen 3 `SM8650`, codenames `pineapple` / `tiro`), Android 14 enforces the GKI 2.0 split-boot layout:

| Partition | Size | Header / Format | Contents | Modified by this project? |
| :--- | :--- | :--- | :--- | :--- |
| `boot_a` / `boot_b` | `100,663,296` bytes (`96 MiB`) | Boot Header `v4`, `4096`-byte page | Uncompressed ARM64 Linux `Image` only (no ramdisk) | **Yes** |
| `init_boot_a` / `init_boot_b` | `8,388,608` bytes (`8 MiB`) | Boot Header `v4` | Generic Android first-stage ramdisk | **No** |
| `vendor_boot_a` / `vendor_boot_b` | `100,663,296` bytes (`96 MiB`) | Vendor Boot Header `v4` | SM8650 DTB, vendor ramdisk, early `.ko` modules | **No** |
| `dtbo_a` / `dtbo_b` | `25,165,824` bytes (`24 MiB`) | DTBO | Nubia board device-tree overlays | **No** |
| `vendor_dlkm` (inside `super`) | Dynamic (`12 GiB` `super`) | `ext4` / `erofs` | Stock Nubia / Qualcomm loadable kernel modules (`.ko`) | **No** |

Because all hardware-specific drivers (Adreno GPU, display panel, cooling fan, shoulder triggers, Wi-Fi/BT, modem, audio, fingerprint, fast charging) live as loadable `.ko` modules in `vendor_boot` and `vendor_dlkm`, the GKI `Image` in `boot` must preserve **100% binary KMI/ABI compatibility** with `android14-11` (`android/abi_gki_aarch64.stg`).

## 2. Kleaf Build & Fragment Pipeline

1. `scripts/setup.sh` initializes AOSP `common-android14-6.1-2023-07` and pins `common/` to `refs/tags/android14-6.1-2023-07_r7` (`6.1.25-android14-11`).
2. `scripts/build.sh` builds a deterministic Kconfig fragment (`common/nx769j_defconfig.fragment`) from `config/nx769j_gki.fragment` and (for `ksun-susfs`) `config/ksun_susfs.fragment`, pruning any symbol not defined in the synced tree.
3. For early `6.1.25` sublevels, `scripts/build.sh` automatically applies the `6.1`-specific SUSFS compatibility adaptations (`susfs_idmap_compat.py` when `i_user_ns` is absent, `#include <trace/hooks/sched.h>` and `#include <linux/dma-buf.h>` context headers in `fs/proc/base.c`, `susfs_restore_context.py`, `susfs_fdinfo_fanotify_arity.py`, `fix_selinux_hide.py`, and `harden_kernel.py`).
4. Google Kleaf compiles `//common:kernel_aarch64` with `--config=fast` (ThinLTO) using AOSP's pinned Clang/LLD prebuilt toolchain. If an older 2023 Kleaf revision lacks `--defconfig_fragment`, `scripts/build.sh` detects this and appends the pruned fragment directly to `gki_defconfig`.
5. `scripts/verify.sh --post-build` validates ARM64 `ARMd` magic, `CONFIG_ARM64_4K_PAGES=y`, all fragment symbols, SUSFS binary presence, and invokes `scripts/abi_gate.sh` to enforce zero symbol/CRC drift against `android/abi_gki_aarch64.stg`.
