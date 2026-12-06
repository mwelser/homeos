# Roadmap

Phases are sequential; each ends with a demo and a short retro. Dates are set when a phase starts.

| Phase | Goal | Exit criteria |
|---|---|---|
| **0 — Foundation** | Shared understanding, no production code | Vision, threat model, architecture, crypto design, first ADRs accepted; guidelines and CI in place |
| **1 — Vault** | One node stores data encrypted with the owner's key | `keyd` + encrypted storage; unlock/lock; key backup/recovery design implemented; tests + fuzzing |
| **2 — Apps** | Apps run isolated with explicit permissions | `appd` on containerd; permission manifest; API; minimal web UI; one real app (e.g. photo library) running |
| **3 — Friends** | Two nodes share data directly, E2E encrypted | `netd`: key-based pairing, WireGuard mesh, relay fallback; share an album; mutual encrypted backup |
| **4 — Agents** | A local agent works with scoped access | `agentd`: MCP server, capability tokens, confirmation flow, audit log; local model via Ollama/llama.cpp |
| **5 — Bootable** | HomeOS installs and updates as an appliance | Immutable signed image, A/B updates, installer from USB on reference hardware |
| **6 — Compute pool** | Friends lend compute under workload policies | Scheduler across trusted nodes; `home only` / `trusted friends` / `my network` enforced |
| **7 — Public beta** | Outsiders can use it | External security audit, docs, mobile clients for photo sync |

## Phase 0 checklist

- [ ] `docs/vision.md` reviewed by both maintainers
- [ ] `docs/architecture/threat-model.md` — assets, adversaries, trust boundaries agreed
- [ ] `docs/architecture/crypto.md` — key hierarchy and recovery agreed
- [ ] `docs/architecture/overview.md` — component boundaries and APIs agreed
- [ ] ADR-0001 (Rust), ADR-0002 (immutable Linux base), ADR-0003 (AGPL + CLA) accepted
- [ ] CLA legally reviewed
- [ ] Cargo workspace skeleton + CI (fmt, clippy, test, audit)
- [ ] Final project name chosen; domain and GitHub org secured
- [ ] GitHub Project board with Phase 1 issues

## Open questions (to resolve in Phase 0)

- Final name (HomeOS is a working title; name conflicts exist).
- Storage layer: ZFS native encryption vs. LUKS + filesystem vs. application-level encryption — see `crypto.md`.
- Key recovery model: paper key, Shamir shares with friends, hardware key, or a combination.
- Reference hardware for Phase 5.
