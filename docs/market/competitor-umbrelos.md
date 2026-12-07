# Competitor analysis: umbrelOS

> Status: **Draft for decision** — as of 2026-12-07 (umbrelOS 2.1). Internal document. Sources at the bottom.
> Decision column **accepted** by the maintainers on 2026-12-07. The binding scope lives in `docs/features.md`.

## Snapshot

| | umbrelOS |
|---|---|
| Positioning | Polished home server OS, "personal cloud", app-first |
| Base | Debian-based, browser UI at `umbrel.local` |
| Hardware | Own devices (Umbrel Home, Umbrel Pro ~699 USD) + free install on DIY x86 / Raspberry Pi 5 |
| License | **PolyForm Noncommercial 1.0.0** — source available, commercial use not permitted |
| Business model | Hardware sales with priority support; partnerships for commercial use |
| Pace | 1.0 → 2.0 (Sep 2026) → 2.1 within a few months; large feature jumps per release |

## Feature inventory and proposal for HomeOS

Legend: **Must** = needed for a credible v1 · **Should** = after core · **Later** = nice to have · **No** = out of scope · **USP** = where we go beyond Umbrel

### Apps

| Umbrel feature | HomeOS | Note |
|---|---|---|
| App store, 400+ apps, one-click install | **Must** (small, curated) | Don't compete on count. Every app ships a permission manifest. |
| Developers can submit apps | Should | Same Compose-based format eases porting |
| Apps reviewed, source available | Must | |
| "Update all" apps | Must | |
| Machines: Windows/Linux/Android VMs in browser | **No** | Non-goal (`vision.md`) |
| Bitcoin node apps | No | Available as normal apps if someone packages them |

### Files and documents

| Umbrel feature | HomeOS | Note |
|---|---|---|
| Files app with previews (photos, video, PDF, sheets) | **Must** | Documents are a core use case |
| Shared folders as drive in Finder/Explorer | Must | SMB, scoped per user |
| Edit Word docs, sign PDFs in Files | Later | |
| Voice memo transcripts | Later | Local model only |
| Markdown notes, music player | No | Leave to apps |
| Mount NAS / other Umbrel folders | Later | |
| Search incl. text in photos, documents, speech | **Must** | Local OCR + index, encrypted index |

### Photos

| Umbrel feature | HomeOS | Note |
|---|---|---|
| Photos app: people recognition, albums, map, Live Photos, panoramas | **Must** | Core use case (replace iCloud/Google Photos); all ML local |
| Phone photo backup in background | **Must** | Native iOS/Android app needed; end-to-end encrypted |

### Backups

| Umbrel feature | HomeOS | Note |
|---|---|---|
| Hourly encrypted backups to USB, NAS, another Umbrel | **Must** | Same retention scheme is sensible (hourly/daily/weekly/monthly) |
| Backup to another Umbrel **via shared Tailscale account** | **USP** | We pair nodes of *different* owners directly, no third-party account |
| Rewind (view folder at a past date) | Must | ZFS/Btrfs snapshots |
| Full restore on new machine during setup | Must | |
| Mac Time Machine target | Should | |

### Remote access and devices

| Umbrel feature | HomeOS | Note |
|---|---|---|
| Local access via browser | Must | |
| Remote access via Tailscale (built-in remote access "in the works") | **USP** | Native WireGuard mesh, no external coordination account |
| iPhone/Android/Mac/Windows apps | Must (iOS + Android first) | |

### Users and security

| Umbrel feature | HomeOS | Note |
|---|---|---|
| Multiple users, private folders, selective app/storage access | Must | |
| 2FA, list of signed-in devices | Must | |
| Local by default, no company account | Must (parity) | |
| App isolation, cross-app file access only with permission | Must (parity) | |
| Public source, reproducible builds | Must (parity) | |
| Encrypted backups | Must (parity) | |
| **Encryption at rest of the live system** | **USP** | Not listed on Umbrel's feature page (only backups are listed as encrypted); community has asked for it. Verify before using in marketing. |
| **Hardware key + PIN unlock** | **USP** | ADR 0004 |
| 29 UI languages | Later | DE + EN first |

### Storage

| Umbrel feature | HomeOS | Note |
|---|---|---|
| FailSafe redundancy (SSD and HDD), hot-swap replace | Must | |
| Live usage per app (CPU, RAM, storage, GPU) | Should | |
| Move apps to external storage | Later | |

### AI and agents

| Umbrel feature | HomeOS | Note |
|---|---|---|
| Ollama one-click, GPU-first | Should | |
| Agents (OpenClaw, Hermes, Murmur) that act on the system, steps shown as cards | Should | |
| Connect Claude Code/Codex etc., choose what they may access | Must | Umbrel already has this → parity, not USP by itself |
| MCP server for agents | Must | |
| **Capability tokens with expiry, confirmation for destructive/outbound actions, full audit log, "data leaves home" marking** | **USP (depth)** | Differentiate on verifiable governance, not on "has agents" |

### Not in umbrelOS — HomeOS only

| HomeOS feature | Status |
|---|---|
| Native friend-to-friend network (pairing by key exchange, no shared account) | Planned, `p2p.md` |
| Key-in at a friend's node, guest sessions | ADR 0005 |
| Paranoid mode (in-person pairing only) | ADR 0005 |
| Mutual encrypted backup between different owners | Planned |
| Pooled compute across friends with workload policies | Planned, Phase 6 |
| Immutable root, signed A/B system updates | ADR 0002 |
| Real open source (AGPL), commercial licensing possible | ADR 0003 |

## Umbrel's strengths we should not underestimate

- UI polish and onboarding are very good; reviewers consistently praise them.
- Release speed is high; features we list as "planned" may ship there first (e.g. built-in remote access).
- 400+ apps and an existing community.
- Own hardware with support.

**Consequence:** competing on polish, app count or general features is a losing game for a two-person team. Compete on trust architecture and the friend network.

## Sources

- umbrelOS feature page: https://umbrel.com/umbrelos
- umbrelOS 2.0 announcement: https://community.umbrel.com/t/introducing-umbrelos-2-0/25444
- NASCompares on umbrelOS 2.0: https://nascompares.com/2026/09/18/umbrelos-hits-ver-2-0-how-much-different-is-it/
- NASCompares Umbrel Pro review: https://nascompares.com/news/umbrel-pro-umbrel-os-review-home-cloud-self-hosting/
- Umbrel support, backups: https://umbrel.com/support/backups-and-recovery/backing-up-your-data
- Umbrel support, remote access: https://umbrel.com/support/basics/remote-access
- License: https://github.com/getumbrel/umbrel/blob/master/LICENSE.md
- Community question on encryption at rest: https://community.umbrel.com/t/umbrel-os-encrypted-installation/22582
