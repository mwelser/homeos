# 0006 — Hybrid post-quantum cryptography by default

- **Status:** Proposed (approved by @mwelser, pending @hippohunter)
- **Date:** 2026-12-07
- **Deciders:** @mwelser, @hippohunter

## Context

Photos and documents stay sensitive for decades. An adversary can record encrypted traffic and backups today and decrypt them once a cryptographically relevant quantum computer exists ("harvest now, decrypt later"). Quantum computers threaten **public-key** cryptography (X25519, Ed25519, RSA); symmetric ciphers (AES-256, ChaCha20) and hashes/HMACs remain secure at current key sizes.

Separately, AI does not break modern ciphers. The realistic AI-related risk is faster discovery of **implementation** bugs. That is addressed by a memory-safe language, fuzzing, minimal attack surface and audits (see `docs/guidelines/security.md`), not by changing algorithms.

Hybrid post-quantum schemes are now mainstream: hybrid X25519MLKEM768 for TLS 1.3 is standardized (RFC 10024, Aug 2026) and enabled by default in major browsers and TLS libraries; age 1.3 (Go reference) added hybrid `mlkem768x25519` recipients and recommends them.

## Options considered

1. **Classical only** — simplest; exposes long-lived data to harvest-now-decrypt-later.
2. **Pure post-quantum** (ML-KEM / ML-DSA only) — no fallback if a weakness is found in the young schemes.
3. **Hybrid classical + post-quantum** wherever public-key crypto is used — secure as long as either component holds.

## Decision

Option 3, **hybrid by default**, using only standardized schemes and established implementations. No custom crypto, no unofficial forks or non-standard formats.

| Area | Mechanism | Implementation |
|---|---|---|
| Data at rest (volumes) | Symmetric (LUKS2 AES-256-XTS) | Already PQ-safe; no change |
| Hardware key unlock | FIDO2 `hmac-secret` (HMAC-SHA-256) | Already PQ-safe; no change |
| Files, sharing, backups | age hybrid recipients `mlkem768x25519` (age v1 format) | `filippo.io/age` ≥ v1.3 |
| Node-to-node transport | WireGuard + **Rosenpass** (PQ key exchange injected as WireGuard PSK, refreshed ~every 2 min) | `rosenpass` (Rust, separate process) |
| API, updates, relays (TLS 1.3) | `X25519MLKEM768` preferred | Go `crypto/tls` (default since Go 1.24) |
| Update / release signing | Hybrid Ed25519 + ML-DSA (FIPS 204) | `crypto/ed25519` + `crypto/mldsa` |
| Node identity / pairing | Hybrid signature + hybrid KEM in the pairing handshake | Design in `p2p.md` before Phase 3 |

### age hybrid recipients

With Go as core language (ADR 0001), the reference implementation `filippo.io/age` (v1.3+) provides hybrid `mlkem768x25519` recipients. The earlier blocker (no confirmed support in the Rust implementation) no longer applies. Unofficial forks with their own formats remain excluded.

## Consequences

- Positive: long-lived data protected against future quantum attacks; aligned with industry direction; credible messaging ("post-quantum by default").
- Negative: larger keys and messages (age PQ recipients ~2000 characters; Rosenpass uses large static keys); additional component (Rosenpass, separate process) in `netd`.
- Not a USP on its own: competitors will adopt PQ as libraries do. It strengthens pillar 1 ("Your key in your hand").
- Follow-up: Rosenpass integration in `netd` design; crypto-agility (versioned algorithm identifiers in all stored and transmitted formats).
