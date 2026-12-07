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

### Backup and compute pools

- A group can opt in to a **mutual backup pool**: members' encrypted, erasure-coded backups are spread across members' nodes (feature idea #3, #15).
- Compute sharing follows workload policies (`trusted friends` / `my network`) with groups as an additional scope.

### Scale

Target: groups from 2 to ~200 members (families to clubs). Larger organisations are out of scope for now.

## Consequences

- Positive: matches how people actually organise; strong network effect (one club brings dozens of users); enables club archives, family archives, owners' association documents, photographer collectives.
- Negative: significantly more complex than pairwise trust (membership consensus, key rotation, conflict handling for shared spaces); MLS library maturity in Go must be evaluated; UX for many groups must stay simple.
- Threat model additions: malicious or compromised group member; compromised group admin (can add members → future content exposed); metadata within a group (members see who else is a member).
- Follow-up: MLS library evaluation; data model for shared spaces and conflict handling; UX concept ("circles" overview); update `p2p.md`, `threat-model.md`; place in roadmap (proposal: Phase 3b after pairwise friends).
