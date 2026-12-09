#!/usr/bin/env bash
# create-test-disk.sh
# Creates a disposable GPT virtual disk image for filesystem experiments and boot testing.
# Usage: ./scripts/create-test-disk.sh [output-image] [size-in-MiB]
# Example: ./scripts/create-test-disk.sh /tmp/test-disk.img 2048
#
# Requirements: dd, parted, mkfs.fat, mkfs.ext4 (or mkfs.exfat), losetup, kpartx (or partprobe)
# Run as root or with sufficient privileges for losetup.
# NEVER run against a real disk device -- this formats the image destructively.

set -euo pipefail

DISK_IMAGE="${1:-/tmp/uni-ventoy-test.img}"
DISK_SIZE_MIB="${2:-4096}"
ESP_SIZE_MIB=512

echo "[uni-ventoy] Creating test disk image: ${DISK_IMAGE} (${DISK_SIZE_MIB} MiB)"

# Safety check: refuse if the target looks like a real block device
if [[ "${DISK_IMAGE}" == /dev/* ]]; then
  echo "ERROR: Refusing to operate on a real device path: ${DISK_IMAGE}"
  echo "       Pass a .img file path, not a /dev/ path."
  exit 1
fi

# Create the raw image filled with zeros.
# bs=1M count=DISK_SIZE_MIB gives a sparse-friendly zeroed image of exactly the requested size.
dd if=/dev/zero of="${DISK_IMAGE}" bs=1M count="${DISK_SIZE_MIB}" status=progress

# Write a GPT partition table with two partitions:
#   partition 1 — EFI System Partition (ESP): 512 MiB, FAT32, esp flag on
#   partition 2 — Data partition: remainder of the disk
# 1MiB start aligns partitions to erase-block boundaries (parted default alignment).
parted -s "${DISK_IMAGE}" \
  mklabel gpt \
  mkpart ESP fat32 1MiB "${ESP_SIZE_MIB}MiB" \
  set 1 esp on \
  mkpart DATA 512MiB 100%

echo "[uni-ventoy] Partition table created."

# Attach the image as a loop device.
# --partscan tells the kernel to scan for partitions so /dev/loopNp1, /dev/loopNp2 appear.
LOOP_DEV=$(losetup --find --show --partscan "${DISK_IMAGE}")
echo "[uni-ventoy] Loop device: ${LOOP_DEV}"

# Ensure the loop device is detached even if a later step fails.
trap "losetup -d '${LOOP_DEV}'" EXIT

# Give udev a moment to create the partition device nodes.
sleep 1

ESP_DEV="${LOOP_DEV}p1"
DATA_DEV="${LOOP_DEV}p2"

# Format the ESP as FAT32 with the label UNIVENTOY.
# -F 32 forces FAT32 (not FAT12/FAT16); required by UEFI spec for the ESP.
mkfs.fat -F 32 -n "UNIVENTOY" "${ESP_DEV}"
echo "[uni-ventoy] ESP formatted as FAT32."

# Format the data partition.
# Default is ext4; set DATA_FS=exfat to test exFAT compatibility with GRUB.
DATA_FS="${DATA_FS:-ext4}"
if [[ "${DATA_FS}" == "exfat" ]]; then
  mkfs.exfat -n "UVDATA" "${DATA_DEV}"
  echo "[uni-ventoy] Data partition formatted as exFAT."
elif [[ "${DATA_FS}" == "ext4" ]]; then
  mkfs.ext4 -L "UVDATA" "${DATA_DEV}"
  echo "[uni-ventoy] Data partition formatted as ext4."
else
  echo "ERROR: Unsupported DATA_FS value: ${DATA_FS}. Use ext4 or exfat."
  exit 1
fi

# Mount the data partition, create the /ISO/ directory, then unmount.
# The ISO directory is where users will drop .iso files in the final product.
MOUNT_DIR=$(mktemp -d)
mount "${DATA_DEV}" "${MOUNT_DIR}"
mkdir -p "${MOUNT_DIR}/ISO"
umount "${MOUNT_DIR}"
rmdir "${MOUNT_DIR}"
echo "[uni-ventoy] /ISO/ directory created on data partition."

# The trap above will detach the loop device on exit.
echo "[uni-ventoy] Done. Test image: ${DISK_IMAGE}"
echo "  To use with ext4:  ./scripts/create-test-disk.sh /tmp/test.img 4096"
echo "  To use with exfat: DATA_FS=exfat ./scripts/create-test-disk.sh /tmp/test.img 4096"
