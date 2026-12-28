# OutTonight — Phase 1B Completion Report (for independent review)
## Submitted 2026-12-26 · Status: AT THE COMPLETION GATE — NOT COMPLETE

**Gate decision (Product Director, 2026-12-26):** the scripted smoke-test evidence is accepted. The final QA gate is **not** marked complete. It remains open on exactly three items. (Status update 2026-12-26, after the hosted schema deployment: the founder created the Supabase staging project — Canada Central, ref `kqppimoybwxbvuzxrdkz`; project identity and region were verified via the Management API; the founder authorized Route B for the schema deployment and `schema.sql` was executed exactly once, its six structural checks passing on the hosted project; the temporary token was deleted and verified dead. The Oregon project in the same account is excluded and was not accessed.) (Second status update 2026-12-26, after the hosted functions deployment: under a separate founder authorization, again via Route B with a fresh project-scoped token, `functions.sql` was executed exactly once on the same verified project and the hosted function/permission checks A–E all matched expectations — see the functions section at the end of this report. Live authentication and Google OAuth remain undemonstrated.) The three items:
1. Hosted Supabase verification — **both deployment halves demonstrated** (schema deployment + six structural checks; functions deployment + hosted function/permission checks A–E). Formal closure of this item is for the founder / Product Director review.
2. Live authentication round-trip (magic link + session recognized by browser and server).
3. Google OAuth verification (provider configured and sign-in demonstrated).
No restart of completed work is required or planned. Each remaining demonstration proceeds only under its own founder authorization, with evidence artifacts, before the gate is re-submitted.

**Governing QA principle (founder, 2026-12-26).** *A feature is not complete because a report says PASS; it is complete when the implementation and its evidence demonstrate PASS.* Every PASS in the matrix below names the artifact that demonstrates it. Anything that could not be demonstrated is marked BLOCKED, not PASS.

**Scope compliance.** Phase 1B was executed strictly within the founder-authorized fixture-based scope: synthetic demonstration data only; no Ticketmaster API calls, content, images, trademarks, or keys; no other provider integration; no public deployment; no affiliate tracking, sponsored placements, or premium features; no paid services. The Ticketmaster clarification letter remains DRAFT — NOT SUBMITTED.

**Repositories**
- Application (PRIVATE): github.com/howtocrm500-tech/outtonight-app @ `7c3ea3e`
- Review (public, docs only): github.com/howtocrm500-tech/outtonight-phase1a-review — this report under `phase1b/`

## What was delivered
Next.js 16 + TypeScript foundation; full EN/FR routing and catalogues; synthetic-fixture ingestion pipeline (normalize → reviewed category mapping → dedupe → expiry; 14 seen / 12 published / 1 duplicate dropped / 1 expired / 1 review queue); discovery, search, filters, categories, event details on synthetic data with bilingual demo labelling; group rooms with invitations, guest + account participation, voting, organizer-only winner selection, invite-link rotation; Supabase schema Rev. 2.1 + security-definer RPCs; authentication (magic link + Google OAuth code, profile auto-provisioning); GitHub Actions CI.

## Remediation rounds completed
1. SECURITY DEFINER hardening: `search_path = ''`, fully qualified references, selective EXECUTE grants (S13 caught and fixed the PUBLIC-only revoke flaw).
2. Room API on Supabase RPCs with server-side session verification; JSON store only under explicit `OUTTONIGHT_LOCAL_DEMO=1`; otherwise fail-closed (503), smoke-verified.
3. Profile provisioning trigger (role always 'user'; A1 tested incl. metadata escalation attempt).
4. America/Toronto timezone implementation; DST transition-hour policies (gap → clamp forward; ambiguous → first occurrence).
5. Winner terminal state + invite rotation at DB, unit, and HTTP levels.
6. Per-room row locking + parallel-session concurrency tests (C1–C3).
7. Unified cookie-based auth (`createBrowserClient` + proxy session refresh); `/auth/callback` bypasses the locale redirect and preserves EN/FR locale.

