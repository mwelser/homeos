# Agents

> Status: **Draft**

## Goal

Let users plug in one or more AI agents that work on their data — organizing photos, filing documents, answering questions — without giving up control.

## Scope (decided 2026-12-10, @mwelser; pending @hippohunter)

- **Gatekeeper, not assistant.** HomeOS builds no own agents and no own models. `agentd` governs access for agents that users bring.
- **Not a pillar of its own.** Agent governance is part of pillar 1 ("every access is yours to grant"), see `positioning.md`.
- **Phase 2** "smart" features (search, OCR, face grouping) come from the packaged photo and document apps, locally — not through `agentd`.
- **Phase 4** gateway: **read-only tools first**; write tools (move, tag, delete, share, send) follow later, always behind the confirmation flow.
- Local models (e.g. Ollama) are ordinary packaged apps under the ADR 0012 sandbox rules that agents may use.

## Interface

`agentd` exposes HomeOS data and actions to agents as an **MCP server** (Model Context Protocol). Agents can be:

- **Local** — model runs on the node (Ollama / llama.cpp) or on a trusted friend's node.
- **External** — a cloud model provider the user explicitly connected.

## Capability tokens

Every agent gets its own identity and one or more grants:

```yaml
agent: paperwork-assistant
model: local/llama-3.x          # or external/<provider>
scope:
  - resource: documents:/insurance
    access: read
  - resource: documents:/inbox
    access: read-write
tools: [documents.search, documents.read, documents.move]
requires_confirmation: [documents.move, documents.delete, share.*, net.*]
expires: 2027-01-31
data_may_leave_home: false
```

- Tokens are signed by the node, bound to agent identity, scope and expiry.
- Tokens are **not** keys; `agentd` performs decryption on the agent's behalf only within scope.
- One agent's token never grants access to another agent's scope.

## Confirmation flow

- **Read** within scope: allowed, logged.
- **Change, delete, share, send, network** (including creating share links): agent proposes → user confirms in UI/mobile → executed. Pre-authorization possible for a bounded task ("file all invoices from inbox this week").

## External models

- Marked in UI as **leaving your home**.
- Before sending, `agentd` shows exactly what content will be transmitted; only approved content is sent.
- `data_may_leave_home: false` blocks external models for that grant entirely.

## Prompt injection

Documents, OCR text and photo metadata are untrusted input. Mitigations:

- Scope limits blast radius.
- Destructive/outbound tools require confirmation.
- Tool results that contain instructions are not executed without the user.
- Audit log makes misuse visible.

## Audit log

Every call: timestamp, agent, tool, resource, decision, confirmation (if any). Append-only, visible in UI, exportable.

## Open questions

- ~~Sandbox for third-party agent code~~ — resolved: HomeOS runs no own agent code; local agents and models are packaged apps under ADR 0012.
- Rate limits and cost limits for external models.
- Standard tool catalog (`photos.*`, `documents.*`, `calendar.*`).
