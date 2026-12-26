# OutTonight — Task 6: Quality & Security (Phase 1A)


## 0. Control status — proposed vs implemented vs tested (added 2026-12-26, Management Review §2D)

**Nothing in this document is implemented or tested yet.** Phase 1A was design-only; there is no application, database, or deployment. Every control below is **PROPOSED** unless a later phase changes its status with evidence.

| Control area | Proposed (Phase 1A design) | Implemented | Tested |
|---|---|---|---|
| API credential management (§1) | ✅ | ❌ — Phase 1B | ❌ — Phase 1B test plan |
| Authentication & authorization (§2) | ✅ | ⚠️ Partial — Supabase Auth UI/client wired and env-gated; **not live** until the founder connects a staging project | ❌ — cannot be tested without the staging project |
| Group-room access controls (§3) | ✅ (schema Rev.2.1 + definer-function model) | ✅ — definer functions implemented; staging app implements the same rules | ✅ — DB-level (local PG16 battery) + app-level unit tests (13/13) + live HTTP smoke tests; see `phase1b/PHASE-1B-REPORT.md` |
| Input validation (§4) | ✅ | ❌ | ❌ |
| Rate limiting (§5) | ✅ | ❌ | ❌ |
| Affiliate redirect tracking (§6) | ✅ | ❌ (later milestone — no affiliation approved) | ❌ |
| Personal data minimization (§7) | ✅ | ❌ | ❌ |
| Error handling (§8) | ✅ | ❌ | ❌ |
| Data retention (§9) | ✅ | ❌ | ❌ |
| Privacy notice & consent mechanisms (§6b) | ✅ | ❌ — pre-launch requirement | ❌ |
| RLS + policies (schema Rev.2.1) | ✅ | ✅ — implemented in the private app repo (`supabase/schema.sql` + `supabase/functions.sql`) | ✅ — **runtime-tested on local PostgreSQL 16** (full battery passed, `phase1b/db-runtime-tests-2026-12-26.txt`). NOT yet deployed to Supabase — no staging project exists; Supabase itself remains untested |

A control may only move to "Implemented" when the code/configuration exists in the Phase 1B build, and to "Tested" only with a recorded test result. This table must be updated in the same commit as any status change.

