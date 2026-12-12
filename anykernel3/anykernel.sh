### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers
## Adapted for Nubia RedMagic 9 Pro (NX769J / NX769S / SM8650 / pineapple / tiro) — Android 14 GKI 6.1

### AnyKernel setup
properties() { '
kernel.string=NX769J Android 14 GKI 6.1 (KernelSU-Next + SUSFS)
do.devicecheck=0
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
do.check_boot_version=0
device.name1=NX769J
device.name2=NX769S
device.name3=pineapple
device.name4=tiro
device.name5=REDMAGIC 9 Pro
device.name6=nx769j
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
keycheck.timeout=10
'; } # end properties

### AnyKernel install
## Android 14 GKI 2.0 partition layout on NX769J (SM8650):
##   boot_a/b        -> Header v4, 96 MiB, uncompressed ARM64 Image (no ramdisk) [TARGET]
##   init_boot_a/b   -> Generic Android ramdisk (8 MiB) [UNTOUCHED]
##   vendor_boot_a/b -> DTB + vendor ramdisk + early modules (96 MiB) [UNTOUCHED]
##   dtbo_a/b        -> Device tree overlays (24 MiB) [UNTOUCHED]
block=boot
is_slot_device=auto
ramdisk_compression=auto
patch_vbmeta_flag=auto
no_magisk_check=1

. tools/ak3-core.sh

running_kver="$(cat /proc/version | awk '{print $3}')"
kver_short="$(printf '%s' "$running_kver" | awk -F'-' '{print $1}')"
dev_model="$(getprop ro.product.model 2>/dev/null || true)"
dev_name="$(getprop ro.product.device 2>/dev/null || true)"
dev_platform="$(getprop ro.board.platform 2>/dev/null || true)"
active_slot="$(getprop ro.boot.slot_suffix 2>/dev/null || true)"

ui_print " "
ui_print "  Device   : ${dev_model:-unknown} (${dev_name:-unknown} / ${dev_platform:-unknown})"
ui_print "  Slot     : ${active_slot:-auto}"
ui_print "  Running  : ${running_kver:-unknown}"

if [ -f "$AKHOME/build_info.txt" ]; then
  while IFS= read -r line; do
    ui_print "  $line"
  done < "$AKHOME/build_info.txt"
fi

# Strictly enforce GKI 6.1 compatibility
case "$kver_short" in
  6.1.*)
    ui_print "  GKI 6.1  : OK ($kver_short)"
    ;;
  *)
    abort "  ERROR: Running kernel ($kver_short) is not GKI 6.1.x! Aborting to prevent bootloop."
    ;;
esac

# Check KMI generation parity (android14-11)
running_kmi="$(printf '%s' "$running_kver" | sed -n 's/.*-\(android14-[0-9][0-9]*\).*/\1/p')"
target_kmi="$(grep -ao 'Linux version 6\.1\.[0-9]*-android14-[0-9]*' "$AKHOME/Image" 2>/dev/null | head -n1 | sed -n 's/.*-\(android14-[0-9][0-9]*\).*/\1/p' || true)"
if [ -n "$running_kmi" ] && [ -n "$target_kmi" ] && [ "$running_kmi" != "$target_kmi" ]; then
  ui_print "  WARNING  : Running KMI ($running_kmi) != Image KMI ($target_kmi)!"
  ui_print "             Stock vendor .ko modules require matching KMI generation."
fi

case "${dev_name}:${dev_platform}:${dev_model}" in
  *NX769J*|*NX769S*|*nx769j*|*nx769s*|*pineapple*|*tiro*|*9\ Pro*|*9S\ Pro*)
    ui_print "  Target   : RedMagic 9 Pro (NX769J / SM8650) verified"
    ;;
  *)
    ui_print "  WARNING  : Non-NX769J prop detected; proceeding only because GKI 6.1.x matched."
    ;;
esac

# Automatic backup of original active boot partition before writing
backup_dir=""
for candidate in /sdcard/Download /data/media/0/Download /tmp; do
  if [ -d "$candidate" ] && [ -w "$candidate" ]; then
    backup_dir="$candidate"
    break
  fi
done
if [ -n "$backup_dir" ] && [ -e "$block" ]; then
  backup_file="${backup_dir}/NX769J_backup_boot${active_slot}_$(date +%Y%m%d_%H%M%S).img"
  ui_print "  Backup   : Saving stock boot partition to $backup_file"
  if dd if="$block" of="$backup_file" bs=4096 2>/dev/null; then
    ui_print "  Backup   : OK ($(wc -c < "$backup_file" 2>/dev/null || echo '?') bytes)"
  else
    ui_print "  WARNING  : Could not write automatic backup to $backup_file (ensure you have a PC backup!)"
  fi
fi

split_boot

if [ -f "$SPLITIMG/ramdisk.cpio" ]; then
  ui_print "  Mode     : Boot image with ramdisk -> unpack_ramdisk + write_boot"
  unpack_ramdisk
  write_boot
else
  ui_print "  Mode     : Pure GKI v4 boot (ramdisk in init_boot) -> flash_boot"
  flash_boot
fi

ui_print " "
ui_print "  Done! Reboot system and open KernelSU-Next Manager."
ui_print "  Recovery : If bootloop occurs, flash your backed-up boot.img via:"
ui_print "             fastboot flash boot${active_slot:-_a} <backup_boot.img>"
ui_print "  Repo     : https://github.com/Only7rb-coder/android_kernel_nubia_NX769J_KernelSU-Next_SUSFS"
ui_print " "
