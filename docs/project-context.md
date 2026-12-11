# Project Context — read this first

> Shared memory of the project for both maintainers and every Claude session (chat or Claude Code).
> Claude has no memory between sessions. **What is not in this repo is not known.**
> Keep this file current: whenever a decision is made, add it to the decision log below in the same commit.

Last updated: 2026-12-10

## 1. What HomeOS is (in one paragraph)

**Mission:** Bring cloud services back into your own four walls. Privacy & security first — my data, my identity.

A privacy-first, distributed home cloud: a Linux-kernel appliance whose entire userland is Go, keeping photos and documents encrypted at home, connecting directly to trusted friends' nodes (sharing, mutual backup, pooled compute) without any company in between, and letting users plug in AI agents under scoped, audited permissions. "HomeOS" is a **working title**.

Details: `README.md`, `docs/vision.md`, `docs/positioning.md`, `docs/features.md`.

## 2. People and roles

| Who | Role |
|---|---|
| Markus Welser (@mwelser) | Co-founder, maintainer. Architecture, security (`keyd`, `policyd`, `agentd`), overall decisions. Head of IT in his day job; deep Microsoft/Azure and self-hosting background. |
| Markus' brother (@hippohunter) | Co-founder, maintainer. Area to be agreed (proposal: `netd`/P2P or `appd` + API/UI). Must confirm ADRs 0001–0007. |
| Claude | Drafts, implements, reviews, documents. Maintainers decide. |

Discussions happen in German; everything in the repo is English.

## 3. Working agreements

- **Docs** (`docs/`, README, ADR drafts): Claude may push directly to `main`.
- **Code:** via pull request. Security-critical components (`keyd`, `policyd`, `agentd`, `netd`, crypto, update signing) need review by **both** maintainers.
- **Architecture/security/crypto/licensing changes:** ADR first (`docs/adr/`), then code.
- ADRs approved by Markus are marked "approved by @mwelser, pending @hippohunter" until @hippohunter confirms.
- Unused branches may be deleted; merged or valuable content is merged first.
- Always develop on the **latest stable Go** (`toolchain` line in `go.mod`, currently go1.27.4).
- No real personal data, keys or photos in the repo; test data is synthetic.
- Process details: `CONTRIBUTING.md`, `docs/guidelines/ai-assisted-dev.md`.

## 4. Current status

- **Phase 0 (Foundation) in progress.** Done: drafts of all core documents, ADR 0001 accepted, ADRs 0002–0012 proposed, guidelines, CI, Go module skeleton (8 placeholder services + CLI, reproducible builds). Open: maintainer reviews, acceptance of Phase-1-relevant ADRs, Phase 1 ADRs, development VM. Authoritative list: exit criteria in `roadmap.md`.
- No functional code yet.
- Repo is **private**. Visibility can be switched to public later — scan the git history for secrets first.

## 5. Decision log

