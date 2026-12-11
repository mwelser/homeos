# Architecture Overview

> Status: **Draft** — to be agreed in Phase 0. Decisions referenced here are tracked in `docs/adr/`.

## Layers

```
┌──────────────────────────────────────────────────────────────┐
│  Clients: Web UI (TypeScript) · iOS/Android (Swift/Kotlin     │
│           + shared Go core via gomobile) · CLI                 │
├──────────────────────────────────────────────────────────────┤
│  api             HTTP/gRPC API, authn, session handling       │
├──────────────────────────────────────────────────────────────┤
│  policyd         single authority for "who may do what"       │
│  keyd            keys, sealing/unsealing, never exports keys  │
│  appd            app lifecycle on containerd, sandboxing      │
│  netd            friend mesh (WireGuard), pairing, relays     │
│  agentd          MCP server for agents, capability tokens     │
│  storaged        encrypted volumes, snapshots, backups        │
├──────────────────────────────────────────────────────────────┤
│  init            PID 1: boot, unlock flow, service supervision│
├──────────────────────────────────────────────────────────────┤
│  Immutable root (dm-verity), A/B partitions                   │
│  Upstream Linux LTS kernel                                    │
└──────────────────────────────────────────────────────────────┘
```

## Components

| Component | Responsibility | Talks to | Security-critical |
|---|---|---|---|
| `init` | Boot, mount, start services in order, A/B fallback | all | yes |
| `keyd` | Generate, seal, unseal, rotate keys; perform crypto ops on request | `policyd`, `storaged`, `netd` | **yes** |
| `policyd` | Evaluate every access request (user, app, agent, peer) against grants; write audit log | all | **yes** |
| `storaged` | Encrypted volumes (LUKS2 per drive + btrfs RAID1, ADR 0013), snapshots, scrub, drive health, versioned and remote backups | `keyd`, `policyd` | yes |
| `appd` | Install/run apps as containers; enforce manifest permissions | `policyd`, containerd | yes |
| `netd` | Pairing via key exchange, WireGuard mesh, relay fallback, sharing | `keyd`, `policyd` | **yes** |
| `agentd` | Expose data/tools to agents via MCP; issue capability tokens; confirmation flow | `policyd`, `appd` | **yes** |
| `api` | Single entry point for clients | all services | yes |

## Principles

- **One decision point, kernel enforcement.** `policyd` decides every *grant* (who may access which collection, ro/rw, how long); services never decide on their own. Enforcement happens at defined enforcement points: per request for API, agents and friends; for container apps and SMB shares via kernel isolation at mount time — inside a granted mount, file operations are confined by the kernel, not authorised one by one (ADR 0012).
- **Keys stay in `keyd`.** Other services ask `keyd` to encrypt/decrypt/sign; they never receive long-term key material.
- **Least privilege per service.** Each service runs as its own user with its own seccomp/AppArmor/Landlock profile.
- **Local IPC** between services over Unix sockets with peer credential checks; schema-first (protobuf or Cap'n Proto — see open ADR).
- **Everything auditable.** Access decisions are logged append-only and are visible in the UI.
- **Logic once, thin clients.** Business logic lives only in the services on the box, behind `api`. Web UI, phone app and CLI only present data and collect input; they never bypass `api` (the CLI talks to it over a local Unix socket). Client-side validation is for usability only — the backend decides.
- **Exceptions that must run on the device:** end-to-end encryption before upload in the phone app (shared Go core via `gomobile`, written once), decryption of share links and WebAuthn in the browser (ADR 0007, ADR 0004), offline queue in the phone app.
- **API contract first.** The `api` interface is described once in a machine-readable contract; client code for the web UI (TypeScript), CLI (Go) and phone apps (Swift/Kotlin) is **generated** from it. Format to be decided (see open decisions).

## Clients (ADR 0011)

| Client | For whom | Notes |
|---|---|---|
| **Browser (web UI)** | Everyone | Daily use, setup, settings; vault unlock with a hardware key via WebAuthn |
| **Phone app (iOS/Android)** | Everyone | Photo import, file access, approvals/confirmations, unlock |
| **SSH console** | Experts, optional | Lands directly in the HomeOS CLI on the box — no Linux shell |

**No software to install on computers.** Usability is the adoption requirement.

### CLI (`homeos`) via SSH console

The `homeos` CLI runs **on the box**. Experts reach it with `ssh owner@homeos.local` (interactive) or `ssh homeos.local homeos <command> --json` (scripts).

- **Same API, same rules:** same permissions, confirmations and audit log as the web UI. No hidden admin back door.
- **Keys only** (FIDO2-backed `ed25519-sk` supported; required in Paranoid mode); off until an SSH key is added in setup; home network and friend mesh only.
- **Feature parity** with the web UI, growing with every phase; human-readable output, `--json`, stable exit codes.
- **Recovery console:** local screen/keyboard, only after unlocking with the recovery key; rollback, reset, log export.

Planned commands:

```
homeos status                     box health, storage, updates
homeos lock                       lock the vault (unlock: browser or phone app)
homeos apps     list|install|remove|logs
homeos backup   run|list|restore
homeos friends  pair|list|remove
homeos groups   list|create|invite|leave
homeos share    create|list|revoke
homeos agents   list|grant|revoke|log
homeos audit    log | report      audit log, privacy report
homeos update   check|apply|rollback
homeos version | help
```

## Key data flows

### Unlock at boot
1. `init` starts `keyd` in locked state.
2. User unlocks via local UI, mobile app or hardware key.
3. `keyd` unseals the volume key; `storaged` mounts encrypted volumes.
4. Remaining services start.

### Share an album with a friend
1. User selects album + friend in UI → `api` → `policyd` creates grant.
2. `netd` establishes/uses WireGuard tunnel to friend's node (direct or via relay).
3. Content is encrypted for the friend's public key (`keyd`) and transferred.
4. Friend's `policyd` records the incoming share; friend's user sees it.

### Agent reads documents
1. User grants agent X read access to folder `/documents/insurance` for 7 days.
2. `agentd` issues a capability token bound to agent X, scope, and expiry.
3. Agent calls MCP tool `documents.search` with token → `agentd` → `policyd` checks → result returned.
4. Every call is written to the audit log.

## Open architecture decisions

- IPC format between services (protobuf/gRPC vs. Cap'n Proto vs. JSON over Unix socket)
- **Client API contract format** for `api` (OpenAPI/JSON vs. Protobuf with gRPC-Web/Connect) incl. code generation for TypeScript, Go, Swift, Kotlin — ADR needed before Phase 2; ideally aligned with the IPC decision
- Storage encryption layer (see `crypto.md`)
- Image build tool (mkosi vs. Yocto vs. NixOS-based)
- Container runtime hardening (gVisor/Kata for untrusted apps?)
