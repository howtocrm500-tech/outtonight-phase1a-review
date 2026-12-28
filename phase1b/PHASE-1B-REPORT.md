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
| 3. Supabase staging DB | Schema Rev. 2.1 finalized as `supabase/schema.sql`. **Not deployed** — no Supabase project existed at build time (founder Step-0 item). *Update 2026-12-26: the founder has since created the project (Canada Central, ref `kqppimoybwxbvuzxrdkz`) and selected Route A; the SQL has NOT yet been executed, so the schema remains undeployed.* The schema was instead deployed and **runtime-tested on a local PostgreSQL 16** (see evidence) |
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
- **Supabase staging is not connected**: at build time the founder's Step-0 accounts did not exist, so the schema/functions are validated on local PostgreSQL 16 with auth stubs, not on Supabase itself, and there is **no hosted staging URL**. *Update 2026-12-26: the Supabase project now exists (Canada Central, ref `kqppimoybwxbvuzxrdkz`, founder-created); the frozen SQL has not yet been executed (Route A, founder-run — see `docs/DEPLOYMENT-MANIFEST.md` and `docs/FOUNDER-DEPLOYMENT-GUIDE.md`). A Vercel project is **not authorized and not required** for this stage.*
- **Auth is wired, not live** (same reason). Account-based room participation in the staging build uses the guest/token model; account rooms activate with Supabase.
- Rooms in the staging build persist to a JSON file store on one server instance — a QA harness, not the production path (which is the tested SQL above).
- J2 (affiliate), J4 (advanced profile), J5 (curated admin) remain deferred to their milestones, per the test plan. The bilingual privacy notice remains a pre-launch gate, not yet drafted as a page.

## Founder actions to unlock hosted staging (free, ~5 minutes, when ready)
1. ~~Create a Supabase project~~ **Done by the founder 2026-12-26** (Canada Central, ref `kqppimoybwxbvuzxrdkz`) → the founder runs the frozen `supabase/schema.sql` then `supabase/functions.sql` personally (Route A — see `docs/FOUNDER-DEPLOYMENT-GUIDE.md`) → provide the project URL + anon key as env vars via secure configuration (never in chat or Git).
2. Vercel: **not authorized and not required for this stage** (a staging deployment may be considered under a later, separate authorization).
3. Decide separately on the Ticketmaster clarification letter (still unsubmitted; not part of this approval).

**Phase 1B stops here, at the completion gate, for Product Director QA and further founder authorization.** No provider integration, monetization, or public launch is authorized or has begun.


---

# REMEDIATION ROUND (2026-12-26) — Completion-Gate Corrections

The Product Director accepted Phase 1B as a local implementation milestone but did **not** pass the completion gate. The corrections below were made within the existing Phase 1B scope. All strict limits preserved (synthetic data only; no provider calls/keys/content; no deployment; no monetization).

## What was fixed

