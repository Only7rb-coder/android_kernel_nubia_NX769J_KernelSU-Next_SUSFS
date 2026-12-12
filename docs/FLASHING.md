# Flashing & Recovery Guide — Nubia RedMagic 9 Pro (`NX769J`)

> **Warning:** This kernel is **Experimental** (compiled & ABI-verified in CI; not yet hardware-tested on physical NX769J devices). Unlocked bootloader required. Always keep a verified copy of your stock `boot_a` and `boot_b` images on a PC before flashing.

## 1. Pre-Flight Verification

On your phone (ADB shell or terminal):
```bash
uname -r
getprop ro.boot.slot_suffix
getprop ro.product.device
```
Confirm:
- `uname -r` starts with `6.1.` and contains `-android14-11-`.
- Note your active slot (`_a` or `_b`).

## 2. Back Up Stock `boot` Partition

Using an existing root shell or custom recovery:
```bash
SLOT="$(getprop ro.boot.slot_suffix)"
dd if="/dev/block/by-name/boot${SLOT}" of="/sdcard/Download/stock_boot${SLOT}.img" bs=4096
sha256sum "/sdcard/Download/stock_boot${SLOT}.img"
```
Copy `stock_boot_a.img` / `stock_boot_b.img` to your PC via `adb pull`.

## 3. Recommended Method: AnyKernel3 ZIP

1. Verify the downloaded file against `SHA256SUMS.txt`.
2. Flash `AK3_NX769J_Android14_<ver>_KSUN_SUSFS.zip` via custom recovery (TWRP/OrangeFox) or Kernel Flasher.
3. The installer:
   - Verifies the running kernel is `6.1.x` (aborts otherwise).
   - Writes an automatic backup of your current `boot` partition to `/sdcard/Download/NX769J_backup_boot*.img`.
   - Replaces **only** the kernel `Image` inside `boot` without touching `init_boot`, `vendor_boot`, or `dtbo`.
4. Reboot and install/open **KernelSU-Next Manager `v3.4.2`** (matching `UAPI v5`).

## 4. Alternative Method: Fastboot `boot.img` (Advanced)

Only use `boot_NX769J_Android14_<ver>_KSUN_SUSFS.img` if your device uses a pure GKI v4 `boot` partition without an embedded ramdisk:
```bash
fastboot getvar current-slot
fastboot flash boot_a boot_NX769J_Android14_<ver>_KSUN_SUSFS.img   # or boot_b
fastboot reboot
```
**Never** flash this image to `init_boot`, `vendor_boot`, or `dtbo`.

## 5. Post-Flash Verification

```bash
uname -r
lsmod | head -n 20        # verify stock vendor .ko modules loaded cleanly
dmesg | grep -iE 'ksu|susfs|failed|taint' | head -n 40
```

## 6. Recovery from Bootloop

Hold Volume Down + Power (or run `adb reboot bootloader`) to enter fastboot, then restore your stock `boot` backup:
```bash
fastboot flash boot_a stock_boot_a.img   # match your active slot
fastboot reboot
```
If the active slot fails to boot, you can also switch slots temporarily (`fastboot set_active other`) if the inactive slot still holds stock firmware.
