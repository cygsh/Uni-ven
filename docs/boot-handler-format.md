# Boot handler format and boot-menu failure states

## Handler manifest format

Each supported ISO has a handler manifest. For v0.1, manifests are GRUB snippet files sourced by grub.cfg, plus a metadata record.

### Handler file location

```
boot/grub/handlers/<handler-id>.cfg     <- GRUB snippet sourced by grub.cfg
boot/grub/handlers/<handler-id>.json    <- metadata record (future use; stub for v0.1)
```

### Handler ID format

`<distro>-<release>-<arch>-v<version>`
Example: `ubuntu-2404-lts-amd64-v1`

### GRUB snippet structure

```grub
# Handler: ubuntu-2404-lts-amd64-v1
# ISO: ubuntu-24.04.1-desktop-amd64.iso
# SHA-256: <verified checksum>
# Boot method: casper loopback
# Required modules: iso9660, loopback, linux, initrd, <data-fs-module>

menuentry "Ubuntu 24.04.1 LTS (Tested)" --class ubuntu {
    set isofile="/ISO/ubuntu-24.04.1-desktop-amd64.iso"
    loopback loop ($datadev)$isofile
    linux (loop)/casper/vmlinuz boot=casper iso-scan/filename=$isofile quiet splash --
    initrd (loop)/casper/initrd
}
```

The exact kernel path, initrd path, and parameters MUST be verified against the actual ISO contents and initramfs (Phase 0 task 8 inspection). Do not copy this stanza without verification.

## Boot-menu failure states

The boot menu must handle every failure state listed below. Each state has a required display behaviour.

### States

| State | Trigger | Required menu behaviour |
|---|---|---|
| No ISO files found | /ISO/ is empty or missing | Show "No bootable images found. Copy supported ISO files to the ISO/ folder on the data partition." |
| ISO files found, none supported | Files present but no matching handler | Show "No supported images found. See supported-images list." List files as "Not tested / Unsupported". |
| Supported image -- file changed | Checksum in compatibility record does not match current file | Show image name with status "Changed -- rerun compatibility check before booting." Do NOT offer it as a boot entry. |
| Handler missing or unloadable | Handler snippet file is absent or causes GRUB error | Show "Handler unavailable for <image>. Reinstall uni-ventoy boot files." |
| Boot attempt failed and returned | Kernel/initramfs returned to GRUB (rare) | Show "Boot attempt failed. See diagnostics." Note: control passed to kernel cannot always return. |
| Corrupt or incomplete ISO | File is present but size or checksum fails | Show "Corrupt or incomplete: <filename>. Re-copy the ISO file." |
| Data partition unreadable | GRUB cannot mount data partition | Show "Cannot read data partition. Run repair from uni-ventoy." |
| GRUB config damaged | grub.cfg missing or parse error | GRUB falls to rescue shell. Document recovery path: boot from live USB and run repair. |

### Menu timeout and default selection

- Timeout: 10 seconds (configurable in grub.cfg, default 10)
- Default: first Tested entry, or the "no images" message entry if none
- Never auto-select an Unsupported or Changed image
- Never loop infinitely if ISO directory scan fails

### Distinguishing states in grub.cfg

```grub
# Pseudo-logic (actual implementation in Phase 3)
# 1. search for data partition by UUID
# 2. if not found: show error entry "Cannot read data partition"
# 3. scan /ISO/*.iso
# 4. for each file: match against handler manifest by checksum
#    - match found, checksum ok: add Tested entry
#    - match found, checksum mismatch: add Changed entry (no boot)
#    - no match: add Unsupported entry (no boot)
# 5. if no entries added: show "No supported images" entry
```

### Recovery route

If grub.cfg is damaged or the EFI binary is missing:
1. Boot the computer from a live USB (any Linux live environment)
2. Run uni-ventoy repair from the application, or run `install-to-test-disk.sh` manually against the USB device (carefully -- verify target identity first)
3. The data partition and ISO files are never touched by repair

Document this in docs/recovery.md (Phase 2+).
