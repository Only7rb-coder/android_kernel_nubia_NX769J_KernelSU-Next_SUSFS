# SUSFS `v2.4.0` Technical Integration Notes (`NX769J` / `android14-6.1`)

## Scope & Transparency Notice

SUSFS (`simonpunk/susfs4ksu`, branch `gki-android14-6.1`, `v2.4.0`) is integrated here strictly as an upstream filesystem/procfs namespace-isolation kernel extension paired with KernelSU-Next (`pershoot/KernelSU-Next`, `dev-susfs`).

- **No `/proc/config.gz` spoofing:** `CONFIG_IKCONFIG_PROC=y` reports the real compiled kernel configuration.
- **No NoMount or third-party evasion bundles:** Excluded to keep the patch surface auditable and ABI-clean.
- **Intended scope:** Documentation covers kernel hooks, Kconfig switches, and KMI safety only; this project does not provide guides or tools to bypass banking security, anti-cheat, DRM, or platform attestation enforcement.

## Enabled Kconfig Switches (`config/ksun_susfs.fragment`)

| Kconfig Symbol | Value | Technical Role |
| :--- | :---: | :--- |
| `CONFIG_KSU` | `y` | Built-in KernelSU-Next driver |
| `CONFIG_KSU_SUSFS` | `y` | Enables SUSFS core hooks (`fs/susfs.c`) |
| `CONFIG_KSU_SUSFS_SUS_SU` | `y` | Inline syscall hooks instead of runtime kprobes |
| `CONFIG_KSU_SUSFS_SUS_PATH` | `y` | Path-level VFS lookup filtering |
| `CONFIG_KSU_SUSFS_SUS_MOUNT` | `y` | Mount namespace entry filtering |
| `CONFIG_KSU_SUSFS_SUS_KSTAT` | `y` | `kstat` metadata reporting hooks |
| `CONFIG_KSU_SUSFS_TRY_UMOUNT` | `y` | Unmount helper for non-privileged app namespaces |
| `CONFIG_KSU_SUSFS_SPOOF_UNAME` | `y` | Optional `uname` hook support |
| `CONFIG_KSU_SUSFS_SPOOF_CMDLINE_OR_BOOTCONFIG` | `y` | Optional `/proc/cmdline` / bootconfig hook support |
| `CONFIG_KSU_SUSFS_OPEN_REDIRECT` | `y` | Controlled VFS `open` redirect hook |
| `CONFIG_KSU_SUSFS_HIDE_KSU_SUSFS_SYMBOLS` | `y` | Restricts internal KSU/SUSFS symbol visibility in `/proc/kallsyms` |

## `android14-6.1` Sublevel Compatibility Helpers

Because `NX769J`'s verified stock baseline is early `6.1.25` (`android14-6.1-2023-07_r7`), `scripts/build.sh` automatically applies four audited adaptation steps before compilation:
1. `patches/susfs_guard_priority_helpers.py` — Guards duplicate priority helpers in `fs/susfs.c`.
2. `patches/susfs_idmap_compat.py` — Adapts `i_user_ns()` calls when the synced `6.1.x` tree predates `mnt_idmap` changes.
3. Context includes in `fs/proc/base.c` (`<trace/hooks/sched.h>` for `6.1.<=25`, `<linux/dma-buf.h>` for `6.1.<=141`) + `patches/susfs_restore_context.py` so `50_add_susfs_in_gki-android14-6.1.patch` applies cleanly with zero `.rej` files.
4. `patches/susfs_fdinfo_fanotify_arity.py` + `patches/fix_selinux_hide.py` + `patches/harden_kernel.py` — Normalizes `show_fdinfo` arity, SELinux visibility, and static safety checks without altering any exported KMI struct ABI.
