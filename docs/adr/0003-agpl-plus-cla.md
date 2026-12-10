# 0003 — AGPL-3.0 plus CLA

- **Status:** Proposed
- **Date:** 2026-12-06
- **Deciders:** @mwelser, @hippohunter

## Context

HomeOS must be open source to be credible as a privacy product, yet the maintainers want to keep the option to monetize later (commercial licenses for hardware vendors, own appliances, optional paid services).

## Options considered

1. **MIT / Apache-2.0** — maximum adoption; anyone, including competitors, can commercialize without giving back.
2. **AGPL-3.0 + CLA** — real open source; network use triggers source disclosure, deterring closed SaaS forks; CLA lets maintainers offer commercial licenses (dual licensing) or relicense.
3. **Source-available (BSL/FSL, PolyForm)** — strong commercial protection; not open source, costs trust.

## Decision

AGPL-3.0 for the core. CLA required for all contributions, including maintainers'. Protocol specs and client SDKs may later use Apache-2.0 to encourage ecosystem adoption (separate ADR). Docs under CC BY 4.0.

## Consequences

- Positive: open source credibility; protection against proprietary forks; dual-licensing possible.
- Negative: some companies avoid AGPL; CLA adds friction for contributors.
- Follow-up: legal review of `CLA.md`; register trademark for final name; founders' agreement between maintainers on IP ownership.