## 1. API credential management
- All provider keys (Ticketmaster, SeatGeek, maps, etc.) live **only** in server-side environment variables (Vercel env / Supabase secrets), never in the repo, never in frontend code, never in reports or chat.
- Keys are supplied by the founder through secure storage; Muse never sees or prints raw key values in deliverables (Phase 1A evidence files contain no credentials — the Ticketmaster tests ran through Muse's managed connector, whose key is not ours and is not reproduced anywhere).
- One key per environment (dev / preview / production); rotate on any suspicion of exposure; provider dashboards checked monthly for quota anomalies.
- The browser never calls a provider API directly — all provider traffic goes through our server (protects keys + respects quotas).

## 2. Authentication & authorization
- Supabase Auth: email magic link + Google OAuth. Passwords are never handled by our code.
- Roles: `user` / `editor` / `admin` on `profiles.role`; role changes are admin-only and logged.
- Row Level Security enabled on every table; the service-role key (which bypasses RLS) exists only in server functions, never in client bundles. **Status: this is a design rule, not a verified fact — no bundle exists yet. Verification is a Phase 1B test (see the test plan: scan the built client bundle for the service-role key and provider keys).** (Correction 2026-12-26: an earlier version of this document incorrectly described this future check in the past tense, as if it had already been performed at a "Milestone-5 bundle inspection." No such inspection has happened; the claim is removed.)
- Anonymous guests exist **only** inside a room scope (see §3). Guests cannot create rooms, save events, or access any account data.

## 3. Group-room access controls
- Room access = unguessable room code (≥12 chars, generated from a CSPRNG) + per-participant token. There is no room directory, no search, `noindex` on room routes, and rooms are excluded from the sitemap.
- The database exposes room data only through scoped server functions that check (room code + participant token) on every call — a leaked link grants access to that one room only, nothing else on the platform.
- Organizer powers (close voting, pick winner, archive, regenerate invite link) check `is_organizer` server-side. Regenerating the link invalidates the old one.
- Rooms expire (default 30 days) and can be archived by the organizer at any time; archived rooms are read-only.
- Residual risk (accepted, disclosed in-product): anyone with the link can join — the UI tells organizers exactly that, in EN and FR.

**Atomic room creation (requirement recorded 2026-12-26, Final Phase 1A Patch §2E):** the Phase 1B `create_room` security-definer function must create the room and its initial organizer participant **in a single transaction** — if participant creation fails, the room must not persist. A room without an organizer is an invalid state: the database enforces *at most one* organizer (partial unique index), and the transaction enforces *at least one*. This is a requirement only; the function is Phase 1B code and is not implemented in Phase 1A.

## 4. Input validation
- All form/API input validated server-side with schemas (zod) — client validation is UX only.
- Curated-event URLs must be https and are stored/displayed as text, never auto-fetched server-side without an allowlist check (SSRF protection for any future link-preview feature).
- Display names and custom room-option titles are length-capped, stripped of markup, and rendered as text (no raw HTML anywhere — no XSS surface from user content).
- File uploads (avatars, curated images): image types only, size-capped, stored in Supabase Storage with content-type checks.

## 5. Rate limiting
- Provider quotas: Ticketmaster public tier is 2 req/sec and 5,000 req/day — ingestion runs on a schedule with a conservative throttle (≤1 req/sec, batched city queries, hard daily budget in code) and caches everything it fetches; a quota breach degrades to "last synced" data, never to live-call storms.
- Our own endpoints: per-IP and per-account limits on room creation, voting, search, and the `/go` redirect (bot/click-fraud protection); magic-link requests rate-limited by Supabase Auth settings.
- `/go` validates the destination against a partner-domain allowlist — it can never be used as an open redirect.

## 6. Affiliate redirect tracking
- Flow: detail page button → `GET /go/[eventSlug]` (server) → insert one `affiliate_clicks` row (event, partner, UTM, referrer, user id if signed in, room id if from a room) → 302 to the partner URL with affiliate parameters applied **at redirect time** from server config.
- Affiliate parameters/IDs are never stored in event rows and never rendered into page HTML (prevents scraping our IDs and keeps partner switching a config change, not a data migration).
- Disclosure: on the detail page beside the button, on the decision screen, and on a standalone `/affiliate-disclosure` page — EN + FR.
- Click-fraud hygiene: obvious bot user-agents and >N clicks/IP/hour are flagged and excluded from reported counts.

## 6b. Privacy notice requirement (added 2026-12-26, Privacy Disclosure Patch)

**Status: PROPOSED — nothing implemented or tested.** A bilingual (English/French) privacy notice is a **pre-public-launch requirement**, not an optional page. It must accurately describe: the categories of information collected (accounts, preferences, guest display names, room participation/votes, operational analytics), purposes of use, retention, disclosures to service providers and partners, third-party services in use (hosting, authentication, analytics, and any future affiliate/sponsored relationships), and the cookies or tracking technologies involved. Any consent mechanism required for a given tracker or processing activity must be implemented **before** that tracking or processing begins — analytics or advertising trackers must not be described as present before they exist, nor omitted once they do. Ticketmaster's response to Q8 (see `compliance/ticketmaster-compliance.md`) must be reviewed before production use of Ticketmaster data. A drafted notice does not by itself establish legal compliance; legal review is a founder decision.

## 7. Personal data minimization (Quebec Law 25 posture)
- Guests: display name + a random per-room token. **No email, no phone, no tracking across rooms.**
- Accounts: email (auth only), display name, preferences the user explicitly sets. No date of birth, no address, no payment data ever (payments happen on partner sites).
- Analytics: cookieless tool preferred (Plausible — Phase 0 recommendation, decision pending); no advertising trackers in MVP; no sale of data, ever.
- Location: filters use a city/neighbourhood the user picks or a radius around a point they approve in the browser; precise device location is never stored server-side.

## 8. Error handling
- Provider outage/quota: serve last-synced data with a visible "last updated" timestamp; never fabricate freshness.
- Ingestion failures: run is logged in `ingestion_runs.errors`, partial imports are transactional (an event is never half-updated), and repeated failures alert the admin queue.
- User-facing errors are plain-language, EN/FR, and never expose stack traces, SQL, or provider error bodies.
- Booking handoff failure (partner link dead): event is flagged for re-verification and the button is hidden until an editor confirms a working link.

## 9. Data retention
- Events: expired events retained 12 months (needed for rooms/saved history), then deleted or anonymized to aggregates.
- Affiliate clicks: raw rows 24 months, then aggregated monthly and raw rows deleted.
- Rooms: archived rooms deleted 12 months after archiving (votes and participant display names included).
- Accounts: deletion in settings deletes profile, preferences, saves, and the user's room participations (votes anonymized); auth record deleted via Supabase.
- Backups: Supabase-managed; retention follows the plan tier (flagged: free tier has no point-in-time recovery — production must be on Pro before launch).

## 10. Privacy & security requirements (summary checklist for Phase 1B+)
- [ ] Privacy policy + terms, EN + FR, reviewed against Law 25 before public launch (legal review is a founder decision — Muse drafts, a lawyer confirms).
- [ ] HTTPS everywhere (Vercel default), HSTS, secure cookies from Supabase Auth.
- [ ] Secrets scan in CI (no keys in repo) + dependency audit in CI.
- [ ] RLS policy tests run in CI against a staging project.
- [ ] French-language parity check in QA for every user-facing string (Bill 96 posture).

---

## Preliminary acceptance tests — main user journeys

### J1 — Solo discovery (no account)
1. Open home in a fresh browser → events shown are all `status=published`, start within the displayed window, and every one traces to a source record. **Pass:** zero events without `source_url`.
2. Apply filters (Comedy + This week) → results all match both. **Pass:** count equals the database count for the same query.
3. Open an event whose source gave no price → **Pass:** no price number appears anywhere on the page; the button reads "See prices on [partner]".

### J2 — Affiliate click-out
1. Click the booking button → exactly **one** `affiliate_clicks` row is created, and the browser lands on the correct partner event page.
2. Disclosure is visible on the detail page without scrolling past the button (mobile viewport). **Pass/fail is visual and binary.**

### J3 — Group decision (the core loop)
1. Signed-in user creates a room from 3 events, copies the invite link.
2. In a second, private browser (no account), open the link, enter a display name, vote ⭐/👍/👎 → votes appear in the organizer's browser without refresh tricks beyond realtime/poll.
3. A third browser **without** the link cannot load the room by guessing/searching. **Pass:** room URL returns the join/not-found state, and the room appears in no listing or sitemap.
4. Guest tries to close voting (organizer action) → **Pass:** action is absent and, if forced via API, rejected server-side.
5. Organizer closes voting and picks the winner → all participants see the same winner and its booking button; the click is logged with the room id.

### J4 — Saved & preferences (account)
1. Sign in, save 2 events, set preferred category → home ordering reflects the preference; sign out and back in → saves persist.
2. Delete account → profile, preferences, and saves are gone; the user's past votes in rooms show as "Former guest" (anonymized), not a name.

### J5 — Curated event lifecycle (admin)
1. Editor submits a curated event missing image provenance → **Pass:** the form refuses to save.
2. Editor completes all mandatory fields → event sits in `pending_review`, invisible publicly.
3. Second editor verifies against the source URL and publishes → event appears in discovery with "Source: [name]" and verification date.
4. Advance the clock past the event end → event auto-expires from discovery but remains visible (labelled "ended") in a room that contained it.

### J6 — EN/FR parity
1. Switch locale on every main screen → no untranslated chrome strings; URLs change to `/fr/...`; event titles remain as billed (titles are not machine-translated).
2. Legal pages (privacy, disclosure) exist in both languages with equivalent content.

### J7 — Abuse & limits
1. Script 100 room-creation attempts from one IP → rate limit engages; legitimate use from another IP unaffected.
2. Call `/go` with a tampered destination parameter → **Pass:** redirect is refused (allowlist), no click row with a non-partner URL exists.
