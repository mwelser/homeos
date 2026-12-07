# 0004 — Unlock methods: passphrase by default, hardware key optional, required in Paranoid mode

- **Status:** Proposed (approved by @mwelser, pending @<brother>)
- **Date:** 2026-12-06, revised 2026-12-07
- **Deciders:** @mwelser, @<brother>

## Context

The Owner Root Key (ORK) must be unlocked at boot and whenever the vault is locked. Data at rest is **always** encrypted (threat model G1). The question is how the owner unlocks it.

A hardware key is the strongest option but adds cost and friction. Most households should be able to use HomeOS without buying one; owners who want maximum protection should be able to require it.

Revision 2026-12-07: hardware key changed from mandatory to optional in normal mode and mandatory in Paranoid mode.

## Options considered

1. **Passphrase** (Argon2id) — no extra hardware; strength depends on the passphrase; offline guessing possible after theft if weak.
2. **TPM 2.0 + PIN** — PIN guessing is rate-limited by the TPM; bound to the device; convenient.
3. **TPM-only auto-unlock** — survives unattended reboots (power outage); a stolen box unlocks itself → weak against theft.
4. **FIDO2 security key with `hmac-secret` / WebAuthn PRF + PIN + touch** — possession required; key material never leaves the token; strongest.
5. **Phone passkey with PRF** — convenient; synced passkeys depend on Apple/Google accounts.

## Decision

Two security modes. Data at rest is encrypted in both.

| | **Normal mode** (default) | **Paranoid mode** (opt-in) |
|---|---|---|
| Primary unlock | Passphrase (Argon2id, minimum strength enforced) **or** TPM 2.0 + PIN | **FIDO2 hardware key + PIN + touch — required** |
| Hardware key | Optional, can be added any time as an additional or primary method | Mandatory; **at least two keys** enrolled (primary + backup) |
| Phone passkey (PRF) | Optional additional method | Optional additional method, never sufficient alone |
| TPM-only auto-unlock after reboot | Optional, off by default, shown with a clear warning ("a stolen box unlocks itself") | **Not available** |
| Paper recovery key | Generated at setup, shown once | Generated at setup, shown once |
| Pairing with new friends | Remote invitation or in person | **In person with hardware key only** (ADR 0005) |

Rules for both modes:

- Hardware key unlock uses FIDO2 `hmac-secret` with a per-node salt; `keyd` uses the output to unwrap the ORK. The ORK is never stored on the token.
- **Any FIDO2 token supporting `hmac-secret` works.** HomeOS never restricts unlock to tokens sold by the project.
- The project never pre-configures tokens and never knows PINs.
- Switching **to** Paranoid mode requires enrolling two hardware keys first. Switching **back** to normal mode requires unlocking with a hardware key and is logged.

## Consequences

- Positive: low entry barrier (no hardware purchase needed); strong opt-in mode for owners and professionals who want it; clear upgrade path (key kit as optional product).
- Negative: normal-mode security depends on passphrase strength or TPM; TPM-only auto-unlock is a conscious trade-off for availability and must stay opt-in with warning; two modes add UX and test complexity.
- Follow-up: implement both modes in `keyd`; passphrase strength policy; TPM sealing design (PCR policy) — separate ADR; test against Nitrokey 3 and YubiKey 5; recovery UX.
