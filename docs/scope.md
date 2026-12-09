# uni-ventoy — Product Scope

## 2. Product scope

A successful v0.1 demonstration must allow a supported Linux user to:

1. Install uni-ventoy using the native package for their distribution family.
2. Launch the application as a normal, non-root user.
3. Select a removable USB drive.
4. Inspect its model, capacity, stable identifiers where available, mount state, and partition layout.
5. Review a clear warning that initialization erases the selected drive.
6. Initialize the drive with the tested GPT/ESP/data layout.
7. Copy supported ISO files into `/ISO/` using the normal file manager.
8. Boot the USB in x86-64 UEFI mode.
9. See a boot menu generated from ISO files on the data partition.
10. Select an image explicitly marked **Tested** and reach its usable live environment or installer.
11. See a useful unsupported/error state for images without a verified handler.
12. Repair boot files without formatting the ISO data partition.
13. Upgrade or uninstall the host application without affecting USB contents.

### 2.1 v0.1 limits

| Area | v0.1 decision |
|---|---|
| Host CPU architecture | x86-64 |
| Host distribution families | Arch-based and Debian-based |
| Host firmware | Normal supported Linux desktop environment |
| Target USB firmware | UEFI only |
| Secure Boot | Not supported; firmware Secure Boot must be disabled |
| Legacy BIOS / CSM | Not supported |
| Initial bootable image | One exact Ubuntu Desktop amd64 ISO release |
| Additional images | Added only after independent test records exist |
| ISO directory | `/ISO/` at the root of the data partition |
| Nested ISO folders | Deferred |
| Partition table | GPT |
| EFI partition | FAT32 |
| Data filesystem | Selected only after full boot-path tests |
| Persistence | Not supported |
| Windows / WinPE ISOs | Not supported |
| Network boot / plugins | Not supported |
| Automatic ISO downloads | Not supported |
| Automatic updater | Not required for v0.1 |
| Arch package | Required |
| Debian package | Required |
| Fedora/openSUSE packages | Deferred |

Unknown ISO files may be displayed as **Not tested / Unsupported**, but must not be presented as working boot options.

### 2.2 Minimum product requirements

- Host: supported x86-64 Linux installation from the published Arch-based or Debian-based test matrix.
- Target: removable USB mass-storage device.
- Capacity: recommend at least 16 GB, but require enough free space for the chosen ISO set and metadata.
- Boot target: x86-64 UEFI computer.
- Secure Boot: disabled for v0.1.
- RAM: 4 GB recommended for the initial desktop test environment; actual installer requirements depend on the selected ISO.

These are initial requirements, not claims that every device meeting them is compatible.

---

## 3.1 Support promise

v0.1 targets two Linux distribution families.

**Arch-based:**

- Arch Linux is the primary baseline.
- EndeavourOS, Manjaro, Garuda and other derivatives may be supported after individual testing.

**Debian-based:**

- Debian is a primary baseline.
- Ubuntu is a primary baseline.
- Linux Mint, Pop!_OS, Zorin OS and other derivatives may be supported after individual testing.

The phrase "Arch-based and Debian-based support" is a development target, not a guarantee that every derivative, version, desktop environment, or custom installation works.

The project must publish the exact tested distributions, versions, architectures, and desktop environments.

Fedora, openSUSE, NixOS, immutable distributions, non-x86-64 hosts, and other untested systems are outside v0.1 support.
