# OutTonight — Option 1 Temporary Staging Execution Report

**Date:** 2026-12-26 (execution window 2026-12-27T04:29Z – 05:05Z)
**Authorization:** Founder, one-time, in the "Outonight" conversation — Option 1 under `STAGING-DEPLOYMENT-PLAN-V4-2026-12-26.md`.
**Baseline:** app commit `f4420469ac553703d5495bd3adec40c4bad741af`; frozen SQL hashes re-verified before use (schema `a47d6d2a…7b8e7ab12`, functions `9bfc57b6…02adb374`).
**Cost:** $0. Netlify Free + Supabase Free throughout; no payment, upgrade, or paid feature at any point.
**Raw evidence:** `docs/evidence/staging-execution-raw-2026-12-26.md`.

## Outcome in one line

The staging deployment worked and passed the full nine-item smoke gate; the database deployment reproduced the verified baseline exactly; **the magic-link round-trip is NOT DEMONSTRATED** — the deployed callback behaviour diverges from the local baseline and no session was created. The run stopped at that point, per protocol. All staging resources were torn down and their deletion verified.

## Phase results

### Phase 1 — Safety and identity: PASS
Pinned commit and both frozen SQL hashes verified from the pinned commit's exact bytes. Both PRs confirmed open and unmerged. The temporary token exposed during the December auth preflight was already revoked (proven by HTTP 401 on 2026-12-27T03:07:18Z) and was not reused. All credentials for this run moved through the Secure Vault only; none were requested or accepted in chat.

### Phase 2 — Isolated resources: PASS
- Supabase staging project (founder-created): name `outtonight-staging`, ref `ieikvsnpjgyjbeazaylu`, region **ca-central-1**, PostgreSQL 17.12, status ACTIVE_HEALTHY. The project-scoped token issued for this run could see **only** this project.
- Netlify site: `outtonight-staging`, id `e15cdd11-ad57-464c-9b25-859e1c606a73`, origin `https://outtonight-staging.netlify.app`. No Git integration.
- The existing Canadian project (`kqppimoybwxbvuzxrdkz`) was not modified or deployed to. The restricted Oregon project was not inspected, paused, deleted, modified, or repurposed.

### Phase 3 — Database deployment: PASS
Frozen `schema.sql` executed exactly once (2026-12-27T04:29:34Z, HTTP 201, result `[]`), then frozen `functions.sql` exactly once (04:29:38Z, HTTP 201, result `[]`). Verification against the staging project, all with actual rows: **18/18 tables** (exact expected names); **RLS enabled 18/18**; extensions pgcrypto 1.3 and pg_trgm 1.6; **13/13 public functions**; SECURITY DEFINER on 12 of 13 (only `set_updated_at` excepted, as designed); `search_path=""` on all 13; **6/6 public triggers** on the correct tables; `on_auth_user_created` trigger on `auth.users` → `public.handle_new_user`; **10/10 named indexes** from the frozen SQL; **42 ACL rows**; grant matrix exact (`create_room` → authenticated + service_role, anon excluded; the other six room RPCs → anon + authenticated + service_role; no client-role EXECUTE on `handle_new_user`, `protect_profile_role`, or `set_updated_at`).

### Phase 4 — Auth and hosting configuration: PASS
- Netlify env vars set before build and confirmed by key read-back: `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` for the **staging** project only; `NODE_VERSION=22`; `OUTTONIGHT_LOCAL_DEMO` unset; no service-role key anywhere.
- Staging auth config (verified by read-back): Site URL `https://outtonight-staging.netlify.app`; redirect allowlist exactly `https://outtonight-staging.netlify.app/auth/callback\?locale=en` and `https://outtonight-staging.netlify.app/auth/callback\?locale=fr` (stored backslash count verified directly: one per pattern); email enabled; Google disabled; `mailer_autoconfirm=false`.
- Configuration note: the new site inherited the Netlify account's default SSO login protection (all pages returned Netlify's login wall, HTTP 401). Login protection was disabled **for this site only**, as the authorization requires a publicly reachable staging deployment; the account-level default was not changed.
- Credential note: the first staging token lacked two Application-services permissions (`api_gateway_keys_read`, `auth_config_read` — the setup recipe carried over from the database-only deployments set that group to No access). The founder issued a replacement token with those rows added (API keys Read only, API key secrets Read only, Auth config Read and write); all subsequent calls succeeded. Both tokens are temporary and are revoked at teardown (see Phase 8).

### Adapter / runtime evidence (from the build)
Netlify Next.js Runtime **@netlify/plugin-nextjs v5.16.13** (auto-installed, unpinned) packaged the pinned app as **1 Node server function** (`___netlify-server-handler`) plus the middleware as an edge handler (`___netlify-edge-handler-node-middleware`, "Next.js Middleware Handler") whose manifest preserves the app's `proxy.ts` matcher verbatim, including the `api|trpc|_next|_vercel` and file-extension exclusions. The Next.js 16 `proxy.ts` runtime mapping is therefore **demonstrated at the packaging level** by this build, and its routing behaviour was exercised by the smoke gate. Build completed in 1m 56s; deploy live at the staging origin.

