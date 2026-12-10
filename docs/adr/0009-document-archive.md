# 0009 — Document archive: build vs. packaged app

- **Status:** Proposed (to be re-evaluated; @mwelser leans towards building our own)
- **Date:** 2026-12-07
- **Deciders:** @mwelser, @hippohunter

## Context

Requirement from @mwelser (2026-12-07): a document archive in HomeOS for invoices, contracts, ID documents (passport etc.) and other personal papers.

Proposed scope:

- **Categories (defaults, editable):** identity (passport, ID card, driving licence, birth/marriage certificate, citizenship, registration), finance & tax (invoices, bank statements, payslips, tax assessments, receipts), contracts & insurance, home (purchase contract, land register, owners' association, operating costs, tradespeople), vehicle, work & education, health (own sensitivity level), warranties & manuals, pets, estate planning (will, power of attorney, advance directive).
- **Inbox:** scan in mobile app (edge detection), e-mail import (own address or IMAP pull), SMB scanner folder, upload.
- **Local processing:** OCR, classification (correspondent, type, date, amount), structured e-invoices (ZUGFeRD/XRechnung). ML local only.
- **Deadlines & reminders:** expiry of passport/licence, warranty end, contract notice periods, vehicle inspection, policy renewals.
- **Retention periods** per category; after expiry HomeOS suggests deletion, never deletes automatically.
- **Tax-year folder:** mark receipts (e.g. income-related expenses, special expenses), export per year for a tax advisor.
- **Read-only originals** like photos (ADR 0008): byte-for-byte, content-hashed; PDF/A as additional rendition only.
- **Vault level:** identity, health and estate documents in a separate area; hardware key required depending on mode; agents have no access by default.
- **Emergency folder / digital estate:** trusted friends get access to a defined folder in an emergency (threshold key split, e.g. 2 of 3, with waiting period and owner veto). Uses audited libraries only (hard rule 1).
- **Travel mode:** selected documents encrypted offline on the phone.
- **Household folders** shared with a partner, separate from private folders.
- **Sharing** via encrypted links and file requests (ADR 0007).
- **Agents:** read-only, scoped queries ("when does my passport expire?") via capability tokens.

## Options considered

1. **Packaged app (Paperless-ngx, GPL-3.0)** — mature OCR, classification, e-mail import, available now. Cons: Python/Postgres/Redis stack, own user and sharing model to be disabled/bridged, upstream dependency; vault, emergency folder and deadlines must be built on top anyway; GPL code cannot enter the HomeOS core (ADR 0003 dual licensing).
2. **Own implementation in HomeOS** — full integration with `keyd` (vault, emergency key split), `policyd` (agents) and the friend network; one UI; Go-only; no licensing constraints. Cons: OCR/classification/inbox to build (OCR engine would be an external, separately running component), significant effort for two people.
3. **Hybrid** — Paperless-ngx in Phase 2 as packaged app for early value; HomeOS-specific features (deadlines, vault, emergency folder, sharing) as own services; replace Paperless with own implementation later.

## Proposal (not decided)

- Photos: keep Immich as packaged app long-term (ADR 0008).
- Documents: @mwelser leans towards **option 2 (build our own)**, because vault, deadlines and emergency folder are core differentiators and tightly coupled to `keyd`. Option 3 remains the fallback if effort is too high for Phase 2.
- Re-evaluate before Phase 2 planning, with an effort estimate for option 2 (MVP: inbox, OCR, categories, search, deadlines, read-only originals).

## Consequences (if option 2)

- Positive: coherent security model, no foreign user/sharing model, one UI, licensing stays clean.
- Negative: longer time to a usable archive; OCR and classification quality must reach Paperless level to be accepted.
- Follow-up: choose OCR engine (separate process, no cgo in core), metadata schema shared with photos, ADR for vault level and emergency key split.
