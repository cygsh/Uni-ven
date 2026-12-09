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
