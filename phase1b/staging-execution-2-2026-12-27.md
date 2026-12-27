# OutTonight — Second Temporary Staging Run: Execution Evidence

**Date:** 2026-12-27 (America/Toronto)
**Plan:** Staging Run 2 Plan v4 · **Deploy source:** `main` @ `187ef289ce36c10ff11733b5f71d5ce00d909d57`
**Outcome:** Deployment and Phase A smoke PASS · **Phase A2 log-safety gate BLOCKED** · **Phase B NOT STARTED** · Teardown COMPLETE (both resources deleted and verified)
**Cost:** $0 (Supabase Free + Netlify Free)

## 1. Credential recovery (pre-execution)

- Netlify access was restored through a newly registered connector (`custom.netlify-api`); its credential authenticated (HTTP 200 on `/api/v1/user`) and Muse's Netlify tooling was rewired to it and live-verified.
- Two Secure Vault entries produced tokens scoped to the existing Canadian project. Both were caught by the pre-use identity check, never used against any project, and revoked by the founder (revocation of the first verified by Muse: the stored credential returned HTTP 401).
- Two tokens pasted into chat during the incident were never used, stored, copied, or tested. The founder confirmed on 2026-12-27 that both have been revoked in Supabase.
- The founder created the new project `outtonight-staging-2`; a token scoped to that project only was then entered through the Secure Vault and verified from Muse's side before any use.

## 2. Identity gate — PASS

The stored Supabase token saw exactly one project, confirmed by a direct identity read before any modification:

| Field | Value |
|---|---|
| Name | `outtonight-staging-2` |
| Ref | `gplyrdszqdscerntetsr` |
| Region | ca-central-1 (Canada Central) |
| Status | ACTIVE_HEALTHY |
| PostgreSQL | 17.12 |
| Organization | `cxiiqtmdipdbvtikmajt` |

The Canadian project and the Oregon project were not modified at any point in this run.

## 3. Database deployment — PASS

Frozen SQL extracts (byte-identical to the frozen SHA-256 hashes) applied once each to the staging project: `schema.sql` → HTTP 201, `[]`; `functions.sql` → HTTP 201, `[]`. Verification with actual rows: 18/18 tables with the exact expected names; RLS enabled 18/18; extensions pgcrypto 1.3 / pg_trgm 1.6; exactly the 13 expected functions; 12 SECURITY DEFINER (only `set_updated_at` is not); all 13 with `search_path` pinned to `""`; 42 ACL rows across the 13; grant matrix exact (`create_room`: authenticated + service_role only; the other six room RPCs: anon + authenticated + service_role); exactly one `on_auth_user_created` trigger. (Count queries were scoped to the expected function names; unscoped counts also return extension-installed functions, which is expected on a fresh project.)

## 4. Netlify site and configuration — PASS

- Site `outtonight-staging-2`, id `2e26b960-b117-4445-84e9-2c3642e10321`, https://outtonight-staging-2.netlify.app, Free plan, no Git connection.
- The site inherited the account's default SSO login protection; it was disabled for this site only (account default untouched); recheck confirmed `sso_login=false`.
- Environment variables set before build and read back by name only: `NEXT_PUBLIC_SUPABASE_URL` (staging-2 URL), `NEXT_PUBLIC_SUPABASE_ANON_KEY` (staging anon key; never printed or logged), `NODE_VERSION=22`. `OUTTONIGHT_LOCAL_DEMO` unset; no service-role key anywhere. Netlify Free rejects per-variable scopes (HTTP 403, "Upgrade your Netlify account to set specific scopes"), so the variables were set without the scopes field — the Free-plan form of the same configuration.
- Supabase auth configuration (staging project only), set and read back: `site_url = https://outtonight-staging-2.netlify.app`; `uri_allow_list` = exactly the two escaped callback patterns (`…/auth/callback\?locale=en`, `…/auth/callback\?locale=fr`), each containing exactly one backslash (verified by direct count); `external_email_enabled=true`, `external_google_enabled=false`, `mailer_autoconfirm=false`, `disable_signup=false`.

## 5. Deployment — PASS

Clean `git archive` export of `187ef289…`; minimal `netlify.toml` in the export only; `npm ci` exit 0; Netlify CLI `deploy --build --prod` exit 0. A first attempt failed on a local CLI config-file permission error (`EPERM … chown` under the default HOME) and was retried with a run-local HOME; no platform or code issue. Production URL: https://outtonight-staging-2.netlify.app · Unique deploy URL: https://6b30bae2cda75a645489edb2--outtonight-staging-2.netlify.app

Adapter mapping re-confirmed from this run's build output (Plan v4 requirement): serverless Function `___netlify-server-handler` (Route Handlers, including `/auth/callback`) plus Edge Function `___netlify-edge-handler-node-middleware` (the app's proxy/middleware) — the same execution path as run 1.

## 6. Phase A smoke — PASS

