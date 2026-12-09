#!/usr/bin/env bash
# create-test-disk-blank.sh
# Creates a blank disk image to use as the install target in QEMU tests.
# The installer should never write to the boot-media disk -- use this as the separate target.
# Usage: ./scripts/create-test-disk-blank.sh [output-image] [size-in-MiB]

set -euo pipefail

DISK_IMAGE="${1:-/tmp/uni-ventoy-install-target.img}"
DISK_SIZE_MIB="${2:-20480}"

if [[ "${DISK_IMAGE}" == /dev/* ]]; then
  echo "ERROR: Refusing to operate on a real device path."
  exit 1
fi

echo "[uni-ventoy] Creating blank install target: ${DISK_IMAGE} (${DISK_SIZE_MIB} MiB)"
dd if=/dev/zero of="${DISK_IMAGE}" bs=1M count="${DISK_SIZE_MIB}" status=progress
echo "[uni-ventoy] Done: ${DISK_IMAGE}"
