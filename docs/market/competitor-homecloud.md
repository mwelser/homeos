# Competitor analysis: Homecloud (homecloud.cloud)

> Status: snapshot 2026-12-07, based on the product website only (no hands-on test). Internal document.

## Snapshot

| | Homecloud |
|---|---|
| Vendor | Libernest Technologies Private Limited (likely India, +91 phone number; country not stated) |
| Product | Pre-built "cube" home server, sold as hardware; "local-first private cloud server for your photos, files, password manager, and documents" |
| Hardware | 2.4 GHz quad-core ARM, 4 GB LPDDR4, 1 or 2 TB NVMe, 2× USB 3.0 + 2× USB 2.0 (up to 4 external drives), Wi-Fi 5, Gigabit Ethernet, status OLED |
| OS | Not named on the website |
| Software | Bundled open-source apps: Immich (photos), Vaultwarden (passwords), Paperless-ngx (documents), Jellyfin (media), Duplicati (backup), Tailscale (remote access) |
| Backup | Encrypted snapshots to **Google Drive or OneDrive** via Duplicati |
| Users | Multi-user with separate storage vaults (families, small offices) |
| Account | No vendor account for core use; internet needed for remote access (Tailscale) and updates |
| Pricing | One-time purchase, no subscription; price only via configurator |
| Open source | Bundled apps yes; own device software not stated |
| Target group | Privacy-conscious families and small businesses (testimonial: chartered accountant's office) |
| Warranty | 1 year, 15-day return |

## Pro

- Very clear consumer message: "pay once, no monthly fees", one box, ready-made app bundle.
- Exactly the apps users want for an iCloud/Google replacement (photos, documents, passwords) — curated, not 400 apps.
- Targets small offices (accountants) — overlaps with our paying segment.

## Contra

- **Weak hardware:** 4 GB RAM on ARM is tight for Immich ML, Paperless OCR and Jellyfin in parallel; no drive redundancy built in (single NVMe).
- **Backup to Google Drive/OneDrive** contradicts the privacy promise (encrypted, but dependent on Big Tech accounts).
- **Remote access via Tailscale** — third-party coordination account.
- No information on encryption at rest, OS, update mechanism, source code of the device software.
- Integrator of existing apps; little own technology → low barrier for competitors.
- Small vendor outside the EU; support and longevity unclear.

## Relevance for HomeOS

Confirms demand for a "box with the right apps" for families and small offices. Shows where we differ: encryption at rest with own key, friend-to-friend backup instead of Google/OneDrive, no third-party account for remote access, open source, PQ crypto. Their app bundle (Immich + Paperless-ngx + Vaultwarden) matches our Phase 2 plan — we must offer more than the bundle.

Source: https://homecloud.cloud/
