# OutTonight — Phase 1B Test Plan (phase-specific)
## Prepared 2026-12-26 per Management Review §4 · Environment: staging (free tiers) only

**Required for Phase 1B:** J1, J3, core localization tests (§L), security tests (§S), auth tests (§A), and the ingestion validation (§I).
**Deferred to their own milestones** (per Review §4): J2 affiliate conversion, J4 advanced profile functionality, J5 curated-event administration, J7 items that depend on those systems. J6 is split: its **core** (locale routing, chrome parity, date formats) is required here; legal-page equivalence is checked when the legal pages are finalized pre-launch.

Every test records: build/commit, environment, tester (Muse), date, result, and evidence (screenshot, query output, or log). A test is "passed" only with its evidence attached to the Phase 1B report.

---

## §I — Ingestion validation (new, Phase 1B-specific)

| ID | Test | Pass condition |
|---|---|---|
| I1 | Live source vs database comparison: run the Phase 1A Montreal queries against the live Discovery API and against our imported tables, same window | ≥95% of live source events are present in the DB; **0** DB events lack a source record; discrepancies listed and explained (e.g. source deletions) |
| I2 | Price integrity: compare price fields source → DB for every imported event | 0 prices in the DB where the source record had no `priceRanges`; 0 prices altered in transit |
| I3 | Dedupe: re-run ingestion twice | Second run creates 0 new event rows (idempotent); 16:00/20:00 same-day performances remain two rows |
| I4 | Taxonomy queue: count events whose (segment, genre, subgenre) has no reviewed mapping | All such events are in the review queue; none is silently assigned a guessed category |
| I5 | Expiry: pick an event whose end time passes during the test window | It leaves discovery at expiry but remains visible, labelled "ended", in a saved list/room containing it |
| I6 | Quota discipline: inspect ingestion run logs | Requests/run and /day within the coded budget (≤1 req/sec; daily total far below 5,000); the API key appears in **no** log line |

## §J1 — Solo discovery (REQUIRED)

1. Fresh browser, no account → home shows only `status='published'` events, all traceable to a source record (spot-check 10 against `source_url`).
2. Filters (category + date) → result count equals the equivalent database query count.
3. Event with no source price → no price figure anywhere on its page; button reads "See prices on Ticketmaster" (or the relevant partner); **no commission/affiliate language anywhere on the page**.
4. Budget filter → **absent** from any result set without verified prices; present and functional on a result set that has them (test data may be a curated fixture, clearly labelled as test data in staging only).
5. Ticketmaster logo present on pages displaying Ticketmaster-sourced data (Branding Guide check); sports event pages show no team/league creative (venue/generic imagery only).

## §J3 — Group decision (REQUIRED)

1. Signed-in organizer creates a room from 3 events; invite link copied.
2. Second browser (private, no account): join via link with a display name; vote ⭐/👍/👎; votes appear for the organizer.
3. Third browser **without** the link: room URL guessed/searched → not accessible; room appears in no listing, sitemap, or search index (`noindex` verified in page headers).
4. Guest attempts organizer actions (close voting, pick winner) via UI (absent) and via direct API calls to the room functions with a participant token → **rejected server-side**.
5. Organizer closes voting, picks the winner → all participants see the same winner; the winner is an option of the same room (composite-FK guarantee, also tested at the DB level in S4).
6. Organizer regenerates the invite link → old link stops working, new link works.

## §L — Core localization (REQUIRED)

| ID | Test | Pass condition |
|---|---|---|
| L1 | Locale routing | Every Phase 1B screen reachable under `/en/…` and `/fr/…`; switching locale keeps the user on the equivalent screen |
| L2 | Chrome parity | Automated string audit: every UI string key exists in both catalogues; manual pass on all screens shows no untranslated chrome in FR mode |
| L3 | Formats | Dates/times render in America/Toronto with en-CA / fr-CA formats (e.g. "Sat, Dec 26, 7:00 PM" / "sam. 26 déc., 19 h 00") |
| L4 | Content rule | Event titles remain as billed in both locales (no machine translation of titles); curated FR descriptions, where present, are used in FR mode |
| L5 | Errors & emails | Auth and form error messages, and the magic-link email, render in the user's locale |

## §S — Security (REQUIRED)

| ID | Test | Pass condition |
|---|---|---|
| S1 | RLS — catalogue | Anonymous client can read published events; cannot read draft/pending/removed events (direct PostgREST query attempts return nothing) |
| S2 | RLS — personal data | User A cannot read or modify User B's profile, preferences, or saved events via direct API calls |
| S3 | Privilege escalation | User A attempts `update profiles set role='admin'` on their own row → **database raises an exception** (trigger); attempts to insert a profile with `role='admin'` → rejected by policy |
| S4 | Room integrity at the DB level | Direct inserts attempting (a) a vote whose participant belongs to another room, (b) a winner from another room's options, (c) a second organizer for a room → **all rejected by FK/unique constraints** |
| S5 | Room access control | Direct table selects on `group_sessions`/`votes` as anon and as an unrelated signed-in user → denied; access succeeds only through the definer functions with a valid room code + participant token |
| S6 | Secrets | Built client bundle and the git history are scanned → no provider API key, no service-role key, no `.env` content present |
| S7 | Input handling | Display names / custom option titles containing markup render as inert text (no script execution); oversized inputs rejected server-side |
| S8 | Organizer flag | A participant row's `is_organizer` cannot be set or flipped by any client-role request (only the definer-function path) |
| S9 | Atomic room creation | Force participant creation to fail during `create_room` (e.g. invalid organizer identity) → **no `group_sessions` row persists** (transaction rolled back); a successful call always yields exactly one organizer participant |
| S10 | Audit-history protection | Attempt to delete a profile that is referenced by `event_verifications.verified_by`, `category_mappings.reviewed_by`, or `event_duplicates.resolved_by` → **rejected (ON DELETE RESTRICT)**; the audit records remain intact |
| S11 | Participant identity XOR | Insert a room participant with both `user_id` and `guest_token`, and one with neither → **both rejected** by the CHECK constraint; the two valid shapes insert cleanly |
| S12 | Duplicate-pair order | Insert pair (A,B) then (B,A) into `event_duplicates` → second insert **rejected** by the normalized unique index; (A,A) also rejected |

## §A — Authentication (REQUIRED)

| ID | Test | Pass condition |
|---|---|---|
| A1 | Magic-link sign-in | Link arrives, signs in, profile row auto-created with `role='user'` and the chosen locale |
| A2 | Google OAuth | Same outcomes as A1 via Google |
| A3 | Session behaviour | Sign-out clears access to account data; expired session cannot call account endpoints |
| A4 | Guest boundary | A guest (room token only) cannot reach any account endpoint and cannot create a room |

## Deferred tests (recorded so they are not lost)

- **J2** (affiliate click-out & disclosure) → monetization milestone, after at least one affiliation is approved.
- **J4** advanced profile (beyond A1–A4 + preferences basics) → profile milestone.
- **J5** curated-event administration → curation milestone (workflow already specified).
- **J6** legal-page equivalence → pre-launch gate.
- **J7** abuse/rate-limit items tied to `/go` → monetization milestone; room-creation rate limiting is covered in S-tests if implemented in Phase 1B, otherwise deferred with it.
