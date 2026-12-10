# 0010 — Groups ("circles") and membership in many groups

- **Status:** Proposed (approved by @mwelser 2026-12-07, pending @hippohunter)
- **Date:** 2026-12-07
- **Deciders:** @mwelser, @hippohunter

## Context

The friend network (`p2p.md`) is designed **pairwise**: owner A trusts owner B. Real life is organised in groups: family, circles of friends, clubs (sports, music, fire brigade), interest groups (photo club, hiking group), neighbours / owners' associations, colleagues and small teams, parent groups.

Requirement from @mwelser (2026-12-07): an owner must be able to be a **member of several groups at the same time** and be connected to **different friends individually**, with each relationship kept separate.

Brand guardrail (`positioning.md`): groups consist of **people who know each other**. No public groups, no discovery of strangers.

## Options considered

1. **Pairwise only** — groups emulated by sharing with each member individually. Simple; does not scale (30 club members = 30 shares, no shared space, no group backup, no clean leave).
2. **Central group server** (one node hosts the group) — simple; single point of failure and a privileged admin node; contradicts the distributed model.
3. **Groups as first-class, distributed objects** — each group has its own identity, membership list, keys and spaces; replicated across members' nodes; an owner's node holds many independent memberships plus individual friendships.

## Decision

Option 3.

### Model

```
Owner node
├── Individual friendships (pairwise, as today)        Anna, Ben, …
└── Memberships (any number)                            Family · Photo club · Hiking group · Owners' association · …
    └── per group: own keys, own spaces, own roles, own policies
```

- An owner can belong to **any number of groups** and keep **any number of individual friendships** in parallel. The same person can be an individual friend *and* a member of shared groups; each relationship has its own grants.
- **Isolation between groups:** a group never learns which other groups a member belongs to, nor sees data of other groups. Data moves between groups only when the owner explicitly shares it.
- **Per-group display profile:** owners may choose the name/avatar shown in each group (e.g. full name in the family, first name in the club). This is presentation, not anonymity — members still know each other and pairing is explicit.

### Group objects

| Element | Description |
|---|---|
| Group identity | Group key pair; membership list signed by group admins; replicated to all members |
| Roles | `owner/admin` (manage members and roles), `member` (read/write in spaces as permitted), `guest` (read-only, time-limited) |
| Spaces | Shared albums, document folders, calendars within the group; each space has its own content keys and permissions |
| Policies | Per group: may members store backups for each other? lend compute? use agents in group spaces? |
| Invitations | Invite by key exchange (QR/link), or in person via key-in (ADR 0005); in Paranoid mode only in person |

### Joining and leaving

- Joining requires an invitation from an admin **and** acceptance by the invitee; no automatic or public joining.
- On leave or removal, **group and space keys are rotated** so the former member cannot read new content. Content already copied cannot be recalled (documented limit, same as ADR 0005/0007).
- Groups survive without any single node: admin rights can be held by several members; the group lives on as long as members' nodes exist.

### Crypto

Group key agreement and rotation use an established, standardised protocol with an audited Go implementation — candidate: **MLS (Messaging Layer Security, RFC 9420)**, with post-quantum ciphersuites as they become available (ADR 0006). No custom group crypto (hard rule 1). Library selection is a follow-up decision.

**Note on terminology:** MLS speaks of "messages". In HomeOS these are **machine-to-machine control data between members' nodes** (member added/removed, key updates, "new content in a group space" notifications) — **not** a chat feature. HomeOS has no messenger (see `feature-ideas.md` §D). MLS assumes a delivery service that distributes these control messages reliably and in order; in HomeOS this role is taken by the members' nodes themselves (design follow-up).

### Ordering of group changes: anchors and sequencer

MLS requires that all commits of a group (member added/removed, key updates) are applied in **one total order** per epoch; concurrent commits would fork the group's keys. Something must order them.

**Design (proposal):**

1. **Anchor nodes:** each group designates 2–5 anchor nodes, typically the admins' boxes that are usually online.
2. **Sequencer:** one anchor orders and distributes the group's control messages (commits). It is elected among the anchors only, using an established consensus library (`hashicorp/raft` or `etcd-io/raft`) — no custom consensus.
3. **Failover:** if the sequencer goes offline, the remaining anchors elect a new one by majority of anchors (with 3 anchors, 2 suffice). Raft terms and MLS epoch numbers fence off a former sequencer that comes back — this prevents split brain **among honest anchors after crashes or network partitions**, not against a malicious anchor (see fault and trust model below).
4. **Members** are ordinary nodes: they pull pending control messages when they come online and verify them.

**The sequencer has no cryptographic privileges:**
- It cannot decrypt anything beyond what it may read as a member.
- It cannot forge commits or add members: every commit is signed by its author, membership changes require an admin signature, and every node verifies them.
- It **can** misbehave on ordering and delivery: delay or withhold commits, reorder pending commits, and **equivocate** (send different valid commits for the same epoch to different members, forking the group). See the fault and trust model below for detection and recovery.

#### Fault and trust model

Raft (both candidate libraries) is **crash-fault tolerant**: with 2f+1 anchors it tolerates f crashed or unreachable anchors, but it **assumes no anchor lies**. Raft therefore provides availability and ordering among honest anchors — it does **not** protect against a malicious anchor or a malicious majority. Integrity comes from MLS and signatures; equivocation is **detected**, not prevented.

