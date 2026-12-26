# OutTonight — Revised Phase 1B Roadmap
## Prepared 2026-12-26 after the Phase 1A Management Review · **Starts only on the founder's explicit approval**

**Infrastructure rule:** staging/free tiers only (Vercel Hobby for development previews, Supabase Free). No paid services. No production deployment before quality approval. No public launch with Ticketmaster data before the commercial-use clarification is answered or the founder accepts the risk in writing (see `compliance/ticketmaster-compliance.md`).

**Key-handling rule:** the founder's Ticketmaster API key is entered **only** into server-side environment configuration (Vercel/Supabase env or a local untracked `.env.local` during development). It is never requested through ChatGPT, never published to GitHub, never included in any report, and never committed — the Phase 1B repo gets a `.gitignore` + a pre-commit secret scan from day one.

---

## Step 0 — Gates (before any code)
- [ ] Founder approves Phase 1B explicitly.
- [ ] Founder decides on the Ticketmaster clarification request: submit as drafted / edit / hold. (Development may proceed on staging either way; **publication** may not.)
- [ ] Founder creates (free): GitHub **private** app repository, Supabase project, Vercel account, Ticketmaster developer account + API key.
- **Exit criteria:** accounts exist; key is in server-side env config; nothing is public.

## Step 1 — Foundation
Next.js + TypeScript + Tailwind in the private repo; EN/FR routing with next-intl (`/en`, `/fr`); lint/typecheck in CI; preview deploys on Vercel (staging only).
**Exit criteria:** empty app serves in both locales on a staging URL; CI green.

## Step 2 — Database with tested RLS
Deploy `schema/schema.sql` **Revision 2.1** to the Supabase staging project; implement the security-definer room functions (`create_room`, `join_room`, `cast_vote`, `close_voting`, `pick_winner`, `get_room_state`) — `create_room` must create the room and its organizer participant **atomically, in one transaction** (schema Rev.2.1 requirement; tested by S9); seed categories + event_sources.
**Exit criteria:** the RLS/security test suite (test plan §S) passes against staging — including role-escalation and cross-room integrity attacks. **No UI work proceeds on a database that fails these.**

## Step 3 — Authentication
Supabase Auth: magic link + Google OAuth; profile auto-creation with `role='user'`; EN/FR auth screens.
**Exit criteria:** J-auth tests pass (sign-in/out, profile creation, role cannot be self-elevated — verified against the trigger).

## Step 4 — Ticketmaster ingestion (founder's own key)
Server-side ingestion job for Montreal (the Phase 1A queries), normalization, category-mapping with the human review queue, dedupe per the schema rules, expiry. Runs on staging only.
**Exit criteria — the first ingestion validation:** a scripted comparison of the **live source response vs. the records imported into our database**: ≥95% of source events present, 0 events in the DB without a source record, 0 prices present where the source had none, 0 cross-source duplicates, every unmapped taxonomy combination queued for review. The comparison report is a Phase 1B deliverable.

## Step 5 — Public discovery UI
Home/Discover, search + filters (**budget filter rendered only when the result set contains verified prices**), category pages (with the overlap explanation), event details (Ticketmaster logo per the Branding Guide on pages displaying Ticketmaster data; plain outbound booking links — **no commission language anywhere**; sports events use venue/generic imagery until Q5 is answered).
**Exit criteria:** J1 passes on staging.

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
