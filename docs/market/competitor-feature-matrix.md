# Competitor feature matrix, scoring and ranking

> Status: snapshot **2026-12-11**. Internal document. Complements `competitors.md` (landscape) and the detailed analyses `competitor-umbrelos.md`, `competitor-homecloud.md`.
> **HomeOS is in Phase 0: nothing in the HomeOS column has shipped.** It shows the planned scope (`features.md`) with the phase. Competitors are rated on what they ship today.
> Facts marked _(verify)_ come from general knowledge, not from a checked source. Verify every claim before external use.
> Scores are **judgements from HomeOS' perspective** (privacy-first home cloud for households and small professionals), not a neutral product test.

## 1. All systems in scope

| # | System | Category | Licence / model | Hardware |
|---|---|---|---|---|
| 1 | **umbrelOS** (Umbrel) | Home cloud OS | PolyForm Noncommercial; OS free | Own (Umbrel Home, Pro) + DIY x86 / Raspberry Pi 5 |
| 2 | **StartOS** (Start9) | Sovereign personal server OS | MIT | Own (Server One) + DIY x86 / ARM / Raspberry Pi |
| 3 | **ZimaOS / CasaOS** (IceWhale) | Home server / NAS OS | Free up to 4 disks and 3 users; $29 lifetime licence beyond | Own (ZimaBoard 2, ZimaCube) + any x86-64 |
| 4 | **Homecloud** (Libernest) | Home cloud appliance | Commercial, one-time purchase | Own ARM cube |
| 5 | **Synology BeeStation** | Consumer personal cloud | Proprietary | Own, single drive |
| 6 | **HexOS** | Simplified UI on TrueNAS | Paid licence, cloud account | DIY x86 |
| 7 | **Synology DSM** | NAS OS | Proprietary | Own (DiskStation) |
| 8 | **UGREEN UGOS Pro** | NAS OS | Proprietary | Own (NASync, iDX) |
| 9 | **TerraMaster TOS 7** | NAS OS | Proprietary | Own (TNAS) |
| 10 | **QNAP QTS / QuTS** | NAS OS | Proprietary | Own |
| 11 | **Minisforum MinisCloud OS** | NAS OS | Proprietary | Own (N5 series) |
| 12 | **TrueNAS Community Edition** | NAS / storage OS | Open source (GPL) | Own (TrueNAS Mini) + DIY x86 |
| 13 | **Unraid** | NAS / homelab OS | Paid licence _(verify)_ | DIY x86 |
| 14 | **Nextcloud** (Hub / AIO) | Self-hosted collaboration cloud | AGPL; enterprise subscription | Any server |
| 15 | **Cosmos Cloud** | Self-hosting control panel | Open source | Any server |
| 16 | **Runtipi** | App manager | Open source | Any server |
| 17 | **YunoHost** | Self-hosting distribution | AGPL | Any server |
| 18 | **Cloudron** | App platform | Commercial subscription _(verify)_ | Server / VPS |
| 19 | **FreedomBox** | Privacy server distribution | Open source (Debian) | Any server |
| 20 | **Ente Photos** | End-to-end encrypted photo cloud | AGPL; subscription, self-hostable | Hosted or own server + S3 |
| 21 | **Proton Drive** | End-to-end encrypted cloud drive | Subscription | Hosted |
| 22 | **iCloud + Advanced Data Protection** | End-to-end encrypted Apple cloud | Subscription | Hosted |

## 2. Feature matrix

Legend: ✅ yes · 🟡 partial, opt-in, via add-on app or with limits · ❌ no · ❔ not advertised / unknown · **P1…P7** = planned HomeOS phase · n/a = not applicable.
Columns: the 11 systems closest to HomeOS. Panels (Cosmos, Runtipi, YunoHost, Cloudron, FreedomBox), QNAP, MinisCloud, HexOS, Homecloud, Proton and iCloud are rated in §5 only.

### 2.1 Security and privacy

