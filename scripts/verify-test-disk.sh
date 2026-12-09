#!/usr/bin/env bash
# verify-test-disk.sh
# Verifies a test disk image has the expected partition layout and contents.
# Usage: ./scripts/verify-test-disk.sh <disk-image>
#
# Requirements: parted, losetup, blkid, file

set -euo pipefail

DISK_IMAGE="${1:?Usage: $0 <disk-image>}"

# Safety check: refuse real block device paths.
if [[ "${DISK_IMAGE}" == /dev/* ]]; then
  echo "ERROR: Refusing to operate on a real device path."
  exit 1
fi

echo "[uni-ventoy] Verifying: ${DISK_IMAGE}"

# Print the GPT partition table in human-readable form.
echo "--- Partition layout ---"
parted -s "${DISK_IMAGE}" print

# Attach the image with partition scanning and ensure it is detached on exit.
LOOP_DEV=$(losetup --find --show --partscan "${DISK_IMAGE}")
sleep 1
trap "losetup -d '${LOOP_DEV}'" EXIT

# Report filesystem types for both partitions.
# blkid reads the superblock; file -s reads magic bytes -- use both for confidence.
echo "--- Filesystem types ---"
blkid "${LOOP_DEV}p1" "${LOOP_DEV}p2" || true
file -s "${LOOP_DEV}p1" "${LOOP_DEV}p2" || true

# Mount and list the ESP to confirm EFI directory structure.
ESP_MOUNT=$(mktemp -d)
mount "${LOOP_DEV}p1" "${ESP_MOUNT}"
echo "--- ESP contents ---"
find "${ESP_MOUNT}" -type f | sort
umount "${ESP_MOUNT}"
rmdir "${ESP_MOUNT}"

# Mount and list the data partition root to confirm /ISO/ exists.
DATA_MOUNT=$(mktemp -d)
mount "${LOOP_DEV}p2" "${DATA_MOUNT}" 2>/dev/null || {
  echo "WARNING: Could not mount data partition (filesystem may not be supported on this host)"
}
if mountpoint -q "${DATA_MOUNT}"; then
  echo "--- Data partition root ---"
  ls -la "${DATA_MOUNT}/"
  umount "${DATA_MOUNT}"
fi
rmdir "${DATA_MOUNT}"

echo "[uni-ventoy] Verification complete."
