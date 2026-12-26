# OUTTONIGHT — PHASE 0 REPORT
## Product Discovery and Technical Planning

**Prepared by:** Muse (Development & Implementation Agent)
**Directed by:** ChatGPT (Product Director / Project Manager / QA Manager)
**Founder:** Founder — final decision-making authority
**Date:** 2026-12-26
**Status:** Phase 0 only. No application development has been started. Awaiting approval before Phase 1.

**Product:** OutTonight — "Discover experiences. Decide together. Make memories."
Social entertainment discovery for Montreal, Canada. English + French. Mobile-first responsive web app (PWA-ready, no native apps in MVP).

---

# 1. EXECUTIVE SUMMARY

OutTonight is buildable with the environment and stack available today, at near-zero cost during development and roughly **US$45/month at commercial launch** (Vercel Pro $20 + Supabase Pro $25, before domain and email costs).

The product's differentiator — group planning rooms with voting — is technically straightforward and is *not* the hard part of this project. **The hard part is event data supply.** No single free, authorized API provides complete, reliable Montreal entertainment listings with prices and availability:

- Ticketmaster Discovery API is real, free, and immediately usable for concerts/sports/theatre, but it does not provide seat availability and often does not provide prices, and its affiliate commission requires a separate approval through Impact.
- Eventbrite's API is real but is primarily for an organizer's own events; it is not a general Montreal-wide discovery feed.
- Activities/experiences (tours, attractions, classes, nightlife) — a large part of "going out" — are not covered by either.

**Recommendation:** Launch data strategy = **Ticketmaster Discovery (automated) + founder-approved manual curation (admin-entered events from venues/organizers) + affiliate deep links (Viator/GetYourGuide for experiences, Ticketmaster/SeatGeek for tickets)**. This respects the brief's rules: no fabricated events, no prohibited scraping, no invented prices or availability.

The recommended stack confirms the brief's suggestion — **Next.js + TypeScript on Vercel, Supabase (Postgres + Auth + Storage) behind it** — because it keeps one codebase, gives SEO (critical for organic acquisition), reuses the same backend for future native apps, and stays on free tiers until launch.

Everything else in the MVP (discovery, filters, detail pages, group rooms, invitations, voting, saved activities, affiliate click tracking, EN/FR) is standard, low-risk engineering, broken into 6 milestones in Section 5.

---

# 2. A — DEVELOPMENT ENVIRONMENT (inspected 2026-12-26)

## Available and verified in Muse's development environment

| Item | Verified state |
|---|---|
| Operating system | Linux (Ubuntu-based VM), x86_64 |
| Node.js | v24.22.1 |
| npm / npx | 10.9.4 |
| Bun | 1.4.4 (available as alternative runtime/package manager) |
| Python | 3.12.3 (utility scripting, data jobs) |
| Git | 2.43.0 |
| Vercel CLI | Present (`/opt/hatch/bin/vercel`) |
| Cloudflare tooling | Wrangler cache present; used previously for the founder's grosstonetpay.com (Cloudflare Pages) |
| Internet access | Verified live: npm registry and GitHub API reachable |
| Disk / compute | ~192 GB free disk; modest shared CPU/RAM — fine for development and builds, not for hosting production traffic |
| Browser automation | Available — useful for QA, checking live partner pages, and verifying listings |
| Research connectors in this environment | Ticketmaster and Places Search connectors exist for *Muse's own research/QA* (e.g., sanity-checking Montreal listings). They are **not** product backends and must not be built into the app. |

## Existing project files

- **No OutTonight project files exist.** Searched the workspace 2026-12-26: no folder, code, design, or prior research for OutTonight. Phase 1 starts from a clean slate.
- Relevant precedents in the founder's portfolio (experience, not reusable code for this stack): grosstonetpay.com (static site, Cloudflare Pages) and the United Volleyball website (static HTML).

## Constraints

- **No Docker, no local PostgreSQL server** in this environment. Not a blocker: local development will use Supabase's hosted dev project (or Supabase CLI cloud-linked project) instead of a local stack.
- **No pnpm / yarn / Deno** installed. npm (or Bun) will be the package manager unless the Product Director directs otherwise.
- **Accounts are the founder's.** Per standing founder rules, Muse does not create accounts, accept terms, or enter payment details in the founder's name. The founder must create and own: GitHub (repo), Vercel, Supabase, domain registrar, analytics, and any affiliate/API accounts. Muse then works with access/keys supplied through secure storage — **keys are never pasted in chat, never committed to the repo, and never placed in frontend code.**
- **This VM is a development environment, not production hosting.** Production must live on Vercel + Supabase (or approved equivalent).
- **No API keys currently exist** for any OutTonight integration (no Ticketmaster, Supabase, maps, or analytics accounts yet). Every integration in Section 4E is therefore either "publicly verified to exist" or "requires founder account/approval" — none is live today.

