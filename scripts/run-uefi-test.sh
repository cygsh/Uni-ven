#!/usr/bin/env bash
# run-uefi-test.sh
# Launches a QEMU/OVMF test of a uni-ventoy disk image.
# Usage: ./scripts/run-uefi-test.sh <disk-image> [install-target-image]
#
# Requirements: qemu-system-x86_64, OVMF firmware (set OVMF_CODE and OVMF_VARS_TEMPLATE)
# The UEFI variable store is copied to a temp file each run so state does not persist.
#
# Environment variables:
#   OVMF_CODE            Path to OVMF_CODE.fd (read-only firmware)
#   OVMF_VARS_TEMPLATE   Path to OVMF_VARS.fd template (copied per run)
#   QEMU_RAM             RAM in MiB (default 2048)
#   QEMU_DISPLAY         Display mode: gtk, sdl, vnc=:1, none (default gtk)
#
# Example:
#   OVMF_CODE=/usr/share/edk2/x64/OVMF_CODE.fd \
#   OVMF_VARS_TEMPLATE=/usr/share/edk2/x64/OVMF_VARS.fd \
#   ./scripts/run-uefi-test.sh /tmp/uni-ventoy-test.img

set -euo pipefail

DISK_IMAGE="${1:?Usage: $0 <disk-image> [install-target]}"
INSTALL_TARGET="${2:-}"

# Firmware paths must be provided; fail fast with a clear message if missing.
OVMF_CODE="${OVMF_CODE:?Set OVMF_CODE to path of OVMF_CODE.fd}"
OVMF_VARS_TEMPLATE="${OVMF_VARS_TEMPLATE:?Set OVMF_VARS_TEMPLATE to path of OVMF_VARS.fd}"

QEMU_RAM="${QEMU_RAM:-2048}"
QEMU_DISPLAY="${QEMU_DISPLAY:-gtk}"

# Copy the UEFI variable store to a temp file so each test run starts clean.
# OVMF writes boot entries and other state to the vars store; a shared file
# would accumulate stale NVRAM entries across runs and invalidate test results.
VARS_COPY=$(mktemp --suffix=.fd)
cp "${OVMF_VARS_TEMPLATE}" "${VARS_COPY}"
trap "rm -f '${VARS_COPY}'" EXIT

echo "[uni-ventoy] OVMF_CODE:  ${OVMF_CODE}"
echo "[uni-ventoy] VARS copy:  ${VARS_COPY}"
echo "[uni-ventoy] Disk image: ${DISK_IMAGE}"
echo "[uni-ventoy] RAM:        ${QEMU_RAM} MiB"
echo "[uni-ventoy] Display:    ${QEMU_DISPLAY}"

# Build the QEMU argument array incrementally so each logical block is clear.
QEMU_ARGS=(
  qemu-system-x86_64

  # KVM acceleration for realistic boot timing; remove -enable-kvm if unavailable.
  -enable-kvm
  -m "${QEMU_RAM}"
  -cpu host
  -smp 2

  # OVMF UEFI firmware split into read-only code and read-write vars.
  # pflash is required by OVMF; plain -bios won't expose the variable store.
  -drive "if=pflash,format=raw,readonly=on,file=${OVMF_CODE}"
  -drive "if=pflash,format=raw,file=${VARS_COPY}"

  # uni-ventoy disk attached as USB mass storage to match real USB boot.
  # Using qemu-xhci (USB 3) + usb-storage places the disk on the USB bus,
  # which is how UEFI will see a real USB stick.
  -drive "if=none,id=usbdisk,format=raw,file=${DISK_IMAGE}"
  -device qemu-xhci,id=xhci
  -device usb-storage,bus=xhci.0,drive=usbdisk

  # Serial console on stdio lets GRUB and kernel log appear in the terminal.
  # Useful for headless CI runs (combine with QEMU_DISPLAY=none).
  -serial stdio

  -display "${QEMU_DISPLAY}"
)

# Optional second disk as an install target (simulate writing to a destination drive).
# Safety: refuse real device paths — only image files are permitted here.
if [[ -n "${INSTALL_TARGET}" ]]; then
  if [[ "${INSTALL_TARGET}" == /dev/* ]]; then
    echo "ERROR: Refusing to attach a real device as install target."
    exit 1
  fi
  # Attach as virtio-blk so the guest OS sees it as a separate internal disk,
  # distinct from the USB boot device.
  QEMU_ARGS+=(
    -drive "if=none,id=installdisk,format=raw,file=${INSTALL_TARGET}"
    -device virtio-blk-pci,drive=installdisk
  )
  echo "[uni-ventoy] Install target: ${INSTALL_TARGET}"
fi

echo "[uni-ventoy] Launching QEMU..."
"${QEMU_ARGS[@]}"
