# 0014 — Reference hardware: tiers, minimum requirements, certification checklist

- **Status:** Proposed (2026-12-11, requested by @mwelser; pending review by @mwelser and @hippohunter)
- **Date:** 2026-12-11
- **Deciders:** @mwelser, @hippohunter

## Context

`roadmap.md` lists "reference hardware" as an open question, and Phase 1 needs real hardware to test unlock (ADR 0004) and the storage layout (ADR 0013). Positioning is hardware-neutral: "runs on boxes you can buy" (`positioning.md`, category "not a NAS OS"); an own appliance stays optional (Phase 5+).

Market situation (late 2026, see `market/competitors.md` §E):

- Many vendors sell x86 boxes that explicitly allow a third-party OS (Beelink, GMKtec, IceWhale/Zima, TerraMaster, UGREEN, Minisforum, Aoostar).
- The DRAM shortage made the Raspberry Pi 5 expensive: the 16 GB model costs $385, and a complete 16 GB build with NVMe is about $475–500, more than an Intel N150 mini PC with 16 GB and 2× M.2.
- The Raspberry Pi has no built-in TPM; its official bootloader supports verified (secure) boot but no measured boot into a TPM. ADR 0004's default (TPM auto-unlock sealed to measured boot) therefore does not work on a Pi without own boot-chain work.
- Cheap x86 firmware varies in quality: Secure Boot key enrollment, firmware TPM behaviour and update policy must be checked per model (known issue class: boards shipped with test platform keys, "PKfail").

## Options considered

1. **Raspberry Pi as primary platform** — large community, ARM efficiency; but no TPM/measured boot, single PCIe lane (redundancy hard), weak for photo ML/OCR, price advantage gone. Rejected as primary; accepted as a small tier.
2. **Own appliance from the start** — full control of firmware and case; but capital, CE/EMC certification, logistics, liability. Deferred to Phase 5+.
3. **Hardware-neutral x86 (amd64) with a small certified list in tiers, arm64 kept buildable (chosen).**

## Decision

### Architectures

- **amd64 is the primary architecture** for all tiers that hold a user's main data.
- **arm64 stays buildable from day one** (Go cross-compile, `CGO_ENABLED=0`; gokrazy supports Raspberry Pi). arm64 is supported only for the *friend backup node* role until measured boot is solved there.

### Tiers

| Tier | Role | Minimum requirements | Candidates (to be certified) |
|---|---|---|---|
| **S — Friend backup node** | Stores friends' encrypted backups (ciphertext only, ADR 0005); can also be a small personal node without photo ML | 4 GB RAM (8 GB recommended), 1 NVMe/SATA drive (2 recommended), 1 GbE | Raspberry Pi 5 (8 GB) + NVMe HAT (+ optional TPM HAT), ZimaBoard 2 832 |
| **M — Standard (reference)** | Main box for households | x86-64 with AES-NI, **16 GB RAM**, **≥ 2 internal drive slots** (NVMe or SATA), firmware TPM 2.0 (Intel PTT / AMD fTPM), UEFI Secure Boot with **custom key enrollment**, 2.5 GbE recommended, idle ≤ 15 W | Beelink ME mini 16 GB (N150, 6× M.2, 2× 2.5 GbE), ZimaBoard 2 1664 (N150, 2× SATA + PCIe x4 dual NVMe), Beelink EQ14, GMKtec G9 |
| **L — Large / photographers, small offices** | Many TB on HDDs, faster ML, 10 GbE | Tier M plus ≥ 4 SATA bays, ≥ 16–32 GB RAM (ECC optional), 10 GbE recommended | TerraMaster F4-424 Pro, UGREEN DXP4800 Plus, ZimaCube Pro, Minisforum N5 Pro (ECC), Aoostar WTR Pro |

Development and CI use the QEMU + swtpm VM (`dev/vm/`) in addition to real hardware.

### Unlock defaults per tier (consistent with ADR 0004)

| Tier | TPM auto-unlock after reboot | Default unlock |
|---|---|---|
| M, L (certified: measured boot + PCR policy works) | **On by default**, as in ADR 0004 | TPM auto-unlock; passphrase / TPM+PIN / FIDO2 as configured |
| S on x86 with working TPM | On by default | as M |
| S on Raspberry Pi (no measured boot) | **Not available** | Passphrase or FIDO2 key after every reboot; the UI explains why. A TPM HAT alone does not change this without a measured boot chain (follow-up) |
| Any device failing the TPM/Secure Boot checks | **Not available** | as Raspberry Pi |

Rule: **TPM auto-unlock is only offered where the certification checklist below passes.** HomeOS never silently falls back to an unsealed key.

### Certification checklist (per model and firmware version)

A model is "certified" for a tier only when all applicable items pass on real hardware and the result is recorded in `docs/hardware/<model>.md`:

1. **Secure Boot:** custom PK/KEK/db enrollment works (setup mode reachable); vendor/test keys can be removed; the box refuses an unsigned HomeOS image; no known test platform keys in the shipped firmware.
2. **TPM:** firmware TPM 2.0 present and enabled; PCR 7 reflects the Secure Boot state; PCRs used by the PCR policy (TPM sealing ADR) are stable across reboots and change on firmware/boot-chain tampering; sealing survives a normal reboot and fails after a Secure Boot change.
3. **Firmware updates:** vendor publishes updates; update does not reset Secure Boot keys silently (if it does: documented re-enrollment flow).
4. **Storage:** all drive slots visible; NVMe health log / SMART readable; ADR 0013 layout works (pool on 2 drives, drive pulled, replace, scrub).
5. **Power and boot:** boots unattended after power loss (auto power-on setting); headless boot without display; idle power measured.
6. **Network:** onboard NICs supported by the mainline LTS kernel; Wake-on-LAN optional.
7. **Hardware key:** FIDO2 key on USB works for unlock (ADR 0004).
8. **Performance smoke test:** photo import + face grouping + OCR on a synthetic data set within agreed limits (limits set in Phase 2).

### Purchases for development (proposal)

- 1× **Beelink ME mini 16 GB** (tier M, NVMe layout).
- 1× **ZimaBoard 2 1664** (tier M, SATA + PCIe layout).
- Optional later: 1× Raspberry Pi 5 8 GB + NVMe HAT (tier S, arm64 and "no TPM auto-unlock" path).

### Cases and own hardware

- 3D-printed cases are welcome for **tier S and DIY builds** (published as open hardware files; PETG/ASA, not PLA, because of heat; active or passive cooling verified).
- **Selling** assembled devices (own case, power supply) needs CE/EMC/LVD conformity, WEEE registration and warranty handling — not before Phase 5, decided separately.

## Consequences

- **Positive:** start on cheap, available hardware without own production; clear minimums; honest per-device security claims; ADR 0004 defaults stay valid where they can be guaranteed; arm64 path kept open.
- **Negative / accepted trade-offs:** certification effort per model and firmware version; cheap vendors' firmware quality and update policy are outside our control; Raspberry Pi users get a weaker default (manual unlock after reboot); RAM is soldered on most M-tier boxes (choose 16 GB at purchase).
- **Follow-up work:**
  - TPM sealing / PCR policy ADR (which PCRs, update handling, re-sealing after A/B updates).
  - Measured boot on Raspberry Pi with a TPM HAT — research spike, not planned.
  - `docs/hardware/` with one file per tested model and a compatibility table in the README once the first models pass.
  - Buy the dev boxes; run checklist items 1, 2, 4 first (they decide whether tier M candidates are viable).
  - Update `roadmap.md` (open question "reference hardware" → this ADR), `project-context.md` (done in this change).
