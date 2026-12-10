# 0005 — Key-in at a friend's node

- **Status:** Proposed (approved by @mwelser, pending @hippohunter)
- **Date:** 2026-12-06
- **Deciders:** @mwelser, @hippohunter

## Context

Owners who have a hardware key (optional in normal mode, required in Paranoid mode — ADR 0004) want to walk up to a friend's HomeOS box, plug in their own hardware key and choose what to connect: pair the two nodes, show selected content (e.g. an album on the friend's TV), or set up sharing/backup/compute agreements.

The friend's box is **foreign hardware**. It controls all communication with the plugged-in token: it can observe a PIN typed on it, ask the token for arbitrary `hmac-secret` outputs while the user touches it, and it sees everything it displays in plaintext. A compromised friend's box must not be able to compromise the owner's vault.

## Options considered

1. **Unlock the owner's vault on the friend's box** — maximum convenience; exposes the ORK unwrap secret and all data to foreign hardware. Rejected.
2. **Token as identity only; owner's home node decides; selection on the owner's phone** — no secret leaves the token or the home node; foreign box gets only a scoped, time-limited session.
3. **No physical key-in; pairing via QR/link only** — safe but loses the strong in-person ceremony.

## Decision

Option 2.

1. **Identity, not unlock.** On a foreign node the token is used only for a FIDO2 assertion (signature) with a credential dedicated to identification. It is **never** asked for the `hmac-secret` used to unwrap the ORK. The foreign node's `keyd` must refuse to request it, and the token credential for vault unlock is distinct from the identification credential.
2. **Home node decides.** The foreign node forwards the request over the mesh to the owner's home node. The owner's home node evaluates it via `policyd`.
3. **Selection and approval on the owner's phone**, not on the foreign device's screen or keyboard. The owner picks what to connect (pairing, specific albums/folders, duration, sharing/backup/compute agreement) and approves.
4. **Scoped guest session.** Read-only by default, limited to the selected resources, time-limited, nothing cached to disk on the foreign node, ended immediately when the token is unplugged or the time expires, revocable from the phone.
5. **In-person pairing ("Paranoid mode", optional).** If the nodes are not yet paired, key-in starts the pairing flow: both owners compare a safety code shown on their phones. Remote pairing via invitation link/QR remains the default. In **Paranoid mode** (ADR 0004: hardware key required for unlock) in-person key-in pairing is mandatory for every new friend; remote invitations are rejected. In normal mode, owners can still require in-person pairing per trust level (e.g. only for `backup-partner` and `compute-partner`).
6. **Clear UI marker.** The foreign node shows "Foreign device: content shown here is visible to this device" for the whole session.
7. **PIN exposure.** Where the token requires a PIN, prefer a flow that avoids entering it on foreign hardware (biometric token, or phone-based approval). If a PIN is entered on foreign hardware, the UI warns.

## Consequences

- Positive: strongest available pairing ceremony; useful guest viewing; a compromised friend's box cannot unlock the owner's vault or reach data beyond the approved scope.
- Negative: requires the owner's phone and connectivity to the home node; content viewed on the foreign device is visible to it (documented limit).
- Follow-up: separate FIDO2 credentials (unlock vs. identify) in `keyd`; guest-session type in `policyd`; mesh request/approve protocol in `netd`; phone approval flow; threat model update (done in this PR).
