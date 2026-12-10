# Feature Scope

> Status: **Accepted** 2026-12-07 (maintainers adopted the proposal in `docs/market/competitor-umbrelos.md`).
> Changes to this list are decided by both maintainers and noted in the changelog at the bottom.

Phase 2 details (binding / conditional / deferred): `roadmap.md` § Phase 2 scope.

Legend: **Must** = required for public beta (Phase 7) · **Should** = after core · **Later** = nice to have · **No** = out of scope · **USP** = differentiator (see `positioning.md`)

## Must

| Area | Feature | Phase |
|---|---|---|
| Security | Encryption at rest of the live system (**USP**) | 1 |
| Security | Unlock in normal mode via passphrase or TPM + PIN; TPM auto-unlock after reboot on by default (switchable); optional hardware key; paper recovery (ADR 0004) | 1 |
| Security | **Paranoid mode**: hardware key + PIN required (≥ 2 keys), no TPM auto-unlock, in-person pairing only (**USP**, ADR 0004/0005) | 1 (unlock), 3 (pairing) |
| Security | Hybrid post-quantum crypto by default for transport, sharing, backups, signing (ADR 0006) | 3 (transport/sharing), 5 (signing) |
| Storage | Redundancy across drives (SSD/HDD), replace failed drive while running | 1 |
| Storage | Snapshots, "view folder at a past date" and restore | 1 |
| Apps | Curated app store, one-click install, every app with permission manifest | 2 |
| Apps | App isolation; cross-app file access only with permission; enforcement boundary per ADR 0012 (grant in `policyd`, kernel-enforced mounts, Compose only within manifest limits) | 2 |
| Apps | Apps reviewed, source available; "update all" | 2 |
| Users | Multiple users, private folders, selective app/storage access | 2 |
| Users | 2FA, list of signed-in devices | 2 |
| Files | Files app with previews (photos, video, PDF, sheets) | 2 |
| Files | Shared folders as network drive (SMB), one share per granted collection and user (ADR 0012) | 2 |
| Photos | Photo library: people, albums, map, Live Photos/panoramas — ML local only | 2 **binding** via packaged app; own integration later |
| Photos | Automatic, configurable import from Apple Photos (iOS/macOS via PhotoKit, E2E) into a per-user Camera Roll; no iCloud credentials on the box (ADR 0008, proposed) | 2 **conditional** (fallback: watched import folder); own clients Phase 7 |
| Photos | Originals read-only: no editing in HomeOS; sort, search, categorise, albums, tags, trash = metadata only (ADR 0008, proposed) | 2 **binding** for read-only originals (mount level); metadata layer **conditional** |
| Documents | Document archive: inbox (scan/e-mail/SMB), local OCR + classification, categories, read-only originals, deadlines & reminders, retention periods, tax-year export (ADR 0009, proposed; build vs. packaged app open) | 2 **binding**: Paperless-ngx packaged; own MVP **conditional**; deadlines/vault/emergency folder/retention/tax export **deferred** unless own MVP |
| Search | Search incl. text in photos and documents (local OCR, encrypted index) | 2: per packaged app; unified encrypted index **deferred** |
| Backups | Hourly encrypted backups to USB/NAS, retention hourly/daily/weekly/monthly | 2 |
| Backups | Full restore on a new machine during setup | 2 |
| Friends | Native friend network: pairing by key exchange, no third-party account (**USP**) | 3 |
| Friends | Remote access via own WireGuard mesh, no external account (**USP**) | 3 |
| Friends | Direct E2E sharing of albums/folders/documents (**USP**) | 3 |
| Friends | Mutual encrypted backup between different owners (**USP**) | 3 |
| Friends | Key-in at a friend's node, guest sessions, Paranoid mode (**USP**, ADR 0005) | 3 |
| Sharing | Encrypted share links for people without HomeOS: key in URL fragment, expiry, download limit, optional password, revocable, audit log (ADR 0007) | 3 |
| Sharing | File request links: recipients upload files, encrypted in their browser (ADR 0007) | 3 |
| Agents | MCP gateway for agents users bring (Claude Code, Codex …); **read-only tools first**, write tools later behind confirmation; no own HomeOS agents or models | 4 |
| Agents | Capability tokens with scope + expiry, confirmation for destructive/outbound actions, audit log, "leaves your home" marking (part of pillar 1, not a USP on its own) | 4 |
| System | Immutable root, signed A/B system updates (ADR 0002) | 5 |
| System | Public source, reproducible builds | 5 |
| Mobile | iOS + Android app: E2E photo backup in background, file access | 7 |
| Base | Local by default, no company account, no phone-home | all |
| Clients | Browser (web UI) and phone app for everyone; **no software to install on computers** (ADR 0011) | all |
| CLI | `homeos` CLI on the box, reached via optional **SSH console** (no Linux shell, keys only incl. FIDO2, off until enabled, LAN/mesh only); feature parity with the web UI, `--json`, same permissions and audit log (ADR 0011) | all |

Ideas not yet decided: `docs/feature-ideas.md`.

## Should

| Area | Feature |
|---|---|
| Friends | **Groups ("circles")**: membership in any number of groups in parallel to individual friendships; isolated groups, shared spaces, roles, group backup pool, key rotation on leave (**USP**, ADR 0010, Phase 3b) |
| Compute | Pooled compute across friends with workload policies (**USP**, Phase 6) |
| Apps | Third-party developers can submit apps |
| Backups | Mac Time Machine target |
| AI | Local models as a packaged app (e.g. Ollama) that agents may use, GPU-first; sandboxed per ADR 0012 |
| System | Live usage per app (CPU, RAM, storage, GPU) |
| Documents | Vault level for ID/health/estate documents, emergency folder for trusted friends (key split), travel mode, household folders (ADR 0009, proposed) |

## Later

Edit Word docs / sign PDFs in Files · voice memo transcripts (local model) · mount external NAS folders · move apps to external storage · more UI languages (DE + EN first)

## No

Own HomeOS AI agents or models, built-in agents acting on the system (HomeOS is the gatekeeper, not the assistant) · VMs (Windows/Linux/Android) · Bitcoin node apps as product feature · markdown notes / music player as built-ins (leave to apps) · competing on app count

## Changelog

- 2026-12-07 — Initial scope accepted, based on umbrelOS analysis.
- 2026-12-07 — Added hybrid post-quantum crypto as Must (ADR 0006).
- 2026-12-07 — Added encrypted share links and file requests as Must (ADR 0007).
- 2026-12-07 — Hardware key optional in normal mode, required in Paranoid mode (ADR 0004 revised).
- 2026-12-07 — TPM auto-unlock after reboot on by default in normal mode (ADR 0004).
- 2026-12-07 — Groups/circles added as Should, Phase 3b (ADR 0010, approved by Markus).
- 2026-12-10 — AI/agents re-scoped (@mwelser, pending @hippohunter): no longer a pillar; gateway read-only first; built-in agents moved to **No**; local models only as packaged app.
- 2026-12-07 — CLI `homeos` added as Must across all phases (Markus).
- 2026-12-07 — CLI runs on the box via SSH console; no desktop CLI; clients = browser + phone app (ADR 0011, Markus: usability top priority).
- 2026-12-07 — Proposed: automatic Apple Photos import + read-only photo library (ADR 0008).
- 2026-12-07 — Proposed: document archive (ADR 0009); build vs. Paperless-ngx to be re-evaluated.