| Date | Decision | Why / note | Where |
|---|---|---|---|
| 2026-12-06 | Build our own home cloud OS instead of using Umbrel/ZimaOS/TrueNAS | Existing platforms are app-first; none combines encryption at rest, a friend network without third-party accounts, and governed AI agents | `vision.md` |
| 2026-12-06 | Name "HomeOS" is only a working title | Name taken many times (existing HomeOS project, former Microsoft Research HomeOS); all good domains taken (see §7) → new name needed before going public | `roadmap.md` |
| 2026-12-06 | License **AGPL-3.0 + CLA** (dual licensing possible) | Real open source for trust; protects against closed SaaS forks; CLA keeps option for commercial licenses | ADR 0003 |
| 2026-12-06 | Linux kernel, no own kernel; immutable, A/B updates | Own kernel/drivers unrealistic for two people | ADR 0002 |
| 2026-12-06 | Key-in at a friend's node: token identifies only, home node decides, selection on owner's phone, scoped guest session | Friend's box is foreign hardware and must never unlock the owner's vault | ADR 0005 |
| 2026-12-07 | Feature scope adopted from umbrelOS analysis (Must/Should/Later/No) | Don't compete on app count/VMs; compete on trust + friend network | `features.md`, `market/competitor-umbrelos.md` |
| 2026-12-07 | Photo library in Phase 2 as a packaged app first (e.g. Immich), own integration later | Early value without months of own photo app work | `features.md` |
| 2026-12-07 | **Hybrid post-quantum crypto by default** (X25519+ML-KEM, Ed25519+ML-DSA, Rosenpass for WireGuard) | Harvest-now-decrypt-later for long-lived private data. Note: AI does not break modern ciphers; the AI risk is implementation bugs → memory safety, fuzzing, audits | ADR 0006 |
| 2026-12-07 | Encrypted share links + file-request links for people without HomeOS | Most real-world sharing goes to people without HomeOS (tax advisors, doctors, relatives); key in URL fragment | ADR 0007 |
| 2026-12-07 | **Go instead of Rust** as core language | PQ crypto in Go stdlib (`crypto/mlkem`, `crypto/mldsa`, hybrid TLS), audited (Trail of Bits 2025), age reference implementation with PQ; ecosystem (containerd, WireGuard, Tailscale, gokrazy); faster for two people. Rust was the first draft | ADR 0001 |
| 2026-12-07 | Hardware key **optional** in normal mode, **required in Paranoid mode** | Low entry barrier; strong opt-in mode. Normal mode unlocks via passphrase or TPM + PIN | ADR 0004 |
| 2026-12-07 | Paranoid mode = hardware key + PIN required (≥ 2 keys), no TPM auto-unlock, new friends only paired in person | One clearly defined high-security mode | ADR 0004, 0005 |
| 2026-12-07 | **TPM auto-unlock after reboot ON by default** in normal mode | Availability after power outages. Trade-off: a box stolen as a whole boots and unlocks (removed drives stay unreadable). Professionals should be steered to Paranoid mode | ADR 0004 |
| 2026-12-07 | Userland = **only Go** on a Linux kernel (gokrazy as reference); bare-metal Go (TamaGo) rejected | Drivers, filesystems, dm-crypt, WireGuard, containers would all have to be written in-house | ADR 0002 |
| 2026-12-07 | Always latest stable Go; `toolchain` pinned in `go.mod`, CI warns when behind | Maintainer preference | `guidelines/coding.md` |
| 2026-12-07 | Friend network extended to **groups**: owners can be members of many groups (family, clubs, interest groups, neighbours, colleagues) and keep individual friendships in parallel; groups isolated from each other — **approved by Markus**, Should, Phase 3b | Markus' requirement; matches real life, strong network effect | ADR 0010 |
| 2026-12-07 | **Mission:** "Bring cloud services back into your own four walls. Privacy & security first — my data, my identity." Identity = ownership, not anonymity | Markus | `vision.md`, README |
| 2026-12-07 | CLI `homeos` is a Must across all phases: feature parity with the web UI, JSON output, same API/permissions/audit log | Markus | `features.md`, `architecture/overview.md` |
| 2026-12-07 | **Usability is top priority** for adoption. Clients = browser + phone app, **no software to install on computers**; CLI runs on the box via optional SSH console (no Linux shell, keys only incl. FIDO2); desktop CLI rejected | Markus | ADR 0011, `vision.md` |
| 2026-12-07 | **Logic once, thin clients:** business logic only in the backend behind `api`; web UI, phone app and CLI generated from one API contract; device-side crypto as shared Go code (`gomobile`) | Markus | `architecture/overview.md`, `guidelines/coding.md` |
| 2026-12-10 | Review fixes: groups use crash-fault-tolerant Raft only among anchors; malicious sequencer/anchors are **detected, not prevented**; BFT not a goal | Review finding P1; Byzantine faults were overstated | ADR 0010, threat model G9 |
| 2026-12-10 | Phase 2 scope split into **binding / conditional / deferred** with fallbacks (Paperless-ngx and Immich packaged, watched import folder) — proposed for confirmation | Review finding P1; ADRs 0008/0009 still proposed | `roadmap.md` |
| 2026-12-10 | Enforcement boundary: `policyd` decides grants, kernel enforces mounts for apps and SMB; Compose only within manifest limits; file-level audit not default (proposed) | Review finding P2 | ADR 0012, G3 |
| 2026-12-10 | Phase 0 status = "in progress" with explicit exit criteria; Phase 1 starts when they are met or waived | Review finding P2 | `roadmap.md` |
| 2026-12-10 | **Phase 2 scope (binding / conditional / deferred) confirmed by @mwelser**, pending @hippohunter | Maintainer approval | `roadmap.md` |
| 2026-12-10 | **ADR 0012 (enforcement boundaries) approved by @mwelser**, pending @hippohunter | Maintainer approval | ADR 0012 |
| 2026-12-10 | Second maintainer's GitHub handle: **@hippohunter**; `@hippohunter` placeholders replaced | — | all ADRs, `roadmap.md` |
| 2026-12-10 | **Two pillars instead of three:** "AI on your terms" merged into pillar 1 ("every access is yours to grant"). HomeOS is the gatekeeper, not the assistant: no own agents/models; Phase 2 smart features via packaged apps; Phase 4 MCP gateway read-only first. Confirmed by @mwelser, pending @hippohunter | Not unique (Umbrel has agent access control), local AI needs GPUs, prompt-injection risk to trust, AI can deter privacy-aware users | `positioning.md`, `agents.md`, `features.md`, README |
| 2026-12-10 | **Development VM:** QEMU (hvf, arm64) + swtpm on macOS, Bash script `dev/vm/vm.sh`, guest **Ubuntu 26.04** (Debian 13 planned, but its arm64 kernel lacks the TPM TIS driver); image swappable for the later HomeOS image; CI runs shellcheck only | Approved plan by @mwelser; Debian→Ubuntu forced by finding | `dev/vm/README.md` |
| 2026-12-11 | **Category: not a NAS OS.** HomeOS is "the private cloud for you and your people", hardware-neutral ("runs on boxes you can buy"); vendor NAS OSes (ZimaOS, UGOS, TOS, MinisCloud) added to the competitor landscape; BYO-friendly hardware recorded as enabler, not competitor. Confirmed by @mwelser, pending @hippohunter | Hardware is commodity, vendor OSes cover storage/apps well; differentiation = owner keys + cross-owner, cross-vendor friend network | `positioning.md`, `market/competitors.md` |
| 2026-12-11 | **ADR 0013 drafted (Proposed):** LUKS2 per drive + btrfs RAID1, read-only snapshots, monthly scrub; hybrid with age for data leaving the box; no hardware RAID, no ZFS, no btrfs RAID5/6; `cryptsetup`/`btrfs-progs` as helper processes | Mainline kernel only, checksums + self-healing, online drive replace, usability | ADR 0013, `crypto.md`, `roadmap.md` |
| 2026-12-11 | **ADR 0014 drafted (Proposed):** hardware-neutral amd64 with tiers S (friend backup node, incl. Raspberry Pi), M (standard: 16 GB, ≥ 2 drives, fTPM, custom Secure Boot keys) and L (photographers/small offices); TPM auto-unlock only on devices passing the certification checklist; arm64 buildable; dev boxes: Beelink ME mini 16 GB + ZimaBoard 2 1664 | Cheap BYO-friendly hardware available; Pi has no measured boot; firmware quality varies | ADR 0014 |
| 2026-12-11 | **Competitor feature matrix, scoring and ranking** of 22 systems (`market/competitor-feature-matrix.md`). Result: no system combines owner-held keys and a friend network without third parties; ZimaOS threat raised to rising/high; gaps to decide: encrypted cloud/S3 backup (opt-in), desktop sync client, parity RAID for tier L | Markus' request | `market/competitor-feature-matrix.md`, `competitors.md` |
| 2026-12-07 | SSH console / CLI with a modern TUI using Charm libraries (Wish, Bubble Tea, Lip Gloss, Bubbles/Huh; MIT, Go) — candidate, confirm in spike | Markus | ADR 0011, `CLAUDE.md` stack |
| 2026-12-07 | Short service names without project prefix (`cmd/keyd`, binary `keyd`); only the CLI is `homeos` | Shorter, readable logs; a project rename touches only CLI and module path | `guidelines/coding.md` |

