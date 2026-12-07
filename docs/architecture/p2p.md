# Friend Network (P2P)

> Status: **Draft**

## Model

Friend-to-friend, not open peer-to-peer. A node only ever talks to nodes its owner explicitly paired with. There is no public directory and no discovery.

## Pairing

1. Owner A creates an invitation in the UI → contains A's node identity public key, WireGuard public key, reachable endpoints, one-time secret.
2. Invitation is transferred out-of-band (QR code in person, or a link via a messenger).
3. Owner B accepts → nodes perform an authenticated handshake using the one-time secret, then pin each other's identity keys.
4. Both owners confirm a short verification code (safety number) to rule out a man-in-the-middle.

### In-person pairing with a hardware key — "Paranoid mode" (optional)

Plugging the owner's hardware key into the friend's node starts pairing directly; both owners compare a safety code on their phones. See "Key-in" below and ADR 0005.

- Normal mode: remote pairing via invitation (above) is allowed; key-in pairing is available if the owner has a hardware key.
- **Paranoid mode** (ADR 0004, hardware key required): every new friend must be paired in person with a hardware key; remote invitations are rejected.
- Can also be required per trust level only, e.g. in-person for `backup-partner` and `compute-partner`, remote allowed for `friend`.

## Key-in at a friend's node

An owner can plug their hardware key into a friend's node and choose what to connect. Design (ADR 0005):

- The token only **identifies** the owner (FIDO2 assertion). It is never used to unlock the owner's vault on foreign hardware.
- The request goes over the mesh to the owner's **home node**, which decides via `policyd`.
- The owner **selects and approves on their own phone**: pairing, specific albums/folders, duration, or a sharing/backup/compute agreement.
- The result is a **scoped guest session**: read-only by default, time-limited, no caching on the foreign node, ends when the token is unplugged.
- The foreign node shows a persistent "foreign device" marker.

## Connectivity

- **Direct** WireGuard tunnel where possible (IPv6, UPnP/NAT-PMP, hole punching).
- **Relay fallback** when direct fails. Relays are operated by the owner or a friend, never by the project by default. Relays forward encrypted WireGuard packets only.
- Reference implementations to study: Tailscale/Headscale (coordination + DERP relays), Nebula, Syncthing relays.

## Trust levels

| Level | Example grants |
|---|---|
| `friend` | Receive shares the owner sends |
| `backup-partner` | Store owner's encrypted backups |
| `compute-partner` | Run owner's jobs tagged `trusted friends` |
| Group roles (`admin`, `member`, `guest`) | Per group, see ADR 0010 |

Grants are per friend, revocable, and enforced by `policyd` on **both** sides.

## Sharing

- Content keys are re-wrapped for the friend's public key; the owner's root key is never shared.
- Revocation stops future access; data already copied to a friend cannot be recalled (documented limit).

## Share links for people without HomeOS (ADR 0007)

For recipients without a HomeOS node (tax advisor, doctor, relatives):

- Owner creates a link for a file or folder. Content is encrypted on the owner's node with a fresh key; the key is only in the URL fragment (`#…`), which browsers never send to servers.
- Per link: expiry, max downloads, optional password, revocable; every access is logged.
- Content stays on the owner's node and is served via a relay (owner's or a friend's); the relay sees ciphertext only.
- **File requests:** inbound links let a recipient upload files into a chosen folder; files are encrypted in the browser to the owner's public key.
- Limits: holder of the full link has the file until expiry/revocation; browser-side decryption relies on code served by the owner's node; downloaded copies cannot be recalled.

## Groups / circles (ADR 0010)

Besides pairwise friendships, owners can be members of **any number of groups** (family, friends, clubs, interest groups, neighbours, colleagues) at the same time.

- Each group has its own identity, signed membership list, roles (admin, member, guest), shared spaces and policies; it is replicated across members' nodes — no central group server.
- Groups are isolated from each other: a group never sees other memberships or other groups' data. The same person can be an individual friend and a co-member of groups; each relationship has its own grants.
- Optional per-group display profile (presentation only — members know each other; no anonymity).
- Join only by invitation plus acceptance; on leave/removal group and space keys rotate. Group key agreement via an established standard (candidate: MLS, RFC 9420), no custom crypto.
- Groups can opt in to a mutual backup pool and to compute sharing.

## Compute pool (Phase 6)

- Jobs carry a policy: `home only`, `trusted friends`, `my network`.
- Scheduler only places jobs on nodes whose trust level permits it.
- Lending nodes set resource limits (CPU, GPU, RAM, hours) and can stop at any time.

## Open questions

- Coordination: fully serverless vs. optional self-hosted coordinator.
- Offline friends: store-and-forward via a third trusted node?
- Fair-use accounting between friends.
