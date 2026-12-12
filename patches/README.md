# NX769J (`android14-6.1`) Patch & Compatibility Helpers

All scripts in this directory are deterministic, idempotent, and fail loudly on unexpected upstream drift.

| Script | Purpose | Provenance |
|---|---|---|
| `append_fragment.py` | Merges Kconfig fragments cleanly into the Kleaf defconfig fragment and prunes undeclared symbols. | Adapted from `WildKernels/GKI_KernelSU_SUSFS` |
| `verify_fragment.py` | Verifies every requested Kconfig option in the fragment survived Kleaf's `olddefconfig` resolution. | Adapted from `WildKernels/GKI_KernelSU_SUSFS` |
| `susfs_guard_priority_helpers.py` | Wraps `susfs_switch_to_ksu_domain()` and `susfs_restore_creds()` under `#ifdef CONFIG_KSU_SUSFS_PRIORITY_UID_FILTER` to avoid `-Werror=unused-function`. | Adapted from `WildKernels/GKI_KernelSU_SUSFS` |
| `susfs_idmap_compat.py` | Adapts `fs/susfs.c` `i_user_ns()` call sites to `&init_user_ns` when building on early `6.1.x` sublevels without `i_user_ns()`. | Adapted from `WildKernels/GKI_KernelSU_SUSFS` |
| `susfs_restore_context.py` | Restores `#include <trace/hooks/*.h>` patch context lines dropped by newer GKI sublevels before applying `50_add_susfs_in_gki-android14-6.1.patch`. | Adapted from `WildKernels/GKI_KernelSU_SUSFS` |
| `susfs_fdinfo_fanotify_arity.py` | Aligns `fanotify_fdinfo()` callback signature with the 3-argument `show_fdinfo()` hook when present. | Adapted from `WildKernels/GKI_KernelSU_SUSFS` |
| `fix_selinux_hide.py` | Fixes Clang `-Wpointer-bool-conversion` and external linkage in `selinux_hide.c` under GKI `CONFIG_WERROR=y`. | NX769J / GKI Clang compatibility |
| `harden_kernel.py` | Fixes `fsnotify_mark` slab leak & error-path group cleanup in `fs/susfs.c`, plus `uts_sem` locking race and negative-fd close guard in KernelSU-Next `supercall.c`. | Source audit safety fix |
