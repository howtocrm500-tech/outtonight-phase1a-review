# OUTTONIGHT — PHASE 1A REPORT
## Event Data Validation & Product Architecture

**Prepared by:** Muse (Development & Implementation Agent)
**Directed by:** ChatGPT (Product Director / Project Manager / QA Manager)
**Founder:** Founder — final authority
**Date:** 2026-12-26
**Authorization scope respected:** No MVP development started. No applications submitted. No contracts accepted. No charges incurred. No event data invented. All Ticketmaster results below are genuine API responses retrieved 2026-12-26.

**Companion files (evidence & working documents):**
Paths below are the **public review-repository** layout (github.com/howtocrm500-tech/outtonight-phase1a-review). The private workspace keeps the same content under `phase1a/` working names.
- `data/ticketmaster-test-results.md` — Task 1 results summary
- `data/analysis-output.txt`, `data/analysis-output-2.txt` — the verbatim analysis runs that produced the numbers below
- `data/sample-api-responses.json` — sanitized sample records (see the price-field clarification in Section B)
- `research/alternative-providers.md` — full Task 2 research with sources
- `research/curated-events-workflow.md` — full Task 3 workflow
- `schema/schema.sql` — proposed PostgreSQL schema (Task 4; **Revision 2** after the Management Review — Revision 1 must not be deployed)
- `wireframes/wireframes.html` — 9-screen mobile wireframe prototype with EN/FR toggle (Task 5, corrected)
- `security/quality-and-security.md` — security/quality document + acceptance tests (Task 6, corrected)
- Raw Ticketmaster API responses are retained **only** in the private workspace (not published — see the test-results document for why)

---

## A. REAL TICKETMASTER API TEST RESULTS

**Method.** Official Ticketmaster Discovery API, accessed through Muse's managed Ticketmaster connector (the same Discovery endpoints a direct developer key calls: event search + event details). Queries run 2026-12-26, conservatively throttled (sequential, ≥2s between calls, 12 calls total — far inside the documented public quota of 2 req/sec, 5,000/day).

- Geography: city = Montreal, country = CA
- Window: **2026-12-26 → 2027-01-25 (30 days)**, sorted by date
- Page size 200 (all results fit in one page)

| Query | Results |
|---|---|
| All events, Montreal, 30 days | **114 performances** |
| Music | 44 |
| Sports | 10 (all 10 are Canadiens hockey) |
| Arts & Theatre | 24 |
| Comedy (genre filter) | 17 |
| Family | **0** (90-day window: only 1) |
| Keyword "festival" | **0** in this window |

**Freshness / status:** 112 of 114 are `onsale`, 2 are `rescheduled`, 0 cancelled in the returned set. All 114 carry full sales-public data. Date spread is real and current (earliest = today, 2026-12-26; latest = 2027-01-25; 65 weekend / 49 weekday).

