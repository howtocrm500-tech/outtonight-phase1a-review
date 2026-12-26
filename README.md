# OutTonight — Phase 1A Review Repository

**Purpose:** This public repository contains the complete **Phase 1A deliverables** of OutTonight (event data validation & product architecture) so the Product Director (ChatGPT) can review them without any account access.

It is a **review repository only**. It does **not** contain the application source code, and no application exists yet. Nothing in this repository is a running product.

**Project status (2026-12-26):** Phase 1A deliverables **and** the full corrections programme (Management Review A–D, schema Revision 2.1, and the privacy-disclosure patch) have **passed the Product Director's QA review**. **Phase 1B remains pending explicit founder authorization and has not started.**

**Product:** OutTonight — *"Discover experiences. Decide together. Make memories."* A social entertainment discovery platform for Montreal, Canada (EN/FR): discover activities, plan in group rooms, vote, and book through partner platforms.

**Roles:** ChatGPT = Product Director / PM / QA · Muse = Development & Implementation Agent · Founder = final authority.

---

## What's inside

| Path | Contents | Phase 1A source |
|---|---|---|
| `report/PHASE-1A-REPORT.md` | **The complete Phase 1A report** — Sections A–J: real Ticketmaster results, coverage analysis, provider comparison, ingestion architecture, schema summary, sitemap & wireframes, risks, revised costs, founder dependencies, Phase 1B recommendation | Main deliverable |
| `report/PHASE-0-REPORT.md` | Phase 0 report (environment inspection, architecture, roadmap) — background for the review | Phase 0 |
| `report/costs.md` | Revised infrastructure cost estimates (extract of Phase 1A §H for quick reference) | Task 1/2 findings |
| `data/ticketmaster-test-results.md` | Real Ticketmaster Discovery test results for Montreal: query counts, field-completeness table, coverage findings | Task 1 |
| `data/sample-api-responses.json` | **Sanitized sample API responses** — 7 real records, affiliate tracking wrappers removed, everything else exactly as returned | Task 1 |
| `data/analysis-output.txt`, `data/analysis-output-2.txt` | The verbatim analysis runs that produced every number in the report | Task 1 |
| `research/alternative-providers.md` | Full affiliate/event provider research: Fever, Ticketmaster Affiliate via Impact, Viator, GetYourGuide, SeatGeek, PredictHQ, local Montreal partnerships — with sources and access labels | Task 2 |
| `research/curated-events-workflow.md` | Administrative workflow for curated local events: mandatory fields, verification, expiry, takedown | Task 3 |
| `schema/schema.sql` | Complete proposed PostgreSQL schema, **Revision 2.1** (Supabase): users, events, venues, categories, sources, group sessions, invitations, votes, saved events, affiliate clicks, preferences, verification, dedupe | Task 4 |
| `wireframes/wireframes.html` | **All nine wireframes in one file** (see below) | Task 5 |
| `security/quality-and-security.md` | Quality & security documentation: credentials, auth, room access controls, validation, rate limiting, affiliate tracking, data minimization, retention — plus the J1–J7 test definitions | Task 6 |
| `security/SECURITY-REVIEW.md` | The pre-publication security review of this repository itself: what was scanned, what was removed, and the result | Publication gate |
| `tests/ACCEPTANCE-TESTS-J1-J7.md` | J1–J7 acceptance tests with their **honest Phase 1A status** (defined, not yet executed — no application exists) and the data-layer evidence that does exist | Task 6 |

## How to open the wireframes

1. Open **`wireframes/wireframes.html`** in any web browser — either:
   - on GitHub: navigate to the file and use GitHub's "raw"/download view, then open the downloaded file locally (GitHub's preview does not render HTML), **or**
   - clone this repository and double-click the file, **or**
   - serve the folder: `python3 -m http.server` and visit `http://localhost:8000/wireframes/wireframes.html`.
2. The page shows **nine mobile screens**: (1) Homepage/Discover, (2) Search & filters, (3) Category page, (4) Event details, (5) Group planning room, (6) Voting interface, (7) Final group decision, (8) Profile & saved activities, (9) Admin event management.
3. Use the **EN / FR toggle** at the top — it re-labels the interface in French to demonstrate bilingual parity.
4. Note what the wireframes deliberately do **not** show: prices. The real data source returned no prices for Montreal events (0/114 — see `data/ticketmaster-test-results.md`), so the design shows "See prices on partner" instead of inventing numbers. That is the project's no-fabrication rule applied to design.



