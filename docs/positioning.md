# Positioning & USP

> Status: **Draft for decision.** Based on `docs/market/competitor-umbrelos.md`.

## The gap

Home server platforms and vendor NAS OSes (umbrelOS, ZimaOS, UGOS, TOS, MinisCloud, Synology, HexOS) solve **"run apps at home easily"**. They do not solve:

1. **Trust without a third party.** Remote access and node-to-node backup typically depend on an external account (e.g. Tailscale).
2. **Protection of the running system's data at rest**, tied to something the owner physically holds.
3. **Connecting different owners.** They are single-household systems. Sharing with friends means links, cloud relays or shared accounts.
4. **Verifiable AI governance.** Agents are being added everywhere; scoped, expiring, audited access is not the norm. Not a differentiator on its own (umbrelOS already offers agents with access control) — for HomeOS it is part of pillar 1.

## Category: not a NAS OS

> Proposed 2026-12-11 by Claude, confirmed by @mwelser, pending @hippohunter.

Hardware is a commodity: many vendors sell x86 boxes that allow a third-party OS (see `market/competitors.md` §E). Their own OSes cover storage, Docker apps, media and backup well, and are improving fast. HomeOS does **not** compete in that category.

| We are | We are not |
|---|---|
| The private cloud for you and your people | Another NAS operating system / "Synology replacement" |
| Hardware-neutral: "runs on boxes you can buy" (and later an optional own appliance) | A hardware brand that competes on bays, CPUs or transcoding |
| Defined by keys in the owner's hand and a cross-owner, cross-vendor friend network | Defined by storage features, app count or RAID options |

Consequences:

- **Lead with the people, not the box.** Messaging and website never open with drives, bays or RAID. Storage redundancy is expected, not advertised.
- **The difference must be felt in the first 15 minutes:** boot from USB, pair the phone, unlock with your key, connect one friend's box. Setup on third-party hardware must be at least as easy as a vendor NAS out of the box — otherwise the security advantage does not count.
- **Show the friend network early.** A minimal "back up to my brother's box" demo is worth more than any storage feature (timing proposal in open decisions below).

## USP (one sentence)

> **HomeOS is the home cloud you unlock with a key in your hand and connect with people you trust — no company, no account, no AI in between unless you allow it.**

## Two pillars

> Decided 2026-12-10 by @mwelser, pending @hippohunter: **two pillars**. "AI on your terms" is no longer a pillar of its own; governing AI agents is part of pillar 1. See "AI and agents" below.

