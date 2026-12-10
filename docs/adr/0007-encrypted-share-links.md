# 0007 — Encrypted share links for people without HomeOS

- **Status:** Proposed (approved by @mwelser, pending @hippohunter)
- **Date:** 2026-12-07
- **Deciders:** @mwelser, @hippohunter

## Context

Node-to-node sharing (`p2p.md`) only works between HomeOS owners. Most real-world sharing goes to people without HomeOS: tax advisors, lawyers, doctors, tradespeople, relatives. Without a secure way to do this, users fall back to e-mail attachments or third-party clouds — defeating the purpose. For target group C (small professionals) this is the main sharing case.

## Options considered

1. **No external sharing** — consistent but impractical; users leak data via e-mail/Dropbox.
2. **Plain share links (server-side access control only)** — simple; the node and any relay see plaintext in transit, link leaks expose content.
3. **End-to-end encrypted share links, key in URL fragment** (pattern used by Bitwarden Send / former Firefox Send) — content encrypted on the owner's node; decryption key only in the `#fragment`, which browsers never send to servers; relay sees ciphertext only.
4. **Require recipients to install a client** — stronger, but high friction; recipients won't do it.

## Decision

Option 3, as a **Must in Phase 3**.

- **Encryption** on the owner's node with a fresh random key per share; standard authenticated encryption via the platform crypto library (no custom crypto). Key placed in the URL fragment only.
- **Controls per link:** expiry (default 7 days, max configurable), maximum downloads, optional password (sent separately; combined with the fragment key via a standard KDF), revocable at any time.
- **Delivery:** content stays on the owner's node; served through a relay operated by the owner or a friend (same relay infrastructure as `p2p.md`). The relay never receives the fragment key.
- **File requests (upload links):** optional inbound links where a recipient can upload files to a specific folder; uploads are encrypted in the browser to the owner's public key before leaving the device; size and count limits.
- **Audit:** creation, access, downloads and revocation are logged and visible to the owner.
- **Defaults:** share links are off until the owner enables external sharing; every link shows its scope and expiry before creation.
- **Agents** may not create share links without explicit user confirmation (`agents.md` outbound rule).

## Consequences

- Positive: closes the most common real-world sharing gap; key differentiator for professionals ("share securely with anyone").
- Negative / limits (documented in README "Honest limits" and threat model):
  - Whoever holds the full link holds the file (until expiry/revocation) → password option, short expiry.
  - Decryption runs in the recipient's browser using JavaScript served by the owner's node. A compromised node could serve malicious code. Weaker than node-to-node sharing.
  - The owner's node must be online and reachable via a relay.
  - Downloaded copies cannot be recalled.
- Follow-up: relay design must support anonymous browser recipients with rate limiting and abuse protection; Subresource Integrity / pinned, versioned web client; UX for password delivery.