| Feature | HomeOS | umbrelOS | StartOS | ZimaOS | UGOS Pro | TOS 7 | DSM | BeeStation | TrueNAS | Unraid | Nextcloud | Ente |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Whole data volume encrypted at rest **by default** | P1 | ❔ | ❔ | ❔ | 🟡 folder-level, opt-in (since 08/2026) | 🟡 AES-256, opt-in _(verify)_ | 🟡 encrypted shared folders, opt-in | ❔ | 🟡 dataset encryption, opt-in | 🟡 opt-in _(verify)_ | 🟡 server-side encryption, opt-in | ✅ E2E |
| Unlock with owner's hardware key (FIDO2), Paranoid mode | P1 | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Data leaving the box encrypted end-to-end (backups, shares) | P2/P3 | 🟡 encrypted backups | 🟡 password-encrypted backups | ❔ | ❔ | ❔ | 🟡 _(verify)_ | 🟡 | 🟡 encrypted replication | ❔ | 🟡 E2E per folder, opt-in | ✅ |
| Post-quantum crypto by default | P3/P5 | ❔ | ❔ | ❔ | ❔ | ❔ | ❔ | ❔ | ❔ | ❔ | ❔ | ❔ |
| No vendor account needed (incl. remote access) | ✅ | 🟡 local yes; remote via Tailscale account or Tor | ✅ | ✅ self-generated device ID | 🟡 _(verify)_ | 🟡 TNAS.online needs TerraMaster account | 🟡 QuickConnect needs Synology account | 🟡 _(verify)_ | ✅ | 🟡 _(verify)_ | ✅ | 🟡 hosted account; self-host possible |
| Open source | ✅ AGPL | 🟡 source-available, non-commercial | ✅ MIT | 🟡 CasaOS open; ZimaOS _(verify)_ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ | ✅ AGPL | ✅ AGPL |
| App isolation, cross-app access only with permission | P2 (kernel-enforced, ADR 0012) | 🟡 per-app storage controls (2.0) | 🟡 LXC per service | ❔ | ❔ | ❔ | 🟡 | n/a | 🟡 | 🟡 | n/a | n/a |
| Immutable root, signed A/B updates | P5 | ❔ | 🟡 image-based _(verify)_ | ❔ | ❔ | ❔ | ❔ | ❔ | 🟡 boot environments | ❔ | ❌ | n/a |
| 2FA | P2 | ✅ | ❔ | ❌ (review of 1.6) | ✅ _(verify)_ | ✅ _(verify)_ | ✅ | ✅ _(verify)_ | ✅ | 🟡 _(verify)_ | ✅ | ✅ |
| No telemetry / no phone-home | ✅ | ❔ | ✅ _(verify)_ | ✅ vendor claim | ❔ | ❔ | ❔ | ❔ | ❔ | ❔ | ✅ self-hosted | ✅ _(verify)_ |

### 2.2 People, remote access, sharing

| Feature | HomeOS | umbrelOS | StartOS | ZimaOS | UGOS Pro | TOS 7 | DSM | BeeStation | TrueNAS | Unraid | Nextcloud | Ente |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Remote access without a third-party service | P3 | ❌ Tailscale / Tor; built-in "in the works" | ✅ StartTunnel, WireGuard | ✅ P2P, "no third-party server" (vendor claim) | 🟡 UGREENlink (vendor service) | 🟡 TNAS.online (vendor network) | 🟡 QuickConnect (vendor relay) | 🟡 vendor relay | 🟡 WireGuard manual / TrueNAS Connect | 🟡 _(verify)_ | ✅ own domain/setup | n/a (hosted) |
| **Friend network across owners** (pairing, direct) | **P3** | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | 🟡 federation between servers | ❌ |
| Mutual backup between different owners | **P3** | 🟡 Umbrel-to-Umbrel via shared Tailscale account | ❌ | ❌ | ❌ | ❌ | 🟡 to another Synology with shared credentials | ❌ | 🟡 replication via SSH keys | ❌ | ❌ | ❌ |
| Groups / circles (clubs, families) with shared spaces | P3b | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | 🟡 groups, federated shares | 🟡 family plan, shared albums |
| Share links for people without the system | P3 (E2E, key in URL fragment) | ❔ | ❔ | 🟡 one link, not E2E | 🟡 | 🟡 | 🟡 | 🟡 | 🟡 WebShare (TrueNAS 26) | ❔ | ✅ incl. E2E links (Hub 26) | ✅ E2E |
| File request links (outsiders upload) | P3 | ❔ | ❔ | ❔ | ❔ | ❔ | ✅ | ❔ | ❔ | ❔ | ✅ incl. encrypted file drops | ❔ |
| Pooled compute across friends | P6 | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| Key-in at a friend's box | P3 | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |

