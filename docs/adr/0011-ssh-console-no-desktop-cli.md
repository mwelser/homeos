# 0011 — Clients: browser and phone app; optional SSH console into the HomeOS CLI; no desktop software

- **Status:** Proposed (approved by @mwelser 2026-12-07, pending @hippohunter)
- **Date:** 2026-12-07
- **Deciders:** @mwelser, @hippohunter

## Context

Usability is decisive for adoption: HomeOS will only succeed if it is as easy as the cloud services it replaces (@mwelser, 2026-12-07). Every additional piece of software users must install on their computers adds friction, support effort and version drift.

At the same time experts want a command line, and the device has no Linux shell (ADR 0002).

An earlier draft (`architecture/overview.md`) planned a `homeos` CLI running on the owner's laptop and talking to the box via the API.

## Options considered

1. **Desktop CLI on the laptop** — scriptable, can talk to local USB hardware keys. But: separate builds for macOS/Windows/Linux, code signing and Apple notarisation, update channel, compatibility with different box versions; one more thing to install. Rejected.
2. **No CLI at all** — simplest; experts lose scripting and a fast admin path. Rejected.
3. **SSH console into the HomeOS CLI on the box** — `ssh owner@homeos.local` lands directly in the HomeOS CLI (no Linux shell); non-interactive commands for scripts; nothing to install (SSH ships with macOS, Linux, Windows; apps exist for phones). Chosen as an **optional** expert path.
4. **Full Linux shell via SSH** — contradicts ADR 0002 (no shell, minimal attack surface). Rejected.

## Decision

**Clients for everyone: the browser (web UI) and the phone app.** No software to install on computers. The phone app is required anyway for photo import (ADR 0008).

**Optional for experts: SSH console.**

- The SSH server is part of HomeOS (Go) and starts **only** the HomeOS CLI — no `bash`, no file system access, no port forwarding, no SFTP.
- **Modern terminal UI:** the console is built with the Charm libraries (MIT, Go): **Wish** for the SSH server (built on `gliderlabs/ssh`, which uses `golang.org/x/crypto/ssh`), **Bubble Tea** for the interactive TUI, **Lip Gloss** for styling, **Bubbles/Huh** for components and forms. Candidate — to be confirmed in a short spike (security review of Wish middlewares, disabling port forwarding/SFTP, auth hooks for FIDO2 keys).
- The TUI is for interactive use; every command also works non-interactively with plain/`--json` output for scripts.
- The CLI binary runs on the box; it calls the same internal API as the web UI: same permissions, confirmations and audit log. No hidden admin back door.
- Interactive (`ssh homeos.local`) and non-interactive for scripts (`ssh homeos.local homeos backup run --json`); stable exit codes.
- **Keys only**, no passwords. FIDO2-backed SSH keys (`ed25519-sk`) supported; **required in Paranoid mode**.
- **Off until enabled:** the setup assistant offers to add an SSH public key; without a key SSH stays off. Reachable only on the home network and via the friend mesh, never exposed to the internet.
- Critical actions (pairing, agent grants, share links, deletions) need the same confirmation as in the UI (e.g. on the owner's phone).
- **Vault unlock with a hardware key** happens in the browser (WebAuthn talks to the USB/NFC key directly) or in the phone app — not via SSH, because the FIDO2 `hmac-secret` cannot be forwarded over SSH.

**Recovery console (local only):** screen and keyboard attached to the box, available only after unlocking with the recovery key, with a minimal command set (rollback, factory reset, log export). Still no Linux shell.

## Consequences

- Positive: nothing to install on computers; one CLI implementation that always matches the box version; experts get a fast, scriptable path; hardware keys usable for SSH login.
- Negative: SSH server is additional attack surface → off by default, keys only, LAN/mesh only, audited; no scripting from machines without SSH (rare).
- Revisit a desktop CLI only if a concrete need appears that the browser, phone app or SSH console cannot cover (e.g. managing many boxes, bulk file transfer).
- Changes the CLI section in `architecture/overview.md`; extends ADR 0002 (no shell remains true).
- **Open conflict with ADR 0008:** ADR 0008 proposes an optional macOS Photos helper for continuous import — that is software on a computer. Proposal: allow it only as an **optional, documented exception** for Mac users (not needed for any core function); decision together with ADR 0008. Deferred beyond Phase 2 in any case (`roadmap.md`).
