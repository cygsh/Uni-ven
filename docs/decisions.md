# uni-ventoy — Decision Log

**Project:** uni-ventoy  
**Date:** 2026-12-09  
**Version:** 0.1 scope

## Scope statement

uni-ventoy is a Linux-native multiboot USB manager targeting x86-64 Arch-based and Debian-based host distributions. v0.1 must prove that a real Linux live environment can boot from an ISO file stored on a USB data partition, then ship one Arch package and one Debian package containing the same application, bootloader assets, and handler manifests. Development proceeds in small, testable stages and does not advance until the exit criteria for each phase pass.

---

## Decision 001 — License

**Decision:** Apache-2.0  
**Reason:** Permissive license; common in the Rust ecosystem; compatible with GTK4 (LGPL-2.1+) when distributed as a dynamically linked binary; allows downstream packaging without copyleft propagation.

---

## Decision 002 — Host architecture

**Decision:** x86-64 only for v0.1  
**Reason:** Defined in Section 1.1. Narrowing scope to one architecture makes the first boot proof tractable. Additional architectures are deferred.

---

## Decision 003 — Firmware

**Decision:** UEFI only for v0.1; no legacy BIOS/CSM support  
**Reason:** Defined in Section 1.1. UEFI is the standard firmware mode on x86-64 hardware purchased in the last decade. Legacy BIOS/CSM adds bootloader complexity without enabling a broader user base for v0.1. Secure Boot is not supported; must be disabled.

---

## Decision 004 — Bootloader

**Decision:** GRUB 2; exact version TBD after Phase 0 research  
**Reason:** Defined in Sections 1.1 and 5.2. GRUB 2 supports UEFI, ISO9660, and loopback mounting, which are required for the boot path. The version and build configuration will be pinned after Phase 0 environment research; boot assets must come from the project's pinned build, not the host GRUB package.

---

## Decision 005 — Initial bootable image

**Decision:** One exact Ubuntu Desktop amd64 ISO; specific release TBD after Phase 0 research  
**Reason:** Defined in Sections 1.1 and 5.3. Ubuntu Desktop amd64 is the most widely tested live/installer ISO for GRUB loopback boot. The exact release will be pinned by filename and SHA-256 after official download and verification. Additional images are deferred until after Phase 1.

---

## Decision 006 — Test environment

**Decision:** QEMU + OVMF  
**Reason:** Defined in Sections 1.1 and 10.2 (Phase 0). Disposable virtual disks eliminate physical USB wear during development. OVMF provides a standards-compliant UEFI firmware for x86-64. Physical USB smoke test is deferred to Phase 5.

---

## Decision 007 — Data filesystem

**Decision:** NOT frozen; will be selected after Phase 0 filesystem experiment  
**Reason:** Section 5.5 requires testing at least ext4 and exFAT. GRUB support alone does not prove that the initramfs can locate the ISO after kernel hand-off. The filesystem will be chosen only after the full boot path passes on the candidate filesystem. This decision will be updated with evidence in Phase 0.

---

## Decision 008 — GUI stack

**Decision:** Rust + GTK4 + Libadwaita  
**Reason:** Defined in Section 6.1. A single Rust application with GTK4/Libadwaita integrates natively with the GNOME platform, provides access to UDisks2/D-Bus, and ships as one binary across both Arch and Debian package tracks without a separate runtime. Libadwaita follows the platform HIG without custom theming.

---

## Decision 009 — Privilege model

**Decision:** UDisks2/Polkit first; a narrow privileged helper only where those APIs cannot safely do the job  
**Reason:** Defined in Section 6.2. The GUI must never run as root. UDisks2 provides safe, audited device access and Polkit authorization for destructive operations. A privileged helper with a narrow typed API will be introduced only for operations that UDisks2/Polkit cannot handle safely and reliably, with explicit documentation of why each helper operation is necessary.
