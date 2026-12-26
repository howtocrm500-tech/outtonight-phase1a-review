# OutTonight — Revised Phase 1B Roadmap
## Prepared 2026-12-26 after the Phase 1A Management Review · **Starts only on the founder's explicit approval**

**Infrastructure rule:** staging/free tiers only (Vercel Hobby for development previews, Supabase Free). No paid services. No production deployment before quality approval. No public launch with Ticketmaster data before the commercial-use clarification is answered or the founder accepts the risk in writing (see `compliance/ticketmaster-compliance.md`).

**Credentials rule (scope aligned 2026-12-26):** Phase 1B requires **no external provider credentials at all**. The fixture-based scope uses no Ticketmaster API key, makes no live provider calls, and displays no provider content. (When a future gated milestone authorizes live integration, the founder's key will live only in server-side environment configuration — never requested through ChatGPT, never published, never in a report, never committed.)

---

## Phase 1B permitted scope (aligned 2026-12-26, after Product Director QA)

1. Next.js / TypeScript foundation in a **separate private application repository**.
2. Bilingual EN/FR routing and interface foundation.
3. Supabase **staging** database using schema **Revision 2.1**.
4. RLS, security-definer room functions, and runtime security testing.
5. Authentication and basic account management.
6. Discovery UI using **clearly labelled, fully synthetic demonstration events**.
7. Search, filtering, event details, and category navigation using synthetic data.
8. Group rooms, invitations, participant voting, and winner selection.
9. Localization, automated tests, and staging QA.

### Explicitly excluded until a separate founder decision
- Live Ticketmaster API calls.
- Ticketmaster event-data ingestion or storage.
- Displaying Ticketmaster event content, photos, or trademarks.
- Use of a Ticketmaster API key.
- Public deployment or commercial use of Ticketmaster-derived data.

These remain gated on written clarification or the appropriate permission, **followed by** a separate founder authorization. The sanitized Phase 1A Ticketmaster samples must **not** be used as application fixtures: fixtures are newly created synthetic records with no copied event descriptions, images, or provider content. Synthetic discovery screens must display a clear demonstration-data label in both languages ("Demonstration data — not real events" / "Données de démonstration — événements fictifs").

## Step 0 — Gates (before any code)
- [ ] Founder approves Phase 1B explicitly. *(The Product Director's QA acceptance of Phase 1A is not this approval.)*
- [ ] Founder decides **separately** whether to submit the Ticketmaster clarification letter. The letter decision and the development decision are independent: Phase 1B's fixture-based scope does not depend on the letter, and submitting the letter does not authorize live integration.
- [ ] Founder creates (free): GitHub **private application repository** (separate from this review repo), Supabase project (staging), Vercel account (staging).
- [ ] **No Ticketmaster developer account or API key is required** for the initial Phase 1B work; no external provider credentials are required for the fixture-based scope.
- **Exit criteria:** accounts exist; the app repo is private; nothing is public; no provider credentials exist in the project.

## Step 1 — Foundation
Next.js + TypeScript + Tailwind in the private repo; EN/FR routing with next-intl (`/en`, `/fr`); lint/typecheck in CI; preview deploys on Vercel (staging only).
**Exit criteria:** empty app serves in both locales on a staging URL; CI green.

## Step 2 — Database with tested RLS
Deploy `schema/schema.sql` **Revision 2.1** to the Supabase staging project; implement the security-definer room functions (`create_room`, `join_room`, `cast_vote`, `close_voting`, `pick_winner`, `get_room_state`) — `create_room` must create the room and its organizer participant **atomically, in one transaction** (schema Rev.2.1 requirement; tested by S9); seed categories + event_sources.
**Exit criteria:** the RLS/security test suite (test plan §S) passes against staging — including role-escalation and cross-room integrity attacks. **No UI work proceeds on a database that fails these.**

## Step 3 — Authentication
Supabase Auth: magic link + Google OAuth; profile auto-creation with `role='user'`; EN/FR auth screens.
**Exit criteria:** J-auth tests pass (sign-in/out, profile creation, role cannot be self-elevated — verified against the trigger).

## Step 4 — Synthetic fixture ingestion and normalization
Build and test the ingestion architecture against **synthetic fixture records only**: newly created demonstration events (invented titles, venues, and descriptions; no copied provider content, descriptions, or images), loaded through the same normalization → category-mapping review → deduplication → expiry pipeline the live connector will one day use. Fixtures are stored with a dedicated `synthetic_demo` source so they can never be mistaken for real listings, and every screen that shows them carries the bilingual demonstration-data label.
**Exit criteria:** the fixture test suite (test plan §I) passes — completeness/provenance, no fabricated prices, idempotent re-ingestion, unmapped-taxonomy queueing, correct expiry — and a scan of the staging environment confirms **zero live Ticketmaster network requests and zero API-key usage** during Phase 1B.

## Future milestone — Live provider integration (NOT part of Phase 1B)
Only after (a) written clarification/permission from Ticketmaster (or the relevant provider) **and** (b) a separate, explicit founder authorization: implement the live connector, run the first live source-vs-database comparison, quota validation, and API-key security tests (moved here from the Phase 1B test plan §I). Until both gates pass, no live calls, no ingestion, no display of provider content or trademarks.

## Step 5 — Staging discovery UI
Home/Discover, search + filters (**budget filter rendered only when the result set contains verified prices** — synthetic fixtures with prices must be internally consistent and are still labelled demonstration data), category pages (with the overlap explanation), event details. The UI uses **synthetic records only** and makes their demonstration status obvious with the bilingual label on every discovery surface. **No Ticketmaster logos, trademarks, or data** appear anywhere in Phase 1B — branding/attribution requirements apply only when Ticketmaster data use is authorized in the future milestone.
**Exit criteria:** J1 (fixture version) passes on staging.

## Step 6 — Group rooms, invitations, voting
Room creation from selected events, shareable invite links, guest join (display name only), voting (up/down/star), live ranking, organizer decision + winner state.
**Exit criteria:** J3 passes on staging, including the no-link-no-access and guest-cannot-close tests.

## Step 7 — Localization completion (core)
Full EN/FR chrome, forms, errors, and email templates for the Phase 1B surface; locale-correct dates/times (America/Toronto, en-CA/fr-CA).
**Exit criteria:** core localization tests (test plan §L) pass — no untranslated strings on any Phase 1B screen.

## Step 8 — Staging QA & Phase 1B report
Run the full Phase 1B test plan on staging; fix; re-run. Deliver: test results with evidence, the ingestion comparison report, updated security control-status table (controls move to Implemented/Tested only with evidence), and a go/no-go recommendation for the next milestone.
**Exit criteria:** Product Director QA review + founder approval. **Production deployment is a separate, later decision — it is not part of Phase 1B.**

---

## Pre-launch gates (apply before ANY public launch, whenever it happens)

- **Bilingual privacy notice (EN/FR) — a pre-public-launch requirement:** published and linked from the global footer, accurately describing collection, purposes, retention, disclosures, third-party services (hosting, authentication, analytics, future affiliate/sponsored relationships), and cookies/tracking. Any required consent mechanisms must be implemented **before** the relevant tracking or processing begins.
- **Ticketmaster's response to Q8** (privacy disclosures — see `compliance/ticketmaster-compliance.md`) reviewed before production use of Ticketmaster data.
- **Legal review remains a founder decision.** No document, draft, or notice in this project claims legal compliance merely because a draft exists.

## Explicitly NOT in Phase 1B
- Affiliate redirect/conversion system and tracking (monetization milestone — and gated on approvals).
- Curated-event administration UI (its own milestone; the schema and workflow already support it).
- Advanced profile functionality beyond preferences basics.
- Sponsored placements, premium features, PWA polish, native apps.
- Production deployment and public launch.