### 2.3 Photos and documents

| Feature | HomeOS | umbrelOS | StartOS | ZimaOS | UGOS Pro | TOS 7 | DSM | BeeStation | TrueNAS | Unraid | Nextcloud | Ente |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Photo library with local AI (faces, search) | P2 via packaged app | ✅ | 🟡 via apps | ✅ Photos (1.8): map, memories | ✅ AI album, natural-language search | ✅ AI photos | ✅ Synology Photos | ✅ | 🟡 via apps | 🟡 via apps | 🟡 apps (Memories, Recognize) | ✅ on-device ML |
| Phone photo backup app | P2 (packaged app's client), own app P7 | 🟡 iOS app in beta (2.0) | ❌ | ✅ Zima Client, Live Photos | ✅ | ✅ TNAS Mobile | ✅ | ✅ | ❌ | ❌ | ✅ | ✅ |
| Import from iCloud / Apple Photos | P2 conditional (ADR 0008) | ❔ | ❌ | ❔ | ❔ | ❔ | ❔ | ✅ | ❌ | ❌ | ❔ | 🟡 _(verify)_ |
| Read-only originals (no accidental edits) | P2 (ADR 0008) | ❌ | ❌ | ❌ | ❌ | ❌ | 🟡 WriteOnce folders | ❌ | 🟡 immutable snapshots | ❌ | ❌ | ❌ |
| Document archive with OCR, deadlines | P2 (Paperless packaged; own MVP conditional) | 🟡 app | 🟡 app | 🟡 app | 🟡 text extraction, AI file organisation | ❔ | ❌ _(verify)_ | ❌ | 🟡 app | 🟡 app | 🟡 apps | ❌ |
| Office editing in the browser | ❌ (Later) | ✅ open, edit, sign (2.1) | ❌ | ❔ | ❔ | ✅ | ✅ Synology Office | ❔ | ❌ | ❌ | ✅ | ❌ |
| Voice memo transcription | ❌ (Later) | ✅ (2.1) | ❌ | ❌ | ✅ | ❔ | ❔ | ❌ | ❌ | ❌ | 🟡 Assistant | ❌ |

### 2.4 Storage and backup

| Feature | HomeOS | umbrelOS | StartOS | ZimaOS | UGOS Pro | TOS 7 | DSM | BeeStation | TrueNAS | Unraid | Nextcloud | Ente |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Drive redundancy, replace while running | P1 (btrfs RAID1) | ✅ FailSafe | ❔ | ✅ | ✅ RAID 0/1/5/6/10 | ✅ TRAID | ✅ | ❌ single drive | ✅ ZFS | ✅ parity | n/a | n/a |
| Parity RAID (RAID5/6, RAID-Z) for many drives | ❌ (ADR 0013) | ✅ "choose how many drives can fail" | ❔ | ✅ _(verify)_ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ | n/a | n/a |
| Data checksums / self-healing | P1 | ❔ | ❔ | ❔ | 🟡 btrfs | ✅ btrfs | ✅ data checksum | ❔ | ✅ | 🟡 | n/a | n/a |
| Snapshots / "view folder at a past date" | P1 | ✅ Rewind | ❔ | ❔ | ✅ _(verify)_ | ✅ | ✅ | ❔ | ✅ | 🟡 | 🟡 file versions | ❌ |
| Backup to USB / NAS | P2 | ✅ | ✅ differential | ✅ 3-2-1 | ✅ | ✅ | ✅ | 🟡 | ✅ | 🟡 | 🟡 host | n/a |
| Backup to commercial cloud (S3, Google Drive …) | ❌ (friends instead) | ❔ | ❔ | ✅ cloud mount, 3-2-1 | ✅ | ✅ | ✅ | ✅ BeeProtect | ✅ cloud sync | 🟡 apps | 🟡 | n/a |
| SSD cache / tiering | ❌ | ❔ | ❌ | ❔ | ✅ | ✅ _(verify)_ | ✅ tiering (7.3) | ❌ | ✅ | ✅ cache pool | n/a | n/a |
| Mac Time Machine target | Should | ❔ | ❌ | ❔ | ✅ _(verify)_ | ✅ _(verify)_ | ✅ | ✅ | ✅ | ✅ | ❌ | n/a |

### 2.5 Apps, AI, platform

| Feature | HomeOS | umbrelOS | StartOS | ZimaOS | UGOS Pro | TOS 7 | DSM | BeeStation | TrueNAS | Unraid | Nextcloud | Ente |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| App store | P2, small and curated, permission manifests | ✅ 400+ | ✅ | ✅ | ✅ | ✅ | ✅ | 🟡 few | ✅ | ✅ community | ✅ Nextcloud apps | n/a |
| Docker / Compose | 🟡 Compose within sandbox rules (ADR 0012) | ✅ | ❌ own packaging (LXC) | ✅ | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ | n/a | n/a |
| Virtual machines | ❌ (No) | ✅ | ❌ | ✅ ZVM | ✅ _(verify)_ | ✅ KVM | ✅ | ❌ | ✅ | ✅ | n/a | n/a |
| Built-in AI assistant / local LLM | ❌ (No; Ollama as app: Should) | 🟡 Ollama + agents | ❌ | 🟡 "agent server" | ✅ Uliya (local, optional cloud APIs) | ✅ "AI-native", OpenClaw | 🟡 AI Console | ❌ | ❌ | ❌ | ✅ Assistant | ❌ |
| Agent gateway with scoped, audited access | P4 (read-only first) | 🟡 connect agents, choose access | ❌ | ❔ | ❔ | 🟡 | 🟡 data masking | ❌ | ❌ | ❌ | 🟡 | ❌ |
| Own hardware with support | ❌ (Phase 5+, optional) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | 🟡 partners | n/a |
| Runs on third-party hardware | ✅ amd64 (ADR 0014) | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ✅ | n/a |
| Desktop sync client (Windows / macOS) | ❌ (ADR 0011: no desktop software; SMB + browser) | 🟡 network drive | ❌ | ✅ | ✅ | ✅ | ✅ Drive client | ✅ | ❌ | ❌ | ✅ | ✅ |
| Price | Free (AGPL) | OS free; hardware | Free; hardware | Free ≤ 4 disks / $29 | With hardware | With hardware | With hardware | With hardware | Free (CE) | Licence | Free self-hosted | Subscription |

## 3. What competitors have and HomeOS does not

| Feature | Who has it | HomeOS today | Recommendation |
|---|---|---|---|
| **Backup to a commercial cloud / S3** (age-encrypted) | ZimaOS, UGOS, TOS, DSM, BeeStation, TrueNAS | ❌ (friends instead) | **Add as Should, opt-in, encrypted before upload.** The friend network has a cold-start problem: the first user has no friend with a box yet. An encrypted offsite copy from day one closes the gap without breaking principle 5 (opt-in). |
| **Desktop sync client** (Windows / macOS) | DSM, Nextcloud, Ente, ZimaOS, UGOS, TOS, BeeStation | ❌ by decision (ADR 0011) | Keep, but **test with users**: documents and offline files on laptops are an everyday need. Revisit after beta interviews; SMB and browser may not be enough for type C (professionals). |
| **Parity RAID** (RAID5/6, RAID-Z) | almost all NAS OSes, Umbrel | ❌ (ADR 0013: btrfs RAID1 only) | Fine for tiers S/M. For tier L (4–6 HDDs) RAID1 wastes half of the capacity → **follow-up in ADR 0013**: evaluate mdadm RAID6 + dm-integrity + btrfs, or accept as limitation. |
| Office editing in the browser | Umbrel 2.1, TOS, DSM, Nextcloud | Later | Packaged app (Collabora / OnlyOffice) in Phase 2+, no own development. |
| Voice memo transcription | Umbrel 2.1, UGOS | Later | Packaged app with local model; low priority. |
| Built-in AI assistant / local LLM | UGOS, TOS, Nextcloud, (Umbrel, DSM) | ❌ by decision | Keep "gatekeeper, not assistant" (`positioning.md`). Vendors now compete on AI — our message is control, not features. |
| Virtual machines | Umbrel, ZimaOS, UGOS, TOS, DSM, TrueNAS, Unraid | ❌ by decision | Keep "No". |
| SSD cache / data tiering | DSM, UGOS, TOS, TrueNAS, Unraid | ❌ | Not needed for tiers S/M; revisit for tier L. |
| Large app catalogue (400+) | Umbrel | ❌ by decision | Keep: curated and isolated beats many. |
| Own hardware with support | Umbrel, Start9, Zima, all NAS vendors | ❌ until Phase 5+ | ADR 0014: certified third-party boxes first. |
| Ransomware detection / security scanner | TOS, UGOS (virus scan), DSM | 🟡 read-only snapshots | Later: alert on mass-change patterns using snapshot diffs. |
| Mature multi-device ecosystem (TV apps, many clients) | DSM, UGOS | ❌ | Out of scope; browser + phone app. |

## 4. Analysis per system

**umbrelOS** — Best UI and onboarding, fast releases (1.0 → 2.1 within months), multi-user since 2.0, photos with AI, transcripts, document signing, FailSafe redundancy, connect-your-agents. Weak spots: remote access relies on Tailscale or Tor (built-in "in the works"), no encryption at rest advertised, non-commercial licence. **Lesson:** this is the UX bar HomeOS must reach. **Threat: high.**

**StartOS** — Closest in values: open source (MIT), sovereignty, own tunnel (StartTunnel) and WireGuard, encrypted differential backups, LXC isolation (0.4, July 2026). Weak spots: crypto/Bitcoin community, little for photos and documents, technical audience. **Lesson:** strong on self-hosted networking without third parties — compare our `netd` design with StartTunnel. **Threat: medium–high** (values), low for households.

**ZimaOS** — Has moved fastest towards HomeOS' positioning: free on any x86, account-free device ID, P2P remote access "without a third-party server" (vendor claim, unverified), Photos app with mobile backup (1.8, October 2026), 3-2-1 backup, cheap own hardware. Weak spots: no encryption focus, 2FA missing in the 1.6 review, no friend network, partly closed _(verify)_. **Lesson:** "runs on any box + simple remote access + photos" is no longer a differentiator. **Threat: rising to high** (closest hardware-neutral UX competitor).

**UGREEN UGOS Pro** — Monthly releases, strongest local AI (AI album, transcription, local LLM), good hardware per price. Folder encryption only since August 2026 and only opt-in; remote access via vendor service; closed. **Lesson:** feature velocity is high; competing on features loses. **Threat: medium.**

**TerraMaster TOS 7** — Redesigned in 2026: btrfs snapshots, TRAID, AI photos, Office editing, VM manager, ransomware detection. Remote access requires a TerraMaster account; "AI-native" is largely marketing per reviews. **Threat: low–medium.**

**Synology DSM** — Most mature NAS OS: checksums, encrypted shared folders, Photos, Drive (desktop client), Office, tiering, more than 50 security updates per year. Closed, QuickConnect via Synology account, history of drive restrictions (relaxed in 7.3 for 2025 models). **Lesson:** reliability and long-term updates are what buyers trust. **Threat: medium** (mass market).

**Synology BeeStation** — Simplest setup, iCloud Photos import, desktop client. Single drive without redundancy, closed ecosystem, cloud backup via Synology. **Lesson:** onboarding and the iCloud import set the bar for ADR 0008. **Threat: high** for households.

**TrueNAS CE** — Strongest storage (ZFS, snapshots, replication, dataset encryption), open source. Expert tool, no consumer UX, no photo/document focus. **Lesson:** storage integrity is expected; HomeOS must not be weaker here. **Threat: low.**

**Unraid** — Mixed drive sizes, large community, paid licence, homelab audience, no privacy focus. **Threat: low.**

**Nextcloud** — The only competitor with **cross-owner sharing (federation)** and growing E2E (browser setup, E2E public links and file drops since Hub 26 Winter). Heavy to run, E2E opt-in per folder, admin effort. **Lesson:** federation proves demand for cross-server sharing; our friend network must be simpler (pairing, no admin). **Threat: medium.**

**Ente Photos** — Best privacy for photos: audited E2E, on-device ML, legacy feature, encrypted sharing, self-hostable. Photos only, hosted by default. **Lesson:** for privacy-aware photo users, Ente is the benchmark to beat — HomeOS must explain why "at home + your people" is better than "E2E in a cloud". **Threat: high** (photos).

**Others** (rated in §5 only): QNAP (feature-rich, security incident history _(verify)_), MinisCloud (very young), HexOS (cloud account required), Homecloud (closed, Tailscale, weak hardware), Cosmos / Runtipi / YunoHost / Cloudron / FreedomBox (server tools, not household products), Proton Drive and iCloud ADP (E2E but data not at home, subscription).

## 5. Scoring and ranking

### Method

Six criteria, scored 1 (poor) to 5 (excellent) on the **shipped** product, weighted by what HomeOS' target groups value:

| Criterion | Weight | What counts |
|---|---|---|
| **P** Privacy & security | 25 % | Encryption at rest/E2E, owner-held keys, no vendor account, open source, data at home |
| **N** People & remote without third parties | 20 % | Remote access without vendor services, sharing with other owners, groups, mutual backup |
| **U** Usability & mobile | 20 % | Setup, UI, phone app, effort to run |
| **M** Photos & documents | 15 % | Photo library, AI search, phone backup, document archive |
| **S** Storage & backup | 10 % | Redundancy, checksums, snapshots, backup targets |
| **E** Maturity & ecosystem | 10 % | Release history, apps, community, support |

### Ranking (weighted score, max. 5.0)

| Rank | System | P | N | U | M | S | E | **Score** | Threat to HomeOS |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Ente Photos | 4 | 3 | 5 | 4 | 2 | 4 | **3.80** | High (photos) |
| 2 | umbrelOS | 3 | 2 | 5 | 4 | 4 | 4 | **3.55** | **High** |
| 3 | Synology DSM | 3 | 2 | 4 | 4 | 5 | 5 | **3.55** | Medium |
| 4 | iCloud + ADP | 3 | 2 | 5 | 4 | 2 | 5 | **3.45** | Medium (status quo) |
| 5 | Nextcloud | 4 | 4 | 2 | 3 | 2 | 5 | **3.35** | Medium |
| 6 | ZimaOS | 2 | 3 | 4 | 4 | 4 | 3 | **3.20** | **Rising → high** |
| 7 | UGOS Pro | 2 | 2 | 4 | 5 | 4 | 3 | **3.15** | Medium |
| 8 | Proton Drive | 4 | 2 | 4 | 2 | 2 | 4 | **3.10** | Medium |
| 9 | TerraMaster TOS 7 | 2 | 2 | 4 | 4 | 4 | 3 | **3.00** | Low–medium |
| 10 | StartOS | 4 | 3 | 3 | 1 | 3 | 3 | **2.95** | Medium–high (values) |
| 11 | Synology BeeStation | 2 | 2 | 5 | 3 | 2 | 4 | **2.95** | **High** (households) |
| 12 | Cloudron | 3 | 2 | 4 | 2 | 3 | 4 | **2.95** | Low |
| 13 | QNAP QTS | 2 | 2 | 3 | 4 | 4 | 4 | **2.90** | Low |
| 14 | TrueNAS CE | 4 | 2 | 1 | 1 | 5 | 4 | **2.65** | Low |
| 15 | YunoHost | 3 | 2 | 3 | 2 | 2 | 3 | **2.55** | Low |
| 16 | Homecloud | 2 | 1 | 4 | 4 | 2 | 1 | **2.40** | Medium |
| 17 | HexOS | 2 | 1 | 4 | 1 | 5 | 2 | **2.35** | Low |
| 18 | FreedomBox | 4 | 2 | 2 | 1 | 2 | 2 | **2.35** | Low |
| 19 | Unraid | 2 | 2 | 2 | 1 | 4 | 4 | **2.25** | Low |
| 20 | MinisCloud OS | 2 | 2 | 3 | 2 | 3 | 1 | **2.20** | Low |
| 21 | Cosmos Cloud | 3 | 2 | 2 | 1 | 1 | 2 | **2.00** | Low |
| 22 | Runtipi | 2 | 1 | 3 | 1 | 1 | 2 | **1.75** | Low |
| — | *HomeOS (target, not shipped)* | *5* | *5* | *4* | *3* | *4* | *1* | ***4.00*** | — |

Reading the ranking:

- **No system scores above 4 on both P and N.** That combination — privacy with owner-held keys **and** connecting people without a third party — is the empty spot HomeOS aims at. Nextcloud comes closest (federation) but fails on usability; Ente comes closest on privacy but is a cloud for photos only.
- The HomeOS target score is a **plan, not a result**: maturity is 1, usability 4 is unproven, and photos/documents rely on packaged apps (3). Until Phase 3 ships, HomeOS has no advantage at all.
- **Threat ranking** (who can take our target users first): 1. umbrelOS, 2. Synology BeeStation, 3. Ente Photos, 4. ZimaOS, 5. StartOS, 6. Nextcloud, 7. Synology DSM, 8. UGOS Pro.

## 6. Conclusions for HomeOS

1. **The empty spot is confirmed:** privacy with owner-held keys + friend network without a third party. Nobody ships both. Nextcloud federation shows demand, but it is an admin tool.
2. **Table stakes are rising fast** (2026): photos with local AI, phone backup, redundancy, snapshots, simple remote access are standard at Umbrel, ZimaOS, UGOS, TOS, Synology. HomeOS needs them at parity in Phase 1–2, mostly through packaged apps — but they are not reasons to switch.
3. **ZimaOS is the competitor to watch:** hardware-neutral, free, account-free, P2P remote access, photos. Verify its remote-access architecture and encryption; update `competitors.md` (threat raised from medium).
4. **Close two gaps that hurt the friend network's cold start:** encrypted backup to a commercial cloud/S3 as opt-in (Should), and a minimal "back up to a friend" demo early (`positioning.md`).
5. **Re-check two decisions with users, not now:** no desktop sync client (ADR 0011) and RAID1-only for tier L (ADR 0013).
6. **Benchmarks for messaging:** against Ente ("at home and with your people, not in a cloud"), against Umbrel ("your key, no Tailscale"), against Synology/ZimaOS ("your friends' boxes, any vendor").

## Sources (2026-12-11)

- umbrelOS: https://umbrel.com/umbrelos, https://umbrel.com/support/basics/remote-access, https://nascompares.com/2026/09/18/umbrelos-hits-ver-2-0-how-much-different-is-it/, `competitor-umbrelos.md`
- StartOS: https://www.rootdata.com/projects/detail/Start9, https://community.start9.com/t/guide-updated-automating-backups-on-startos-0-4-0-advanced/5620/1, https://www.sourceforge.net/projects/startos.mirror
- ZimaOS: https://www.zimaspace.com/zimaos, https://www.zimaspace.com/docs/zimaos/features, https://www.zimaspace.com/zimaos/pricing, https://notebookcheck.net/ZimaOS-1-8-brings-a-private-Google-Photos-alternative-to-your-own-NAS.1425249.0.html, https://nascompares.com/news/zimaos-1-6-review-2026-best-easy-diy-nas-software/
- UGOS Pro: https://techtest.org/ugreen-ugos-pro-2026-im-update-check-verschluesselung-ki-und-neue-funktionen-im-ueberblick/, https://www.digitec.ch/en/page/encryption-on-ugreen-nas-ugos-pro-comes-of-age-43413, https://ai.ugreen.com/pages/operating-system, https://www.techradar.com/computing/ugreen-nasync-idx6011-pro-nas-review
- TerraMaster TOS 7: https://www.terra-master.com/blogs/page/tos-7-0-deep-dive, https://forum.terra-master.com/en/viewtopic.php?p=59311, https://terra-master.com/pages/tos7, https://itsfoss.com/terramaster-f4-425-pro-first-impressions/, https://games.gg/news/terramaster-f4-425-pro-review-2026/
- Synology DSM 7.3: https://www.synology.com/en-global/company/news/article/dsm73, https://www.synology.com/en-id/dsm/7.3/software_spec/dsm
- TrueNAS: https://www.truenas.com/wp-content/uploads/2026/03/TrueNAS_Features_Table_February_2026.pdf, https://www.truenas.com/blog/blog-truenas-26-beta1-release
- Nextcloud: https://nextcloud.com/blog/nextcloud-hub26-winter/, https://heise.de/-11186171
- Ente, BeeStation, Homecloud, HexOS, panels, Proton, iCloud: see sources in `competitors.md`
