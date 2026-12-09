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
