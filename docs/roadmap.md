# Roadmap

Phases are sequential; each ends with a demo and a short retro. Dates are set when a phase starts. Feature scope per phase: `docs/features.md`.

| Phase | Goal | Exit criteria |
|---|---|---|
| **0 — Foundation** | Shared understanding, no production code | Vision, threat model, architecture, crypto design, first ADRs accepted; guidelines and CI in place |
| **1 — Vault** | One node stores data encrypted with the owner's key | `keyd` + encrypted storage (LUKS2 per drive + btrfs RAID1, ADR 0013); passphrase / TPM+PIN unlock, optional hardware key, Paranoid mode, recovery; guided add/replace drive while running; scheduled read-only snapshots + restore; monthly scrub and drive-health warnings; tests + fuzzing |
| **2 — Apps & daily use** | Usable as a home cloud on one node | `appd` on containerd; curated store with permission manifests; multi-user + 2FA; Files app + SMB shares; photo library (packaged app first); local search incl. OCR; hourly encrypted backups to USB/NAS; full restore |
| **3 — Friends** | Two nodes of different owners connect directly | `netd`: key-based pairing, WireGuard mesh, relay fallback, remote access without third-party account; E2E sharing; mutual encrypted backup; key-in + guest sessions; Paranoid mode |
| **3b — Groups** | Many groups per owner, isolated from each other | ADR 0010: group identity, roles, shared spaces, key rotation on leave, group backup pool |
| **4 — Agents** | Agents users bring work with scoped, audited access | `agentd`: MCP gateway, read-only tools first, capability tokens with expiry, confirmation flow for anything that changes or leaves the home, audit log, "leaves your home" marking; no own agents or models |
| **5 — Bootable** | HomeOS installs and updates as an appliance | Immutable signed image, A/B updates, installer from USB on certified hardware (ADR 0014) |
| **6 — Compute pool** | Friends lend compute under workload policies | Scheduler across trusted nodes; `home only` / `trusted friends` / `my network` enforced |
| **7 — Public beta** | Outsiders can use it | External security audit, docs, mobile clients for photo sync |

## Phase 2 scope — binding vs. conditional vs. deferred

> Status: **confirmed by @mwelser 2026-12-10, pending @hippohunter**. Only the "binding" section may be planned as committed work. ADRs 0008 and 0009 are still *Proposed*; their features are therefore **conditional** and each has a defined fallback.

### Binding for Phase 2 (independent of open ADRs)

| Area | Scope |
|---|---|
| Apps | `appd` on containerd; curated store; permission manifests; enforcement per ADR 0012 |
| Users | Multiple users, private folders, 2FA, signed-in devices |
| Files | Files app (browser) with previews; SMB shares per user (ADR 0012) |
| Backups | Hourly encrypted backups to USB/NAS with retention; full restore on a new machine |
| Photos (minimal) | Photo library as **packaged app** (Immich or equivalent), originals mounted **read-only** at the mount level so editing cannot alter them; ML local only |
| Photo import (minimal) | **Watched import folder** (SMB/browser upload) — always available |
| Documents (minimal) | **Paperless-ngx as packaged app** (ADR 0009 option 3 = fallback), originals read-only at the mount level |
| Clients | Browser UI; SSH console optional (ADR 0011) |
| API | Client API contract ADR decided before Phase 2 starts |

### Conditional — only if the ADR is accepted before Phase 2 starts

| Feature | Depends on | If accepted | If not (fallback) |
|---|---|---|---|
| Automatic Apple Photos import via the packaged app's iOS client | ADR 0008 + check that the client meets E2E/read-only rules | In Phase 2 | Watched import folder only; own iOS client in Phase 7 |
| HomeOS metadata layer for photos (albums/tags as sidecar, Apple edits as second rendition) | ADR 0008 | Partly in Phase 2 via packaged app features | Packaged app's own albums/tags |
| Own document archive MVP (inbox, OCR, categories, search, deadlines, read-only originals) | ADR 0009 option 2 **with effort estimate** | Replaces Paperless-ngx in Phase 2 | Paperless-ngx stays; own archive in a later phase |

### Deferred — not part of Phase 2 in any case

- Own photo app and own iOS/Android clients (Phase 7)
- macOS Photos helper (ADR 0008) — also conflicts with ADR 0011 "no software on computers"; needs an explicit exception first
- Deadlines & reminders, vault area, emergency folder, retention periods, tax-year export — unless delivered by the own document archive MVP (conditional above)
- Unified encrypted search index across photos **and** documents (Phase 2 search = what the packaged apps provide)

## Phase 0 checklist — exit criteria

Phase 0 is **in progress**. Phase 1 starts when every item below is checked or explicitly waived by both maintainers (waivers are recorded in `project-context.md`).

**Done**
- [x] Drafts: vision, positioning, feature scope, threat model, architecture overview, crypto design, friend network, agents
- [x] ADR 0001 (Go) accepted
- [x] Go module skeleton + CI (gofmt, vet, golangci-lint, race tests, govulncheck, reproducible build)
- [x] Competitor analysis, feature ideas list

**Open — required before Phase 1**
- [ ] Both maintainers reviewed `vision.md`, `threat-model.md`, `crypto.md`, `overview.md`
- [ ] ADRs relevant for Phase 1 accepted by both: 0002 (Linux base), 0004 (unlock modes), 0006 (post-quantum), 0012 (enforcement boundaries)
- [ ] Phase 1 ADRs written: storage encryption layer (**drafted: ADR 0013, proposed**), TPM sealing / PCR policy, C dependencies under the no-cgo rule (libfido2, cryptsetup), image builder
- [x] Development VM (QEMU + `swtpm`) available — `dev/vm/`; FIDO2 in the VM still open
- [ ] GitHub Project board with Phase 1 issues

**Open — required before going public / external contributions (not blocking Phase 1)**
- [ ] ADR 0003 (AGPL + CLA) accepted; CLA legally reviewed
- [ ] Final project name; domain and GitHub org secured; trademark check
- [ ] Placeholders replaced (`<security-email>`, `<your-email>`); `@hippohunter` → `@hippohunter` done 2026-12-10

**Decided later (not Phase 0):** ADRs 0005, 0007, 0010, 0011 (Phase 2–3b), 0008/0009 and the client API contract ADR (before Phase 2, see Phase 2 scope).

## Open questions (to resolve in Phase 0)

- Final name (HomeOS is a working title; name conflicts exist).
- ~~Storage layer~~ → proposed in ADR 0013 (LUKS2 per drive + btrfs RAID1, age for data leaving the box).
- Key recovery model: paper key, Shamir shares with friends, hardware key, or a combination.
- ~~Reference hardware~~ → proposed in ADR 0014 (tiers S/M/L, amd64 primary, certification checklist).