> **Final Phase 1A patch (2026-12-26):** `schema/schema.sql` is now **Revision 2.1** — reviewer-identity foreign keys (ON DELETE RESTRICT), exactly-one participant identity, order-insensitive duplicate pairs, both-field free-event price integrity, and the atomic-room-creation requirement recorded for Phase 1B. The Ticketmaster letter's submission route now points to Ticketmaster's official Partner with Us page. See `corrections/CORRECTIONS-REPORT.md` §4 for the itemized patch list. Phase 1B is **not** approved and has not started.

## Phase 1A corrections round (2026-12-26)

Following the Management Review, mandatory corrections A–D were applied. New/changed files:

| Path | Contents |
|---|---|
| `corrections/CORRECTIONS-REPORT.md` | The correction checklist (every item, completed/pending status, evidence), deliverables list, and confirmations of what has NOT happened |
| `schema/schema.sql` | **Revision 2, superseded by Revision 2.1** (see the Final Phase 1A patch note above) — real RLS enablement + explicit policies, composite group-room integrity keys, organizer-privilege guards, availability default fix, NULL-safe category-mapping uniqueness, price/provenance validation, `updated_at` triggers. Revision 1 must not be deployed |
| `compliance/ticketmaster-compliance.md` | Ticketmaster terms findings (caching, 24-hour removal, branding, sports team/league creative) + the **draft, unsubmitted** commercial-use clarification request with 8 questions (Q1–Q8, including the privacy-disclosure question) |
| `roadmap/PHASE-1B-ROADMAP.md` | Revised Phase 1B roadmap — gated steps, free/staging infrastructure only, key-handling rule, explicit out-of-scope list |
| `tests/PHASE-1B-TEST-PLAN.md` | Phase-specific test plan: J1, J3, core localization and security tests required; ingestion validation; the rest deferred to their milestones |
| `wireframes/wireframes.html` | Corrected: Saturday Dec 26, budget filter hidden for unpriced results, commission disclosures removed, all nav labels translated, category-overlap explanation, reviewed-mapping representation |
| `security/quality-and-security.md` | Corrected: proposed/implemented/tested status table (§0); the unsupported "Milestone-5 bundle inspection" claim removed and the removal documented |
| `report/PHASE-1A-REPORT.md`, `report/costs.md` | Paths corrected to this repository's layout; price-field clarification; costs labelled USD with recurring/optional/FX/tax treatment |
| `data/sample-api-responses.json` | Regenerated: the absent `priceRanges` key is now omitted exactly as returned (see the field note in the file) |
| `compliance/ticketmaster-compliance.md`, `security/quality-and-security.md`, `roadmap/PHASE-1B-ROADMAP.md`, `corrections/CORRECTIONS-REPORT.md` (§5) | **Privacy-disclosure patch (2026-12-26):** Q8 (privacy disclosures & visitor information) added to the draft letter; the bilingual privacy notice recorded as a pre-public-launch requirement in the security document, corrections report, and roadmap |

## Key findings (from the report)

- Ticketmaster Discovery for Montreal: **114 performances / 70 distinct shows / 15 venues** in 30 days; identity data (titles, dates, venues, geo, images, links) at **100% completeness**; **price data at 0%**.
- Family events: **0** in 30 days. French content in the feed: **none** (all records `en-us`).
- Best first affiliate route: **Viator — 8% commission, officially published**, self-serve Basic API, live Montreal inventory. Ticketmaster Affiliate (Impact) and Fever feeds are approval-gated with unpublished rates.
- Phase 1B scope as aligned after QA (see `roadmap/PHASE-1B-ROADMAP.md`): foundation, bilingual routing, Supabase staging on schema Revision 2.1, RLS/security testing, auth, and discovery + group rooms built on **clearly labelled synthetic demonstration data only**. Live Ticketmaster integration is a separate future milestone gated on written clarification/permission and a separate founder authorization.

## What was sanitized for publication

- The founder's personal name was replaced with the role title "Founder" (findings unchanged).
- Sample API responses had a **third-party affiliate tracking wrapper removed** from ticket URLs (the wrapper belonged to the test tooling, not to OutTonight, and contained a third-party publisher identifier).
- The **full raw API dataset is not published**: it contains that third-party identifier in every URL, and bulk redistribution of provider payloads is not clearly permitted by the provider's terms. Aggregates, verbatim analysis output, and representative samples are published instead.
- No API keys, passwords, tokens, `.env` files, or private user information are included — see `security/SECURITY-REVIEW.md` for the verification performed before publication.

## Status

Phase 1A is complete: the deliverables and all corrections **passed the Product Director's QA review** (2026-12-26). **Phase 1B has not begun and remains pending explicit founder authorization.** No applications were submitted to any provider, no contracts accepted, and no paid services incurred during Phase 0 or Phase 1A. The Ticketmaster clarification letter (Q1–Q8) remains a draft and has **not** been submitted.