## Test matrix (final)
| Area | Status | Evidence |
|---|---|---|
| Local unit tests | PASS — 35/35, under TZ=UTC and TZ=America/Toronto | CI run + repo test files |
| Local PostgreSQL tests | PASS — battery S1–S14 + A1 + S13, 34 PASS, exit 0 | `db-runtime-tests-final-2026-12-26.txt` |
| Concurrency tests | PASS — C1/C2/C3 with real parallel psql sessions | `concurrency-tests-2026-12-26.txt` |
| Timezone / DST tests | PASS — incl. transition-hour policies | `src/lib/time.test.ts`, CI |
| Browser/server auth tests | PASS locally (mocked); live round-trip BLOCKED | `src/lib/auth.test.ts`, `src/proxy.test.ts` |
| HTTP surface (rendering, room loop, rotation, fail-closed mode, callback) | PASS — 18/18 scripted checks against the production build; the script runs in CI on every push | app repo: scripts/smoke-api.sh, `http-smoke-2026-12-26.txt` |
| CI / GitHub Actions | PASS — app ✓ + db ✓ | https://github.com/howtocrm500-tech/outtonight-app/actions/runs/51918774313 |
| Hosted Supabase verification | **DEMONSTRATED (deployment + structural/permission checks)** — hosted schema deployment: demonstrated · six schema structural checks: demonstrated · `functions.sql` deployment: demonstrated (2026-12-26, separate authorization) · hosted function and permission verification (checks A–E): demonstrated · live auth: outstanding (separate gate item) · Google OAuth: outstanding (separate gate item) | `hosted-schema-deployment-2026-12-26.md`, `hosted-schema-deployment-raw-2026-12-26.md`, `hosted-functions-deployment-2026-12-26.md`, `hosted-functions-deployment-raw-2026-12-26.md` |
| Google OAuth verification | BLOCKED — provider configuration is a founder action | app repo: docs/GOOGLE-OAUTH-SETUP.md |
| GitHub branch protection | BLOCKED — GitHub free plan returns 403 for private repos (Pro or public required; public not acceptable) | API response recorded in PHASE-1B-REPORT |

## Outstanding, in order
1. **Independent review of this report** (current step).
2. Founder decision: GitHub Pro (for branch protection) or accept unprotected `main` for now.
3. ~~Founder creates Supabase + Vercel staging projects~~ — **Superseded 2026-12-26:** the founder created the Supabase project (Canada Central, ref `kqppimoybwxbvuzxrdkz`). Route A was selected at that time and a founder deployment guide was prepared, but Route A was never used: the founder subsequently authorized **Route B** (delegated execution via Secure Vault) for the schema deployment, and Route B is the route actually used (see the hosted section). **Vercel is not authorized and not required for this stage.** Env vars, when needed, go via secure configuration only.
4. Hosted deployment: schema half **done** (2026-12-26, Route B, evidence in the hosted schema section); functions half **done** (2026-12-26, separate Route B authorization, checks A–E demonstrated, evidence in the hosted functions section). Remaining hosted demonstrations are exactly gate items 2 and 3 — the live authentication round-trip and Google OAuth verification — each under its own founder authorization → completion gate decision. No hosted behavioural or room-lifecycle testing has been authorized or performed.
5. Ticketmaster letter: separate founder decision, still unsubmitted.

**No Phase 2, provider integration, monetization, or public launch has begun or is authorized.**


## Hosted verification — migration preflight (2026-12-26)

**Project (founder-created, founder-stated at the time):** Canada Central (ca-central-1), Project Reference ID `kqppimoybwxbvuzxrdkz`. **The old Oregon project must NOT be used** (founder instruction). *This section is the historical preflight record: at preflight time no database changes had been made. The deployment it planned has since taken place — see "Hosted schema deployment — DEMONSTRATED" at the end of this report, which supersedes the plan status below.*

