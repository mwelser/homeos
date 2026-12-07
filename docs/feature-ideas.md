# Feature Ideas — for discussion

> Status: **Proposed, not decided.** Ideas beyond the accepted scope in `docs/features.md`.
> Maintainers fill in the **Decision** column (Must / Should / Later / No). Decided items move to `features.md` (with changelog entry) and to the decision log in `project-context.md`.
> Pillars (see `positioning.md`): 1 = Your key in your hand · 2 = A cloud made of friends · 3 = AI on your terms · Base = needed to switch at all.

## A. Strongest differentiators

| # | Feature | Value | Pillar | Effort | Claude's recommendation | Decision |
|---|---|---|---|---|---|---|
| 1 | **Digital legacy / emergency access** _(note: Ente Photos already has a legacy feature for photos — our angle is all data + friend key shares, see `market/competitors.md`)_ — a trusted person requests access; the owner has X days to veto; then access to released areas only. Optionally backed by key shares held by several friends (Shamir) | Solves "what happens to my photos and documents if something happens to me" — emotionally strong, poorly solved by cloud providers | 1 + 2 | Medium | Should (build together with #2) | |
| 2 | **Friend-assisted recovery** — recovery key split across e.g. 3 of 5 friends; no single friend can use it | No data loss when hardware keys and paper recovery are lost; meaningful use of the network. ADR was already pending | 1 + 2 | Medium | Should | |
| 3 | **Backup distributed across several friends** — encrypted and erasure-coded so no friend holds a full copy and individual nodes may fail | Replaces cloud backup completely, no subscription; strong network-effect argument | 2 | High | Should | |
| 4 | **Migration from iCloud, Google Photos, OneDrive** — import incl. albums, metadata, Live Photos | Biggest entry barrier: without easy migration nobody switches | Base | Medium | **Must** | |
| 5 | **Privacy report** — monthly and on demand: what left the home, who (friend, app, agent, link) accessed what | Makes the core promise visible and verifiable; no competitor offers it | 1 + 3 | Low (audit log exists) | **Must** | |

## B. Strong, second priority

| # | Feature | Value | Pillar | Effort | Claude's recommendation | Decision |
|---|---|---|---|---|---|---|
| 6 | **Auto-share by person** — all photos showing Anna go to Anna's HomeOS, after her consent | Solves "send me the holiday photos"; brings new users into the network | 2 | Medium | Should | |
| 7 | **Paperwork assistant (local)** — classify invoices, contracts, insurance; detect deadlines (notice periods, warranty and ID expiry) and remind | Daily value of the document vault; local model only | 3 | Medium | Should | |
| 8 | **Emergency folder** — structured place for IDs, insurance, will, access instructions, with release rules | Complements #1 | 1 | Low | Should | |
| 9 | **Travel mode** — sensitive folders disappear from the phone before a border crossing and return afterwards | Real protection when travelling (known from 1Password) | 1 | Low–medium | Later | |
| 10 | **Integrity attestation by friends** — the box reports its measured boot state to friends' nodes; tampering or unexpected reboots are noticed and the owner is warned | Mutual monitoring without a central service; technically unique | 1 + 2 | High | Later | |
| 11 | **Calendar and contacts (CalDAV/CardDAV)** | Needed to fully replace iCloud/Google | Base | Low (as app) | Should | |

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

## Discussion notes

_Add questions, objections and decisions here (date, who)._

- 2026-12-07 — List created by Claude on Markus' request for discussion with his brother.
