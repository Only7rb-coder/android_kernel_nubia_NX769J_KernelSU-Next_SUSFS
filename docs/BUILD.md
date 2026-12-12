# Building the NX769J Android 14 GKI 6.1 Kernel

## Host Prerequisites

- **OS:** Ubuntu 22.04 / 24.04 x86_64 (or Debian-based Linux)
- **CPU / RAM:** `>= 4` cores, `>= 16 GB` RAM (add `16 GB` swap on 16 GB machines for ThinLTO linking)
- **Disk:** `>= 60 GB` free space for AOSP GKI `repo` sync and Bazel output base
- **Packages:**
  ```bash
  sudo apt-get update
  sudo apt-get install -y bc bison build-essential ccache curl flex git jq libelf-dev libssl-dev lz4 perl python3 zip
  ```

## Local Build Commands

```bash
# Default: 2023-07 stock baseline (6.1.25-android14-11), KernelSU-Next + SUSFS v2.4.0
./scripts/build.sh --device NX769J --patch-level 2023-07 --variant ksun-susfs

# Build Vanilla GKI (no root/SUSFS) reusing the already-synced workspace
./scripts/build.sh --device NX769J --patch-level 2023-07 --variant vanilla --skip-sync

# Build a newer Android 14 6.1 security patch level
./scripts/build.sh --device NX769J --patch-level 2024-10 --variant ksun-susfs

# Override KernelSU-Next or SUSFS pins to track upstream HEAD
./scripts/build.sh --device NX769J --ksu-commit latest --susfs-commit latest

# Clean dist/ only, or dist/ + work/
./scripts/clean.sh
./scripts/clean.sh --all
```

## GitHub Actions CI/CD

Navigate to **Actions -> Build NX769J GKI 6.1 Kernel (KernelSU-Next + SUSFS) -> Run workflow** to build on demand with selectable `os_patch_level`, `variant` (`ksun-susfs`, `vanilla`, or `both`), `ksu_uapi_version`, optional commit overrides, and automatic GitHub Pre-release publishing.

Pushing a version tag matching `v*` (e.g., `v0.1.0-alpha.1`) automatically triggers validation, compilation, zero-drift ABI gating, and Pre-release publication with `SHA256SUMS.txt` and `abi-gate-*.txt`.
