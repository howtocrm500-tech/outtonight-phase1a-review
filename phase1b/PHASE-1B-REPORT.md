# OutTonight — Phase 1B Milestone Report
## Fixture-based scope, as authorized by the founder 2026-12-26 · Status: COMPLETE — at the Phase 1B completion gate

**Authorization boundary honoured:** no live Ticketmaster calls, no provider data/descriptions/images/trademarks, no API keys or provider credentials, no Phase 1A samples as fixtures, no public deployment, no affiliate/sponsored/premium features, no paid services. All data is newly invented synthetic demonstration data, labelled in both languages on every discovery surface.

**Repositories**
- Application (PRIVATE): `github.com/howtocrm500-tech/outtonight-app` — commit `af9d5a0` (this report is committed on top).
- Review (public, docs only): `github.com/howtocrm500-tech/outtonight-phase1a-review` — pre-implementation stale-reference corrections at commit `c86454d`.

**Pre-implementation corrections (per the authorization):** the three stale documentation references were corrected and marked SUPERSEDED in the review repo: (1) Phase 1A Report §J (live-pipeline Phase 1B recommendation), (2) Phase 0 Report Milestone-2 row + founder decision #2 (real-data discovery / launch data strategy), (3) Acceptance-tests J1/J7 framing (Ticketmaster dataset as test basis; `/go` affiliate redirect as current scope).

---

## What was built (roadmap steps 1–9)

| Step | Result |
|---|---|
| 1. Foundation | Next.js 16.5 + TypeScript + Tailwind in the private repo; production build green (all routes compile) |
| 2. Bilingual routing | next-intl with `/en` + `/fr` route trees, full message catalogues, locale switcher, FR dates via `fr-CA` + America/Toronto; Next 16 `proxy.ts` convention used (middleware is deprecated in 16) |
| 3. Supabase staging DB | Schema Rev. 2.1 finalized as `supabase/schema.sql`. **Not deployed** — no Supabase project exists yet (founder Step-0 item). The schema was instead deployed and **runtime-tested on a local PostgreSQL 16** (see evidence) |
| 4. Room functions + DB security | `supabase/functions.sql`: `create_room` (atomic), `join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `get_room_state` — all security-definer, dual identity model (account = auth.uid(), guest = token) |
| 5. Authentication | Supabase Auth magic-link UI + client wired, **env-gated**: with no staging project connected, the account page states that honestly in both languages instead of pretending to work |
| 6. Fixture pipeline | 14 invented fixture records → normalize → reviewed category mapping → dedupe → expiry. Ingestion output: **seen 14, duplicates dropped 1, published 12, expired 1, priced 6, unpriced 7, review queue 1** |
| 7. Discovery UI | Discover, search + filters, category pages, event details — synthetic data only, demo banner + per-card demo labels in EN/FR; **budget filter renders only when the result set contains priced records** (verified live both ways) |
| 8. Group rooms | Full loop over the staging store + API: create (atomic with organizer), invite link, guest join (display name only), add options, ⭐/👍/👎 voting (changeable, one per person), organizer-only winner pick, same-room enforcement |
| 9. Localization + tests + QA | Unit tests, DB runtime tests, build, and live HTTP smoke tests (below) |

## Bugs the runtime testing caught (and fixed)
1. **Schema helpers referenced `profiles` before it existed** — SQL-language function bodies validate at creation; helpers moved after the `profiles` table (schema Rev. 2.1 note added; statement count unchanged, 88). *Would have failed identically on Supabase.*
2. **`create_room` violated the participant XOR constraint** — the first draft set both `user_id` and `guest_token` for the organizer. Fixed with the dual identity model: account participants authenticate via `auth.uid()` (token NULL), guests via token.
3. **Rooms were born `draft`, not `open`** — `join_room` correctly refused joins. `create_room` now sets `status='open'` explicitly.

## Test evidence

**Unit tests (vitest) — 13/13 passed** (`npm test`):
- §I pipeline: I1 completeness/provenance, I2 no fabricated prices, I3 dedupe + distinct performances, I4 review queue, mapping correction (demo-003 → theatre), I5 expiry, free-event integrity.
- Rooms (J3 core): atomic create + exactly one organizer, guest join/token, token auth, vote changeability + tally, cross-room vote rejection, organizer-only winner + same-room winner.

**Database runtime tests — ALL PASSED, exit code 0** (`supabase/rls-tests.sql` on local PostgreSQL 16; full log in `docs/evidence/db-runtime-tests-2026-12-26.txt`):
S1 published-only catalogue reads · S2 personal-data isolation · S3a role-escalation blocked by trigger · S3b foreign/admin profile insert blocked · S5 direct votes insert denied (definer-only) · room flow end-to-end (create/join/option/vote/wrong-token rejected/guest winner rejected/organizer winner/no token leak in room state) · S4a cross-room vote FK · S4b cross-room winner FK · S4c second-organizer unique · S11a/b participant XOR · S12 duplicate-pair order + self-pair · free-event price check · S10 reviewer-FK delete RESTRICT.

**HTTP smoke tests against the production build (all passed):**
EN + FR home render with the bilingual demo banner · room API loop (create → join → add option → guest ⭐ vote tallied at score 2 → guest decide = `organizer_only` → organizer decide = `decided`, correct winner) · budget input absent on an unpriced result set, present on a priced one · expired event absent from discovery · unmapped event discoverable with a "review queue" tag · event detail renders with demo label.

**I6 (no live provider contact):** the pipeline and app contain no provider client, endpoint, or key; the only occurrence of the word "Ticketmaster" in the application source is a comment recording that the Phase 1A samples were **not** used. No network calls to any provider were made during Phase 1B.

## Honest limitations / what is NOT done
- **Supabase staging is not connected**: the founder's Step-0 accounts (Supabase project, Vercel project) do not exist yet, so the schema/functions are validated on local PostgreSQL 16 with auth stubs, not on Supabase itself, and there is **no hosted staging URL**. Connecting takes minutes once the founder creates the (free) projects and the env vars are set; the app is env-gated for exactly that.
- **Auth is wired, not live** (same reason). Account-based room participation in the staging build uses the guest/token model; account rooms activate with Supabase.
- Rooms in the staging build persist to a JSON file store on one server instance — a QA harness, not the production path (which is the tested SQL above).
- J2 (affiliate), J4 (advanced profile), J5 (curated admin) remain deferred to their milestones, per the test plan. The bilingual privacy notice remains a pre-launch gate, not yet drafted as a page.

## Founder actions to unlock hosted staging (free, ~5 minutes, when ready)
1. Create a Supabase project (free tier) → run `supabase/schema.sql` then `supabase/functions.sql` → provide the project URL + anon key as env vars (never in chat-shared repos; Vercel env or local `.env.local`).
2. Create a Vercel project (free/Hobby) linked to the private repo for staging previews.
3. Decide separately on the Ticketmaster clarification letter (still unsubmitted; not part of this approval).

**Phase 1B stops here, at the completion gate, for Product Director QA and further founder authorization.** No provider integration, monetization, or public launch is authorized or has begun.
