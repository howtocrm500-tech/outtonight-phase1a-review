# Staging Execution 4 — Raw Companion (2026-12-28)

Identifiers and observed values only. No credential values, canary values,
request records, callback URLs, or query values are recorded here.

## Baseline

- app `origin/main`: `187ef289ce36c10ff11733b5f71d5ce00d909d57`
- schema.sql SHA-256: `a47d6d2a17fcb509cfd2419653220a54c9b8650b0e3afd610f11f2f7b8e7ab12`
- functions.sql SHA-256: `9bfc57b63dce04b14043066f058916639a3b859be4022aa1f3112b0070adb374`
- scaffolding branch: `staging/cloudflare-opennext-proof`
- scaffolding commit: `ef3020a70d07d92271f6993cefd77f384c4f77b3`
- scaffolding PR: app repo #5 (open, unmerged)
- adapter: `@opennextjs/cloudflare` 1.21.2 (exact); wrangler 4.177.0 (exact)

## Accounts and resources

- Cloudflare account id: `11d28c02f9887edd0b5f77db7873e73e` (Free plan)
- workers.dev subdomain: `sabir-0899`
- Cloudflare token verify: HTTP 200, status active, token id
  `723895084fbb5349b508d23ccec4d851`
- token-detail read: HTTP 403 (code 9109) — policy list not readable
- zones list: HTTP 200 (zone details returned — Zone Read present)
- Supabase staging-4 ref: `qqgtlomydjeyhtwmtlip` (ca-central-1, org
  `cxiiqtmdipdbvtikmajt`); first entered token saw only the Canadian project
  (gate fail, unused)
- Worker name: `outtonight-staging-4`; worker id
  `31c7343f4fb64cd794c927ce5ffd0132`; script tag
  `31c7343f4fb64cd794c927ce5ffd0132`
- Worker created_on: 2026-12-28T07:23:20.247753Z; deployed_on:
  2026-12-28T07:23:34.243081Z; Version ID `c8843237-e8f6-4260-8f80-596ee9a10a11`
- Worker URL: `https://outtonight-staging-4.sabir-0899.workers.dev`

## Database verification (staging-4)

- schema.sql apply: HTTP 201 `[]`; functions.sql apply: HTTP 201 `[]`
- tables 18; rls_tables 18; functions 13; secdef 12; pinned search_path 13;
  auth_triggers 1; acl_rows 42
- create_room grantees: authenticated, postgres, service_role (no anon)
- extensions: pgcrypto 1.3, pg_trgm 1.6

## Auth config (staging-4, read back after PATCH 200)

- site_url: `https://outtonight-staging-4.sabir-0899.workers.dev`
- uri_allow_list: the two callback patterns for that origin with
  `locale=en` / `locale=fr`, each with exactly one literal backslash before
  the `?` (shown doubled in JSON output by escaping)
- external_google_enabled: false; mailer_autoconfirm: false

## Phase A probes (~2026-12-28T07:24Z)

- GET /en → 200; GET /fr → 200
- POST /api/rooms (no auth) → 401 `{"error":"authentication_required"}`
- GET /auth/callback (no code) → 307,
  Location `/en/account?auth_error=sign_in_failed`
- GET /auth/callback?code=<canary>&locale=fr → 307,
  Location `/fr/account?auth_error=sign_in_failed` (canary absent)
- GET /en?probe=<control canary> → 200
- isolation: Canadian ref hits 0 (HTML en/fr, 11 landing chunks, 13 account
  chunks); staging-4 ref hits 1 chunk (account bundle)

## Configuration read-backs

- GA Get Worker: observability.enabled true; redact_query_string true;
  logs {enabled true, invocation_logs true, persist true,
  head_sampling_rate 1}; traces {enabled false, persist true};
  issues {enabled false}; logpush false; tail_consumers []; tags [];
  subdomain.enabled true; previews_enabled true
- List Previews (Beta): result [], total_count 0, one page
- GET observability/config: result.datasets []
- GET observability/datasets: one dataset only — `agents`
- GET observability/config/datasets/{cloudflare-workers | workers-logs |
  workers-traces}: HTTP 404 "Unknown dataset" (each)
- GET observability/config/effective?dataset=cloudflare-workers&resource=
  outtonight-staging-4: HTTP 404 "Unknown dataset"

## Teardown

- DELETE Worker script: HTTP 200; GET Worker after: HTTP 404 (code 10007);
  GET worker URL /en: HTTP 404
- Supabase pre-delete identity GET: 200 (ref/name/region matched);
  DELETE: HTTP 200, internal id 77587165; post-delete GET: HTTP 403
- Local run directory and canary files: deleted
- Credential revocation: founder-reported done 2026-12-28; Muse verified
  the same day — Cloudflare token verify HTTP 401 "Invalid API Token";
  Supabase project list HTTP 401 "Invalid access token". Pre-revocation both
  credentials authenticated (Cloudflare verify 200/active; Supabase list 200),
  so the 401s are attributable to the revocations. Run 4 operational record
  CLOSED.
- Reconciliation addendum published 2026-12-28 after founder acceptance;
  first rejected Supabase token confirmed revoked by the founder the same
  day (founder-reported; the token value was never available to Muse).
  That credential-accountability item is closed. The eight §11 support
  questions remain unsubmitted and unanswered, and whether Cloudflare
  retained the synthetic canary remains UNKNOWN; those uncertainties remain
  unresolved.