## 6. Rejected options (don't re-discuss without new facts)

- Own kernel / bare-metal Go (TamaGo) — see ADR 0002.
- Rust as core language — see ADR 0001 (revisit only if Go's PQ/crypto situation changes).
- MIT/Apache or source-available (BSL/PolyForm) licenses — see ADR 0003.
- Unlocking the owner's vault on a friend's box — see ADR 0005.
- Unofficial age forks with own PQ formats — see ADR 0006.
- Anonymity network / stealth mode (Tor, onion routing, cover traffic) — anonymity is not a goal; too slow for large data; see `feature-ideas.md` §D.
- Any Tor/darknet/anonymity image in messaging — HomeOS is "secure and private, not anonymous"; see brand guardrails in `positioning.md`.
- VMs, Bitcoin apps, competing on app count — see `features.md`.

## 7. Business notes (not decided unless stated)

- **Revenue ideas:** commercial licenses for hardware vendors (enabled by AGPL + CLA); own pre-installed appliance (Phase 5+); **HomeOS Key Kit** (2 branded FIDO2 keys + recovery card + guided setup) as upgrade for Paranoid mode; optional paid services (managed relay, encrypted offsite backup) — always opt-in.
- **Key Kit rules:** keys ship sealed in factory state; the project never pre-configures keys or knows PINs; HomeOS works with any FIDO2 key. Candidate suppliers: Nitrokey (Business Fulfillment with own branding, open-source firmware, EU) and Yubico (reseller program, custom etching).
- **Target groups (proposal, open):** entry = circles of friends/family with one technical person (network effect); first paying segment = small professionals with confidential data (doctors, lawyers, tax advisors) in the EU. Umbrel's PolyForm Noncommercial license excludes their commercial use.
- **Before selling anything (Austria):** suitable trade licence (Handelsgewerbe for goods), distance-selling rules (14-day withdrawal), warranty, imprint/T&C, possible registration duties for electronics (Elektroaltgeräteverordnung) — clarify with WKO. Recommended: founders' agreement between the brothers (IP ownership, decisions, exit); trademark registration (EUIPO) once the name is final; legal review of `CLA.md`.

### Domain check (2026-12-06, via Porkbun/RDAP)

`homeos.dev/.org/.net/.eu/.cloud/.tech/.me/.sh/.one/.space/.pro/.info` taken. Aftermarket: `.com` 1.75M USD, `.app` 100k USD, `.io` ~3.6k USD, `.xyz` ~2k USD. Free and cheap: `homeos.systems`, `homeos.network`, `homeos.fyi`, `homeos.now`. Recommendation: choose a new name with `.com` or `.dev` available.

## 8. Open items / next steps

Phase gate items are tracked as exit criteria in `roadmap.md`; this list adds context and order.

1. @hippohunter: review core docs and confirm ADRs 0001–0012.
2. @hippohunter: confirm the **Phase 2 scope** (binding / conditional / deferred) in `roadmap.md` — confirmed by @mwelser 2026-12-10.
3. Accept the Phase-1-relevant ADRs: 0002 (pending both), 0004, 0006, 0012 (approved by @mwelser, pending @hippohunter).
4. Write Phase 1 ADRs: ~~storage encryption layer~~ (ADR 0013 drafted), TPM sealing / PCR policy, C dependencies under the no-cgo rule (libfido2, cryptsetup), image builder (gokrazy-based vs. mkosi vs. own).
5. Development VM: done for LUKS + TPM unlock (`dev/vm/`); open: FIDO2 in the VM (USB passthrough best effort; spike: software authenticator via usbip).
6. Before Phase 2: client API contract ADR (OpenAPI vs. Protobuf/Connect) with code generation, aligned with the IPC format; decide ADR 0008 (incl. macOS helper vs. ADR 0011 conflict) and ADR 0009 (own document MVP needs an effort estimate).
7. Confirm the target group (`positioning.md`). Pillars: two pillars confirmed by @mwelser 2026-12-10, pending @hippohunter.
8. Discuss and decide `docs/feature-ideas.md` (19 ideas).
9. ADR 0010 (groups): evaluate MLS libraries for Go incl. PQ ciphersuites and external sequencer support (issue #5); design two-admin threshold for Paranoid-mode groups.
10. Final project name + domain + GitHub org + trademark check; CLA legal review.
11. Replace placeholders: `<security-email>` (SECURITY.md), `<your-email>` (README), date in `CONTRIBUTORS.md`.
12. Verify Umbrel's lack of encryption at rest before using it in public messaging; review `docs/market/competitors.md`.
13. Review and accept ADR 0014 (reference hardware tiers); buy dev boxes (Beelink ME mini 16 GB, ZimaBoard 2 1664) and run certification checklist items 1, 2, 4; create `docs/hardware/`.
14. Review and accept ADR 0013 (storage layout, drafted 2026-12-11); then test in the dev VM (2 virtual drives, failure, replace, scrub with injected corruption).
15. Decide whether a minimal friend-backup demo moves ahead of Phase 3 (`positioning.md`).
16. Decide gaps from `market/competitor-feature-matrix.md` §3: (a) encrypted backup to commercial cloud/S3 as opt-in Should (cold start of the friend network), (b) re-test "no desktop sync client" (ADR 0011) with users, (c) parity RAID for tier L (follow-up to ADR 0013). Verify ZimaOS remote-access architecture and encryption.

## 9. How to continue with Claude

- **Claude Code:** open the repo; `CLAUDE.md` loads automatically and points here. Start with: "Read docs/project-context.md and continue with open item N."
- **Claude chat:** paste or attach this file plus the relevant docs; results go back into the repo as Markdown/ADR.
- After every session: update §5 (decisions) and §8 (open items) in the same commit as the change.
