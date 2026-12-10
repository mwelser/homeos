# 0001 — Go as core language

- **Status:** Accepted (2026-12-07, @mwelser; to be confirmed by @hippohunter)
- **Date:** 2026-12-07
- **Deciders:** @mwelser, @hippohunter

## Context

HomeOS core services (`init`, `keyd`, `policyd`, `storaged`, `appd`, `netd`, `agentd`, `api`) are security-critical, long-running system daemons. Security is the product's core promise. ADR 0006 requires hybrid post-quantum cryptography. The team is two people developing with heavy AI assistance; every line must be reviewable by a human.

An earlier draft of this ADR proposed Rust. It was revised before acceptance after evaluating post-quantum library maturity.

## Options considered

1. **Rust** — memory safety without GC, strict compile-time checks (no nil, no data races), shared mobile core via UniFFI, Rosenpass is Rust. But: no confirmed hybrid PQ support in the official Rust age implementation; slower development; steeper review burden.
2. **Go** — memory-safe, simple, fast to write and review. Standard library ships `crypto/mlkem` (since 1.24), `crypto/mldsa` (since 1.27), hybrid `X25519MLKEM768` in `crypto/tls`; core crypto packages independently audited (Trail of Bits, 2025) and part of a FIPS 140-3 validated module. age (reference implementation) supports hybrid `mlkem768x25519` recipients since v1.3. Ecosystem fit: containerd, wireguard-go/wgctrl, Tailscale/Headscale (NAT traversal, relays), Syncthing, Talos Linux. But: nil pointers and data races surface at runtime; GC complicates secret zeroization; mobile sharing via gomobile less elegant.
3. **Python** — unsuitable for a long-running, concurrent system daemon shipped as an appliance.

## Decision

**Go** for all core services and the CLI. TypeScript for the web UI. Swift/Kotlin for mobile apps, with shared logic via `gomobile` where useful. Existing components written in other languages (e.g. Rosenpass in Rust) may run as separate processes.

Reasoning: for this team and this crypto profile, Go offers the stronger *available* security foundation (audited, PQ-ready standard library) and the faster path to a working, reviewable system. Runtime-class bugs are mitigated through tooling (see Consequences).

## Consequences

- Positive: PQ crypto from the standard library; reference age implementation; direct reuse of Go infrastructure code; faster development and review.
- Negative and mitigations:
  - Nil dereferences / data races → `go vet`, `staticcheck`, `golangci-lint` (incl. `errcheck`, `gosec`), race detector in CI, native fuzzing.
  - GC may copy secrets; zeroization not guaranteed → secrets confined to `keyd`, minimal lifetime, explicit clearing, `mlock`ed buffers where needed; documented in `crypto.md`.
  - cgo would weaken memory safety → `CGO_ENABLED=0` by default; any cgo dependency (e.g. libfido2, libcryptsetup) needs an ADR or must run as a separate helper process.
- Follow-up: Go module layout and guidelines (`docs/guidelines/coding.md`), CI, update ADR 0006 implementation column.
