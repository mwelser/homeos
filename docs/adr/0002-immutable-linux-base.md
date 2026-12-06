# 0002 — Immutable Linux base instead of own kernel

- **Status:** Proposed
- **Date:** 2026-12-06
- **Deciders:** @mwelser, @<brother>

## Context

HomeOS should be a "native" OS: it boots on bare metal, is fully controlled by the project and behaves like an appliance. Writing a kernel and drivers from scratch is a multi-year effort (cf. Redox OS) and out of reach for a small team.

## Options considered

1. **Own kernel** — maximum control; unrealistic effort, no hardware support.
2. **General-purpose distro + our services** (like umbrelOS on Debian) — fast start; large attack surface, mutable system, package drift.
3. **Upstream Linux LTS kernel + minimal immutable userland we own** (like Talos Linux, Bottlerocket) — own PID 1, no shell/package manager, read-only root verified by dm-verity, A/B updates.

## Decision

Option 3. Development and early phases may run on a standard Debian VM for speed; the production image (Phase 5) is immutable.

## Consequences

- Positive: small attack surface, atomic updates and rollback, reproducible images, full control over userland.
- Negative: more build tooling (image builder, signing, update server); debugging without a shell needs dedicated tooling.
- Follow-up: ADR for image builder (mkosi vs. Yocto vs. Nix-based); ADR for secure boot / TPM usage.