---

# 3. B + C — RECOMMENDED TECHNICAL ARCHITECTURE & APPLICATION STRUCTURE

## 3.1 Architecture recommendation (confirms the brief's suggested stack)

| Layer | Recommendation | Why |
|---|---|---|
| Frontend | **Next.js (App Router) + React + TypeScript**, Tailwind CSS | One codebase for web + future PWA; server rendering gives SEO for event pages (the organic-acquisition engine); TypeScript catches data-shape errors from external APIs early |
| Internationalization | **next-intl**, route-based locales `/en/...` and `/fr/...` | French is not a translation afterthought in Quebec — it is a legal and market requirement (see Risks). Route-based locales also give separate EN/FR URLs for SEO |
| PWA | Manifest + icons + install prompt in a late MVP milestone; **no offline-heavy features** | Cheap to add on Next.js; full offline/service-worker complexity is not justified for MVP |
| Backend | **Next.js Route Handlers / Server Actions + Supabase** — no separate backend server in MVP | Keeps costs and complexity at zero extra services; all business logic in server-side TypeScript functions that a future native app can call through the same REST endpoints |
| Database | **Supabase Postgres** | Relational data (users, events, groups, votes) is genuinely relational; Postgres full-text + trigram search covers MVP search without a separate search service |
| Auth | **Supabase Auth** — email magic link + Google OAuth, anonymous guest identity for group voting | Guests must be able to vote from a shared link without creating an account (core viral loop); accounts are for saving preferences/favourites. Guest sessions upgrade to accounts without losing votes |
| Storage | Supabase Storage | Event images cached from providers (where their terms allow caching), user avatars. No user photo features in MVP beyond avatars |
| Event ingestion | Scheduled server-side job (Vercel Cron → ingestion function) pulling authorized APIs, normalizing into our `events` tables, de-duplicating | Provider APIs are never called directly from the browser: protects API keys, respects rate limits, lets us cache (Ticketmaster's free tier is only 5,000 calls/day — see 4E) |
| Affiliate tracking | **Own redirect endpoint** `/go/[eventSlug]` that logs the click, then 302-redirects to the partner's affiliate URL | We keep our own click record (partner cookies/networks alone are not reliable attribution), the disclosure sits on the detail page and beside the button, and partner URLs can be changed without a redeploy |
| Analytics | **Plausible (or GA4 if the Product Director prefers) + our own `affiliate_clicks` and product events in Postgres** | Quebec Law 25 consent requirements favour a lightweight, cookieless option (Plausible); product-level questions (room created → votes → click-out) are answered from our own database, not a third-party tool. Final choice is a decision item (Section 7) |
| Hosting / deployment | **Vercel** (GitHub → preview deploys per pull request → production), Supabase hosted | Preview URLs per change make QA by the Product Director/founder practical; free tiers cover all development |
| Email | Transactional provider (e.g., Resend) via Supabase Auth / server functions | Invitations and magic links need deliverability; added only when accounts are created — not needed for Milestone 1 |
| Error monitoring | Sentry free tier (optional, Milestone 4+) | Standard; can be deferred without architectural cost |

**Alternatives considered and not recommended for MVP:**
- *Plain React SPA (no Next.js):* cheaper to host, but loses server-rendered SEO for event pages — conflicts with the "strong organic acquisition" objective.
- *Separate backend (NestJS/Rails/etc.) + separate frontend:* more "future-proof" on paper, but doubles build and hosting cost for an MVP whose API surface is small. The Next.js + Supabase design keeps business logic in portable server functions and SQL, so a future native app reuses the same Supabase database, Auth, and REST endpoints.
- *Cloudflare Pages/Workers instead of Vercel:* viable (founder already uses Cloudflare for grosstonetpay.com) and slightly cheaper at scale, but Next.js support and preview-deploy QA flow are smoothest on Vercel. Switching later is possible; the database (Supabase) is host-independent.

## 3.2 Event data architecture

```
Authorized providers (Ticketmaster Discovery, later SeatGeek / partners)
        │  server-side only, API keys in server env
        ▼
Ingestion job (scheduled, e.g. every 6h for Montreal)
  - fetch → normalize → de-duplicate (provider + provider_event_id unique)
  - store provider price *range only if the provider returned one*
  - store last_synced_at; expire events after end time
        ▼
Our Postgres: events / venues / categories (single source the UI reads)
        ▲
Manual curation (admin role): venues/organizers/founder-entered events
  - flagged source = 'curated', entered_by, source_url required
```

Rules enforced by design, per the brief: the UI can only display a price, time, or availability state that exists in our database from a provider response or a human-entered source URL. There is no code path that invents a price or an availability label. Where a provider gives no price, the page shows "See prices on [partner]" instead of a number.

## 3.3 Sitemap

```
/[locale]/
├── /                              Home — discovery feed, categories, tonight/this weekend
├── /discover                      Search + filters (category, date, budget, neighbourhood/distance)
├── /events/[slug]                 Event / experience detail + affiliate booking link + disclosure
├── /categories/[slug]             Category landing pages (SEO)
├── /saved                         Saved activities (account)
├── /rooms/[code]                  Group planning room (private, link-access)
├── /rooms/[code]/join             Invitation landing for shared links
├── /auth/sign-in                  Sign in / magic link / Google
├── /account                       Profile, preferences (language, categories, budget defaults)
├── /how-it-works                  Explainer (SEO + trust)
├── /affiliate-disclosure          Affiliate disclosure page
├── /privacy  /terms               Privacy policy (Law 25) / Terms — EN + FR
└── /admin                         (Role-gated) curated events, sponsored placements, moderation
/go/[eventSlug]                    (Not a page) affiliate redirect + click logging
```

## 3.4 Navigation

- **Mobile (primary):** bottom bar — Discover, Search, Saved, Rooms, Account.
- **Desktop:** top bar with the same five, plus language switcher EN/FR always visible.
- Group rooms are reached by shared link / Rooms list, never by public browsing.

## 3.5 Core user journeys

1. **Solo discovery:** Home → filter by tonight + budget + category → detail page → Save, or click "Book on [partner]" (disclosure shown) → `/go` logs click → partner site.
2. **Group decision (the differentiator):** User picks 2–5 candidate activities → "Plan with friends" creates a room → shareable link sent (text/WhatsApp/etc.) → friends open link as guests (no account) → each votes 👍 / 👎 / ⭐ on each option, optionally suggests another activity → room shows live ranking → organizer picks the winner → everyone sees the booking link for the winner.
3. **Returning user:** Sign in → preferences (favourite categories, default budget, language) personalize the home feed → saved activities surface first.

## 3.6 Group voting workflow (detail)

- Room states: `draft → open (voting) → decided → archived`. Only the organizer can close voting / pick the final winner; the app proposes the top-ranked option but never auto-decides.
- Access: room = random unguessable code + link token. Anyone with the link can view candidates and vote as a guest (display name only). Only signed-in organizers create rooms in MVP (spam control).
- Voting: one vote row per (room_option, guest/user) — changeable while voting is open. Ranking = ⭐ count, then 👍 count, then fewest 👎. Ties shown honestly as ties for the organizer to break.
- Privacy: rooms are never publicly listed or indexed (`noindex`, not in sitemap); votes are visible inside the room only.

---

# 4. D + E — DATABASE PROPOSAL & INTEGRATIONS

## 4.1 Database proposal (Supabase Postgres, Row Level Security on every table)

| Table | Key fields | Notes |
|---|---|---|
| `profiles` | id (→ auth.users), display_name, locale (en/fr), avatar_url, is_admin, created_at | One row per account; preferences in `user_preferences` |
| `user_preferences` | user_id, category_ids[], default_budget_max, default_radius_km, home_area | Drives personalized recommendations (rule-based in MVP, no ML) |
| `categories` | id, slug, name_en, name_fr, icon, sort_order | Seeded list: Concerts, Comedy, Theatre, Sports, Nightlife, Food & Drink, Attractions, Festivals, Classes, Free events |
| `venues` | id, name, address, neighbourhood, city, lat, lng, google_place_id (nullable) | De-duplicated by name+address |
| `events` | id, slug, title, description_en/fr (nullable), category_id, venue_id, starts_at, ends_at, price_min, price_max, currency, is_free, image_url, source (`ticketmaster`/`seatgeek`/`curated`/…), source_event_id, source_url, booking_url, is_sponsored, sponsored_rank, status, last_synced_at | **Unique (source, source_event_id).** Price fields nullable — null means "we do not display a price," never an estimate |
| `saved_activities` | user_id, event_id, created_at | Unique (user_id, event_id) |
| `group_sessions` (rooms) | id, code (unique, unguessable), organizer_id, title, status, winner_option_id, expires_at, created_at | RLS: readable only via link-token function or membership |
| `room_options` | id, session_id, event_id (nullable), custom_title/url (for suggested non-catalogue ideas), added_by, position | An option is usually a catalogue event, but guests may suggest an off-catalogue idea (title + link) |
| `room_participants` | id, session_id, user_id (nullable), guest_token, display_name, is_organizer | Guests identified by a per-room token stored in their browser |
| `invitations` | id, session_id, invited_by, channel (link/email), token, accepted_at | MVP invitations are link-based; email invitations reuse the same token when email is added |
| `votes` | id, room_option_id, participant_id, vote (`up`/`down`/`star`), created_at, updated_at | Unique (room_option_id, participant_id) — one changeable vote per person per option |
| `affiliate_clicks` | id, event_id, user_id (nullable), session_id (nullable), partner, destination_url, utm fields, referrer page, created_at | Written by `/go` before redirect; this is our revenue-attribution source of truth |
| `analytics_events` (optional) | id, user_id/guest id, event_name, properties (jsonb), created_at | Only if we self-log product events beyond Plausible/GA4 |

Indexes: events by (starts_at), (category_id, starts_at), full-text on title; votes by room_option; clicks by (event_id, created_at). All timestamps stored in UTC, displayed in America/Toronto.

## 4.2 Integrations — verified vs. possible

### Verified to exist (public documentation checked 2026-12-26)

| Integration | What it gives us | Status / limits |
|---|---|---|
| **Ticketmaster Discovery API** | Events, venues, attractions for Montreal: concerts, sports, theatre, comedy, festivals | Free developer key, self-serve. **Limits: 2 requests/sec, 5,000 requests/day** on the public tier — hence server-side ingestion + caching, never live browser calls. **No seat-level availability; price ranges often missing.** Affiliate commission is a *separate* program run through **Impact**, requires approval, pays roughly 1% baseline (varies by market/category), and pays nothing on primary tickets in the first 24h after public on-sale. API use ≠ affiliate approval |
| **Eventbrite API v3** | An organizer's own events, ticket classes, venues | Free key, self-serve. **Not a city-wide discovery feed** — the old public event-search endpoint no longer exists. Useful later only for specific organizer partnerships. **No public affiliate program found** |
| **Supabase** | Postgres, Auth, Storage, RLS | Free tier: 500 MB DB, 50,000 monthly active users, 1 GB storage; **free projects pause after ~1 week of inactivity** (fine for dev, not for production). Pro from **$25/mo** |
| **Vercel** | Next.js hosting, preview deploys, cron jobs | Hobby free tier is for personal/non-commercial use — **a commercial launch needs Pro at $20/mo**. Combined launch baseline: **~$45/mo** |
| **next-intl / Next.js i18n** | EN/FR routing and message catalogues | Open source, no account or cost |

### Possible — require founder account, approval, or further investigation (NOT verified as available to us)

| Integration | Purpose | What's required |
|---|---|---|
| Ticketmaster Affiliate (via Impact) | Commission on ticket click-outs | Founder applies as publisher; approval not guaranteed; rates set at onboarding |
| SeatGeek API + affiliate | Second ticket source, often better price data | Developer/affiliate application; terms to be reviewed |
| Viator / GetYourGuide affiliate | Experiences, tours, attractions in Montreal — fills Ticketmaster's biggest gap | Affiliate account approval (both run public affiliate programs; commission and cookie terms to be confirmed at signup) |
| Google Maps Platform / Places | Geocoding venues, "near me", place photos | Founder Google Cloud account + billing enabled; per-call pricing; key restricted server-side |
| Mapbox (alternative) | Maps display | Account + token; free tier exists, terms to confirm |
| PredictHQ | Broad event intelligence feed (incl. local events) | Paid product — pricing/approval to be investigated only if the free sources prove too thin |
| Fever / DICE | Montreal nightlife & music events | No general public API known; would require a partnership conversation |
| Tourisme Montréal / local venues & organizers | Local, French-first Montreal listings | No public API verified; route is partnership + curated admin entry (already in the design) |
| Plausible / PostHog / GA4 | Product analytics | Founder account; choice is a decision item (Law 25 consent posture differs) |
| Resend (or similar) | Magic-link / invitation email deliverability beyond Supabase defaults | Founder account; needed from Milestone 3–4 |
| Sponsored placements | Revenue line #2 in the brief | **No integration needed** — implemented as `is_sponsored` flag + admin controls in our own database, always labelled "Sponsored" |

**Explicitly excluded:** scraping event sites whose terms prohibit it, unofficial APIs, and any source whose terms we have not read. If a source's terms are unclear, it stays out until clarified.

---

# 5. F — DEVELOPMENT ROADMAP (MVP milestones)

Each milestone is independently reviewable. Nothing ships publicly until the founder approves a launch.

| # | Milestone | Deliverables | Acceptance criteria |
|---|---|---|---|
| 0 | **Phase 0 — this report** | Environment inspection, architecture, DB proposal, roadmap, risks, decisions list | Founder + Product Director approve, and Section 7 decisions answered |
| 1 | **Foundation skeleton** | Next.js + TypeScript + Tailwind project in a Git repo; EN/FR routing with next-intl; Supabase project connected; DB schema (Section 4.1) migrated; Auth (magic link + Google); home page shell with sample *clearly-labelled placeholder* content in a dev-only environment | Site runs locally and on a Vercel preview URL; sign-in works; EN/FR switch works on every page; no real event data displayed anywhere yet |
| 2 | **Discovery with real data** *(⚠️ SUPERSEDED 2026-12-26: Phase 1B discovery is built on clearly labelled synthetic demonstration data only; live Ticketmaster ingestion is a separate gated milestone — see the Phase 1B roadmap in the review repository)* | Ticketmaster ingestion job for Montreal; categories/venues normalization; home feed, search + filters (category/date/budget/distance), event detail pages; curated-event admin entry | Every displayed event traces to a provider response or a curated source URL; no invented prices (missing price → "See prices on partner"); filters return correct results against the live ingested set; ingestion respects the 5,000/day quota |
| 3 | **Group rooms & voting** | Room creation from selected events, shareable link + guest identity, voting (up/down/star), live ranking, organizer decision, winner state | Two separate browsers (one guest, no account) can join via link, vote, see the same ranking update; rooms are unlisted/noindex; only organizer can close/decide |
| 4 | **Monetization & accounts** | `/go` affiliate redirect + click logging; affiliate disclosure on detail pages + disclosure page; saved activities; preference-based home ordering; sponsored flag + labelling in admin | Click on a booking button creates exactly one `affiliate_clicks` row and lands on the correct partner URL; disclosure visible without scrolling on mobile detail pages; sponsored items always labelled |
| 5 | **PWA, analytics, hardening** | PWA manifest/installability; analytics wired (chosen tool); privacy policy + terms (EN/FR); accessibility pass (WCAG 2.1 AA targets); performance pass (mobile Lighthouse ≥ 90 on home/detail) | Installable on Android/iOS browser; consent posture matches Law 25 decision; no secrets in client bundle (verified by build inspection); error monitoring live |
| 6 | **Launch readiness (founder-gated)** | Production accounts (Vercel Pro/Supabase Pro), custom domain, final QA checklist, soft-launch to Montreal test users | Founder explicitly approves launch; rollback = previous Vercel deployment; nothing in this milestone happens automatically |

Future features named in the brief (roulette, weekly challenges, notifications, native apps) are **not** in any milestone above, by design.

---

# 6. G — RISK ASSESSMENT

| Area | Risk | Severity | Mitigation |
|---|---|---|---|
| Business / data | **Event data is thin or incomplete for Montreal** — Ticketmaster skews to large venues; nightlife, small venues, free/local events are under-represented | **High** | Curated admin entry from day one (Milestone 2), experience affiliates (Viator/GetYourGuide), local partnerships later. Do not promise coverage we don't have |
| Business | **Affiliate approval is not guaranteed** (Ticketmaster/Impact and others can decline or set low rates; ticket commissions ~1% baseline are thin) | High | MVP works with plain (non-affiliate) partner links so the product is not blocked; revenue expectations stay conservative; sponsored placements and premium are the longer-term lines |
| Business | SEO competition for "things to do in Montreal" is strong (Tourisme Montréal, MTL Blog, Time Out, Google itself) | Medium | Differentiate on group decision, not listings volume; category/neighbourhood long-tail pages; EN+FR coverage many competitors do poorly |
| Legal (Quebec) | **Charter of the French Language (Bill 96):** a consumer product offered in Quebec must be available in French of equal quality | High if ignored | French is a first-class locale from Milestone 1, not a later translation task; all UI strings, legal pages, and curated content need FR versions |
| Legal / privacy | **Quebec Law 25:** consent, privacy policy, data-minimization, breach duties for user accounts, guest tokens, analytics, click tracking | Medium–High | Cookieless analytics preference, minimal guest data (display name only), privacy policy EN/FR in Milestone 5, RLS + link-token design limits exposure of room data |
| Legal | Provider terms: Ticketmaster content caching/branding rules, affiliate disclosure requirements (Competition Bureau / FTC-style disclosure) | Medium | Read and follow each provider's terms before ingestion ships; visible disclosures built into Milestone 4, not added after |
| Privacy / product | **Group link leakage:** anyone with a room link can see candidates and votes | Medium | Unguessable codes, noindex, expiry, organizer can archive; users warned in-product that the link is the key. No sensitive data ever lives in a room |
| Technical | Free-tier limits: Ticketmaster 5,000 calls/day; Supabase free pauses when idle; Vercel Hobby is non-commercial | Medium | Ingestion + caching design; paid tiers ($45/mo) budgeted before any public launch; no launch on free tiers |
| Technical | Stale events (cancelled/postponed shows remaining listed) | Medium | `last_synced_at` + automatic expiry; detail pages show source and a "confirm details on partner" line |
| Operational | **Founder-only accounts & approvals are the critical path** — Muse cannot create Supabase/Vercel/affiliate accounts or accept their terms | Medium | Section 7 lists exactly which accounts are needed and when; development (Milestone 1) needs only GitHub + Supabase + Vercel |
| Operational | Single-developer-agent workflow: direction (ChatGPT) and execution (Muse) are separate, with the founder relaying | Low–Medium | Milestone-by-milestone reports in this format; every milestone ends with a reviewable preview URL or artifact, not a verbal claim |
| Cost | Costs creep (maps API per-call pricing, PredictHQ, email volume) | Low at MVP scale | Maps/PredictHQ are optional and gated behind explicit approval; monthly baseline is fixed at ~$45 + domain |

---

# 7. H — DECISIONS REQUIRED & NEXT STEP

Only decisions that genuinely block or steer the next phase:

1. **Approve the stack** — Next.js + TypeScript + Supabase + Vercel, as recommended in Section 3.1 (or direct an alternative).
2. **Approve the launch data strategy** *(⚠️ SUPERSEDED 2026-12-26: the founder authorized a fixture-based Phase 1B on 2026-12-26; any live-data strategy requires Ticketmaster's written clarification/permission plus a separate founder authorization)* — Ticketmaster Discovery (automated) + curated admin events + plain partner links first, affiliate links as approvals land. (Alternative: delay Milestone 2 until affiliate/partnership approvals exist — not recommended.)
3. **Accounts (founder action, needed for Milestone 1):** create/own GitHub repo, Supabase project, and Vercel account, and provide Muse access. No payment required at this stage (free tiers).
4. **Domain:** is a domain already owned for OutTonight? If not, founder purchases it (suggested: check `outtonight.ca` and `outtonight.com` — availability **not yet checked**). Needed only by Milestone 6, but the name affects accounts, so early is better.
5. **Analytics choice:** Plausible (cookieless, Law 25-friendly, small monthly fee) vs. GA4 (free, cookie/consent burden) vs. PostHog. Recommendation: Plausible.
6. **Budget acknowledgement:** ~US$45/month (Vercel Pro + Supabase Pro) plus domain, from public launch — $0 during development. Founder to confirm this is acceptable before Milestone 6, not now.
7. **Brand assets:** logo/colours — do they exist, will ChatGPT/founder supply them, or should a simple placeholder wordmark be used through the MVP? (Placeholder recommended; branding must not block Milestone 1.)

## Recommended next step

**Approve Phase 0 and Decisions 1–3, then Milestone 1 (Foundation skeleton)** — project setup, EN/FR routing, Supabase schema, and auth, delivered as a running preview URL with no real event data. That milestone proves the entire stack end-to-end at $0 cost, and every later milestone builds on it.

**No further development will begin until Phase 0 is approved.**

---
*End of Phase 0 report. Prepared for copy-paste relay to the Product Director (ChatGPT) and founder approval.*
