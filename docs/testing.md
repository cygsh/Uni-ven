# Testing environment record

Fill this in on the Linux development host before beginning Phase 0 experiments.
Each field is required before Phase 0 exits.

## Host system

| Field | Value |
|---|---|
| Distribution | _e.g. Arch Linux, kernel 6.x_ |
| Kernel version | |
| Desktop environment | |
| Architecture | x86-64 |

## Tool versions

| Tool | Package | Version | Notes |
|---|---|---|---|
| grub-install | grub or grub2 | | record exact version and build flags if possible |
| grub-mkimage | grub or grub2 | | must match grub-install |
| qemu-system-x86_64 | qemu-full (Arch) / qemu-system-x86 (Debian) | | |
| OVMF firmware | edk2-ovmf (Arch) / ovmf (Debian) | | record path to OVMF_CODE.fd |
| fdisk / gdisk | util-linux / gptfdisk | | |
| mkfs.fat | dosfstools | | |
| mkfs.ext4 | e2fsprogs | | |
| mkfs.exfat | exfatprogs or exfat-utils | | note which is available |
| isoinfo / isoread | cdrtools or genisoimage | | for ISO inspection |
| lsinitrd / unmkinitramfs | mkinitcpio (Arch) / initramfs-tools (Debian) | | for initramfs inspection |
| sha256sum | coreutils | | |
| blkid | util-linux | | |
| losetup | util-linux | | |

## QEMU invocation (fill after first working run)

Record the exact working command in scripts/run-uefi-test.sh.

| Parameter | Value |
|---|---|
| OVMF_CODE path | |
| OVMF_VARS path (disposable copy) | |
| Virtual USB disk attachment flag | -drive if=none,...,id=usbdisk -device usb-storage,drive=usbdisk |
| USB controller | usb-ehci or xhci |
| RAM | -m 2048 (minimum for live ISO) |
| Display | -display gtk or -display vnc |

## ISO under test

| Field | Value |
|---|---|
| Distribution | Ubuntu Desktop amd64 |
| Release | _TBD -- fill in Phase 0 task 6_ |
| Filename | |
| Byte size | |
| SHA-256 | |
| Source URL | |
| Download date | |
| Signature verified | yes / no / not available |

## Filesystem candidates

| Filesystem | GRUB can read | initramfs can find ISO | Full boot reached | Notes |
|---|---|---|---|---|
| ext4 | | | | |
| exFAT | | | | |
| NTFS | optional | | | |

Fill after Phase 0 experiments (tasks 11-12).

## QEMU test procedure

### One-time setup

1. Install QEMU and OVMF on the Linux host (see Tool versions table above).
2. Record OVMF_CODE and OVMF_VARS paths in the Tool versions table.
3. Set environment variables:
   ```bash
   export OVMF_CODE=/usr/share/edk2/x64/OVMF_CODE.fd      # Arch path
   # export OVMF_CODE=/usr/share/OVMF/OVMF_CODE_4M.fd      # Debian/Ubuntu path
   export OVMF_VARS_TEMPLATE=/usr/share/edk2/x64/OVMF_VARS.fd
   ```

### Full boot test sequence

```bash
# 1. Create the uni-ventoy test disk (ext4 data partition)
sudo ./scripts/create-test-disk.sh /tmp/uv-boot.img 4096

# 2. Install GRUB EFI files (once GRUB build is pinned in Phase 0)
sudo ./scripts/install-to-test-disk.sh /tmp/uv-boot.img

# 3. Mount data partition and copy ISO
LOOP=$(sudo losetup --find --show --partscan /tmp/uv-boot.img)
sleep 1
sudo mount "${LOOP}p2" /mnt
sudo cp /path/to/ubuntu-24.04.1-desktop-amd64.iso /mnt/ISO/
sudo umount /mnt
sudo losetup -d "${LOOP}"

# 4. Create blank install target
./scripts/create-test-disk-blank.sh /tmp/uv-install-target.img 20480

# 5. Verify disk layout
sudo ./scripts/verify-test-disk.sh /tmp/uv-boot.img

# 6. Launch QEMU
./scripts/run-uefi-test.sh /tmp/uv-boot.img /tmp/uv-install-target.img
```

### Per-run checklist

- [ ] Fresh disposable UEFI variable store (run-uefi-test.sh handles this automatically)
- [ ] Install target disk is blank (never reuse a partially initialized disk without inspection)
- [ ] Serial output captured (redirected to stdio by default)
- [ ] Result recorded in test-records/

### Phase 1 repeatability requirement

Run the full sequence 10 times from clean state. Record each run:

| Run | Date | GRUB version | Filesystem | ISO SHA-256 match | initramfs found ISO | Live env reached | Log file |
|---|---|---|---|---|---|---|---|
| 1 | | | | | | | |
| 2 | | | | | | | |
| 3 | | | | | | | |
| 4 | | | | | | | |
| 5 | | | | | | | |
| 6 | | | | | | | |
| 7 | | | | | | | |
| 8 | | | | | | | |
| 9 | | | | | | | |
| 10 | | | | | | | |
