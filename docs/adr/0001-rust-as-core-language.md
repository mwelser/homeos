# 0001 — Rust as core language

- **Status:** Proposed
- **Date:** 2026-12-06
- **Deciders:** @mwelser, @<brother>

## Context

HomeOS core services (`init`, `keyd`, `policyd`, `storaged`, `appd`, `netd`, `agentd`, `api`) are security-critical, long-running system daemons. Security is the product's core promise. A large share of code will be written with AI assistance by a two-person team.

## Options considered

1. **Rust** — memory safety without GC; strict type system catches many bugs at compile time; strong crypto/networking crates (`rage`, `rustls`, `boringtun`); same core can be shared with mobile clients via UniFFI. Slower initial development, steeper learning curve, smaller contributor pool.
2. **Go** — fast development, simple language, large self-hosting ecosystem (Tailscale, Syncthing, containerd, Talos). Nil-pointer and data-race bugs surface at runtime; GC; sharing core with mobile less clean (`gomobile`).
3. **Python** — fastest prototyping; unsuitable for a long-running, concurrent system daemon and for distribution as an appliance.

## Decision

Rust for all core services and the shared client core. TypeScript for the web UI. Swift/Kotlin for mobile UI shells.

Reasoning: for a security-first product, compile-time guarantees outweigh development speed. With AI-assisted development, the Rust compiler acts as a strict reviewer that rejects many errors before they run.

## Consequences

- Positive: memory safety, one crypto/sync implementation across server and mobile, fewer runtime bug classes.
- Negative: slower start; maintainers need Rust proficiency to review code — budget learning time in Phase 0/1.
- Follow-up: Cargo workspace layout, `docs/guidelines/coding.md`, CI with `clippy`, `cargo-audit`, `cargo-deny`.