**Preflight results**
- Project is live: `https://kqppimoybwxbvuzxrdkz.supabase.co/rest/v1/` answers `401 No API key found` — the expected key-gated response of a healthy, provisioned project. (Region is founder-stated; it is not publicly verifiable without a key.)
- No credentials of any kind were held by Muse for this project at preflight time; none were requested in chat. (The later Route B execution used a founder-issued, project-scoped token through the Secure Vault; it has been deleted and verified dead — see the hosted section.)
- SQL audit of the two deployment files (`supabase/schema.sql`, 586 lines; `supabase/functions.sql`, 243 lines): no local test-stub leakage (`app.*` settings appear only in test files); `auth.*` references are exactly the platform surface (`auth.uid` ×18, `auth.role` ×1, `auth.users` trigger target); role grants reference `anon`/`authenticated`/`service_role`, all native to Supabase; hardened `search_path = ''` throughout.
- Watch items: (a) `create extension if not exists pgcrypto / pg_trgm` installs unqualified — pgcrypto is normally pre-installed on Supabase (no-op); if pg_trgm creation or the `gin_trgm_ops` indexes error in the SQL Editor, the fallback is enabling the extension via Dashboard → Database → Extensions, then re-running only the failed statements. (b) The 18 `CREATE TABLE` statements are not idempotent — correct for a fresh project; on any partial failure the run STOPS for diagnosis, never a blind re-run.

