#!/usr/bin/env bash
# Safely clean build outputs (dist/) and optionally the synced AOSP workspace (--all) for NX769J.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${WORK_DIR:-$REPO_ROOT/work}"
OUT_DIR="${OUT_DIR:-$REPO_ROOT/dist}"
CLEAN_ALL="false"

usage() {
  cat <<'EOF'
Usage: scripts/clean.sh [options]

Options:
  --work-dir <path>  Workspace directory (default: ./work)
  --out-dir <path>   Output artifacts directory (default: ./dist)
  --all              Also remove the synced AOSP GKI workspace (work/)
  -h, --help         Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --work-dir) WORK_DIR="$2"; shift 2 ;;
    --out-dir) OUT_DIR="$2"; shift 2 ;;
    --all) CLEAN_ALL="true"; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "ERROR: Unknown option: $1" >&2; usage; exit 2 ;;
  esac
done

[ -d "$OUT_DIR" ] && { echo "[*] Removing $OUT_DIR"; rm -rf "$OUT_DIR"; } || echo "[*] Output directory already clean: $OUT_DIR"
if [ "$CLEAN_ALL" = "true" ]; then
  [ -d "$WORK_DIR" ] && { echo "[*] Removing $WORK_DIR"; rm -rf "$WORK_DIR"; } || echo "[*] Workspace directory already clean: $WORK_DIR"
fi
echo "[+] Cleanup complete."
