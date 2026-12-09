# Compatibility records and ISO checksum verification

## Two-phase checksum verification

ISO integrity is verified at two separate points, as required by Section 5.4 of the plan.

### Phase A: Before an ISO is accepted as a tested image (download verification)

1. Download only from the official source URL recorded in the ISO record file.
2. Verify GPG signature on the official SHA256SUMS file.
3. Run `sha256sum -c SHA256SUMS --ignore-missing` to confirm ISO checksum.
4. Record exact SHA-256, byte size, source URL, and download date in the ISO record.
5. Do not mark an image Tested if its checksum does not match the official value.

### Phase B: After an ISO is copied to the USB data partition (copy verification)

```bash
# Calculate SHA-256 of the copied file
sha256sum /path/to/usb/ISO/ubuntu-24.04.1-desktop-amd64.iso

# Compare byte size
stat --format="%s" /path/to/usb/ISO/ubuntu-24.04.1-desktop-amd64.iso
```

Compare both values against the recorded download checksum and byte size.

- Mismatch: do not mark the image ready. Report as "Corrupt or Incomplete".
- Match: proceed to compatibility check.

### When to re-verify

Re-run Phase B verification whenever:
- An ISO file is replaced or overwritten
- The ISO filename changes (file may have been swapped)
- A prior compatibility record exists but the file has changed

The application must not use the filename alone to identify an ISO as Tested.

## Compatibility status values

| Status | Meaning |
|---|---|
| Detected | An ISO file exists in /ISO/ |
| Identified | File matches a known image family by checksum |
| Tested | This exact image+configuration passed all Phase 1 exit criteria |
| Unsupported | No matching validated handler exists |
| Failed | An attempted boot failed; failure details retained |
| Corrupt / Incomplete | File size or checksum verification failed |

An image is Tested only when ALL of the following are recorded:
- Exact filename and SHA-256
- Official source URL
- Handler ID and version
- GRUB version and build
- Firmware mode and architecture
- Data filesystem and partition layout
- QEMU/OVMF versions (or physical test details)
- Test date and result
- Evidence that initramfs found the ISO and live environment accessed required files
- Known limitations

Changing any of these (ISO bytes, handler, GRUB build, data filesystem) invalidates the test record until retested.

## Compatibility record location

`test-records/images/<handler-id>.md`

Example: `test-records/images/ubuntu-24.04.1-desktop-amd64.md`

## Handler manifest schema (v0.1)

The exact schema is in `docs/boot-handler-format.md`. Required fields for a Tested record:

| Field | Required | Example |
|---|---|---|
| handler_id | yes | ubuntu-2404-lts-amd64-v1 |
| distribution | yes | Ubuntu |
| release | yes | 24.04.1 LTS |
| architecture | yes | amd64 |
| iso_sha256 | yes | (64-char hex) |
| iso_filename | yes | ubuntu-24.04.1-desktop-amd64.iso |
| boot_method | yes | casper-loopback |
| filesystem_requirement | yes | ext4 or exfat (after Decision 007 finalized) |
| grub_modules | yes | list |
| status | yes | Tested |
| test_date | yes | ISO 8601 |
| test_result | yes | pass |
| known_limitations | yes | none / list |