| Check | Result |
|---|---|
| `GET /en` | 200 |
| `GET /fr` | 200 |
| `GET /en/discover` | 404 — correct: the app defines no such route (Discover is the locale home page); identical to baseline |
| Unknown path | 404, default Next.js page (the app ships no custom not-found page; same as run 1's recorded note) |
| `POST /api/rooms` unauthenticated | 401 `{"error":"authentication_required"}` (exact) |
| `GET /auth/callback` (no code) | 307 → `/en/account?auth_error=sign_in_failed` (the corrected strict behaviour) |
| `GET /auth/callback?code=<canary>&locale=fr` | 307 → `/fr/account?auth_error=sign_in_failed`; the canary value does not appear in the `Location` header |
| Project-ref isolation | Canadian project ref: 0 hits across served HTML and all fetched JS chunks. Staging ref: present in the account page's client bundle (the configured Supabase URL) |

## 7. Phase A2 log-safety gate — BLOCKED

- Both retained log surfaces were identified exactly: Function logs for `___netlify-server-handler` and Edge Function logs for `___netlify-edge-handler-node-middleware`. Documented retention (Netlify documentation, per Plan v4): at least 24 hours, extending to seven days on certain plans.
- The records could not be read. Netlify serves log records from a separate analytics host (`analytics.services.netlify.com`); the stored Netlify credential is registered for `api.netlify.com` only, and the credential-delivery mechanism does not extend to the analytics host. The Netlify CLI's historical log fetch and a direct request to the same endpoint both returned **HTTP 401 Unauthorized**. The same credential worked normally against `api.netlify.com` throughout this run.
- Consequently, whether the Phase A canary value, full callback URLs, or query strings appear in the retained logs is **UNDETERMINED**. The absence of readable records is not evidence that the logs are clean. No exposure conclusion could be made: both log surfaces were inaccessible, so whether the canary, full callback URLs, or query strings appear in the retained logs remains undetermined. This is not a FAIL (the prohibited exposure condition was not observed) and it cannot be a PASS (neither surface was adequately assessed).
- No raw platform logs were exported, copied, or retained. No logging settings or configurations were changed during the inspection.
- A possible unblock (founder's decision, untested): re-registering the Netlify connector with the analytics host included, followed by a fresh vault entry of the Netlify token. Reading the logs in Netlify's web dashboard would require signing in to the founder's Netlify account in a browser; no saved Netlify login exists and that step was outside the task's authorization.

Full Phase A2 report: `~/workspace/outtonight/STAGING-RUN-2-PHASE-A2-REPORT-2026-12-27.md` (founder-facing copy).

## 8. Phase B — NOT STARTED

No authentication email was sent, no link was clicked, no session was created, and no room was created. The magic-link round-trip remains **NOT DEMONSTRATED**. This run does not close the final QA gate; Google OAuth remains a separate, undemonstrated gate item.

## 9. Teardown — COMPLETE, verified

Executed 2026-12-27 under the founder's teardown instruction (Plan v4 mandatory teardown; Phase A2 BLOCKED).

- **Netlify site deleted.** `DELETE /api/v1/sites/2e26b960-b117-4445-84e9-2c3642e10321` completed (the API returns an empty success body). Independent verification: `GET` on the exact site ID returns **HTTP 404** with all site fields null, and https://outtonight-staging-2.netlify.app serves Netlify's "Not Found" page (HTTP 404) instead of the application.
- **Supabase staging project deleted.** An exact-ref identity guard was enforced immediately before deletion (ref `gplyrdszqdscerntetsr`, name `outtonight-staging-2`, ca-central-1 — exact match). `DELETE /v1/projects/gplyrdszqdscerntetsr` returned **HTTP 200** with the deleted project's identity echoed (internal id 77355667, ref and name exact). Independent verification: the identity endpoint for the exact ref no longer resolves the project (HTTP 403 — the project-scoped token's scope no longer maps to any project; the same post-deletion pattern verified in run 1). No other Supabase project was enumerated, inspected, or altered during teardown.
- **Local scratch removed.** The run directory (`~/workspace/outtonight/staging-run-2-2026-12-27/`) — clean export tree, CLI state, helper scripts, canary file, SQL extracts, build log — was deleted in full and verified absent. No raw platform logs or credentials were retained anywhere (none were ever exported).

## 10. Credential revocation status

- **Chat-pasted tokens (2):** founder-confirmed revoked in Supabase (2026-12-27). Never used or stored; not retested, per instruction.
- **Mis-scoped vault tokens (2):** revoked by the founder; the first revocation was verified by Muse (stored credential returned HTTP 401).
- **Run credentials (Netlify credential; Supabase staging-2 token):** **REVOKED AND VERIFIED — closed 2026-12-27.** The founder revoked both credentials through the provider dashboards and confirmed completion; Muse then verified each independently: the Netlify credential returns **HTTP 401** on `GET /api/v1/user`, and the Supabase token returns **HTTP 401 "Invalid access token"**. (A check run shortly before revocation showed the Netlify credential still active at HTTP 200 and the Supabase token still authenticating against the deleted project's 404 response, so the 401 results are attributable to the revocations.) With this verification, the run's operational record is closed. The unresolved authentication QA items in Sections 7–8 and 11 are unaffected and remain open.

## 11. Residual uncertainty

- The contents of Netlify's retained logs for the Phase A window were never determined (Section 7). Deleting the site does not retroactively establish anything about what the retained logs contained during the run, and no claim is made that provider-side log records were purged.
- The final QA gate remains open. Nothing in this run demonstrates the live authentication round-trip or Google OAuth.
