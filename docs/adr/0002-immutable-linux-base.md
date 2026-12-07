# 0002 — Immutable Linux base instead of own kernel

- **Status:** Proposed
- **Date:** 2026-12-06
- **Deciders:** @mwelser, @<brother>

## Context

HomeOS should be a "native" OS: it boots on bare metal, is fully controlled by the project and behaves like an appliance. Writing a kernel and drivers from scratch is a multi-year effort (cf. Redox OS) and out of reach for a small team.

## Options considered

1. **Own kernel** — maximum control; unrealistic effort, no hardware support.
2. **General-purpose distro + our services** (like umbrelOS on Debian) — fast start; large attack surface, mutable system, package drift.
3. **Upstream Linux LTS kernel + minimal immutable userland we own** (like Talos Linux, Bottlerocket, gokrazy) — own PID 1, no shell/package manager, read-only root verified by dm-verity, A/B updates.
4. **Bare-metal Go without a kernel** (e.g. TamaGo) — no kernel attack surface; but on x86 practical only under a hypervisor or UEFI; every driver (NVMe/SATA, NIC, USB for FIDO2, TPM, GPU), filesystems, dm-crypt, WireGuard and container isolation would have to be written in-house. Rejected: years of work and a new, unaudited attack surface.

## Decision

Option 3: **Linux kernel, and above it only Go.** The kernel starts `homeos-init` (Go) as PID 1; every userland process is a static Go binary built with `CGO_ENABLED=0`. No shell, no package manager, no C userland on the device. Exceptions (e.g. Rosenpass, container runtime components, cryptsetup if needed) run as separate, pinned binaries and are listed explicitly.

**gokrazy** is the reference model and a candidate base/tooling for the image (Go-only userland, Go init, A/B updates, supports x86_64 PCs and VMs); **Talos Linux** is the reference for an API-only, immutable system design. Development and early phases may run on a standard Debian VM for speed; the production image (Phase 5) is immutable.

## Consequences

- Positive: small attack surface, atomic updates and rollback, reproducible images, full control over userland.
- Negative: more build tooling (image builder, signing, update server); debugging without a shell needs dedicated tooling.
- Follow-up: ADR for image builder (gokrazy-based vs. mkosi vs. own builder); ADR for secure boot / TPM usage; list of non-Go exceptions on the device.