Detection mechanism: members verify commit signatures, epoch numbers and the MLS transcript hash, and cross-check the **epoch authenticator** with other members they are connected to (peer gossip). Diverging authenticators for the same epoch reveal a fork.

| Scenario | Effect | Detection | Recovery | Tolerated? |
|---|---|---|---|---|
| ≤ f anchors crash / offline | None on safety; failover elects a new sequencer | Raft | Automatic | **Yes** |
| Majority of anchors offline | Control plane stalls (no member changes, no key rotation); content keeps working | Members see no new epochs | Wait, or admins designate new anchors | **Yes** (degraded) |
| One compromised anchor (not sequencer) | Can disrupt elections (repeated elections → liveness attack); cannot forge commits | Election churn visible to admins | Admins revoke its anchor role (signed admin action) | **Partly** — availability only |
| Compromised sequencer | Delay, withhold, reorder; **equivocation → fork** | Stalls; epoch-authenticator mismatch between members | Members freeze the group on fork detection; admins remove the anchor and re-establish group state with a new epoch and key rotation | **Partly** — detected, not prevented |
| Compromised majority of anchors | Persistent malicious sequencer: stall and forks; the group cannot heal through Raft | As above | Out-of-band: owners re-create the group without the compromised nodes | **No** |
| Compromised admin node (often also an anchor) | Can add members (signed, visible to all) → those members read **future** content | Membership change visible to all members | Other admins remove the added members and the admin; key rotation | **No** for future content until noticed |

**What we claim:** no split brain under crash faults and partitions; under malicious anchors, forks and stalls are **detected** and the group can be re-established, but availability and future-content confidentiality are not guaranteed. We do **not** claim Byzantine fault tolerance.

**Recommendations / follow-up:**
- Anchors on boxes of **different owners**; at least two admins per group.
- Paranoid-mode groups: membership changes require **two admin signatures** (threshold), so a single compromised admin cannot add members — design follow-up.
- Byzantine-fault-tolerant consensus (PBFT, HotStuff, Tendermint-style) was considered and **rejected for now**: it needs 3f+1 mostly-online anchors and considerably more complexity. Revisit if the threat model requires tolerating malicious anchors.

**Degradation:** if no anchor is reachable, the group keeps working for content — keys are held locally, photos and documents sync directly between members' nodes. Only membership changes and key rotations wait until an anchor is back.

**Control plane vs. data plane:** the sequencer only handles control data (membership, keys, sync notifications). Content never flows through it; it moves directly between members' nodes (multi-source transfers).

#### Options considered for ordering

| Option | Assessment |
|---|---|
| **Raft (or similar consensus) across all members** | **Rejected.** Raft needs a majority of all participants to elect a leader and commit. Home boxes are often offline (power off, holidays, slow links); in a club of 30 a majority is frequently unreachable and the whole group would stall. Heartbeats to all members also add load that grows with group size. Raft is a good fit for a small, mostly-online set — hence it is used **only among the 2–5 anchors**. |
| **Leaderless (CRDT / gossip only)** | Rejected for key management: MLS needs a total order of commits; concurrent commits fork the group key and are hard to merge safely. CRDTs remain a candidate for *content metadata* in shared spaces (e.g. album membership), not for keys. |
| **Fixed single master (one box forever)** | Rejected: single point of failure; the group stalls permanently if that owner leaves or the box dies. |
| **Central HomeOS server as delivery service** | Rejected: contradicts "no company in between" and no phone-home. |
| **Byzantine-fault-tolerant consensus among anchors** (PBFT, HotStuff, Tendermint-style) | Rejected for now: needs 3f+1 mostly-online anchors (≥ 4 to tolerate one malicious anchor), high complexity and message load for home boxes. Malicious behaviour is instead detected via MLS signatures and epoch authenticators. |
| **Anchors + sequencer elected among anchors** | **Chosen** — crash-fault-tolerant consensus where it works (small, mostly-online set), cryptographic detection of malicious behaviour, graceful degradation everywhere else. |

### Backup and compute pools

- A group can opt in to a **mutual backup pool**: members' encrypted, erasure-coded backups are spread across members' nodes (feature idea #3, #15).
- Compute sharing follows workload policies (`trusted friends` / `my network`) with groups as an additional scope.

### Scale

Target: groups from 2 to ~200 members (families to clubs). Larger organisations are out of scope for now.

## Consequences

- Positive: matches how people actually organise; strong network effect (one club brings dozens of users); enables club archives, family archives, owners' association documents, photographer collectives.
- Negative: significantly more complex than pairwise trust (membership consensus, key rotation, conflict handling for shared spaces); MLS library maturity in Go must be evaluated; UX for many groups must stay simple.
- Threat model additions: malicious or compromised group member; compromised group admin (can add members → future content exposed); metadata within a group (members see who else is a member).
- Follow-up: MLS library evaluation; anchor/sequencer design incl. consensus library choice (`hashicorp/raft` vs. `etcd-io/raft`) and anchor selection UX; data model for shared spaces and conflict handling; UX concept ("circles" overview); update `p2p.md`, `threat-model.md`; place in roadmap (proposal: Phase 3b after pairwise friends).
