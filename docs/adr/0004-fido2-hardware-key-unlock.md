# 0004 — Hardware key unlock via FIDO2 hmac-secret

- **Status:** Proposed (approved by @mwelser, pending @<brother>)
- **Date:** 2026-12-06
- **Deciders:** @mwelser, @<brother>

## Context

The Owner Root Key (ORK) must be unlocked at boot and whenever the vault is locked. Users want a physical object they hold in their hand. A password alone is weak; a key stored only on the server does not protect against a stolen device. See `docs/architecture/crypto.md` and threat model goals G1, G7.

## Options considered

1. **Password only** (Argon2id) — simple; vulnerable to weak passwords and offline guessing after theft.
2. **TPM-only sealing** — convenient auto-unlock; a stolen powered-off box may unlock itself; no user presence.
3. **FIDO2 security key with `hmac-secret` (CTAP2) / WebAuthn PRF + PIN** — key material never leaves the token; requires possession + PIN + touch; standard, widely supported (LUKS2 via `systemd-cryptenroll`, age plugins); works over USB and NFC.
4. **Smartcard / OpenPGP / PIV** — mature, but more complex UX and tooling.

## Decision

Option 3 as the primary unlock method:

- The token derives a secret via `hmac-secret` using a per-node salt; `keyd` uses it to unwrap the ORK. The ORK itself is never stored on the token.
- Unlock requires **possession + PIN + user presence (touch)**. Biometric tokens may replace the PIN.
- **At least two tokens** are enrolled per owner (primary + backup) before setup completes.
- A **paper recovery key** is generated at setup and shown once. Shamir-based recovery with friends is a later option (separate ADR).
- **Any FIDO2 token supporting `hmac-secret` works.** HomeOS never restricts unlock to tokens sold by the project.
- Phone passkeys with PRF may be enrolled as an **additional** factor, never as the only one (synced passkeys depend on Apple/Google accounts).
- The project never pre-configures tokens and never knows PINs. Tokens ship in factory state; enrollment happens on the user's node.

## Consequences

- Positive: theft of the box or the token alone reveals nothing; standard hardware; good UX via NFC on phones.
- Negative: lost tokens + lost recovery key = data loss; unlock needs the user present (no unattended reboot unlock unless an explicit, documented TPM+token policy is added later).
- Follow-up: implement enrollment/unlock in `keyd`; test against Nitrokey 3 and YubiKey 5; document recovery UX; evaluate unattended-reboot policy.
