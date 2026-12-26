# OutTonight — Phase 1A, Task 2: Alternative Event Sources

**Prepared by:** Muse (Development & Implementation Agent)
**Directed by:** ChatGPT (Product Director / PM / QA) — Founder has final authority
**Date:** 2026-12-26
**Scope:** Research only. No applications were submitted, no accounts created, no one was contacted.

## How to read the labels

- **Confirmed access** — we actually hold access today. *(Nothing in this document is Confirmed access — no applications have been filed.)*
- **Publicly documented (no access yet)** — the program/API is publicly documented by the provider; joining is self-serve or a standard signup, but we have not joined.
- **Requires approval** — the provider manually reviews/approves partners before access or before higher tiers.
- **Partnership-only** — no self-serve route; access comes only from a negotiated business relationship.

## Commission rule used throughout

A commission figure is stated only where it was found on the provider's own official pages (or an official partner help centre). Where only third-party affiliate directories report a figure, it is flagged **third-party, not officially verified**. Where no figure is published, this document says **"not publicly verified"** — no rate has been invented or estimated.

---

## Comparison table

| # | Provider | Best fit for OutTonight | API / feed | Affiliate program | Commission (officially published?) | Montreal coverage | Access label |
|---|---|---|---|---|---|---|---|
| 1 | **Fever** | Immersive experiences, Candlelight concerts, exhibitions, nightlife, food & drink — the "experiences" layer Ticketmaster misses | Transactional API (catalog, availability, pricing, booking, webhooks) for approved distribution partners; feeds/custom integrations for "selected partners" only | Yes — runs on **Impact**; also listed on networks such as Takeads | **Not publicly verified** — Fever's official page says rates "vary depending on the partnership setup" and can scale with volume; no % published | **Strong and visible** — Fever operates a Montreal city catalogue (AURA at Notre-Dame Basilica, Candlelight series, immersive exhibitions, Prison Island Montréal, etc.); 500+ cities / 55+ countries claimed | Affiliate: **Publicly documented (no access yet)**. API/feeds: **Requires approval / Partnership-only** |
| 2 | **Ticketmaster Affiliate via Impact** | Concerts, sports, theatre, comedy, festivals — primary + resale tickets | Discovery API / Discovery Feed (covered in Task 1); affiliate tracking injected via Impact Publisher ID | Yes — Global Affiliate Program, managed on **Impact** | **Not publicly verified on official sources** — Ticketmaster's official FAQ says "specific rates and terms can be discussed during the onboarding process." Third-party Impact listings report figures (see §2) that conflict with each other — do not rely on them | **Strong** — Ticketmaster is the dominant primary ticketer for Montreal arenas/venues (Bell Centre/evenko inventory, MTELUS, etc.) | **Requires approval** (manual review; Ticketmaster asks applicants to contact them *before* signing up on Impact) |
| 3 | **Viator (Tripadvisor)** | Tours, day trips, attraction tickets, food tours, cruises — visitor and "tourist-in-your-own-city" inventory | **Affiliate API in 3 tiers:** Basic (default with affiliate account, no pre-approval), Full and Full + Booking (approval + certification). Also links, widgets, banners, Viator Selector, Viator Shop | Yes — in-house Viator Partner Program (also listed on Awin in some markets at different terms) | **8% on completed bookings — officially published** by Viator's Partner Resource Center and Partner Help. Awin route reported at a lower default rate (third-party) | **Good** — live Montreal catalogue (Old Montréal walking tours, Mile End food tour, RESO Underground City, Quebec City day trips, boat cruises, attraction tickets) | Affiliate + Basic API: **Publicly documented (no access yet)**. Full / Full + Booking API: **Requires approval** |
| 4 | **GetYourGuide** | Tours, attraction entry tickets, walking/food tours, day trips — overlaps Viator | **Partner API in 3 tiers** with high traffic gates (Basic/Teaser needs ≥100k monthly visits or 50k app downloads). Below that: affiliate links/widgets only | Yes — in-house Partner Program at partner.getyourguide.com | **8% base commission — officially published** in GetYourGuide's Partner Resource Center ("New partners receive an 8% base commission per booking") | **Good** — live Montreal catalogue (Old Montréal tours, guided bus tour, RESO, food tours, Quebec City/Montmorency day trips, attraction tickets) | Affiliate links/widgets: **Publicly documented (no access yet)**. Partner API: **Requires approval + traffic thresholds OutTonight cannot meet at launch** |
| 5 | **SeatGeek** | Concerts, sports, theatre — resale/marketplace tickets, strong in US/Canada | **Public REST API** (events, performers, venues, taxonomies) with a free developer Client ID; affiliate tracking via `aid`/`rid` parameters on ticket URLs | Yes — SeatGeek Partner Program, built into the API platform | **No % rate officially published.** SeatGeek's official platform page states partners earn "an average of $11 per sale generated" and describes the model as a revenue share (its own blog describes 50/50 revenue share — dated material, see §5) | **Moderate** — SeatGeek covers Canada (seatgeek.ca) and lists Montreal major-venue events, but its catalogue is resale-led and thinner for smaller Montreal venues than Ticketmaster primary inventory | API: **Publicly documented (no access yet)**. Partner Program: **Publicly documented (no access yet)** |
| 6 | **PredictHQ** | Event *intelligence* (demand signals), not consumer booking: broad local-event discovery incl. festivals, community, school holidays, weather | Events API / Features API / Forecasts, REST + Python/JS SDKs, OAuth 2.0 | **None** — it sells data; there is no affiliate/booking revenue | N/A (no affiliate program). **Pricing not published** — official pricing page shows no figures; plans are Trial / Starter / Premium per its Terms, priced by # of event categories + cities selected | **Global data model includes Canada/Montreal** (19 categories, 100M+ events claimed), but it provides **no ticket prices, no booking links, no affiliate URLs** — events would still need a booking source | **Requires approval / sales-led** (14-day free trial is self-serve; paid plans via sales quote) |
| 7 | **Direct Montreal venue / organizer partnerships** | The local layer no API covers well: independent venues, comedy, theatre, festivals, French-language events | **No API and no public listing feed found** (see §7) — data would arrive by agreement: shared spreadsheet/CSV/iCal, organizer submission, or manual curation | No formal program — terms are whatever is negotiated (affiliate link to the venue's official ticketing, sponsored placement, or simple free listing) | **Not applicable / negotiated** — no published rates exist | **Montreal-only, by definition the deepest local coverage** — MTELUS, Bell Centre (evenko), Place des Arts, Corona Theatre, comedy clubs, festivals, Tourisme Montréal member listings | **Partnership-only** |

**Bottom line for Phase 1A:** Only two sources combine (a) real Montreal inventory, (b) a documented path in, and (c) an officially published commission: **Viator (8%)** and **GetYourGuide (8%, links/widgets only at our scale)**. **Fever** has the most on-brand Montreal experience inventory and a documented affiliate route via Impact, but its rate is unpublished. **Ticketmaster Affiliate** is strategically essential (primary tickets) but is approval-gated with unpublished rates. **SeatGeek** is the easiest second ticket API. **PredictHQ** is a paid data expense with no revenue attached — defer. **Local partnerships** are a manual, relationship-driven channel — start with curation, not contracts.

---

## 1. Fever (feverup.com)

**Access label:** Affiliate program — *Publicly documented (no access yet)*. API / feeds — *Requires approval / Partnership-only*.

- **Event categories:** Immersive exhibitions & experiences, concerts & festivals (incl. its Candlelight series), attractions, museums, theatre & performing arts, live shows, nightlife & clubs, food & drinks, cinema, courses & workshops, tours & sightseeing, live sports, family/entertainment centres, theme/water parks, zoos & aquariums, spa & wellness, fairs & conventions. (Category list taken from Fever's official affiliate page.)
- **Geographic coverage:** Fever claims 500+ cities in 55+ countries and 200K+ experiences. **Montreal is an active, well-stocked city** on feverup.com — current Montreal listings include the AURA experience at Notre-Dame Basilica, Festilumi, Prison Island Montréal, Candlelight concerts, immersive exhibitions and food/drink events, priced in CAD.
- **API / feed availability:** Two distinct routes:
  1. **Affiliate route (links first):** tracking links, banners, approved images, deep links and reporting. "For selected partners, we may also support more advanced options such as feeds, or custom integrations" — i.e. feeds are discretionary, not self-serve.
  2. **Distributors / Transactional API:** a documented REST "Transactional API" (catalog, inventory/availability & pricing, booking, webhooks; backend-to-backend, Bearer JWT) exists for distributors/resellers/platforms. Access requires credentials issued by Fever's partner/integration team — there is no self-serve developer signup. Fever also runs a separate Distributors Program (B2B marketplace, wholesale/resale) for travel agencies, OTAs, hotels and platforms.
- **Affiliate program:** Yes. Signup is routed through **Impact** (the official affiliate page's "Sign up now" goes to app.impact.com). Fever is also listed on third-party networks (e.g. Takeads) for approved publishers.
- **Application requirements (official FAQ):** an active website, platform, app or digital channel to promote experiences; the program targets publishers, blogs, city guides, newsletters, review sites, loyalty/cashback platforms, affiliate networks and apps. Influencers are directed to a separate Ambassador Program; resellers to the Distributors Program.
- **Commission:** **Not publicly verified.** Fever's official affiliate page states only that partners "earn a commission on every eligible ticket sold," that "commission structures may vary depending on the partnership setup," and that rates "can scale based on sales volume for selected partners." No percentage is published. Any rate would be set inside Impact / the partner agreement at onboarding.
- **Attribution model & restrictions:** Booking is completed **on Fever** (Fever handles checkout, ticketing, payment and support); the affiliate earns on eligible sales generated through its tracking links, feeds or approved integrations. Only Fever-provided approved images/creatives should be used. Exact cookie window and promotional restrictions are in the Impact program terms — **not publicly visible before joining**.
- **Pricing / integration costs:** Officially **free to join** — "no setup fees, hidden costs, or maintenance fees." API/distributor integration cost is our own development time; commercial terms for the Transactional API are not published.
- **Approval requirements:** Impact publisher approval for the affiliate program; Fever's discretionary approval for feeds, custom integrations and Transactional API credentials.
- **Fit note:** Fever fills exactly the categories OutTonight's group-voting product needs (immersive, date-night, group experiences in Montreal) that Ticketmaster covers poorly. Rate opacity is the only unknown.
- **Sources:**
  - https://business.feverup.com/en/partner-programs/affiliate-program/ (official — categories, Impact signup, "free to join", commission wording, feeds "for selected partners")
  - https://business.feverup.com/en/partner-programs/experience-distribution-platform/ (official — distributor/API route)
  - https://feverup.stoplight.io/docs/transactional-api/4864f37aec80e-fever-transactional-api (official API docs — catalog/inventory/booking/webhooks, credentials via partner team)
  - https://support.feverup.com/hc/en-us/articles/54783027976212-How-do-I-join-the-Fever-affiliate-program (official support — free, links enough to start)
  - https://feverup.com/en/montreal/top-10 (official — live Montreal catalogue evidence)

## 2. Ticketmaster Affiliate Program via Impact

**Access label:** *Requires approval.*

- **Event categories:** Concerts/music, sports, theatre, comedy, festivals, family attractions — across Ticketmaster plus sibling platforms whose data flows through the same developer ecosystem (TicketWeb, Universe, Front Gate Tickets, etc.).
- **Geographic coverage:** Global program (North America, LATAM, EMEA and other markets). The Canada/US offer is the relevant one for Montreal; Ticketmaster is the primary ticketer for most large Montreal venues and promoters (e.g. evenko/Bell Centre inventory is sold via Ticketmaster).
- **API / feed availability:** The **Discovery API** and **Discovery Feed** (Task 1 covers the API in depth: public tier 2 req/sec, 5,000 req/day). Affiliate linkage: once approved, the partner enters its **Impact Publisher ID** in the Ticketmaster Developer Portal profile, and tracking is injected into event URLs returned by the API/feed. Deep links, widgets and banners are also offered. **API access does not by itself grant affiliate rights** — they are separate approvals that are designed to be linked.
- **Affiliate program:** Yes — the Ticketmaster Global Affiliate Program, with tracking, reporting and payouts managed by **Impact**. Compensation is on **sales delivered, not traffic** (CPS), in both primary and resale channels.
- **Application requirements:** Apply for the affiliate program (sign-up page on the Developer Portal) **and** hold an Impact publisher account. Ticketmaster's official FAQ explicitly says: *"Before signing up at Impact Radius, please reach out to us about whether you're appropriate for the program!"* (distributedcommerce@ticketmaster.com) — i.e. a manual suitability review. Impact marketplace rules additionally require a connected promotional channel (website, app, social profile, newsletter or podcast) and passing marketplace review.
- **Commission:** **Not publicly verified on official sources.** Ticketmaster's official developer FAQ states verbatim that *"specific rates and terms can be discussed during the onboarding process."* For the record only, third-party listings of the Impact Canada/US offer report a tiered structure (roughly 0.5%–1.5% of face value on primary tickets depending on customer type, ~5% on resale) — but other third-party sources report different figures (1% baseline; ranges up to ~4–5%), and cookie windows are variously reported as 7 days and 30 days. **These third-party figures conflict and must not be used for planning**; the binding terms only exist inside the approved Impact program.
- **Attribution model & restrictions (officially documented):**
  - **No commission on primary tickets during presales or during the first 24 hours following a public on-sale.**
  - Official FAQ: Ticketmaster cookie valid **30 days**; TicketsNow (resale) cookie **60 days**. (Note the conflict with third-party listings claiming 7 days — another reason to rely only on the signed program terms.)
  - Destination URLs must be wrapped with the Impact tracking wrapper / use API-returned tracked URLs to be credited.
  - Brand-keyword (paid search on Ticketmaster trademarks) restrictions apply in the program terms (standard for Impact programs; full terms visible only after approval).
  - Discovery API terms separately restrict caching/display of event content and prohibit building a replacement Ticketmaster experience — relevant to how OutTonight may cache and present listings (cross-ref Task 1).
- **Pricing / integration costs:** No published signup or program fee. Cost is development time plus Impact's standard publisher terms.
- **Approval requirements:** Manual — Ticketmaster suitability contact first, then Impact publisher approval, then linking of Publisher ID to the developer account.
- **Sources:**
  - https://github.com/ticketmaster-api/ticketmaster-api.github.io/blob/HEAD/support/faq/index.md (official Ticketmaster developer FAQ — rates "discussed during onboarding", no commission in first 24h after on-sale, 30-day / 60-day cookies, Impact onboarding steps, "reach out before signing up")
  - https://www.whichprogram.com/en/affiliate-program/ticketmaster (third-party Impact listing — Canada/US figures and 7-day cookie; **conflicts with the official FAQ, listed here only to document the discrepancy**)
  - https://developer.ticketmaster.com/partners/distribution-partners/affiliate-sign-up/ (official sign-up route, as referenced by the Developer Portal)

## 3. Viator (Tripadvisor)

**Access label:** Affiliate program + Basic Affiliate API — *Publicly documented (no access yet)*. Full / Full + Booking API — *Requires approval*.

- **Event categories:** Tours and activities only — guided/walking/food tours, day trips, attraction & museum tickets, cruises and water tours, classes & workshops, multi-day excursions, transfers, seasonal experiences. It does **not** cover concerts, sports or theatre as such.
- **Geographic coverage:** 300,000+ experiences in 2,500 destinations worldwide (Viator's own figure). **Montreal coverage is live and reasonably deep:** Old Montréal walking tours, Mile End food tour, RESO Underground City tours, city sightseeing tours, St. Lawrence cruises, jet boating, Quebec City & Montmorency Falls day trips, attraction tickets (e.g. Museum of Illusions), many listings offered in English and French.
- **API / feed availability:** The **Affiliate API** has three officially documented tiers:
  - **Basic Access (default):** granted automatically with a new affiliate account — no pre-approval, no certification. Product content and availability; customer books on viator.com.
  - **Full Access:** adds richer product data; requires Viator approval **and** passing API certification before going live.
  - **Full + Booking Access:** booking happens on the partner's own site using Viator payment tools, Viator remaining merchant of record; requires approval + certification.
  - Non-API tools: Viator Selector (link builder), widgets, banners, deep links, and Viator Shop (a shareable storefront link aimed at creators).
  - Upgrades between tiers carry **no additional cost** (officially stated); the cost is development + certification effort.
- **Affiliate program:** Yes — the in-house **Viator Partner Program** (partnerresources.viator.com). Free, quick signup, **no traffic or follower minimums** (officially stated); an existing Tripadvisor account speeds signup. Viator also appears on Awin in several markets (incl. US/Canada) — third-party reporting puts the Awin default rate lower (4%) with exclusions; the direct program is the better documented route.
- **Commission:** **8% — officially published.** Viator's Partner Help states: *"The Travel Agent Program and Viator affiliate solutions (widgets, deep links, banners, and Affiliate API) all have 8% commission on any experience booked."* Commission is paid on **completed** bookings (after the experience takes place; cancelled bookings pay nothing). Payouts: bank transfer monthly with a $50 minimum (balances roll over); PayPal weekly with no minimum; earned commission does not expire.
- **Attribution model & restrictions:**
  - **30-day cookie** on affiliate links/widgets/API referrals: any experience booked within 30 days of the click earns commission (Travel Agent "share with client" links have a 90-day window — a different track).
  - Attribution rides on link parameters (partner ID / medium / campaign); altering or stripping them loses credit.
  - Per Viator's API terms as reported from its partner resources: API content may only be used on the partner's own domain, and **Viator's unique content displayed via the API must not be indexed by search engines** — OutTonight must write its own descriptions around Viator products rather than publishing Viator copy as SEO pages.
- **Pricing / integration costs:** None published — free signup, free API access at all tiers.
- **Approval requirements:** None for affiliate signup + Basic API. Approval + certification for Full and Full + Booking.
- **Sources:**
  - https://partnerhelp.viator.com/en/articles/69-how-much-will-i-receive-in-commission-for-bookings-made-from-my-referrals (official Partner Help — 8% across affiliate solutions; 30-day cookie; 90-day agent-link window)
  - https://partnerresources.viator.com/creator/ (official — 8%, 30-day cookie, payout thresholds, no minimums, 300,000+ experiences / 2,500 destinations)
  - https://partnerresources.viator.com/travel-commerce/levels-of-access/ (official — Basic/Full/Full+Booking tiers, approval + certification, no extra cost)
  - https://partnerresources.viator.com/travel-commerce/affiliate/ (official — no signup/API costs; Basic Access immediate with an affiliate account)
  - https://www.viator.com/en-IN/tours/Montreal/See-Montreal/d625-41741P1 (official Montreal listing — evidence of live Montreal inventory)

## 4. GetYourGuide

**Access label:** Affiliate links/widgets — *Publicly documented (no access yet)*. Partner API — *Requires approval* and gated by traffic thresholds.

- **Event categories:** Tours and activities — walking/food tours, guided city tours, attraction & skip-the-line entry tickets, day trips, cruises, classes, seasonal activities. Like Viator, it does not cover concerts/sports/theatre ticketing.
- **Geographic coverage:** 150,000+ experiences worldwide (GetYourGuide's own figure), strongest in Europe but with a **live, credible Montreal catalogue**: Quebec City & Montmorency Falls day trips, Montreal guided bus tour, Original Old Montréal Walking Tour, RESO Underground City, Mile End / Old Montreal food tours, La Grande Roue and Museum of Illusions tickets, day trips and seasonal tours.
- **API / feed availability:** The **Partner API** (REST/JSON, spec published on GitHub, token-authenticated) has three officially documented access levels with hard eligibility gates:
  - **Basic (Teaser):** short description, images, ratings, prices — requires **minimum 100,000 monthly website visits or 50,000 app downloads**.
  - **Reading:** full descriptions, options, availability — requires **1M+ monthly visits and 300+ monthly bookings** (for existing Basic partners).
  - **Masterbill:** booking on the partner's site with monthly billing — offered only by partner managers; deposit + specialised contract required.
  - Below those thresholds, partners get **affiliate links and widgets** (incl. an automatic widget) — no raw data feed.
- **Affiliate program:** Yes — the in-house **Partner Program** (partner.getyourguide.com). Free to join, no fees or commitment period (officially stated).
- **Commission:** **8% base — officially published.** GetYourGuide's Partner Resource Center: *"New partners receive an 8% base commission per booking. Commission is earned once the activity takes place…"* Paid monthly by bank transfer or PayPal. (A separate travel-agent track advertises a temporary 16% introductory rate for agents' first 60 days — that is the agent program, not the affiliate program, and is not assumed here.) Higher/custom rates for large partners are mentioned in third-party sources but **not officially published** — treat as not publicly verified.
- **Attribution model & restrictions:** Cookie window reported as **30 days** in GetYourGuide's official creator help ("every purchase made within 30 days of clicking your link is attributed to you", commission on the entire order); third-party sources variously report 31 days — use the official 30-day figure. Commission only on activities that **took place** and were fully charged; cancellations void commission. Third-party reporting indicates bookings completed inside the GetYourGuide app may not attribute — flagged as **not confirmed on an official page we could open**. Brand-bidding on GetYourGuide trademarks is prohibited in network listings of the program.
- **Pricing / integration costs:** No program fees. API access has no published per-call price — it is granted by tier/eligibility, not bought.
- **Approval requirements:** Partner Program signup with review; Partner API strictly tier-gated as above — **OutTonight cannot qualify for even Basic API access at launch**, so the realistic integration is links/widgets behind our own `/go` redirect, with product data entered via the affiliate tools rather than a feed.
- **Sources:**
  - https://partner.getyourguide.support/hc/en-us/articles/13981068165917-Our-partner-program (official Partner Resource Center — 8% base commission, no fees/commitment, monthly statements)
  - https://partner.getyourguide.support/hc/en-us/articles/13981133907613-API-integration-and-requirements (official — API tiers and the 100k / 1M traffic gates, Masterbill deposit + contract)
  - https://partner.getyourguide.support/hc/en-us/articles/23082933149981-How-to-get-started-with-the-Affiliate-Program-as-a-Creator (official — 30-day attribution, up-to-8% creator wording, monthly payout)
  - https://github.com/getyourguide/partner-api-spec/wiki/ (official public API spec — endpoints exist; token still partner-issued)
  - https://www.getyourguide.com/montreal-l195/ (official — live Montreal catalogue evidence)

## 5. SeatGeek

**Access label:** API + Partner Program — *Publicly documented (no access yet)*.

- **Event categories:** Concerts, sports, theatre, comedy, festivals — live-event ticketing with a resale/marketplace emphasis. No tours/attractions/experiences.
- **Geographic coverage:** US-centric with real Canadian coverage (dedicated seatgeek.ca). Montreal major events (arena concerts, Canadiens, large theatre) appear; depth for mid-size and French-language Montreal venues is weaker than Ticketmaster's primary inventory — SeatGeek is a complement, not a replacement.
- **API / feed availability:** A documented public **REST API** (platform.seatgeek.com) covering events, performers, venues and taxonomies, returning JSON with venue geo-coordinates and ticket price data. Access is via a **free developer Client ID** (SeatGeek developer account); a Client Secret is only needed for OAuth user-level actions. The API is for discovery/referral — booking itself happens on SeatGeek. (Note: because SeatGeek protects its consumer site with strong anti-bot tooling, the official API is the only legitimate data route — scraping is neither necessary nor permitted as a strategy.)
- **Affiliate program:** Yes — the **SeatGeek Partner Program** is built into the platform: ticket URLs carry partner parameters (`aid` = affiliate ID, `rid` = referral ID) and sales through those links earn revenue share.
- **Application requirements:** Create a SeatGeek account and register as a developer to get a Client ID; join the Partner Program to receive affiliate IDs. No traffic threshold has been published (SeatGeek historically marketed "no threshold" for developers — dated claim, not re-verified on a current official page).
- **Commission:** **No percentage rate is officially published.** SeatGeek's official platform page states: *"Current members earn an average of $11 per sale generated."* SeatGeek's own (2012-era) platform blog described the model as a **50/50 revenue split** of SeatGeek's transaction revenue, averaging ~$11/sale at the time. Treat "$11 average" as an official marketing figure, not a guaranteed rate, and the 50/50 split as **dated** until confirmed in current partner terms at signup.
- **Attribution model & restrictions:** Attribution is by the `aid`/`rid` parameters on the outbound ticket URL — if the parameters are missing, no credit. Full current restrictions (brand bidding, caching/display rules, prohibited promotion methods) are in the Partner Program terms presented at signup; they are **not fully published on public pages** we could open, so they are recorded here as *to be confirmed at signup*, not assumed.
- **Pricing / integration costs:** API access is free; no published program fees.
- **Approval requirements:** Developer registration is self-serve; Partner Program enrollment terms apply at signup (no manual pre-approval process is publicly documented).
- **Sources:**
  - https://seatgeek.ca/build (official — API positioning, Partner Program, "average of $11 per sale")
  - https://chairnerd.seatgeek.com/page/12/ (SeatGeek's official engineering blog — 50/50 revenue-share description; dated 2012, flagged as such)
  - https://www.wppim.com/products/pi-events-for-seatgeek/ (third-party integrator documentation — Client ID model, `aid`/`rid` tracking parameters; used only for the tracking-mechanics detail)

## 6. PredictHQ

**Access label:** *Requires approval / sales-led* (self-serve 14-day trial only).

- **Event categories:** 19 categories of *event intelligence* — concerts, festivals, sports, performing arts, community events, expos, conferences, plus non-entertainment demand signals (public holidays, school holidays, severe weather, airport delays, broadcasts). 100M+ events claimed, aggregated from 10,000+ sources.
- **Geographic coverage:** Global, including Canada/Montreal — subscriptions are scoped by the specific **cities and event categories** selected, and queries outside the subscribed scope return nothing.
- **API / feed availability:** Events API, Features API (pre-aggregated ML features) and Forecasts, delivered by REST API (OAuth 2.0; Python and JavaScript SDKs) and data-warehouse delivery on higher plans. Rate limits are set by plan and not published.
- **Affiliate program:** **None.** PredictHQ sells data licences. Its events generally carry **no consumer ticket prices and no affiliate booking URLs** — it cannot by itself power OutTonight's "book" step or earn commission; any event sourced from it still needs a ticketing destination found elsewhere.
- **Application requirements:** 14-day free trial (no credit card) is self-serve. Paid use requires a sales conversation and a subscription scoped to categories/cities.
- **Commission:** Not applicable.
- **Attribution model & restrictions:** Data-licence terms govern caching, display and redistribution; the Terms of Service define Trial / Starter / Premium plans, with Starter pricing *"determined by the number of Event Categories and Cities selected"* and Premium *"subject to separately agreed terms and pricing."* Display rights for a consumer-facing event calendar must be confirmed in the licence before relying on them — the product is marketed primarily for internal demand forecasting, not for republishing listings.
- **Pricing / integration costs:** **Not published.** PredictHQ's official pricing page lists products (Events / Features / Forecasts) and the free trial but **no prices**. Third-party directories report entry pricing around $500/user/year — **third-party only, not verified on PredictHQ's site**; the real figure for a Montreal-scoped, consumer-display licence can only come from a sales quote (which we have not requested, per instructions).
- **Approval requirements:** Sales-led contracting for any paid plan.
- **Recommendation:** Defer. PredictHQ solves a problem OutTonight does not have yet (demand forecasting) and does not solve the ones it does have (ticket links, prices, commission). Revisit only if free/affiliate sources leave a proven Montreal coverage gap that justifies a paid data licence.
- **Sources:**
  - https://www.predicthq.com/pricing (official — products and free trial; no published prices)
  - https://www.predicthq.com/legal/terms (official Terms — Trial/Starter/Premium structure; Starter priced by categories + cities; Premium separately agreed)
  - https://www.predicthq.com/apis/event-api (official — API positioning, 19 categories, OAuth 2.0, SDKs)

## 7. Direct local venue & organizer partnerships (Montreal)

**Access label:** *Partnership-only.* No API, no program, no published rates — everything is negotiated relationship by relationship.

- **What this channel is:** Bilateral arrangements with the venues, promoters and organizers who actually produce Montreal nightlife and culture, under which OutTonight lists their events (manually curated or organizer-submitted into our admin workflow — Task 3) and links out to their official ticketing, in exchange for visibility, group-planning distribution, and potentially sponsored placement later.
- **Who the realistic counterparties are:**
  - **evenko / Bell Centre / MTELUS / Corona Theatre / Place Bell** — Montreal's dominant promoter/venue group (Osheaga, îleSoniq, Heavy Montréal, plus year-round arena and theatre shows). Their ticketing runs through Ticketmaster, so most of their inventory already reaches OutTonight via Task 1/§2 — a direct partnership would be about promotion/sponsorship, not data.
  - **Place des Arts** — Montréal's main performing-arts complex (OSM, Opéra de Montréal, Grands Ballets, theatre) with its own box office; a natural anchor for theatre/dance/classical coverage that marketplaces cover thinly.
  - **Independent and mid-size venues / comedy / theatre** — e.g. comedy clubs, independent music venues, French-language theatres and improv (LNI at MTELUS), festivals (Juste pour rire / Just For Laughs, Jazz Fest, MUTEK, etc.). This long tail is precisely where APIs are weakest and where a Montreal-first product can differentiate — and where French-language coverage (a Bill 96 and market necessity) is richest.
  - **Tourisme Montréal (mtl.org)** — the city's destination-marketing organization. It maintains a large public "What to do / Festivals and events" calendar on mtl.org and a membership program (~1,000 members; categories include Activities, Nightlife, Museums, Festivals and events, Gastronomy, Visits and tours) whose members receive visibility on Tourisme Montréal's platforms.
- **Is there a public listing feed from Tourisme Montréal?** **No public API, developer feed, or data syndication product was found.** Listings on mtl.org are a member/partner benefit managed by Tourisme Montréal itself; there is no documented way for a third-party app to pull their calendar programmatically, and scraping mtl.org is not an authorized route. The realistic interactions are (a) a membership/partnership conversation with Tourisme Montréal, or (b) ignoring their calendar as a data source and treating them as a promotional peer. **This is a finding of "none found in public documentation," not proof that no private arrangement exists.**
- **API / feed availability:** None. Practical data-transfer mechanisms, in order of realism: organizer self-submission through OutTonight's own admin form (Task 3), periodic CSV/spreadsheet or iCal exports agreed with a partner, or manual curation by us from the organizer's public announcements *with their permission and a source URL recorded per event*.
- **Affiliate / commercial model:** No published program or rates. Options to negotiate per partner: (1) free listing + plain link to official ticketing (no revenue, builds coverage and relationships); (2) link through the venue's existing ticketing affiliate route where one exists (for evenko inventory, that is Ticketmaster/Impact — §2); (3) **sponsored placement** inside OutTonight (labelled, per the business model in the Phase 0 report) once traffic justifies it. Any revenue figure would be invented at this stage, so none is stated.
- **Application / approval requirements:** None formal — founder-led outreach, a one-page pitch, and (for anything beyond free listings) a written agreement covering data accuracy, image rights, update/removal duties, and sponsorship labelling. Per the Phase 1A directive, **no outreach has been made**.
- **Costs:** Staff/agent time for curation and verification (Task 3 workflow), not licence fees. Tourisme Montréal membership, if ever pursued, has membership fees that vary by category — **not publicly verified here** and not budgeted.
- **Risks specific to this channel:** stale data if a partner stops updating (mitigated by verification dates and expiry in the Task 3 workflow), image-rights exposure if photos are copied without permission, and relationship risk if listings are wrong — hence provenance + verification fields on every curated event.
- **Sources:**
  - https://www.mtl.org/en/what-to-do (Tourisme Montréal's public events calendar — evidence of the listing product; no developer/feed documentation is linked from it)
  - https://tourisme.mtl.org/en/industry/assistance-programs-partners/assistance-program-festivals-events-and-exhibitions-pafee (Tourisme Montréal industry/partnership pages — partner relations run through membership and programs, not APIs)
  - https://dam.mtl.org/m/7e03c5ec503efe0/original/MEM_Avantages-Membres-Tourisme-Montreal-EN.pdf (Tourisme Montréal membership benefits — website visibility is a member benefit; member categories include Activities, Nightlife, Festivals and events)

---

## Summary recommendations for the Product Director

1. **Apply first (when the founder authorizes applications): Viator** — self-serve, officially published 8%, Basic API included, real Montreal tours/attractions inventory. Lowest friction, real revenue terms known in advance.
2. **Apply in parallel: Ticketmaster Affiliate via Impact** — strategically essential for primary Montreal tickets; expect manual review and unpublished rates; do not model revenue until terms are in hand. **Fever via Impact** belongs in the same batch — one Impact publisher account can serve both, and Fever's Montreal experience inventory is the best category fit for group outings; rate unknown until onboarding.
3. **GetYourGuide: join the Partner Program for links/widgets only.** Its API is traffic-gated far beyond launch scale (≥100k monthly visits for the lowest tier) — plan on link-based integration behind our `/go` redirect.
4. **SeatGeek: register a developer Client ID when a second ticket source is wanted** — free, documented, and its API is the legitimate route to its data; treat the "~$11 average per sale" as indicative only.
5. **PredictHQ: do not buy in Phase 1.** Paid, sales-led, no booking links, no commission, and display rights for a consumer calendar are unconfirmed.
6. **Local partnerships: build the curation muscle, not contracts, in Phase 1** — the Task 3 admin workflow *is* the partnership product. Founder-led outreach to evenko/Place des Arts/Tourisme Montréal is a Phase 2+ business decision; no public feed exists to shortcut it.

*End of Task 2 research. All commission and terms claims above are traceable to the cited sources as read on 2026-12-26; figures that could not be verified on an official/public source are explicitly marked as not publicly verified rather than estimated.*
