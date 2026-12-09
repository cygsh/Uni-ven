# Disk layout

## Partition layout specification (v0.1)

GPT with two partitions:

| Partition | Size | Type GUID | Filesystem | Label | Purpose |
|---|---|---|---|---|---|
| 1 — EFI System | 512 MiB | C12A7328-F81F-11D2-BA4B-00A0C93EC93B | FAT32 | UNIVENTOY | UEFI fallback app, GRUB modules, grub.cfg, handler snippets |
| 2 — Data | Remaining | 0FC63DAF-8483-4772-8E79-3D69D8477DE4 (Linux data) or EBD0A0A2-B9E5-4433-87C0-68B6B72699C7 (MS Basic Data) | TBD — see filesystem selection | UVDATA | ISO files, uni-ventoy metadata |

**Data partition type GUID:** Use Linux data GUID for ext4. Use MS Basic Data for exFAT if
cross-platform read is a goal. Decision deferred to after Phase 0 filesystem experiments.

## EFI partition layout

```
EFI/
  BOOT/
    BOOTX64.EFI       <- UEFI removable-media fallback; pinned GRUB EFI binary
boot/
  grub/
    grub.cfg          <- main menu configuration
    modules/          <- GRUB modules loaded at runtime
    handlers/         <- per-ISO handler snippets sourced by grub.cfg
```

Do NOT create or modify host NVRAM boot entries. The removable-media fallback path
(`EFI/BOOT/BOOTX64.EFI`) is the only supported method.

## Data partition layout

```
ISO/
  *.iso               <- user-copied ISO files
.uni-ventoy/
  metadata.json       <- uni-ventoy metadata (format TBD in Phase 2)
```

## Filesystem selection decision gate

Do NOT select the data filesystem until Phase 0 experiments pass. See Section 5.5 of the plan.

For each candidate, the following must all pass before selection:

1. GRUB can identify and read the data partition using `search` by UUID/label
2. GRUB can read the full ISO file (including data near end of file)
3. The initramfs (casper for Ubuntu 24.04) can locate the ISO on that filesystem after the kernel starts
4. The live environment can access all required files
5. Large files (>4 GiB) work
6. Fragmented files work

| Candidate | GRUB read | Initramfs find | Full boot | Large file | Decision |
|---|---|---|---|---|---|
| ext4 | _test_ | _test_ | _test_ | _test_ | _pending_ |
| exFAT | _test_ | _test_ | _test_ | _test_ | _pending_ |

Record results in `docs/testing.md` filesystem candidates table after Phase 0 experiments.

## Alignment and formatting parameters

- Partition alignment: 1 MiB boundaries (parted default)
- FAT32: `mkfs.fat -F 32 -n UNIVENTOY`
- ext4: `mkfs.ext4 -L UVDATA` (no extra options for v0.1 prototype)
- exFAT: `mkfs.exfat -n UVDATA`

Record exact mkfs commands and versions used in `docs/testing.md`.

## Safety rules

- Never hard-code `(hd0,gpt2)` in grub.cfg — use `search` by UUID/label
- Record partition UUIDs after each test disk creation
- Verify partition layout after creation with `parted <image> print` or `gdisk -l <image>`
- Never pass a real `/dev/` path to `create-test-disk.sh`
