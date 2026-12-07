# Architecture Overview

> Status: **Draft** — to be agreed in Phase 0. Decisions referenced here are tracked in `docs/adr/`.

## Layers

```
┌──────────────────────────────────────────────────────────────┐
│  Clients: Web UI (TypeScript) · iOS/Android (Swift/Kotlin     │
│           + shared Go core via gomobile) · CLI                 │
├──────────────────────────────────────────────────────────────┤
│  homeos-api      HTTP/gRPC API, authn, session handling       │
├──────────────────────────────────────────────────────────────┤
│  homeos-policyd  single authority for "who may do what"       │
│  homeos-keyd     keys, sealing/unsealing, never exports keys  │
│  homeos-appd     app lifecycle on containerd, sandboxing      │
│  homeos-netd     friend mesh (WireGuard), pairing, relays     │
│  homeos-agentd   MCP server for agents, capability tokens     │
│  homeos-storaged encrypted volumes, snapshots, backups        │
├──────────────────────────────────────────────────────────────┤
│  homeos-init     PID 1: boot, unlock flow, service supervision│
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
| `storaged` | Encrypted volumes, snapshots, versioned and remote backups | `keyd`, `policyd` | yes |
| `appd` | Install/run apps as containers; enforce manifest permissions | `policyd`, containerd | yes |
| `netd` | Pairing via key exchange, WireGuard mesh, relay fallback, sharing | `keyd`, `policyd` | **yes** |
| `agentd` | Expose data/tools to agents via MCP; issue capability tokens; confirmation flow | `policyd`, `appd` | **yes** |
| `api` | Single entry point for clients | all services | yes |

## Principles

- **One decision point.** Every access goes through `policyd`. Services never decide on their own whether something is allowed.
- **Keys stay in `keyd`.** Other services ask `keyd` to encrypt/decrypt/sign; they never receive long-term key material.
- **Least privilege per service.** Each service runs as its own user with its own seccomp/AppArmor/Landlock profile.
- **Local IPC** between services over Unix sockets with peer credential checks; schema-first (protobuf or Cap'n Proto — see open ADR).
- **Everything auditable.** Access decisions are logged append-only and are visible in the UI.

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
- Storage encryption layer (see `crypto.md`)
- Image build tool (mkosi vs. Yocto vs. NixOS-based)
- Container runtime hardening (gVisor/Kata for untrusted apps?)
