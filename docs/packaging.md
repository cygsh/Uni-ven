# uni-ventoy — Packaging and Distribution Test Matrix

## Distribution test matrix (Section 3.2)

Before the first public release, choose and record exact supported releases.

| Family | Required baseline | Additional derivative test |
|---|---|---|
| Arch-based | Arch Linux | One selected derivative (TBD) |
| Debian-based | Debian stable | Ubuntu LTS |
| Optional | Not required for initial release | Manjaro, EndeavourOS, Linux Mint, Pop!_OS, etc. |

The examples are candidates, not automatic support claims.

---

## Per-tested-system record format

For every tested system, record:

- **Distribution name and release** — exact name and version string.
- **Kernel version** — `uname -r` output at time of test.
- **Desktop environment** — name and version.
- **GTK4 version** — exact package version installed.
- **Libadwaita version** — exact package version installed.
- **UDisks2 version** — exact package version installed.
- **Polkit version** — exact package version installed.
- **Relevant package dependency versions** — all runtime dependencies with their installed versions.
- **Application version** — uni-ventoy version under test.
- **Installation test results** — clean install, upgrade, reinstall, removal, dependency resolution.
- **Runtime test results** — launch, device discovery, authorization paths, ISO detection, packaging lifecycle safety.

If a distribution is not tested, label it **Not yet verified**.

---

## Package tracks

Both package tracks (Arch `.pkg.tar.zst` and Debian `.deb`) must be built from the same tagged source commit and install identical:

- Application binary.
- Desktop entry and icons.
- Boot assets (pinned GRUB EFI executable and required modules).
- Handler manifests and configuration templates.
- Shared configuration locations.

Only package metadata, dependency names, and necessary distribution-specific integration may differ.

---

## Runtime dependency contract

Package names are verified against Arch Linux and Debian 12 / Ubuntu 22.04 LTS as of the plan date. Derivatives may differ. The application performs a read-only preflight at first launch (see Section 3.5 of the plan). The host GRUB package is NOT a runtime dependency; boot assets come from the project's pinned build.

| Capability | Arch package name | Debian/Ubuntu package name | Min version (if known) | Notes |
|---|---|---|---|---|
| GTK4 runtime | gtk4 | libgtk-4-1 | 4.6+ | |
| Libadwaita runtime | libadwaita | libadwaita-1-0 | 1.2+ | |
| UDisks2 service | udisks2 | udisks2 | 2.9+ | requires D-Bus |
| udev device discovery | systemd | udev | -- | udev is part of systemd on Arch; separate pkg on Debian |
| Polkit authorization | polkit | policykit-1 | -- | |
| GLib/GIO (D-Bus) | glib2 | libglib2.0-0 | 2.72+ | pulled in by GTK4 on most systems |
| Filesystem utilities (optional) | util-linux | util-linux | -- | only if not covered by UDisks2 API |
| GRUB EFI assets | (bundled -- NOT host GRUB) | (bundled -- NOT host GRUB) | pinned | see Section 3.6 of plan |

---

## Build dependencies

| Capability | Arch package name | Debian/Ubuntu package name |
|---|---|---|
| Rust toolchain | rustup (AUR) or rust | rustc, cargo |
| GTK4 dev headers | gtk4 | libgtk-4-dev |
| Libadwaita dev headers | libadwaita | libadwaita-1-dev |
| pkg-config | pkgconf | pkg-config |
| GLib dev headers | glib2 | libglib2.0-dev |

---

## Package ownership spec

### Installed file layout

| Path | Arch | Debian/Ubuntu | Notes |
|---|---|---|---|
| Application binary | /usr/bin/uni-ventoy | /usr/bin/uni-ventoy | |
| Desktop entry | /usr/share/applications/uni-ventoy.desktop | /usr/share/applications/uni-ventoy.desktop | |
| Icon (scalable) | /usr/share/icons/hicolor/scalable/apps/uni-ventoy.svg | same | |
| Icon (48px) | /usr/share/icons/hicolor/48x48/apps/uni-ventoy.png | same | |
| Polkit policy | /usr/share/polkit-1/actions/org.uni-ventoy.policy | same | |
| Privileged helper (if needed) | /usr/lib/uni-ventoy/uni-ventoy-helper | /usr/lib/uni-ventoy/uni-ventoy-helper | setuid or Polkit-activated |
| Boot assets dir | /usr/lib/uni-ventoy/boot/ | /usr/lib/uni-ventoy/boot/ | pinned GRUB EFI + modules |
| Handler manifests | /usr/lib/uni-ventoy/handlers/ | /usr/lib/uni-ventoy/handlers/ | |
| Shared config dir | /etc/uni-ventoy/ | /etc/uni-ventoy/ | read-only templates |
| User logs | $XDG_STATE_HOME/uni-ventoy/ or ~/.local/state/uni-ventoy/ | same | never in /tmp |
| App data (compatibility DB) | $XDG_DATA_HOME/uni-ventoy/ or ~/.local/share/uni-ventoy/ | same | |

### Uninstall / upgrade behavior

Package scripts may install application-owned files, register desktop entries and icons, install the approved Polkit policy/helper integration, and create required application-owned system directories.

Package scripts must **never**:

- Partition, format, or mount a USB device.
- Modify host EFI boot entries or host bootloader configuration.
- Write to USB boot files.
- Delete user configuration, logs, or ISOs.
- Run the application as root.

Upgrades must not silently rewrite an already-created USB drive. Any on-media upgrade is an explicit user-initiated operation through the application. Package removal must never erase USB data.
