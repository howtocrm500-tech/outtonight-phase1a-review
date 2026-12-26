# OutTonight — Phase 1B Test Plan (phase-specific)
## Prepared 2026-12-26 per Management Review §4 · Environment: staging (free tiers) only

**Required for Phase 1B:** J1 (fixture version), J3, core localization tests (§L), security tests (§S), auth tests (§A), and the fixture ingestion validation (§I). All data in Phase 1B tests is synthetic; live-provider tests sit in the future gated milestone.
**Deferred to their own milestones** (per Review §4): J2 affiliate conversion, J4 advanced profile functionality, J5 curated-event administration, J7 items that depend on those systems. J6 is split: its **core** (locale routing, chrome parity, date formats) is required here; legal-page equivalence is checked when the legal pages are finalized pre-launch.

Every test records: build/commit, environment, tester (Muse), date, result, and evidence (screenshot, query output, or log). A test is "passed" only with its evidence attached to the Phase 1B report.

---

## §I — Fixture ingestion validation (Phase 1B — synthetic data only; aligned 2026-12-26)

Phase 1B validates the ingestion **architecture** against synthetic fixture records. There are no live Ticketmaster calls, no API key, and no provider content anywhere in this section. The fixtures are newly created demonstration records (invented titles/venues/descriptions), stored under a dedicated `synthetic_demo` source. **All tests in this plan are NOT RUN — no application exists yet.**

| ID | Test | Pass condition |
|---|---|---|
| I1 | Fixture-to-database completeness and provenance: load the fixture set through the ingestion pipeline | 100% of fixture records present in the DB; every record carries its `synthetic_demo` source + provenance; 0 records exist without a fixture source |
| I2 | No fabricated prices: fixtures with no price information are ingested | 0 prices appear in the DB or UI for those records; fixtures that *do* carry prices keep them exactly (no alteration in transit) |
| I3 | Idempotent repeated ingestion: run the fixture load twice | Second run creates 0 new event rows; two synthetic performances of the same fixture show at different start times remain two separate rows |
| I4 | Taxonomy queue: fixtures include combinations with no reviewed mapping | All such records land in the review queue; none is silently assigned a guessed category |
| I5 | Expiry: a fixture event's end time passes during the test window | It leaves discovery at expiry but remains visible, labelled "ended", in a saved list/room containing it |
| I6 | No live provider contact: inspect staging network egress + code during the whole Phase 1B test run | **0 requests to Ticketmaster (or any live provider) endpoints; no API key exists in any environment, config, log, or bundle** |

**Moved to the future gated provider-integration milestone** (not Phase 1B): live Ticketmaster source-vs-database comparison (former I1), live quota validation (former I6), and API-key security testing. Those tests activate only after written clarification/permission **and** a separate founder authorization.

## §J1 — Solo discovery, fixture version (REQUIRED)

1. Fresh browser, no account → home shows only `status='published'` events, all traceable to a **synthetic fixture** record (spot-check 10 against their fixture provenance); every discovery surface shows the bilingual demonstration-data label ("Demonstration data — not real events" / "Données de démonstration — événements fictifs").
2. Filters (category + date) → result count equals the equivalent database query count.
3. Fixture event with no price → no price figure anywhere on its page; **no commission/affiliate language anywhere on the page**, and no live outbound booking link presented as real (demonstration records are labelled as such).
4. Budget filter → **absent** from any result set without verified prices; present and functional on a result set that has them (test data may be a curated fixture, clearly labelled as test data in staging only).
5. **Ticketmaster branding tests are DEFERRED** to the gated provider-integration milestone: synthetic fixture pages must display **no Ticketmaster logos or trademarks** and imply no Ticketmaster data relationship. (Branding Guide display, and the sports team/league-creative restriction, become testable only when Ticketmaster data use is authorized.)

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
