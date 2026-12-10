# 0008 — Read-only photo library with automatic Apple Photos import

- **Status:** Proposed (requested by @mwelser, pending @mwelser and @hippohunter)
- **Date:** 2026-12-07
- **Deciders:** @mwelser, @hippohunter

## Context

Requirement from @mwelser (2026-12-07):

1. Photos from **Apple Photos** (iPhone, iPad, Mac) are imported **automatically** into a "Camera Roll" in HomeOS, and this is **configurable**.
2. In HomeOS photos can be **sorted, searched, categorised and managed**.
3. Photos can **not be edited** in HomeOS.

Constraints:

- Apple offers no server-side API for iCloud Photos. The only official access path is **PhotoKit** on an Apple device (iOS/iPadOS/macOS), with the user's permission.
- Many users run iCloud **Advanced Data Protection (ADP)**. Unofficial iCloud web pullers (e.g. `icloudpd`) only work with ADP off and "Access iCloud data on the web" on, and they need an Apple session token stored on the box. That conflicts with our privacy goals (`vision.md`, hard rule 5).
- iOS limits background execution. Background upload is best effort (background tasks, uploads while charging/on Wi-Fi); fully continuous sync is not possible without the app being opened occasionally. Existing apps (Immich, Ente, PhotoSync) accept the same limit.
- `features.md` already plans the photo library in Phase 2 as a packaged app first (e.g. Immich), and the mobile app with background backup in Phase 7.

## Options considered (import)

1. **iCloud web API puller on the node** (icloudpd-style) — no client needed; but unofficial, breaks when Apple changes the API, requires ADP off and an Apple session on the box. Weakens the user's iCloud security.
2. **HomeOS app on iPhone/iPad (PhotoKit) with background upload** — official, works with ADP, E2E to the node; limited by iOS background rules.
3. **HomeOS helper on a Mac (PhotoKit / Photos library)** — official, runs continuously while the Mac is on, sees the whole iCloud library if "Download Originals" is set; needs a Mac.
4. **Manual export / SMB drop folder** — always works, not automatic.

## Decision

### Import

- **Options 2 + 3 are the supported paths**; option 4 as fallback (a watched "Import" folder). **Option 1 is rejected** as a default; it may only come later as a clearly labelled, opt-in "legacy" importer, if at all.
- In Phase 2 (packaged app) we use the packaged app's own iOS client if it meets the read-only and encryption rules below; our own clients replace it later. This pulls the iOS photo backup forward from Phase 7 to Phase 2 for the packaged-app path.
- Upload is end-to-end encrypted to the node (`crypto.md`); nothing passes through a third party.

### Configuration (per device, per user)

| Setting | Options | Default |
|---|---|---|
| Source | all photos / selected albums | all photos |
| Media types | photos, videos, Live Photos, RAW/ProRAW, screenshots | all except screenshots |
| Version | original only / original + current Apple edit | original + current Apple edit |
| Network | Wi-Fi only / also mobile data | Wi-Fi only |
| Power | only while charging / always | always (background best effort) |
| Deletions on the device | ignore / move to HomeOS trash | ignore (HomeOS is the archive) |
| Target | Camera Roll of this user | Camera Roll |
| Duplicates | detected by content hash, never imported twice | on |

Import is one-way: HomeOS never writes back to Apple Photos.

### Read-only originals

- Every imported file is stored **byte-for-byte unchanged**, addressed by its content hash, with the hash verified on read and covered by snapshots and backups.
- **No editing features:** no crop, rotate, filters, exposure, retouch, no re-encoding of originals. Thumbnails and previews are derived, separate files and can be regenerated.
- Apple edits are imported as a second, also read-only, rendition linked to the original — never as a change to it.
- Packaged apps (Phase 2) must have editing disabled or removed; if an app cannot guarantee this, its storage access to originals is read-only at the mount level (`appd` permission manifest).

### Management (metadata only)

Allowed actions change **metadata, never the file**, and are stored in an encrypted metadata database (sidecar), not written into EXIF:

- Albums, tags/categories, favourites, ratings, hide/archive
- Naming people (faces), correcting date/time or location (stored as override, original EXIF stays visible)
- Sort by date, place, person, album, type, size, camera
- Search: date, place, people, text in photos (OCR), content search ("dog on the beach") — **ML runs locally only**, index encrypted (`features.md`)
- Move to trash (30 days), restore from trash; permanent deletion needs explicit confirmation and is logged. Deletion is the only action that removes an original.

### Agents

Agents get photo access only via capability tokens (ADR 0004 / `agents.md`), read-only by default; no agent can edit originals because no edit API exists.

## Consequences

- Positive: trustworthy archive ("what you put in stays exactly as it was"); works with iCloud ADP; no Apple credentials on the box; clear, small scope (no editor to build or maintain).
- Negative / accepted trade-offs:
  - iPhone background sync is best effort; users must open the app occasionally. A Mac helper gives near-continuous sync.
  - Without an Apple device nothing is imported automatically from iCloud.
  - Users who want to edit must do it in Apple Photos (or another tool) before or after; the edited result arrives as a new rendition.
  - Metadata corrections live in HomeOS only and are exported as sidecars (XMP) on export, not baked into files.
- Follow-up work:
  - Evaluate the Phase 2 packaged app (Immich or other) against: E2E upload, editing disabled, read-only originals, local-only ML.
  - **Conflict with ADR 0011** (no software on computers): the macOS helper needs an explicit optional exception or is dropped; deferred beyond Phase 2 (`roadmap.md`).
  - Design the macOS helper (PhotoKit, signed, notarised) and the iOS client; both are Swift — confirm this is acceptable outside the Go core (ADR 0001 covers core services only).
  - Storage: content-addressed, write-once layout for originals in `storaged` (separate ADR in Phase 1/2).
  - Define the metadata schema and XMP export.