**S1 — SECURITY DEFINER hardening (hard deployment gate).** Every definer function (4 in `schema.sql`, 8 in `functions.sql`) now uses `SET search_path = ''` with fully schema-qualified references (`public.*`, `auth.*`); no extension functions are used (pgcrypto's `gen_random_bytes` replaced by core `gen_random_uuid`). EXECUTE was revoked from PUBLIC **and** from the client roles (Supabase default privileges grant them explicitly — revoking PUBLIC alone was insufficient, a flaw the new S13 permission test caught), then granted selectively: `create_room` → authenticated only; guest-capability RPCs → anon + authenticated (+ service_role); RLS helpers → anon/authenticated/service_role (policy evaluation); trigger functions → no client grants. **S13 added and passing**: temporary shadow tables named like the sensitive public tables cannot redirect any definer function, and anon cannot execute `create_room` while retaining guest reads.

**S2 — Room API now uses Supabase when configured.** Server-side client via `@supabase/ssr` (cookie session pattern). All six room operations call the definer RPCs; room creation verifies the Supabase session server-side (`auth.getUser()`) and never trusts identity headers as proof (the RPCs re-verify participant identity: JWT for accounts, token for guests). The JSON store remains **only** under the explicit `OUTTONIGHT_LOCAL_DEMO=1` flag; without it and without Supabase the API **fails closed (503)** — verified by smoke test: no `data/rooms.json` was created or touched. RPC persistence/restart survival is inherent to PostgreSQL and covered by the DB battery; hosted verification is BLOCKED (below).

**S3 — Authentication.** Profile provisioning implemented: hardened `handle_new_user()` trigger on `auth.users` creates the profile with role **always 'user'** (metadata can never set a role — tested with a metadata role-escalation attempt), locale sanitized to en/fr, safe display-name fallback. **A1: PASS locally** (trigger tested against a stub `auth.users`). Google OAuth implemented in the account UI (`signInWithOAuth` + `/auth/callback` code exchange); founder configuration steps documented in `docs/GOOGLE-OAUTH-SETUP.md`. **A2: BLOCKED** — provider not configured by the founder yet.

**S4 — Timezone.** New `src/lib/time.ts`: explicit America/Toronto conversions via Intl (host-TZ independent). Pipeline and search today/weekend filters rebuilt on it. Weekend defined explicitly: the Saturday+Sunday pair of the current Toronto weekend (see `torontoWeekendRange`). Tests assert absolute UTC instants for winter/summer and **both DST transitions**, plus weekend boundary instants (Sat 00:00 and Sun 23:59 Toronto IN; Fri 23:59 and Mon 00:00 OUT). Suite passes identically under `TZ=UTC` and `TZ=America/Toronto`. Event cards/details already formatted with `timeZone: 'America/Toronto'` (verified in code).

**S5 — Room acceptance.** (a) Invite rotation: `rotate_room_code` RPC + local equivalent + organizer-only API action + bilingual UI control; old code stops resolving immediately, room contents preserved — tested at DB level, unit level, and over HTTP. (b) Winner is terminal in **both** implementations: a second `pick_winner` / `closeAndPickWinner` fails with `room_decided` and the original winner stands — tested at DB and unit level.

**S6 — CI.** `.github/workflows/ci.yml`: app job (`npm ci`, unit tests under both TZs, ESLint, `tsc --noEmit`, build) + db job (PostgreSQL 16 service running the full battery). Evidence files live in `docs/evidence/`.

## Test matrix

| Area | Status |
|---|---|
| Local implementation | **PASS** — build green; ESLint clean; `tsc --noEmit` clean; HTTP smoke tests (discover EN/FR, room loop, rotation, fail-closed mode) recorded |
| Local PostgreSQL tests | **PASS** — full battery S1–S13 + A1 + S5A/S5B, exit code 0, 31 PASS lines (`docs/evidence/db-runtime-tests-remediation-2026-12-26.txt`) |
| Supabase staging | **BLOCKED** — founder has not created the project |
| Hosted authentication | **BLOCKED** — founder setup required |
| Google OAuth | **BLOCKED** — code implemented; provider configuration is a founder action (`docs/GOOGLE-OAUTH-SETUP.md`) |
| Security-definer hardening | **PASS** — search_path='' + qualified refs + selective EXECUTE; S13 shadowing + permission tests pass locally. (Hosted re-test still required after deployment) |
| Timezone verification | **PASS** — DST + boundary tests green under TZ=UTC and TZ=America/Toronto |
| J3 invite rotation | **PASS** — DB + unit + HTTP evidence |
| Winner terminal-state behavior | **PASS** — DB + unit evidence (`room_decided`, winner unchanged) |
| CI | **PENDING** — workflow committed this round; status reported from the actual GitHub Actions run, not assumed |

## Outstanding founder actions (exact)
1. Create the free **Supabase** project.
2. ~~Create the free Vercel/Hobby staging project~~ — **not authorized and not required for this stage** (removed 2026-12-26).
3. Configure `NEXT_PUBLIC_SUPABASE_URL` + `NEXT_PUBLIC_SUPABASE_ANON_KEY` via secure environment settings (local `.env.local`) — never in chat or Git.
4. Configure **Google OAuth** credentials in the Supabase dashboard when ready (`docs/GOOGLE-OAUTH-SETUP.md`).

After setup: deploy the hardened schema + functions to Supabase staging, connect the app, and run the hosted battery (RLS/security, auth/profile, EN/FR smoke, timezone boundaries) before the completion gate can pass. Local PostgreSQL results are labelled local and are **not** Supabase results.

**STOP — Phase 1B completion gate. No Phase 2, provider integration, monetization, or public launch.**


---

# FINAL REMEDIATION ROUND (2026-12-26)

## Corrections made

**Auth clients unified (S1).** The browser client now uses `createBrowserClient` from `@supabase/ssr` (cookie-based session — the same session the server client reads). `src/proxy.ts` now runs next-intl routing **and** Supabase session refresh (`auth.getUser()` with cookie write-back onto the intl response) in one handler. Sign-out uses the browser client, which clears the shared cookies, so the server immediately stops recognizing the session. A unit test proves the browser client is constructed via `createBrowserClient` with the project URL + anon key (mocked); the same-user-after-callback property is additionally covered by the callback tests below. **Live magic-link/OAuth round-trips remain hosted verification (BLOCKED — not yet demonstrated; the staging project has since been created, SQL execution pending).**

**OAuth callback routing (S2).** `/auth/*` bypasses next-intl in the proxy (a locale redirect there previously would have sent the callback to a nonexistent `/en/auth/callback`). The callback handler preserves locale: explicit `?locale=` (the account page now appends the current locale to both OAuth and magic-link redirect URLs) → `NEXT_LOCALE` cookie → `en`. Verified by unit tests (EN default, FR param, FR cookie, invalid param ignored) **and** live HTTP smoke tests against the production build: all three callback variants returned `307 → /{en|fr}/account`; `/` still locale-redirects to `/en`.

**Concurrency (S3).** All state-changing room RPCs (`join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `rotate_room_code`) now take a per-room row lock (`SELECT … FOR UPDATE` on `group_sessions`) and evaluate the terminal-status check under that lock. New evidence:
- Battery S14: a decided room rejects join / vote / add-option with `room_decided` (sequential form).
- `supabase/concurrency-tests.sh` — real parallel psql sessions, all passing: **C1** two concurrent winner picks → exactly one succeeds, the other gets `room_decided`; **C2** two concurrent rotations → exactly one resulting code resolves, the other is dead (`room_not_found`); **C3** vote racing the decision → either counted (landed first) or rejected — never a phantom vote. Evidence: `docs/evidence/concurrency-tests-2026-12-26.txt`. Full battery now 34 PASS lines, exit 0.

**DST transition hours (S4).** Explicit policies in `src/lib/time.ts`: nonexistent spring-forward times (02:00–02:59 on 2026-03-08) **clamp forward** to the first valid instant (03:00 EDT); ambiguous fall-back times (01:00–01:59 on 2026-11-01) select the **first** occurrence (EDT). Detection is by back-conversion. Tests cover the actual transition hours (02:00/02:30/02:59 → 07:00Z; 01:00/01:30/01:59 → 05:00Z/05:30Z/05:59Z; edges 01:59 EST-side and 02:30 EST unambiguous), and the whole suite passes under both `TZ=UTC` and `TZ=America/Toronto`.

**CI (S5).** The workflow (`.github/workflows/ci.yml`) is **committed and executed**. The founder approved the GitHub `workflow` scope via the standard device authorization. First run failed at `npm ci` (peer-resolution conflict: `@types/node@20` vs vite 8's range — the local installs had used `--legacy-peer-deps`, masking it); fixed by aligning `@types/node` to `^22` and regenerating the lockfile. **Green run: https://github.com/howtocrm500-tech/outtonight-app/actions/runs/51918774313** — app job ✓ (npm ci, unit tests under TZ=UTC and TZ=America/Toronto, ESLint, `tsc --noEmit`, build) and db job ✓ (PostgreSQL 16 service: full battery + concurrency suite) on commit `c9b4413`.

## Status table (this round)

| Area | Status |
|---|---|
| Local unit tests | **PASS** — 35/35 (pipeline, rooms, time/DST, auth clients, callback, proxy routing), under TZ=UTC and TZ=America/Toronto |
| Local PostgreSQL tests | **PASS** — battery S1–S14 + A1 + S13, 34 PASS lines, exit 0 (`docs/evidence/db-runtime-tests-final-2026-12-26.txt`) |
| Timezone and DST tests | **PASS** — including transition-hour gap/ambiguity policies |
| Browser/server authentication tests | **PASS (local, mocked)** — createBrowserClient construction, shared cookie-session wiring, callback exchange + EN/FR locale redirects, proxy bypass; **live round-trip BLOCKED** on hosted Supabase |
| CI workflow and GitHub Actions result | **PASS** — committed (`bfb60fb`, fix `c9b4413`); green run https://github.com/howtocrm500-tech/outtonight-app/actions/runs/51918774313 (app ✓ 48s, db ✓ 39s) |
| Hosted Supabase verification | **BLOCKED** — founder has not created the project |
| Google OAuth verification | **BLOCKED** — code complete; provider configuration is a founder action |

**STOP — Phase 1B completion gate. No Phase 2, provider integration, monetization, or public launch.**


## Founder actions — status (2026-12-26)

1. **Protect `main` + require CI checks (app, db): BLOCKED by GitHub plan.** Verified via the API: the private app repository is on a free plan and GitHub returns `403 — Upgrade to GitHub Pro or make this repository public to enable this feature`. Making the repo public is not acceptable (the authorization requires it private), so the remaining route is a founder decision to upgrade to GitHub Pro. When/if that happens, the exact settings to apply are: require a pull request before merging, require status checks `app` and `db`, require branches to be up to date, dismiss stale approvals on new pushes. Until then, `main` is unprotected and direct pushes remain possible — recorded honestly rather than papered over.
2. **Supabase staging setup: PENDING founder.** Account/project creation stays with the founder. The hosted verification is prepared (`scripts/staging-verify.sh`, env-only credentials) and will run as soon as the project URL + anon key are configured through secure environment settings.
