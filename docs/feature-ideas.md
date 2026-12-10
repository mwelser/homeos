# Feature Ideas — for discussion

> Status: **Proposed, not decided.** Ideas beyond the accepted scope in `docs/features.md`.
> Maintainers fill in the **Decision** column (Must / Should / Later / No). Decided items move to `features.md` (with changelog entry) and to the decision log in `project-context.md`.
> Pillars (see `positioning.md`): 1 = Your key in your hand (incl. control over apps, friends and AI agents) · 2 = A cloud made of your people · Base = needed to switch at all. (Pillar 3 "AI on your terms" was merged into pillar 1 on 2026-12-10.)

## A. Strongest differentiators

| # | Feature | Value | Pillar | Effort | Claude's recommendation | Decision |
|---|---|---|---|---|---|---|
| 1 | **Digital legacy / emergency access** _(note: Ente Photos already has a legacy feature for photos — our angle is all data + friend key shares, see `market/competitors.md`)_ — a trusted person requests access; the owner has X days to veto; then access to released areas only. Optionally backed by key shares held by several friends (Shamir) | Solves "what happens to my photos and documents if something happens to me" — emotionally strong, poorly solved by cloud providers | 1 + 2 | Medium | Should (build together with #2) | |
| 2 | **Friend-assisted recovery** — recovery key split across e.g. 3 of 5 friends; no single friend can use it | No data loss when hardware keys and paper recovery are lost; meaningful use of the network. ADR was already pending | 1 + 2 | Medium | Should | |
| 3 | **Backup distributed across several friends** — encrypted and erasure-coded so no friend holds a full copy and individual nodes may fail | Replaces cloud backup completely, no subscription; strong network-effect argument | 2 | High | Should | |
| 4 | **Migration from iCloud, Google Photos, OneDrive** — import incl. albums, metadata, Live Photos | Biggest entry barrier: without easy migration nobody switches | Base | Medium | **Must** | |
| 5 | **Privacy report** — monthly and on demand: what left the home, who (friend, app, agent, link) accessed what | Makes the core promise visible and verifiable; no competitor offers it | 1 | Low (audit log exists) | **Must** | |

## B. Strong, second priority

| # | Feature | Value | Pillar | Effort | Claude's recommendation | Decision |
|---|---|---|---|---|---|---|
| 6 | **Auto-share by person** — all photos showing Anna go to Anna's HomeOS, after her consent | Solves "send me the holiday photos"; brings new users into the network | 2 | Medium | Should | |
| 7 | **Paperwork assistant (local)** — classify invoices, contracts, insurance; detect deadlines (notice periods, warranty and ID expiry) and remind | Daily value of the document vault; local model only; a feature of the document archive (ADR 0009), not a HomeOS agent | 1 | Medium | Should | |
| 8 | **Emergency folder** — structured place for IDs, insurance, will, access instructions, with release rules | Complements #1 | 1 | Low | Should | |
| 9 | **Travel mode** — sensitive folders disappear from the phone before a border crossing and return afterwards | Real protection when travelling (known from 1Password) | 1 | Low–medium | Later | |
| 10 | **Integrity attestation by friends** — the box reports its measured boot state to friends' nodes; tampering or unexpected reboots are noticed and the owner is warned | Mutual monitoring without a central service; technically unique | 1 + 2 | High | Later | |
| 11 | **Calendar and contacts (CalDAV/CardDAV)** | Needed to fully replace iCloud/Google | Base | Low (as app) | Should | |

## A2. Groups

| # | Feature | Value | Pillar | Effort | Claude's recommendation | Decision |
|---|---|---|---|---|---|---|
| 18 | **Groups ("circles")** — be a member of any number of groups (family, friends, clubs, interest groups, neighbours/owners' association, colleagues) in parallel to individual friendships; shared spaces, roles, mutual backup pool, clean leave with key rotation (ADR 0010) | Matches how people organise; strongest network effect (one club = dozens of users); club and family archives | 2 | High | Should — Phase 3b after pairwise friends; requested by Markus | **Should, Phase 3b** (Markus, 2026-12-07) → moved to `features.md` |

## A3. Own identity

| # | Feature | Value | Pillar | Effort | Claude's recommendation | Decision |
|---|---|---|---|---|---|---|
| 19 | **HomeOS as your identity** — one identity per person based on own keys and passkeys; single sign-on (OIDC) for all apps on the box and in your groups; no "Sign in with Google/Apple" needed; the same identity is how friends and groups know you | Makes "my identity" concrete; removes the platform account as the key to your digital life; simpler for families (one login for all apps) | 1 + 2 | Medium | Should — SSO for apps in Phase 2, identity across groups with Phase 3/3b | |

## B2. Performance through peer-to-peer

Encryption itself does not speed anything up — on modern CPUs (AES instructions, or ChaCha20 on chips without them) it costs little and is practically never the bottleneck; post-quantum key exchange only adds cost at connection setup. Speed comes from the peer-to-peer architecture. The bottleneck at home is almost always the **upload** of the internet connection.

| # | Feature | Value | Pillar | Effort | Claude's recommendation | Decision |
|---|---|---|---|---|---|---|
| 15 | **Multi-source transfers** — download chunks of the same data from several friends' nodes in parallel (BitTorrent principle), e.g. when restoring a backup distributed across three friends | Restore and sync roughly scale with the number of sources; works around slow home uploads; strengthens #3 | 2 | Medium–high (together with #3) | Should | |
| 16 | **Direct local path** — devices and nodes in the same network talk directly (LAN discovery), never via the internet or a relay | Photo import and file access at Wi-Fi/LAN speed when at home | Base | Low | **Must** | |
| 17 | **Transfer only changes, store duplicates once** — content-defined chunking, deduplication, delta sync | Large photo/document archives sync and back up a fraction of the data; less storage at backup partners | Base + 2 | Medium | Should | |

## C. For the paying segment (doctors, lawyers, tax advisors)

| # | Feature | Value | Effort | Claude's recommendation | Decision |
|---|---|---|---|---|---|
| 12 | **Retention and deletion periods** (e.g. 7 years under the Austrian Federal Fiscal Code, BAO) with automatic deletion or lock | GDPR and tax law — direct buying argument | Medium | Should | |
| 13 | **Compliance export** — access log and record of processing activities at the push of a button | Saves work during audits | Low–medium | Should | |
| 14 | **Client portal** — branded upload/share links, one folder per client | Builds on ADR 0007, replaces expensive portal software | Medium | Should | |

## D. Considered and not recommended

| Idea | Why not |
|---|---|
| Own messenger | Signal exists; a messenger is a huge project of its own |
| Duress / panic PIN that wipes data | Risk of accidental data loss and liability too high |
| Own media server, smart home, password manager | Available as apps (Jellyfin, Home Assistant, Vaultwarden) — offer via the store, don't build |
| Desktop CLI on the laptop | Extra installation, signing/notarisation, version drift; the SSH console covers the expert need (ADR 0011). Revisit only for a concrete need (many boxes, bulk transfers). |
| **Stealth mode / anonymity network** (onion routing via friends, Tor/I2P transport, cover traffic — inspired by RetroShare, Freenet, Tor, Briar) | Maintainers: anonymity is not a goal; privacy and encryption are. Tor and multi-hop routing would slow transfers considerably (unsuitable for large photo backups). Content stays end-to-end encrypted and friend-to-friend anyway. Open anonymous networks that store strangers' content are excluded (abuse and liability). Metadata (who talks to whom) remains a documented residual risk. |

## Discussion notes

_Add questions, objections and decisions here (date, who)._

- 2026-12-07 — List created by Claude on Markus' request for discussion with his brother.
- 2026-12-07 — Mission "Bring cloud services back home — privacy & security first — my data, my identity" (Markus); added #19 own identity.
- 2026-12-07 — Added #18 groups/circles incl. membership in many groups (Markus' requirement), ADR 0010.
- 2026-12-07 — Added B2 (performance through P2P: #15–17). Stealth mode/anonymity considered and rejected by Markus: privacy and encryption yes, anonymity not a goal.
