# Friend Network (P2P)

> Status: **Draft**

## Model

Friend-to-friend, not open peer-to-peer. A node only ever talks to nodes its owner explicitly paired with. There is no public directory and no discovery.

## Pairing

1. Owner A creates an invitation in the UI → contains A's node identity public key, WireGuard public key, reachable endpoints, one-time secret.
2. Invitation is transferred out-of-band (QR code in person, or a link via a messenger).
3. Owner B accepts → nodes perform an authenticated handshake using the one-time secret, then pin each other's identity keys.
4. Both owners confirm a short verification code (safety number) to rule out a man-in-the-middle.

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

Grants are per friend, revocable, and enforced by `policyd` on **both** sides.

## Sharing

- Content keys are re-wrapped for the friend's public key; the owner's root key is never shared.
- Revocation stops future access; data already copied to a friend cannot be recalled (documented limit).

## Compute pool (Phase 6)

- Jobs carry a policy: `home only`, `trusted friends`, `my network`.
- Scheduler only places jobs on nodes whose trust level permits it.
- Lending nodes set resource limits (CPU, GPU, RAM, hours) and can stop at any time.

## Open questions

- Coordination: fully serverless vs. optional self-hosted coordinator.
- Offline friends: store-and-forward via a third trusted node?
- Fair-use accounting between friends.
