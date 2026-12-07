# 0010 — Groups ("circles") and membership in many groups

- **Status:** Proposed (approved by @mwelser 2026-12-07, pending @<brother>)
- **Date:** 2026-12-07
- **Deciders:** @mwelser, @<brother>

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
3. **Failover:** if the sequencer goes offline, the remaining anchors elect a new one by majority of anchors (with 3 anchors, 2 suffice). Epoch numbers fence off a former sequencer that comes back (no split brain).
4. **Members** are ordinary nodes: they pull pending control messages when they come online and verify them.

**The sequencer is not privileged:**
- It cannot decrypt anything beyond what it may read as a member.
- It cannot add members: membership changes require an admin signature, verified by every node.
- A malicious sequencer can at most delay or withhold control messages; members detect stalls and anchors elect a new sequencer.

**Degradation:** if no anchor is reachable, the group keeps working for content — keys are held locally, photos and documents sync directly between members' nodes. Only membership changes and key rotations wait until an anchor is back.

**Control plane vs. data plane:** the sequencer only handles control data (membership, keys, sync notifications). Content never flows through it; it moves directly between members' nodes (multi-source transfers).

#### Options considered for ordering

| Option | Assessment |
|---|---|
| **Raft (or similar consensus) across all members** | **Rejected.** Raft needs a majority of all participants to elect a leader and commit. Home boxes are often offline (power off, holidays, slow links); in a club of 30 a majority is frequently unreachable and the whole group would stall. Heartbeats to all members also add load that grows with group size. Raft is a good fit for a small, mostly-online set — hence it is used **only among the 2–5 anchors**. |
| **Leaderless (CRDT / gossip only)** | Rejected for key management: MLS needs a total order of commits; concurrent commits fork the group key and are hard to merge safely. CRDTs remain a candidate for *content metadata* in shared spaces (e.g. album membership), not for keys. |
| **Fixed single master (one box forever)** | Rejected: single point of failure; the group stalls permanently if that owner leaves or the box dies. |
| **Central HomeOS server as delivery service** | Rejected: contradicts "no company in between" and no phone-home. |
| **Anchors + sequencer elected among anchors** | **Chosen** — consensus where it works (small, mostly-online set), graceful degradation everywhere else. |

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
