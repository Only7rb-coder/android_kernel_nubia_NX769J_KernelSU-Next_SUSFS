#!/usr/bin/env python3
"""Adapt the scripts/kallsyms.c hunks in 50_add_susfs_in_gki-android14-6.1.patch
when building early android14-6.1 sublevels (e.g., 6.1.25) that predate the
--lto-clang option in scripts/kallsyms.c.

Idempotent: does nothing if scripts/kallsyms.c already contains --lto-clang.
Usage: susfs_kallsyms_compat.py <patch_file> <common_dir>
"""

import os
import sys


def main() -> None:
    if len(sys.argv) != 3:
        sys.exit(f"Usage: {sys.argv[0]} <patch_file> <common_dir>")

    patch_path, common_dir = sys.argv[1], sys.argv[2]
    ks_path = os.path.join(common_dir, "scripts", "kallsyms.c")
    if not os.path.isfile(ks_path) or not os.path.isfile(patch_path):
        return

    ks_src = open(ks_path, encoding="utf-8").read()
    if "--lto-clang" in ks_src:
        print("[*] scripts/kallsyms.c already has --lto-clang; no patch adaptation needed")
        return

    patch_src = open(patch_path, encoding="utf-8").read()
    changed = False

    old_h1 = (
        '-\t\t\t"[--base-relative] [--lto-clang] in.map > out.S\\n");\n'
        '+\t\t\t"[--base-relative] [--lto-clang] [--ksu-susfs-symbol-hide] in.map > out.S\\n");'
    )
    new_h1 = (
        '-\t\t\t"[--base-relative] in.map > out.S\\n");\n'
        '+\t\t\t"[--base-relative] [--ksu-susfs-symbol-hide] in.map > out.S\\n");'
    )
    if old_h1 in patch_src:
        patch_src = patch_src.replace(old_h1, new_h1, 1)
        changed = True

    old_h4 = (
        ' \t\t\t{"base-relative",   no_argument, &base_relative,   1},\n'
        ' \t\t\t{"lto-clang",       no_argument, &lto_clang,       1},\n'
        '+\t\t\t{"ksu-susfs-symbol-hide",  no_argument, &ksu_susfs_symbol_hide,     1},\n'
        ' \t\t\t{},'
    )
    new_h4 = (
        ' \t\t\t{"base-relative",   no_argument, &base_relative,   1},\n'
        '+\t\t\t{"ksu-susfs-symbol-hide",  no_argument, &ksu_susfs_symbol_hide,     1},\n'
        ' \t\t\t{},'
    )
    if old_h4 in patch_src:
        # Also adjust hunk line count from 6,7 -> 5,6 if present
        patch_src = patch_src.replace("@@ -1423,6 +1955,7 @@", "@@ -1423,5 +1955,6 @@", 1)
        patch_src = patch_src.replace(old_h4, new_h4, 1)
        changed = True

    if changed:
        with open(patch_path, "w", encoding="utf-8") as fh:
            fh.write(patch_src)
        print("[+] Adapted scripts/kallsyms.c hunks in SUSFS patch for pre---lto-clang 6.1 tree")


if __name__ == "__main__":
    main()
