# Cryptography & Key Management

> Status: **Draft** — requires agreement of both maintainers and, before 1.0, external review. **No custom cryptography.**

## Requirements

- Encryption at rest for all user data and metadata.
- Keys generated on the owner's devices; never sent to the project.
- Owner can recover after losing one device.
- Sharing with a friend without revealing the owner's master key.
- Key rotation without re-encrypting everything at once.

## Proposed key hierarchy

```
Owner Root Key (ORK)          never leaves keyd; sealed by unlock secret (+ optional TPM/hardware key)
├── Volume Keys (VK)          per encrypted volume (storage layer)
├── Data Encryption Keys      per collection (album, folder), wrapped by ORK
│   └── shared by re-wrapping for a friend's public key
├── Node Identity Key         Ed25519 — signs node statements, pairing
├── WireGuard Key             X25519 — transport to friends
└── Recovery                  ORK split / backed up per recovery model
```

## Primitive choices (proposal)

| Purpose | Choice | Go implementation |
|---|---|---|
| File/blob encryption, sharing | age with **hybrid `mlkem768x25519`** recipients (ADR 0006) | `filippo.io/age` ≥ v1.3 (reference implementation) |
| Signatures | Ed25519; **hybrid Ed25519 + ML-DSA** for release/update signing (ADR 0006) | `crypto/ed25519`, `crypto/mldsa` |
| Password → key | Argon2id | `golang.org/x/crypto/argon2` |
| TLS (API, updates) | TLS 1.3, **X25519MLKEM768** preferred | `crypto/tls` (hybrid PQ default since Go 1.24) |
| Transport between nodes | WireGuard + **Rosenpass** PQ PSK (ADR 0006) | kernel WireGuard via `wgctrl`; Rosenpass as separate process |
| Secret sharing for recovery | Shamir (audited implementation only) | to be evaluated |
| Memory hygiene | explicit clearing, `mlock`, short lifetime (see limits) | `golang.org/x/sys/unix`; evaluate `memguard` |

## Storage encryption — hybrid (ADR 0013, proposed)

| Where | Mechanism | Notes |
|---|---|---|
| Data at rest on the box | **LUKS2 per drive** (dm-crypt, AES-256-XTS), btrfs RAID1 on top | One volume key per drive, released by `keyd` per unlock mode (ADR 0004); keys passed to `cryptsetup` via stdin only |
| Data leaving the box (USB/NAS backups, friends' backups, share links) | **age** hybrid PQ recipients per collection (ADR 0006, 0007) | Friends store ciphertext only (ADR 0005) |

Rejected: ZFS native encryption (out-of-tree module, partly unencrypted metadata), application-level encryption as the only layer (performance, every app would need to handle it). Details and trade-offs (TRIM, helper processes): ADR 0013.

## Unlock (ADR 0004)

| | Normal mode (default) | Paranoid mode (opt-in) |
|---|---|---|
| Primary unlock | Passphrase (Argon2id) or TPM 2.0 + PIN | FIDO2 key + PIN + touch (required, ≥ 2 keys) |
| Hardware key | Optional | Required |
| TPM auto-unlock after reboot | **On by default**, sealed to measured boot (PCR policy); switchable off | Not available |

- Hardware key: FIDO2 `hmac-secret` / WebAuthn PRF; the token output unwraps the ORK in `keyd`; the ORK is never stored on the token. Any compatible FIDO2 token works.
- Separate FIDO2 credentials for **vault unlock** and for **identification at foreign nodes** (ADR 0005). Foreign nodes never request the unlock `hmac-secret`.
- Phone passkeys with PRF only as an additional method.

## Recovery

1. Printed recovery key, generated at setup — both modes (ADR 0004).
2. Backup hardware token — required in Paranoid mode (ADR 0004).
3. Shamir shares distributed to k-of-n trusted friends' nodes — pending, separate ADR.

## Post-quantum (ADR 0006)

- Hybrid classical + post-quantum wherever public-key crypto is used; symmetric parts (LUKS, FIDO2 HMAC) are already PQ-safe.
- All stored and transmitted formats carry versioned algorithm identifiers (crypto-agility).

## Rules

- Secrets live in `[]byte`, never `string`; cleared explicitly after use; confined to `keyd`.
- **Known limit (Go):** the garbage collector may copy memory, so complete zeroization cannot be guaranteed. Mitigation: secrets only in `keyd`, minimal lifetime, `mlock`ed buffers for long-lived keys; threat model treats a compromised running `keyd` as out of scope.
- No secret in logs, panics, error messages or debug output.
- Constant-time comparisons for all secret material.
- Every crypto-relevant change: review by both maintainers + test vectors.
