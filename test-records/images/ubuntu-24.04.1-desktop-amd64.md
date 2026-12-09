# Ubuntu Desktop 24.04.1 LTS amd64 -- ISO record

## Identity

| Field | Value |
|---|---|
| Distribution | Ubuntu Desktop |
| Release | 24.04.1 LTS (Noble Numbat) |
| Architecture | amd64 |
| Filename | ubuntu-24.04.1-desktop-amd64.iso |
| Byte size | _fill after download_ |
| SHA-256 | _fill after download_ |
| Official source URL | https://releases.ubuntu.com/24.04.1/ubuntu-24.04.1-desktop-amd64.iso |
| SHA256SUMS URL | https://releases.ubuntu.com/24.04.1/SHA256SUMS |
| SHA256SUMS.gpg URL | https://releases.ubuntu.com/24.04.1/SHA256SUMS.gpg |
| Download date | _fill after download_ |
| Signature verified | _yes / no / not available_ |

## Verification commands (run on Linux host)

```bash
# Download
wget https://releases.ubuntu.com/24.04.1/ubuntu-24.04.1-desktop-amd64.iso
wget https://releases.ubuntu.com/24.04.1/SHA256SUMS
wget https://releases.ubuntu.com/24.04.1/SHA256SUMS.gpg

# Verify GPG signature on the checksum file
gpg --keyserver hkps://keyserver.ubuntu.com --recv-keys 843938DF228D22F7B3742BC0D94AA3F0EFE21092
gpg --verify SHA256SUMS.gpg SHA256SUMS

# Verify ISO checksum
sha256sum -c SHA256SUMS --ignore-missing
```

## Handler status

| Field | Value |
|---|---|
| Handler ID | ubuntu-2404-lts-amd64-v1 |
| Boot method | casper + loopback.cfg (to be confirmed by ISO inspection) |
| Filesystem requirement | TBD -- see docs/decisions.md Decision 007 |
| GRUB modules required | iso9660, loopback, linux, initrd (+ filesystem module TBD) |
| Compatibility status | Candidate -- not yet Tested |
| Test record | _fill after Phase 1_ |

## Phase 1 test results

_Fill after Phase 1 exit criteria pass._

| Run | Date | GRUB version | Filesystem | Result | Log |
|---|---|---|---|---|---|
| 1 | | | | | |
