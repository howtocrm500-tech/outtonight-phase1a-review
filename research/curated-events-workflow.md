# OutTonight — Task 3: Curated Local Events Workflow (Phase 1A design)

Purpose: cover the Montreal events that authorized APIs miss (Phase 1A evidence: Ticketmaster returned only 15 venues and 70 distinct show titles in 30 days — small venues, cabarets, community and French-language programming are under-represented) **without scraping and without inventing data.**

## Who can add an event — three intake routes

1. **Admin/editor entry** — OutTonight staff enter an event from a public source page (venue site, organizer page, official listing).
2. **Organizer submission** — a venue/organizer submits their own event through a submission form (account required, submission ≠ publication).
3. **Partnership feed** — a partner supplies a spreadsheet/CSV/feed under a written agreement; imported as `source = curated_partner`, still spot-verified.

All three routes land in the same review queue. **Nothing curated is published without human review.**

## Mandatory fields (form refuses to save without them)

| Field | Rule |
|---|---|
| Title | As billed by the organizer; no editorializing |
| Category | From our fixed category list (EN/FR labels) |
| Description EN + FR | Organizer's text (with permission) or our own summary — never copied wholesale from a site whose terms forbid reuse |
| Start / end datetime | With timezone America/Toronto; doors time optional |
| Venue + address | Matched against existing venues (dedupe check shows possible matches before save) |
| **Original source URL** | The public page the data came from — stored as `source_url`, mandatory |
| **Authorized ticket URL** | The organizer's official ticket link. Affiliate wrapping is applied later at redirect time only if we hold that affiliate relationship |
| **Verification date** | Auto-stamped at review; event cannot be published with a verification older than the event's last edit |
| **Event status** | draft → pending_review → published → expired / removed |
| **Image + rights/provenance** | Upload or URL **plus** a provenance note: `organizer-supplied` / `venue press kit` / `provider feed` / `own photo`. No provenance = no image (a category placeholder is shown instead). Hotlinking images from sites without permission is prohibited |

## Review & verification process

1. **Intake** → status `pending_review`, assigned to an editor.
2. **Verify** against the source URL: title, date/time, venue, ticket link all checked field-by-field. Corrections are logged in `event_verifications` (method `manual_correction` / `source_url_check`, with before/after field changes).
3. **Publish** → status `published`, `verified_at` stamped. Organizer submissions additionally require the submitter to confirm they are authorized to list the event (checkbox + name, stored with the submission).
4. **Re-verify** — any edit to date, venue, or ticket URL returns the event to `pending_review`.

## Expiry, correction, removal

- **Automatic expiry:** at `ends_at` (or start + 6h if no end), status → `expired`; expired events disappear from discovery but stay reachable from saved lists/rooms with an "ended" label.
- **Pre-event freshness sweep:** a daily job flags published curated events starting within 72h whose verification is >14 days old → editor re-checks the source URL (one click "still valid" re-stamps verification, logged).
- **Corrections from the public:** every event page carries "Report an error" → creates a review task; corrections are never auto-applied.
- **Cancellation/postponement:** editor sets `availability_status` **only** when the source states it, adds a verification record, and rooms containing the event show a notice to the organizer.
- **Takedown:** organizer/venue request or rights complaint → status `removed` immediately, reason logged; removed events keep their row (audit) but are never displayed.
- **No scraping rule:** editors may *read* a public page and type what it says (with source URL). Automated extraction from any site is prohibited unless that site's terms explicitly allow it or we hold a written agreement.

## Roles

- `admin` — publish, remove, manage editors, sponsored placements.
- `editor` — enter, verify, correct, expire.
- `organizer` (future) — submit and edit own drafts only; cannot publish.

## Workload estimate (for planning)

At launch scale (target: 30–60 curated Montreal events/week to complement API coverage), verification takes ~3–5 minutes/event → roughly **2–5 editor-hours/week**. This is an operational cost of the data strategy and is flagged in the Phase 1A report risks.
