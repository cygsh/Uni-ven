#!/usr/bin/env bash
# install-to-test-disk.sh
# Installs GRUB EFI files onto a test disk image created by create-test-disk.sh.
# Usage: ./scripts/install-to-test-disk.sh <disk-image>
#
# Requirements: losetup, mount, grub-install (pinned build), cp
# Run as root. Never run against a real disk device.

set -euo pipefail

DISK_IMAGE="${1:?Usage: $0 <disk-image>}"
BOOT_ASSETS_DIR="${BOOT_ASSETS_DIR:-./boot/grub}"

# Safety check: refuse real block device paths.
if [[ "${DISK_IMAGE}" == /dev/* ]]; then
  echo "ERROR: Refusing to operate on a real device path."
  exit 1
fi

echo "[uni-ventoy] Installing GRUB EFI to: ${DISK_IMAGE}"

# Attach the image and ensure it is detached on exit.
LOOP_DEV=$(losetup --find --show --partscan "${DISK_IMAGE}")
echo "[uni-ventoy] Loop device: ${LOOP_DEV}"
trap "losetup -d '${LOOP_DEV}'" EXIT

# Give udev time to create the partition nodes.
sleep 1

ESP_DEV="${LOOP_DEV}p1"

# Mount the EFI System Partition.
ESP_MOUNT=$(mktemp -d)
mount "${ESP_DEV}" "${ESP_MOUNT}"

# Ensure the mount is released on exit before the loop device is detached.
trap "umount '${ESP_MOUNT}'; rmdir '${ESP_MOUNT}'; losetup -d '${LOOP_DEV}'" EXIT

# Create the EFI directory tree expected by the UEFI removable-media fallback path.
# BOOTX64.EFI at EFI/BOOT/ is the path UEFI firmware scans when no NVRAM entry is set.
mkdir -p "${ESP_MOUNT}/EFI/BOOT"
mkdir -p "${ESP_MOUNT}/boot/grub/handlers"

# TODO: copy pinned GRUB EFI binary and modules once built in Phase 0.
# Phase 0 task: pin the exact GRUB version and build it reproducibly.
# When ready, uncomment and adjust the paths below:
#   cp "${BOOT_ASSETS_DIR}/BOOTX64.EFI" "${ESP_MOUNT}/EFI/BOOT/BOOTX64.EFI"
#   cp -r "${BOOT_ASSETS_DIR}/modules/" "${ESP_MOUNT}/boot/grub/"

# Copy the GRUB configuration file from the boot assets directory.
cp "${BOOT_ASSETS_DIR}/grub.cfg" "${ESP_MOUNT}/boot/grub/grub.cfg"

echo "[uni-ventoy] GRUB config installed. EFI binary: TODO (Phase 0 task 10 -- pin GRUB build first)"

# Trap handles umount and losetup -d on exit.
echo "[uni-ventoy] Done."