| Pillar | What it means | Proof points |
|---|---|---|
| **1. Your key in your hand** | Everything encrypted at rest, always; unlock with passphrase by default, or switch to Paranoid mode where only your hardware key + PIN opens it. **Every access is yours to grant:** apps, friends, groups and AI agents get scoped, revocable, logged access — and the audit log (later the privacy report, feature idea #5) shows what happened | ADR 0004, ADR 0012, `agents.md`; in Paranoid mode no unlock without possession |
| **2. A cloud made of your people** (family, friends, clubs, interest groups, colleagues; many groups at once) | Pair nodes of different owners directly; share, back up each other, pool compute; key-in at a friend's place; Paranoid mode; encrypted share links for anyone without HomeOS | `p2p.md`, ADR 0005, ADR 0007 |

### AI and agents: the gatekeeper, not the assistant

HomeOS does not ship its own AI assistant or models. It decides what an AI may see — under the same rules as apps and friends.

| For whom | What | When |
|---|---|---|
| Households and families | Local "smart" features without the word *agent*: search, text recognition, face grouping — provided by the packaged photo and document apps, on the box | Phase 2 |
| Professionals and technical owners | Governed gateway for external agents (MCP): capability tokens, **read-only first**, confirmation for anything that changes or leaves the home, audit log, "leaves your home" marking | Phase 4 |
| Nobody | Own HomeOS agents or own models | — |

Why not a pillar: not unique (umbrelOS has agents with access control), good local models need GPUs that cheap home boxes lack, prompt injection is unsolved and an agent incident would hit our core promise of trust, and many privacy-aware users distrust AI — it must not lead the message.

Foundation (expected, not differentiating): photos, documents, backups, apps, multi-user, reproducible open source.

## Brand guardrails: secure and private, not anonymous

HomeOS is **not** an anonymity tool and must never look like one. No Tor/darknet image.

| Use | Avoid |
|---|---|
| secure, private, encrypted, your data at home, your key, my data — my identity (= ownership) | anonymous, untraceable, hidden, darknet, Tor, "invisible to authorities" |
| end-to-end encrypted, post-quantum, open source, audited | "NSA-proof", "unhackable", "uncensorable" |
| trusted friends and family, known people | strangers, anonymous peers, underground |
| transparent: privacy report, audit log, honest limits | secrecy as a selling point |

Rationale: our target groups (families, professionals with confidential data) buy trust and compliance. An anonymity image would scare them off, attract abuse and invite regulatory suspicion. Technically consistent with the rejected stealth mode (`feature-ideas.md` §D).

## What we deliberately don't do

- Compete on app count, VMs, media-server features or UI breadth.
- Offer a hosted cloud.
- Build our own AI agents or models, or lead the messaging with AI. HomeOS is the gatekeeper, not the assistant.
- Lock users to our hardware or keys.

## Target groups — decision needed

| Option | Fit | Note |
|---|---|---|
| **A. Privacy-aware households & families** (iCloud/Google Photos replacement) | High | Biggest market, needs very good mobile apps |
| **B. Circles of friends/family with one technical person** | Very high for pillar 2 | Natural growth: every user brings friends (network effect) |
| **C. Small professionals with confidential data** (doctors, lawyers, tax advisors) in the EU | High for pillar 1 (incl. governed AI) | Willing to pay; Umbrel's noncommercial license excludes commercial use, AGPL + commercial license doesn't |
| **D. Clubs, interest groups and communities** (sports and music clubs, photo clubs, owners' associations, parent groups) | Very high for pillar 2 (with groups, ADR 0010) | Strong multiplier: one club brings dozens of members; club archives are often in free clouds today |
| **E. Professional photographers** | Medium — later segment | Mutual offsite backup among colleagues; demanding (RAW, performance, client galleries); validate with interviews first |

Proposal: **B as entry (with A as the broad message), C as the first paying segment.**

## Messaging (draft)

- Mission line: *Bring your cloud back home. Privacy & security first — my data, my identity.*
- Headline: *Your cloud. Your key. Your people.*
- Sub: *Photos and documents stay encrypted at home. Unlock with a key you hold. Share and back up directly with friends — without any company in between.*
- Proof line: *Open source (AGPL). Reproducible builds. Post-quantum by default. No account. No phone-home.*

## Risks to the USP

- Competitors can add encryption at rest and native remote access (Umbrel announced built-in remote access). Pillar 1 alone is not durable — **pillar 2 (friend network) is the hardest to copy** because it requires a different architecture, not a feature.
- The friend network only has value if friends also run HomeOS → onboarding of the *second* node must be trivial (key-in, QR) and cheap hardware must work.
- **Vendor NAS OSes evolve quickly** (UGREEN in particular) and may add single features such as "backup to a friend". A consistent model of owner-held keys + friend network + kernel enforcement is hard to retrofit because it is architecture, not a feature — but only if we ship it visibly and early.
- Hardware keys add friction. Setup must make it feel like a feature, not a hurdle.

## Open decisions

- [ ] Confirm the pillars — **two pillars**, AI governance within pillar 1: confirmed by @mwelser 2026-12-10, pending @hippohunter
- [ ] Choose primary target group (A/B/C)
- [x] Confirm feature scope — accepted 2026-12-07, see `docs/features.md`
- [ ] Verify the encryption-at-rest gap at Umbrel before using it publicly
- [ ] Category "not a NAS OS" — confirmed by @mwelser 2026-12-11, pending @hippohunter
- [ ] Decide whether a minimal friend-backup demo (two nodes, encrypted backup, no groups) moves ahead of Phase 3 in `roadmap.md`
