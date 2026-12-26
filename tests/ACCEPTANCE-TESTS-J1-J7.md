# Acceptance Tests J1–J7 — Definitions and Phase 1A Status

**Honest status statement:** Phase 1A was a validation and design milestone. **No application exists yet** (Phase 1B has not been authorized), so the J1–J7 journey tests **have not been executed against a running product** and no pass results are claimed anywhere in this repository. Any document that reported "passed" for these tests at this stage would be fabricating results.

What Phase 1A *did* produce: (1) the full test definitions below, ready to execute in Phase 1B, and (2) data-layer pre-validation for the parts of J1/J2 that depend on the event feed rather than the app. Both are shown per test.

| Test | Journey | Status at Phase 1A | Evidence / notes |
|---|---|---|---|
| **J1** | Solo discovery (no account): published-only events, filters correct, no price shown when the source gave none *(⚠️ ALIGNED 2026-12-26: for Phase 1B, J1 runs in its fixture version against synthetic demonstration data — see `tests/PHASE-1B-TEST-PLAN.md`; the Ticketmaster dataset evidence in the next column is Phase 1A background, not the Phase 1B test basis)* | ⏳ **Not run** (no app). **Data layer pre-validated:** in the real Ticketmaster dataset, 114/114 events carry a verifiable source URL and 0/114 carry a price — so the "no invented price" condition is testable and the feed side of it holds | `data/ticketmaster-test-results.md`, `data/analysis-output.txt` |
| **J2** | Affiliate click-out: exactly one click row, correct partner landing, disclosure visible without scrolling past the button | ⏳ **Not run** (no app, no affiliation approved yet). Disclosure placement is specified and visible in the wireframe design | `wireframes/wireframes.html` screens 4 & 7 |
| **J3** | Group decision: create room → guest joins by link without an account → votes sync → link-less third party cannot access → only organizer closes/decides → winner + booking shown to all | ⏳ **Not run** (no app). Access model fully specified | `security/quality-and-security.md` §3, `schema/schema.sql` |
| **J4** | Saved & preferences: sign in, save, preferences affect ordering, persistence across sessions, account deletion anonymizes past votes | ⏳ **Not run** (no app) | `security/quality-and-security.md` §9 (retention/deletion rules) |
| **J5** | Curated event lifecycle: form refuses missing image provenance → pending review is invisible publicly → verify & publish → auto-expire after end, still labelled in rooms | ⏳ **Not run** (no app). Workflow and mandatory-field rules fully specified | `research/curated-events-workflow.md` |
| **J6** | EN/FR parity: locale switch on every main screen, `/fr/` URLs, titles stay as billed, legal pages equivalent in both languages | ⏳ **Not run** (no app). **Design-stage check done:** the wireframe prototype's EN/FR toggle re-labels all interface chrome in French with no missing strings | `wireframes/wireframes.html` (use the EN/FR toggle) |
| **J7** | Abuse & limits: room-creation rate limit engages; tampered `/go` destination is refused (partner allowlist) *(⚠️ ALIGNED 2026-12-26: the `/go` affiliate redirect does not exist in Phase 1B — no affiliate tracking is authorized; that half of J7 is deferred to the monetization milestone. Room-creation rate limiting remains in scope)* | ⏳ **Not run** (no app). Controls specified | `security/quality-and-security.md` §5–6 |

## Full test definitions

The step-by-step definitions, pass conditions, and the security requirements they map to are in `security/quality-and-security.md`, section "Preliminary acceptance tests — main user journeys."

## Phase 1B gate (from the Phase 1A report, Section J)

Phase 1B acceptance requires: the Montreal queries re-run against OutTonight's own pipeline reproducing ≥95% of the events found in Phase 1A, zero displayed prices, zero events without a source, **and J1–J7 passing**. That is when these tests get real results.
