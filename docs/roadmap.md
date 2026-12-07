# Roadmap

Phases are sequential; each ends with a demo and a short retro. Dates are set when a phase starts. Feature scope per phase: `docs/features.md`.

| Phase | Goal | Exit criteria |
|---|---|---|
| **0 — Foundation** | Shared understanding, no production code | Vision, threat model, architecture, crypto design, first ADRs accepted; guidelines and CI in place |
| **1 — Vault** | One node stores data encrypted with the owner's key | `keyd` + encrypted storage; passphrase / TPM+PIN unlock, optional hardware key, Paranoid mode, recovery; drive redundancy; snapshots/restore; tests + fuzzing |
| **2 — Apps & daily use** | Usable as a home cloud on one node | `appd` on containerd; curated store with permission manifests; multi-user + 2FA; Files app + SMB shares; photo library (packaged app first); local search incl. OCR; hourly encrypted backups to USB/NAS; full restore |
| **3 — Friends** | Two nodes of different owners connect directly | `netd`: key-based pairing, WireGuard mesh, relay fallback, remote access without third-party account; E2E sharing; mutual encrypted backup; key-in + guest sessions; Paranoid mode |
| **3b — Groups** | Many groups per owner, isolated from each other | ADR 0010: group identity, roles, shared spaces, key rotation on leave, group backup pool |
| **4 — Agents** | Agents work with scoped, audited access | `agentd`: MCP server, external agents connectable, capability tokens with expiry, confirmation flow, audit log, "leaves your home" marking |
| **5 — Bootable** | HomeOS installs and updates as an appliance | Immutable signed image, A/B updates, installer from USB on reference hardware |
| **6 — Compute pool** | Friends lend compute under workload policies | Scheduler across trusted nodes; `home only` / `trusted friends` / `my network` enforced |
| **7 — Public beta** | Outsiders can use it | External security audit, docs, mobile clients for photo sync |

## Phase 0 checklist

- [ ] `docs/vision.md` reviewed by both maintainers
- [ ] `docs/architecture/threat-model.md` — assets, adversaries, trust boundaries agreed
- [ ] `docs/architecture/crypto.md` — key hierarchy and recovery agreed
- [ ] `docs/architecture/overview.md` — component boundaries and APIs agreed
- [x] ADR-0001 (Go) accepted 2026-12-07
- [ ] ADR-0002 (immutable Linux base), ADR-0003 (AGPL + CLA) accepted
- [ ] CLA legally reviewed
- [x] Go module skeleton + CI (gofmt, vet, golangci-lint, race tests, govulncheck, reproducible build)
- [ ] Final project name chosen; domain and GitHub org secured
- [ ] GitHub Project board with Phase 1 issues

## Open questions (to resolve in Phase 0)

- Final name (HomeOS is a working title; name conflicts exist).
- Storage layer: ZFS native encryption vs. LUKS + filesystem vs. application-level encryption — see `crypto.md`.
- Key recovery model: paper key, Shamir shares with friends, hardware key, or a combination.
- Reference hardware for Phase 5.