**Exact execution plan (each step gated on the previous step's evidence)**
0. Founder approves the finalized deployment manifest. **Access route at plan time: Route A** (below) — superseded for the schema deployment by the founder's Route B authorization; see the hosted section.
1. Deploy `schema.sql` (single run, fresh project). Verify: 18 tables present, RLS enabled on all, helper functions present. — **DONE 2026-12-26 via Route B; see the hosted section.**
2. Deploy `functions.sql`. — **OUTSTANDING: not authorized, not performed.** Verify (when authorized): **13 public functions present in total** (5 from `schema.sql`: `set_updated_at`, `protect_profile_role`, `current_profile_role`, `is_admin`, `is_editor_or_admin`; 8 from `functions.sql`: `create_room`, `join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `rotate_room_code`, `get_room_state`, `handle_new_user`), `on_auth_user_created` trigger attached to `auth.users`, EXECUTE grants match the design (anon cannot execute `create_room`).
3. Hosted anon-surface checks (app repo: scripts/staging-verify.sh H1–H4) with the URL + anon key supplied only via secure environment configuration.
4. Live auth round-trip: magic-link sign-in against staging; profile row auto-created with role `user`; browser and server agree on the user; sign-out clears both.
5. Hosted room loop via RPCs: authenticated create → guest join → vote → organizer decide → rotation; state read back from the database.
6. Google OAuth: only after the founder configures the provider (app repo: docs/GOOGLE-OAUTH-SETUP.md); if not configured, it stays BLOCKED and is reported as such.
7. Evidence pack labelled HOSTED committed to both repositories; this report updated; gate re-submitted for Product Director review.

**Access route — history, accurately recorded.** Route A (founder-run SQL) was selected when this plan was written, and the founder deployment guide (`FOUNDER-DEPLOYMENT-GUIDE.md`) was prepared for it; **Route A was never used**. The founder subsequently authorized **Route B** (delegated execution through the Secure Vault) for the schema deployment, and Route B is the route that was actually executed. Any future `functions.sql` deployment requires its own authorization and route decision.

**Out of scope for this plan:** the old Oregon project (untouched and excluded), Vercel deployment (**not authorized and not required** for this stage — the checks run against a local build pointed at staging), any public/production launch.


## Hosted schema deployment — DEMONSTRATED (2026-12-26)

Recorded from the execution's actual API outputs (summary: `hosted-schema-deployment-2026-12-26.md`; raw responses: `hosted-schema-deployment-raw-2026-12-26.md`):

- **Target:** project ref `kqppimoybwxbvuzxrdkz`, name `outtonight`, region **`ca-central-1` (Management API verified)**, status ACTIVE_HEALTHY, database **PostgreSQL 17.12**. Identity was verified via the Management API before any SQL ran. The Oregon project was not accessed (the execution token was scoped to this single project).
- **File:** `supabase/schema.sql`, source commit `e159ec5649b352596bed9d09b438377e8d92d32a`, 586 lines, SHA-256 `a47d6d2a17fcb509cfd2419653220a54c9b8650b0e3afd610f11f2f7b8e7ab12`.
- **Execution:** Route B (Secure Vault, project-scoped token, surrogate exchange — token never visible to the agent), one execution via `POST /v1/projects/{ref}/database/query` at **2026-12-26T17:20:18Z**, HTTP 201. That endpoint is documented by Supabase as **experimental / Beta**; it performed exactly as specified.
- **Six structural checks — all demonstrated on the hosted project:** 18 expected tables; RLS `true` on 18/18; extensions pgcrypto 1.3 + pg_trgm 1.6; the five schema functions; the six schema triggers on their tables; the ten named indexes.
- **Cleanup:** the temporary token was deleted by the founder (founder-reported); a subsequent authentication attempt returned **HTTP 401 "Invalid access token"** (observed), proving the stored credential is dead.
- **Scope boundary:** `supabase/functions.sql` was **not** executed. Schema deployment and its six structural checks are marked **demonstrated**; the hosted Supabase verification item as a whole is **not** complete — the functions deployment and the hosted function/permission checks remain outstanding, as do the live authentication round-trip and Google OAuth verification. **The final QA gate remains NOT COMPLETE on exactly those three items.** *(Superseded in part by the following section: `functions.sql` has since been deployed and verified under separate authorization. The gate remains NOT COMPLETE on the live authentication round-trip and Google OAuth verification.)*

## Hosted functions deployment — DEMONSTRATED (2026-12-26)

Recorded from the execution's actual API outputs (summary: `hosted-functions-deployment-2026-12-26.md`; raw responses: `hosted-functions-deployment-raw-2026-12-26.md`):

- **Target:** project ref `kqppimoybwxbvuzxrdkz`, name `outtonight`, region **`ca-central-1` (Management API verified)**, status ACTIVE_HEALTHY, database **PostgreSQL 17.12**. Identity was verified via the Management API (HTTP 200) before any SQL ran. The Oregon project was not accessed (the execution token was scoped to this single project). The previous deployment's token had been revoked and was not reused; a fresh project-scoped token was issued for this task through the Secure Vault after its scope was disclosed.
- **File:** `supabase/functions.sql`, source commit `e159ec5649b352596bed9d09b438377e8d92d32a`, 243 lines, SHA-256 `9bfc57b63dce04b14043066f058916639a3b859be4022aa1f3112b0070adb374` — verified from the exact committed bytes before submission. `schema.sql` was not re-executed; its hash is unchanged.
- **Execution:** Route B (Secure Vault, project-scoped token, surrogate exchange — token never visible to the agent), one execution via `POST /v1/projects/{ref}/database/query` at **2026-12-26T18:06:25Z**, HTTP 201. That endpoint is documented by Supabase as **experimental / Beta**.
- **Verification checks A–E — all demonstrated on the hosted project:** (A) exactly the 13 expected public functions; (B) `prosecdef = true` for 12 functions, `false` only for `set_updated_at`, and the pinned empty `search_path` on all 13; (C) exactly one trigger — `on_auth_user_created` on `auth.users` calling `public.handle_new_user`; (D) the exact seven-RPC EXECUTE matrix (`create_room` anon `false` / authenticated `true`; the other six anon `true` / authenticated `true` — the six anonymous grants are intentional, enforced internally by token checks); (E) the full 42-row grant listing via `aclexplode`, matching the frozen SQL, with no client-role EXECUTE on `handle_new_user`, `protect_profile_role`, or `set_updated_at`. No failures or discrepancies.
- **Cleanup:** the founder deleted the temporary token in his dashboard (founder-reported, confirmed by the founder); a follow-up identity request with the stored credential at 2026-12-26T18:14:30Z returned **HTTP 401 "Invalid access token"** (observed; recorded in the raw evidence file, §8), proving the stored credential is dead.
- **Scope boundary:** this task deployed `functions.sql` and ran the five read-only checks only. No users were created, no authentication was tested, Google OAuth was not configured or tested, and no hosted behavioural or room-lifecycle tests were run. **The final QA gate remains NOT COMPLETE** — the remaining items are the live authentication round-trip and Google OAuth verification, each awaiting its own founder authorization.
