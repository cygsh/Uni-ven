# Boot proof plan

This document tracks the full boot-path proof for uni-ventoy v0.1.

## ISO download and verification procedure

### Step 1: Download

Download from the official release source only. See `test-records/images/ubuntu-24.04.1-desktop-amd64.md` for the exact URLs.

Do not use a mirror unless you can verify the checksum against the official SHA256SUMS file signed by the Ubuntu CD signing key.

### Step 2: Verify GPG signature on SHA256SUMS

```bash
gpg --keyserver hkps://keyserver.ubuntu.com --recv-keys 843938DF228D22F7B3742BC0D94AA3F0EFE21092
gpg --verify SHA256SUMS.gpg SHA256SUMS
```

Expected: `Good signature from "Ubuntu CD Image Automatic Signing Key (2012H) <cdimage@ubuntu.com>"`

If the signature does not verify, do not proceed. Re-download SHA256SUMS and SHA256SUMS.gpg.

### Step 3: Verify ISO checksum

```bash
sha256sum -c SHA256SUMS --ignore-missing
```

Expected: `ubuntu-24.04.1-desktop-amd64.iso: OK`

Record the SHA-256 value and byte size in the ISO record file.

### Step 4: Post-copy verification (after copying to USB)

```bash
sha256sum /path/to/usb/ISO/ubuntu-24.04.1-desktop-amd64.iso
```

Compare with the recorded SHA-256. Also compare byte size with `stat --format="%s"`. A mismatch means the copy is incomplete or corrupt -- do not mark the image ready.

## ISO inspection checklist

_See docs/decisions.md Decision 010 and Section 5.3 of the plan. Fill after download on Linux host._

## Boot-path proof log

_Fill after Phase 1 runs._

## ISO inspection checklist

Run these steps on the downloaded ISO before writing any boot entry. Record results in `test-records/images/ubuntu-24.04.1-desktop-amd64.md`.

### 1. List top-level ISO contents

```bash
isoinfo -l -i ubuntu-24.04.1-desktop-amd64.iso | head -60
# or
iso-read -i ubuntu-24.04.1-desktop-amd64.iso -e /README.diskdefines -o /dev/stdout
```

### 2. Check for loopback.cfg

```bash
isoinfo -i ubuntu-24.04.1-desktop-amd64.iso -x /boot/grub/loopback.cfg
```

If present and usable, prefer it over a hand-written stanza (Section 5.3).
Record: present / absent / present but unsuitable.

### 3. Identify kernel and initramfs paths

```bash
isoinfo -l -i ubuntu-24.04.1-desktop-amd64.iso | grep -E '\.(efi|img|vmlinuz|initrd)'
```

Record exact paths -- needed for the GRUB stanza if loopback.cfg is absent.

### 4. Inspect initramfs for ISO discovery mechanism

```bash
# Extract initramfs (Ubuntu uses a split initramfs)
unmkinitramfs /path/to/initramfs /tmp/initramfs-out
grep -r "iso-scan\|findiso\|live-media\|CDLABEL\|casper" /tmp/initramfs-out/scripts/ 2>/dev/null | head -40
```

Record: which kernel parameter triggers ISO discovery and which filesystems the scripts accept.
This is the critical step -- the parameter must match what the initramfs actually implements.

### 5. Record required kernel parameters

Based on initramfs inspection, record the exact parameters needed.
Ubuntu/casper typically uses: `boot=casper iso-scan/filename=/ISO/ubuntu-24.04.1-desktop-amd64.iso quiet splash`
Do NOT copy this blindly -- verify it matches the actual initramfs scripts.

### 6. Check ISO size

```bash
stat --format="%s %n" ubuntu-24.04.1-desktop-amd64.iso
```

Record byte size for post-copy verification.
