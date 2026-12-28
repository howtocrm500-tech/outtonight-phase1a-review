# Staging Run 3 — Execution Evidence (2026-12-27/28)

Plan: Staging Run 2 Plan v4 + Amendment 1 (founder-operated Phase A2), incl. §5.1 as clarified by Amendment 1.1. Deploy source: `main` @ `187ef289ce36c10ff11733b5f71d5ce00d909d57`.

**Outcome: Phase A PASS · Phase A2 BLOCKED (exposure demonstrated on the Observability surface) · Phase B NOT STARTED · Teardown COMPLETE · Credentials revoked and verified.**

## 1. Source and frozen SQL

- `origin/main` verified exactly at the pinned commit before any resource work; independent preflight review returned PASS ("PREFLIGHT PARTIAL — NO BLOCKER IDENTIFIED").
- Frozen SQL extracted from the pinned commit and hash-verified at extraction: `supabase/schema.sql` SHA-256 `a47d6d2a17fcb509cfd2419653220a54c9b8650b0e3afd610f11f2f7b8e7ab12`; `supabase/functions.sql` SHA-256 `9bfc57b63dce04b14043066f058916639a3b859be4022aa1f3112b0070adb374`.

## 2. Identity gates

- §5.1 check 1: founder confirmed credit-based Free-plan Observability eligibility at account level (eligibility only).
- Supabase credential saw exactly one project: `outtonight-staging-3`, ref `pqbgfasmqrccqrowzmph`, ca-central-1, ACTIVE_HEALTHY. Netlify credential: account check HTTP 200 (founder's account). Run 2 credentials re-verified revoked (HTTP 401 each) during preflight. No credential values appear in this evidence.

## 3. Configuration

- Netlify site `outtonight-staging-3` (id `addc9f82-e208-48ce-a5c8-da1c9c9cc25c`); site-only SSO disabled; env set before build (staging Supabase URL, staging anon key — never printed or logged, `NODE_VERSION=22`; no service-role key; `OUTTONIGHT_LOCAL_DEMO` unset).
- Supabase auth config read-back: site URL = the staging origin; redirect allowlist = the two escaped callback patterns (one backslash each); Google disabled; autoconfirm disabled.

## 4. Database — PASS

Frozen SQL applied once each (HTTP 201). Verification: 18/18 tables, RLS 18/18; pgcrypto 1.3, pg_trgm 1.6; exactly the 13 expected functions; 12 SECURITY DEFINER; all 13 `search_path` pinned; 42 ACL rows; grant matrix exact (`create_room` authenticated + service_role only; six room RPCs anon + authenticated + service_role); one `on_auth_user_created` trigger.

## 5. Deployment — PASS

Clean `git archive` export; minimal `netlify.toml` in the export only; `npm ci` clean; CLI `deploy --build --prod` exit 0. Production URL `https://outtonight-staging-3.netlify.app`; deploy ID `6b31e3cf8abafbfd626a0bdd`; adapter mapping re-confirmed (Function `___netlify-server-handler` by API read-back; Edge Function `___netlify-edge-handler-node-middleware` in deploy output).

## 6. Phase A smoke — PASS

- `/en` 200; `/fr` 200.
- Unauthenticated `POST /api/rooms` → 401 `{"error":"authentication_required"}`.
- No-code callback → 307 to `/en/account?auth_error=sign_in_failed`; request ID `01MAXG12NGF98WDASXGVYXMNPQ`; 2026-12-28T04:55:03Z.
- Canary callback (synthetic 64-character value, never recorded here) → 307 to `/fr/account?auth_error=sign_in_failed`; canary absent from the Location header; request ID `01MAXG13H07DS0T6NG09W4T0D9`; 2026-12-28T04:55:04Z.
- Project isolation: Canadian project ref 0 hits across served HTML and all fetched JS chunks; staging ref present in the client bundle.

## 7. Phase A2 — BLOCKED (founder-operated)

- §5.1 check 2 passed before any callback traffic: the founder opened the new site's Observability request-level view; accessible, no paywall.
- Founder-reported findings (Observability): the callback requests appear in the request-level records; the canary callback request is listed with the complete callback URL — including the full code query value — visible in the record; query parameters are visible in the records; the records sufficed for a confident assessment.
- Under the Amendment 1 interpretation, a query value retained and visible in request-level records is exposure. Exposure is demonstrated on this surface, so the gate is BLOCKED regardless of the other two surfaces. No exposure conclusion is softened by the teardown: the finding concerns Netlify's retained records, which outlive the site.
- The founder pasted raw request-list extracts into the chat during inspection, contrary to the metadata-only rule; no canary value, callback URL, code, or raw log record was copied into this evidence or any repository.

## 8. Phase B — NOT STARTED

No authentication email sent; no magic link clicked; no session created. The live authentication round-trip remains NOT DEMONSTRATED.

## 9. Teardown — COMPLETE

- Netlify site deleted: GET exact ID → 404; URL serves Netlify Not Found.
- Supabase staging-3 project deleted under an exact-ref guard: DELETE → HTTP 200, identity echoed (internal id 77567765); re-check → HTTP 403.
- Local run directory deleted in full. The Canadian and Oregon projects were not accessed or modified.

## 10. Credential revocation — verified

Founder revoked both Run 3 credentials; Muse verified afterwards: Netlify → HTTP 401 on `GET /api/v1/user`; Supabase → HTTP 401 "Invalid access token" on `GET /v1/projects`.

## 11. Open items

Live authentication round-trip NOT DEMONSTRATED; Google OAuth NOT DEMONSTRATED; final QA gate OPEN. On Netlify as observed, request-level records retain full callback URLs in plain view, so no real magic-link code should transit this callback until that retention is demonstrably prevented or safely redacted, or the hosting/log posture changes.