**Terms & caching review (from Ticketmaster's published developer terms/FAQ and the Discovery terms of use):** Discovery content may be **cached** (the terms contemplate cached display, not live-call-only), display must not present the app as a replacement for Ticketmaster, higher rate limits are tied to following Ticketmaster branding requirements, and the affiliate program is a **separate** agreement via Impact — API access does **not** confer affiliate rights, and no commission is paid on primary tickets in the first 24 hours after public on-sale. Our ingestion design (server-side, cached, ≤1 req/sec, daily budget) is built to stay inside the public terms. *A direct read of the full terms by the founder/legal is still recommended before launch — this is a summary, not legal advice.*

> **One important observation about the returned URLs:** the connector returns ticket URLs already wrapped in a `ticketmaster.evyy.net` Impact affiliate link. That wrapper belongs to **the connector's own configuration — not to OutTonight.** OutTonight earns nothing from those links, and Phase 1B must use plain `ticketmaster.ca` URLs from our own developer account until/unless our own Impact affiliation is approved.

---

## B. EVENT COVERAGE & MISSING-DATA ANALYSIS

Measured across all 114 returned events (full run in `evidence/analysis-output.txt`):

| Field | Coverage |
|---|---|
| Valid title | **100%** (114/114) |
| Date | **100%** |
| Specific start time (not TBA) | **98.2%** (112/114; 2 time-TBA) |
| Venue name | **100%** |
| Venue street address | **100%** |
| Venue geo coordinates (lat/lng) | **100%** |
| Image (≥1, incl. ≥640px wide, 16:9 available) | **100%** |
| Direct ticket URL | **100%** |
| Description / info text | 87.7% (100/114) |
| **Price information (`priceRanges`)** | **0% (0/114)** |

**The price finding is decisive.** *Clarification (2026-12-26, Management Review §2D): in the original API records the `priceRanges` key is **absent entirely** — it is not present with a null value. An earlier version of the published sample JSON rendered the missing field as an explicit `"priceRanges": null` for readability, which could be misread as the API returning a null field. The samples have been corrected: the key is now omitted exactly as returned, with a field note in the file.*

**The price finding is decisive.** Price ranges were absent from *every* search result — and absent again from all 3 event-detail records we pulled as a check (Canadiens vs. Leafs, Rachid Badouri, Avenue 54 Disco Show). This matches independent documentation of the Discovery API (price data is sparse/absent for many markets). **Conclusion: OutTonight cannot display ticket prices from Ticketmaster Discovery for Montreal.** The product must either (a) show "See prices on partner" (the wireframes already do this), (b) obtain prices from a second source (SeatGeek's API does carry prices — resale market), or (c) use per-event seat-inventory lookups, which are not a catalogue feed and don't scale to browsing. Recommendation: (a) for MVP, (b) as a Phase 2 enhancement. **Budget filters in the MVP therefore cannot filter on real prices for Ticketmaster events** — they can only apply where a source actually provides a price (Viator/GetYourGuide/curated). The filter UI must say so honestly or be scoped accordingly. This is a product decision for the Product Director (see Section I/J).

**Coverage quality problems (all measured, none assumed):**
1. **Concentration:** only **15 venues** and **70 distinct show titles** behind the 114 performances. The top venue (Centre Bell, 40) and one repeating item — **Bell Centre guided tours account for 28 of 114 results** — inflate the headline number. Real "distinct things to do" ≈ 70, of which a large share is hockey + tours of the arena.
2. **Taxonomy is unreliable:** primary segment = Music 44, **Miscellaneous 36**, Arts & Theatre 21, Sports 10, Undefined 3. *The Nutcracker* at Place des Arts is classified **Miscellaneous**, not Arts & Theatre; Bell Centre tours are Miscellaneous/**Undefined** genre. Provider categories cannot be mapped 1:1 — hence the human-reviewed `category_mappings` table in the schema.
3. **Family is effectively absent:** 0 events in 30 days (1 in 90). A "Family" category launched on Ticketmaster data alone would be an empty page.
4. **Festivals: 0** in this window (expected — Montreal's festival season is summer; re-test in spring before drawing conclusions).
5. **French data is absent:** all 114 records carry locale `en-us`, including French-language shows (Simon Gouache, Rachid Badouri). FR descriptions/titles must come from curation or our own translation workflow — the feed will not supply them.
6. **Venue identity splits:** Wilfrid-Pelletier appears under two different Ticketmaster venue records ("Salle Wilfrid-Pelletier/Place Des Arts" ×9 and "Wilfrid-Pelletier" ×8) — same hall, two records. The schema's `canonical_venue_id` exists because of this.
7. **Duplicates:** 0 exact-ID duplicates. A naive name+date+venue check flags 3 apparent pairs, but inspection shows they are **different performances the same day (16:00 and 20:00)** — with start-time in the key, true duplicates = **0**. Dedupe logic must include time or it will delete real shows.

**Verdict on Task 1's question:** Ticketmaster Discovery is *sufficiently reliable as a backbone* (identity, dates, venues, geo, images, links are excellent) and *insufficient as the whole product* (no prices, no family, thin venue diversity, no French, shaky taxonomy). This confirms the Phase 0 data strategy and makes curation + a second source structural requirements, not nice-to-haves.

---

## C. ALTERNATIVE EVENT & AFFILIATE PROVIDER COMPARISON

Full research with sources: `research/alternative-providers.md`. Summary (nothing below is "confirmed access" — no applications have been filed):

| Provider | Montreal fit | API / feed | Affiliate | Commission (officially published only) | Access |
|---|---|---|---|---|---|
| **Viator** | Tours, attractions, food tours — live Montreal catalogue | Basic API self-serve with affiliate account; Full/Booking tiers gated | Yes, in-house | **8% on completed bookings — officially published**, 30-day cookie | Publicly documented; higher API tiers require approval + certification |
| **GetYourGuide** | Tours/attractions, overlaps Viator | Partner API gated at ≥100k monthly visits (Basic) — unreachable at launch; links/widgets only | Yes | **8% base — officially published**, 30-day attribution | Links/widgets publicly documented; API requires approval + traffic |
| **Fever** | Strongest "experiences" fit — AURA, Candlelight, immersive, live CAD Montreal catalogue | Transactional API + feeds for approved/selected partners only | Yes, via Impact | **Not publicly verified** — varies by partnership | Affiliate publicly documented; API partnership-only |
| **Ticketmaster Affiliate (Impact)** | Primary tickets for everything in Section A | Discovery API/Feed (affiliate ID injected) | Yes, via Impact | **Not publicly verified** — Ticketmaster's own FAQ: rates "discussed during onboarding"; no commission in first 24h after on-sale; cookies 30d (TM) / 60d (TicketsNow) per official FAQ | **Requires approval** — Ticketmaster asks applicants to contact them *before* signing up on Impact |
| **SeatGeek** | Resale tickets, concerts/sports/theatre | **Free public REST API** with `aid`/`rid` affiliate tracking parameters | Yes, built into platform | No % published; official page cites "average $11 per sale" | Publicly documented, self-serve developer key |
| **PredictHQ** | Event *intelligence* only — no prices, no booking links | Events API (paid, sales-led) | **None** | N/A — pricing not published | Requires approval; **defer** — cost with no revenue attached |
| **Direct local partnerships** | The local long tail: Place des Arts, independents, comedy, French-language | **No public API or listing feed found** for Tourisme Montréal or the venues (stated as "none found", not proof of absence) | Negotiated | None published — negotiated per partner | Partnership-only; evenko/Bell Centre/MTELUS inventory already flows via Ticketmaster |

**Bottom line:** Viator is the best *first* affiliate application (documented, 8%, real Montreal inventory, self-serve Basic API). Fever is the best *product* fit for experiences but rate-opaque and approval-gated for feeds. Ticketmaster Affiliate is strategically necessary and entirely approval-dependent. SeatGeek is the easiest second ticket source and the only ticket API here that carries prices.

---

## D. PROPOSED EVENT INGESTION ARCHITECTURE

```
SOURCES (server-side only — keys never leave the server)
  Ticketmaster Discovery ──┐
  SeatGeek API (Phase 2) ──┤   scheduled sync, ≤1 req/sec, daily budget,
  Viator Basic API ────────┤   full payload kept in events.raw_payload
  Curated / organizer ─────┘   (human route — Task 3, separate queue)
            │
            ▼
NORMALIZE → map provider taxonomy through category_mappings
            (unmapped combinations queue for human review — Phase 1A
             showed 36/114 events would land wrong without this)
DEDUP     → 1) UNIQUE (source, source_event_id)
            2) candidate match: canonical venue + starts_at + title
               trigram > 0.8 → event_duplicates queue, HUMAN confirms
               (time is in the key — 16:00/20:00 shows are distinct)
ENRICH    → geocode venue once (cached), canonical-venue matching
PUBLISH   → status published; last_synced_at stamped; events whose
            source record disappears are expired, never silently kept
SERVE     → the app reads ONLY our Postgres. Provider APIs are never
            called from the browser or per page-view.
```

Sync cadence proposal: Ticketmaster Montreal every 6 hours (≈8–12 requests/day at current volume — trivially inside quota), Viator weekly for tours/attractions, curated events are event-driven (human). Every run is logged in `ingestion_runs` with request counts and errors.

---

## E. DATABASE SCHEMA

Full executable proposal: **`schema/schema.sql`** (Revision 2: 18 tables, RLS enabled with explicit policies, composite room-integrity keys, validation checks, updated_at triggers). Highlights against the directive's requirements:

- **All required entities present:** users (`profiles`), events, venues, categories, **event sources** (`event_sources`), group sessions, invitations, votes, saved events, affiliate clicks, user preferences, **administrative verification** (`event_verifications`).
- **Provenance is structural:** `events.source_id + source_event_id` (unique together), `source_url` NOT NULL, `raw_payload` retained, `content_hash` for change detection.
- **Price/availability nullable by design:** `price_min/price_max/is_free/availability_status` are all nullable, and `availability_status` defaults to `'unknown'` — the schema makes inventing a price a deliberate act, not an accident.
- **Dedupe & updates:** exact-key uniqueness + trigram candidate queue + human resolution (`event_duplicates`), venue canonicalization (`venues.canonical_venue_id`, `venue_external_ids`), taxonomy mapping table with reviewer fields.
- **Group privacy:** rooms have no public-read policy; access is via scoped server functions checking room code + participant token (detailed in `security/quality-and-security.md`).

---

## F. APPLICATION SITEMAP & WIREFRAMES

**Sitemap** (locale-prefixed `/en`, `/fr` throughout):
```
/[locale]  Home/Discover · /discover (search+filters) · /events/[slug]
/categories/[slug] · /saved · /rooms/[code] (+/join) · /auth/sign-in
/account · /how-it-works · /affiliate-disclosure · /privacy · /terms
/admin (role-gated: review queue, curated events, sponsored, moderation)
/go/[eventSlug] (redirect + click logging, not a page)
```

**Wireframes:** `wireframes/wireframes.html` — open it in any browser. Nine mobile screens: (1) Homepage/Discover, (2) Search & filters, (3) Category page, (4) Event details, (5) Group planning room, (6) Voting interface, (7) Final group decision, (8) Profile & saved, (9) Admin event management. Visual direction: premium dark entertainment theme, warm coral/amber accent, bottom-tab navigation. An **EN/FR toggle** at the top re-labels the interface to demonstrate language parity. Sample content uses **real events from Section A**, and — because the source returned no prices — the wireframes show no prices, demonstrating the honesty rule in the design itself. Design constraints honoured: mobile-first, guest discovery/voting without registration, no 3D, no native apps.

---

## G. TECHNICAL & OPERATIONAL RISKS (updated with Phase 1A evidence)

| Risk | Change after Phase 1A |
|---|---|
| **No prices from the primary source** | **Confirmed, not hypothetical** — 0/114 in search *and* 0/3 in details. Budget filtering and any "from $X" UI are impossible on Ticketmaster data. Needs a Product Director decision (Section J) |
| Thin real coverage (70 distinct titles, 15 venues, tours/hockey skew) | Confirmed by measurement. Curation is a launch requirement, and marketing must not claim breadth we don't have |
| Family category empty on primary source | Confirmed (0/30 days). Fill from Viator/curation or drop the category at launch |
| Affiliate dependence on approvals | Unchanged — Ticketmaster/Impact and Fever feeds are approval-gated with unpublished rates. Only Viator (8%) and GetYourGuide links (8%) are documented self-serve revenue routes |
| French content gap | Confirmed — feed is en-us only. FR event content = curation/translation workload, budgeted in `research/curated-events-workflow.md` operations |
| Taxonomy errors mis-categorizing flagship events (Nutcracker = "Miscellaneous") | Confirmed. Mitigated by reviewed `category_mappings`; adds a small ongoing editorial task per sync |
| Curation workload | ~2–5 editor-hours/week at launch scale (Task 3 estimate) — an operational cost the founder should accept explicitly |
| Quota/terms | Low — measured volume is ~12 requests per full sync vs. 5,000/day quota. Terms summary reviewed; formal legal read still advised pre-launch |
| Privacy (Law 25) / French parity (Bill 96) | Unchanged from Phase 0; designed-for in Task 6 (guest data = display name + random token only; cookieless analytics preferred) |

---

## H. REVISED INFRASTRUCTURE COST ESTIMATES

**All prices in this section are USD**, pre-tax, at the vendors' published US list prices (checked 2026-12). Vercel and Supabase bill in USD; the founder's actual CAD cost will vary with the exchange rate (budget ≈ USD × 1.36–1.40) and **applicable taxes (GST/QST/HST) are extra** where the vendor charges them. Recurring, one-time, and optional items are labelled as such. (Correction 2026-12-26: the original version of this section did not state the currency or tax/FX treatment.)

| Item | Type | Development (now) | Public launch |
|---|---|---|---|
| Vercel Pro | Recurring | $0 (Hobby, dev only — non-commercial) | **US$20/mo** |
| Supabase Pro | Recurring | $0 (Free) | **US$25/mo** |
| Domain (.ca or .com) | Recurring (annual) | — | ~**US$15–25/year** (availability not yet checked) |
| Analytics — Plausible (if chosen) | Recurring, **optional** | $0 | ~US$9/mo (alternative GA4: $0, with consent burden) |
| Email — Resend (when needed) | Recurring, **optional**, usage-based | $0 free tier | US$0–20/mo by volume |
| Ticketmaster Discovery API | — | $0 | $0 |
| SeatGeek API | — | $0 | $0 |
| Viator / GetYourGuide / Fever affiliate | — | $0 | $0 (revenue share, no fees) |
| PredictHQ | **Deferred — not budgeted** | — | Paid, pricing unpublished, no revenue attached |
| Google Maps Platform | **Optional**, pay-per-call | $0 | Only if adopted; not required for MVP (venue coordinates came from Ticketmaster at 100% coverage in testing) |
| **Total** | | **US$0/mo** | **≈ US$54–74/mo recurring + domain (annual)**, pre-tax, before FX |

No paid service has been committed to. Nothing in Phase 0, Phase 1A, or these corrections cost anything.

---|---|---|
| Vercel | $0 (Hobby, dev only) | $20/mo (Pro — Hobby is non-commercial) |
| Supabase | $0 (Free) | $25/mo (Pro — free projects pause when idle and have no PITR backups) |
| Domain (.ca or .com) | — | ~$15–25/**year** (availability not yet checked) |
| Analytics (Plausible, if chosen) | $0 | ~$9/mo (GA4 alternative: $0, with consent burden) |
| Email (Resend, when needed) | $0 free tier | $0–20/mo by volume |
| Ticketmaster Discovery API | $0 | $0 |
| SeatGeek API | $0 | $0 |
| Viator / GetYourGuide / Fever affiliate | $0 | $0 (revenue share, no fees) |
| PredictHQ | **Deferred** | Not budgeted — paid, unpublished pricing, no revenue attached |
| Google Maps Platform (optional) | $0 | Pay-per-call if adopted; not required for MVP (venue coordinates already come from Ticketmaster at 100% coverage) |
| **Total** | **$0/mo** | **≈ $54–74/mo + domain** (vs. $45 estimate in Phase 0 — the delta is analytics/email, now itemized) |

No paid service has been committed to. Nothing in Phase 1A cost anything.

---

## I. DEPENDENCIES REQUIRING FOUNDER ACTION

1. **Accounts for Phase 1B** (free, founder-owned): GitHub repo, Supabase project, Vercel account — plus a **Ticketmaster developer account/API key in the founder's name** (Phase 1A tests ran on Muse's managed connector; the product must run on our own key, and quota/terms attach to it).
2. **Affiliate applications — founder submits, Muse prepares:** recommended order: (1) Viator affiliate (documented, 8%, self-serve), (2) Ticketmaster Affiliate via Impact (requires contacting Ticketmaster first), (3) GetYourGuide affiliate (links/widgets), (4) Fever via Impact. Muse can draft every application; submission and any terms acceptance are the founder's.
3. **Domain decision/purchase** (founder): check and buy the OutTonight domain (.ca and/or .com).
4. **Product decision (with Product Director):** the budget-filter problem in Section B — options are (a) scope budget filters to priced sources only and label them as such, (b) drop budget filtering from MVP discovery, or (c) add SeatGeek early to obtain real prices for ticketed events. Muse recommends (a) + (c) in Phase 2.
5. **Analytics choice** (carried from Phase 0): Plausible (recommended) vs GA4 vs PostHog.
6. **Legal review budget (pre-launch, not Phase 1B):** Law 25 privacy policy + Bill 96 posture + provider terms — Muse drafts, a Quebec lawyer confirms.

---

## J. RECOMMENDATION FOR PHASE 1B

> **⚠️ SUPERSEDED (2026-12-26) — stale reference corrected before Phase 1B implementation.** The recommendation below was written before the Ticketmaster terms review and the Product Director's QA alignment. It is preserved as the historical Phase 1A record, but it is **no longer the plan**: Phase 1B as authorized by the founder is **fixture-based only** (synthetic demonstration data; no live Ticketmaster calls, key, ingestion, or content), and live provider integration is a separate future milestone gated on written permission + separate founder authorization. The current plan is `roadmap/PHASE-1B-ROADMAP.md`; the current tests are `tests/PHASE-1B-TEST-PLAN.md`. The closing sentence below is also historical: the QA review has since passed and the founder has since authorized the fixture-based Phase 1B.

**Proceed to Phase 1B — "Foundation + one real data pipeline" — scoped as follows:**

1. Project foundation: Next.js + TypeScript, EN/FR routing, Supabase schema from `schema.sql` deployed to the founder's Supabase project, auth (magic link + Google), all on free tiers.
2. **One** ingestion pipeline only: Ticketmaster (founder's own key) → normalize → category-mapping review queue → published events, proving the Section D architecture end-to-end with the same Montreal queries used in this report.
3. Public discovery UI (Home, Search, Category, Event detail) reading only our database, with the no-price honesty pattern from the wireframes.
4. Group rooms + voting (the differentiator) — unchanged from the Phase 0 roadmap.
5. **Explicitly not in Phase 1B:** affiliate redirect/monetization (until at least one affiliation is approved — plain partner links meanwhile), Viator/SeatGeek ingestion (Phase 2, unless the Product Director rules (c) on the price decision above), PWA polish, sponsored placements.

**Acceptance gate for Phase 1B:** the Section-A queries re-run against *our own* pipeline reproduce ≥95% of the events found here, with zero displayed prices, zero events without a source, and the J1–J7 acceptance tests (`tests/ACCEPTANCE-TESTS-J1-J7.md`) passing.

**Phase 1A is complete. No further development will begin until ChatGPT's quality review and founder approval of Phase 1B.**

---
*End of Phase 1A report.*