### Phase 5 — Smoke gate: 9/9 PASS
1. English route: `/` → 307 → `/en`; `/en/search` 200. **PASS**
2. French route: `/fr/search` 200 with French content. **PASS**
3. Locale redirects/deep links: `/search` → 307 → `/en/search`; no loops; consistent with the local baseline. **PASS**
4. 404 behaviour: `/en/<nonexistent>` and `/fr/<nonexistent>` → HTTP 404 served by the app. Note: the pinned app ships no custom not-found page, so both locales show the Next.js default 404 page — identical to the local baseline. **PASS (baseline behaviour; the feasibility matrix's phrase "localized 404" is corrected by this evidence — the app has no localized 404 page to serve.)**
5. Account forms: `/en/account` and `/fr/account` render the email field, "Send magic link" / "Envoyer le lien magique", and the (unused) Google button. **PASS**
6. Callback routes: `/auth/callback?locale=en` → 307 → `/en/account`; `?locale=fr` → `/fr/account`; no 404, host error, or loop. **PASS as specified** (the query-preservation divergence below was identified later, during Phase 6 diagnosis).
7. Unauthenticated `POST /api/rooms` → HTTP 401 `{"error":"authentication_required"}`. **PASS**
8. Demo banner: "Demo data" (EN) and "Données de démonstration — événements fictifs" (FR) rendered. **PASS**
9. No Canadian-project exposure: zero occurrences of the Canadian ref or URL in served HTML and in all fetched JS chunks; the only Supabase URL present is the staging project's. **PASS**

### Phase 6 — Magic-link round-trip (A–K): NOT DEMONSTRATED — stopped per protocol
- **A. Request from the app:** demonstrated. A browser submitted the sign-in form for the approved test mailbox (`howtocrm500@gmail.com`) at the staging origin; the app responded "Check your email for the sign-in link."
- **B. Delivery confirmed from the actual inbox:** demonstrated. The email (from `Supabase Auth <noreply@mail.app.supabase.io>`, subject "Confirm your email address") was present in the mailbox, sent 2026-12-27T04:53:50Z; the staging `auth.users` row was created 04:53:49Z.
- **C. Link completion:** partially demonstrated. The link's `redirect_to` was exactly the allowlisted staging callback (`/auth/callback?locale=en`), and the verify endpoint consumed it: `email_confirmed_at` was set (2026-12-27T05:01:12Z). The browser landed on `/en/account`.
- **D. Browser session recognized:** **FAILED.** The account page rendered the signed-out form — no "Signed in as" text, no Sign out control, no error.
- **E. Server-side session:** **FAILED.** `auth.sessions` count = 0 and `last_sign_in_at` is null. No session was ever created, so the code exchange did not complete.
- **F. Auth user exists:** demonstrated (the row from step B).
- **G. Profile created by trigger:** demonstrated — exactly one profile row.
- **H. Role exactly `user`:** demonstrated — the profile's role is `user`; no elevation.
- **I. Authenticated behaviour available:** NOT DEMONSTRATED (no session existed to test with). Unauthenticated restriction was demonstrated (smoke item 7).
- **J/K. Sign out through the app; session invalidated server-side:** NOT DEMONSTRATED (no session existed).

**Diagnosis (observed facts; no repair attempted).** On the staging deployment, `GET /auth/callback?code=<any value>&locale=en` returns `307` to `/en/account?code=<same value>&locale=en` — the original query string is preserved. The identical request against the same pinned commit built and served locally with the standard Next.js server returns the callback handler's own redirect, `307` to `/en/account` **without** any query string (the handler builds a fresh URL per its source). The deployed callback response therefore does not match the handler's response shape, and the exchange did not produce a session. Whether the divergence sits in the adapter's middleware/edge handling of the route is **not established** by this evidence; what is established is the behavioural divergence from the local baseline and the absence of any created session.

Per the authorization, the run stopped here: **no second authentication email was sent, no application code or configuration was changed, no provider was switched, and no workaround was attempted.** A fix — whether in adapter configuration or application code — requires separate authorization and re-review. The founder and Product Director will review this evidence independently; this report does not close the final QA gate.

### Phase 7 — Evidence: PASS
This report and the raw evidence file were added on the existing PR branches only (app repo `docs/evidence/`, mirrored in the review repo under `phase1b/`). No application source was changed, neither PR was merged, and nothing was pushed to `main`. No credentials, keys, tokens, cookies, or magic links appear in any evidence file (the build log was scanned before inclusion).

### Phase 8 — Teardown: resources verified deleted; credential revocation is a founder action (pending)
- Netlify site deleted; verification: site GET returns 404 and the staging URL returns Netlify's site-not-found page. **Verified.**
- Staging Supabase project deleted via the Management API (HTTP 200); verification: the run token's project list is empty and the identity call on the staging ref fails. **Verified.**
- Local cleanup: the archive export, build artifacts, temporary scripts, browser window, and the local saved copy of the sign-in email were removed; a scan confirms no magic-link token remains in the workspace mail folder or the run directory. **Verified.**
- Temporary credentials: the two Supabase staging tokens and the Netlify personal access token can only be revoked by the founder in his dashboards (neither API exposes self-revocation). Revocation was requested in the execution report message; once the founder confirms, invalidation will be verified by HTTP 401 checks, as in previous rounds. **Status at report time: PENDING FOUNDER ACTION.**
- The existing Canadian project and the restricted Oregon project were not touched at any stage.
