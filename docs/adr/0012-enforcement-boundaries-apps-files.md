# 0012 — Enforcement boundaries for apps, file mounts and SMB

- **Status:** Proposed (2026-12-10, from review; approved by @mwelser 2026-12-10, pending @hippohunter)
- **Date:** 2026-12-10
- **Deciders:** @mwelser, @hippohunter

## Context

The architecture states that every access goes through `policyd` (`overview.md`). At the same time HomeOS offers container apps, SMB network shares and Compose-based app definitions (`features.md`). Containers and SMB clients read and write files **directly through the kernel** — they do not ask `policyd` for every file operation. Without a defined enforcement boundary, the promise "apps only see approved data" (README, threat model G3) is not substantiated.

## Decision

### Principle: decide in `policyd`, enforce in the kernel

- **`policyd` is the single decision point** for *grants*: which app, user or SMB session may access which collection, read-only or read-write, and for how long.
- **Enforcement happens at defined enforcement points** that translate a grant into kernel-level isolation. Inside a granted scope, individual file operations are enforced by the kernel, **not** authorised one by one by `policyd`.
- G3 is reworded accordingly: *every grant* is authorised by `policyd` and logged; *every access* is confined by the kernel to granted scopes.

### Enforcement points

| Path | Enforcement point | Mechanism |
|---|---|---|
| Container apps | `appd` + `storaged` at container start | Only granted collections are bind-mounted into the container, each `ro` or `rw` per manifest and grant; per-app UID/GID via user namespaces and idmapped mounts; no host paths outside granted mounts; Landlock/seccomp profile per app |
| Read-only originals (photos, documents) | `storaged` | Originals are mounted **read-only** into every app (ADR 0008/0009), regardless of what the app requests |
| SMB shares | SMB server process managed by `storaged` (candidates: kernel `ksmbd` or Samba as a separate helper process per ADR 0002) | One share per granted collection and user; authentication against HomeOS users; share-level `ro`/`rw`; no "all files" share |
| Browser / phone app / CLI | `api` | Per-request check against `policyd` |
| Agents | `agentd` | Per-call capability token check (`agents.md`) |
| Friends / groups | `netd` | Per-transfer check against `policyd` |

### App manifests and Compose

- Every app ships a **permission manifest**: collections it needs (`ro`/`rw`), network access (none / LAN / internet), devices (e.g. GPU), resource limits.
- Compose files are **accepted only within the manifest's limits**. `appd` rejects or strips: `privileged`, host network, host PID/IPC, arbitrary host bind mounts, device access not in the manifest, added capabilities.
- **"Unconfined" apps** (expert option, off by default): an app that needs more than the sandbox allows can only be installed with an explicit warning and is marked in the UI and privacy report as **not covered** by HomeOS' isolation guarantees. Never available in Paranoid mode.
- README wording "full Docker Compose access" is replaced by "Compose-based apps within the same sandbox rules".

### Audit granularity (honest)

| Event | Logged |
|---|---|
| Grant created / changed / revoked | Always, by `policyd` |
| Container start/stop with its mounts and permissions | Always, by `appd` |
| SMB session open/close, user, share | Always |
| API, agent and friend/group accesses | Per request |
| Individual file reads/writes **inside** a granted container mount or SMB share | **Not by default.** Optional file-level auditing (e.g. fanotify) for selected sensitive collections — follow-up, with performance cost |

The privacy report (feature idea #5) shows this granularity transparently.

## Options considered

1. **Per-file authorisation via a FUSE layer that asks `policyd`** — complete audit and control; but high latency, complexity and a large new attack surface in the data path. Rejected for now; may be revisited for the vault area.
2. **Grant-time decision + kernel enforcement (chosen)** — standard Linux isolation primitives, low overhead, clear boundary.
3. **No isolation, trust apps** — contradicts the product promise. Rejected.

## Consequences

- Positive: the "approved data only" promise has a concrete, testable boundary; standard kernel mechanisms; low overhead.
- Negative: file-level activity inside granted mounts is not logged by default; SMB server choice adds a non-Go component (separate process) or relies on the in-kernel `ksmbd`; Compose freedom is deliberately limited.
- Follow-up: SMB server choice (ksmbd vs. Samba helper) incl. security track record; manifest schema; tests that verify a container cannot see ungranted paths; optional file-level audit for sensitive collections; update README, `overview.md`, threat model G3 (done in this change).
