# Threat Model

> Status: **Draft** — the single most important Phase 0 document. Every security-relevant design decision must reference it.

## Assets

| Asset | Why it matters |
|---|---|
| Photos and documents (content) | Core private data |
| Metadata (filenames, faces, locations, who shares with whom) | Often as revealing as content |
| Owner's keys and recovery material | Compromise = total loss of confidentiality |
| Friend relationships and keys | Enable impersonation and data exfiltration |
| Audit log | Needed to detect misuse; must not be forgeable |
| Compute lent to friends | Abuse, cost, liability |

## Adversaries

| Adversary | Capabilities | In scope? |
|---|---|---|
| Thief with physical access to a powered-off device | Reads disks | **Yes** — removed drives reveal nothing. Whole stolen box: protected by encryption only with auto-unlock off or in Paranoid mode (ADR 0004) |
| Network attacker (ISP, Wi-Fi, relay operator) | Observes/modifies traffic | **Yes** — sees only ciphertext and traffic metadata |
| Malicious or compromised app | Runs inside HomeOS container | **Yes** — limited to its granted scope |
| Malicious or manipulated AI agent (incl. prompt injection via documents) | Calls tools with a valid token | **Yes** — limited to scope; destructive/outbound actions need confirmation |
| External AI provider | Receives data the user chose to send | **Partly** — we limit and show what is sent; we cannot control what happens afterwards |
| Curious or compromised friend node | Holds our encrypted backups; runs our jobs | **Partly** — backups: yes (ciphertext only); compute: no (plaintext visible during processing) |
| Future quantum-capable adversary ("harvest now, decrypt later") | Records encrypted traffic/backups today, decrypts later | **Yes** — hybrid PQ for all public-key crypto (ADR 0006) |
| Holder of a leaked share link | Has URL incl. fragment key | **Partly** — limited by expiry, download count, optional password, revocation (ADR 0007) |
| Anonymous web recipients / abusers of share and upload links | Unauthenticated access to relay endpoints | **Yes** — rate limiting, size limits, no access beyond the link's scope |
| Malicious or compromised group member | Reads group spaces they belong to; may copy content | **Partly** — limited to the group's spaces; key rotation on removal protects new content (ADR 0010) |
| Compromised group admin | Can add members, change roles | **Partly** — new members see only future content; admin actions are signed and visible to all members; multiple admins recommended; two-admin threshold for Paranoid-mode groups (follow-up) |
| Compromised group anchor (not sequencer) | Disrupts sequencer elections | **Partly** — availability only; cannot forge commits; admins revoke anchor role (ADR 0010) |
| Compromised group sequencer | Delays, withholds, reorders, **equivocates** (forks the group) | **Partly** — forks detected via MLS epoch authenticator cross-checks; group frozen and re-established; not prevented (ADR 0010) |
| Compromised majority of a group's anchors | Persistent stall and forks | **No** — out of scope; owners re-create the group out-of-band. Raft is crash-fault tolerant only, not Byzantine-fault tolerant (ADR 0010) |
| HomeOS project / maintainers | Ship updates | **Yes** — signed, reproducible builds; no backdoor capability; no key escrow |
| Compromised friend's node during key-in | Talks to the owner's plugged-in token; may observe a PIN typed on it; sees displayed content | **Yes** — must not obtain the vault unlock secret or data beyond the approved guest scope (ADR 0005) |
| Attacker with root on a running, unlocked node | Full control | **No** — out of scope; we aim to limit blast radius and detect |
| State-level targeted attacker | Hardware implants, 0-days | **No** |

## Trust boundaries

1. Disk ↔ running system (encryption at rest)
2. Service ↔ service (local IPC, separate users, `policyd` checks)
3. Node ↔ app / agent (sandbox + capability tokens)
4. Node ↔ friend node (WireGuard, explicit pairing)
5. Node ↔ internet (relays, external AI, update server)
6. Device ↔ user (unlock, confirmation prompts)

## Security goals

- G1: Data at rest is unreadable without the owner's key.
- G2: No component other than `keyd` handles long-term keys.
- G3: Every grant to an app, agent, user or peer is authorized by `policyd` and logged; every access is confined to granted scopes — per request (API, agents, peers) or by kernel isolation of mounts (apps, SMB, ADR 0012). File-level operations inside a granted mount are not logged by default.
- G4: Agents cannot perform destructive or outbound actions without confirmation unless explicitly pre-authorized for a bounded task.
- G5: Relays and backup hosts learn nothing beyond traffic metadata and ciphertext size.
- G6: Updates are signed; a compromised update server alone cannot push code.
- G7: Loss of a single device does not lose data if recovery was set up.
- G7a: In Paranoid mode, a stolen powered-off box plus a known passphrase is not enough to unlock; possession of an enrolled hardware key is required.
- G8: Plugging the owner's token into a foreign node never exposes the vault unlock secret; the foreign node only gets a scoped, time-limited session approved on the owner's phone.
- G9: Groups — no split brain under crash faults and partitions; forks caused by a malicious sequencer are detected and the group can be re-established. Byzantine fault tolerance is **not** a goal.

## Known residual risks

- Key loss without recovery = permanent data loss (by design).
- Normal mode with default TPM auto-unlock: removed drives stay unreadable, but a box stolen as a whole boots and unlocks; its data is then protected only by HomeOS login and hardening. Owners needing theft protection switch auto-unlock off (passphrase / TPM + PIN at boot) or use Paranoid mode.
- Data processed on a friend's hardware is visible to that hardware.
- Prompt injection can make an agent misuse the access it legitimately has.
- Traffic metadata (who talks to whom, when, how much) is visible to network observers and relays.
- Content shown in a guest session on a friend's node is visible to that node.
- A PIN typed on a foreign device can be observed by it (mitigated by biometric tokens or phone approval).
- Share links: whoever holds the full link can download until expiry/revocation; browser-side decryption trusts code served by the owner's node; downloaded copies cannot be recalled.

## To do

- [ ] STRIDE pass per component
- [ ] Abuse cases for agents (prompt injection through documents and photos' EXIF/OCR text)
- [ ] Decide on secure boot / TPM usage and its limits
