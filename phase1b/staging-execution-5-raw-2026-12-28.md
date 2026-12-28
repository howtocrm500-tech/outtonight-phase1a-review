# OutTonight — Staging Execution 5 Raw Companion (2026-12-28)

Sanitized operational facts only. No canary value (none was ever
created), no request URL or query string, no credential value, no raw
log record.

- Baseline commit: `ca79170eff7907ffa86055805419f1a8fe25c669` (PR #7,
  branch `staging/cloudflare-opennext-run5`, base `main` @
  `187ef289ce36c10ff11733b5f71d5ce00d909d57`).
- Local validation (frozen commit): npm ci PASS; schema PASS; lint PASS;
  tsc PASS; tests 53/53 PASS; OpenNext build PASS. Supabase env: none.
- Cloudflare account: `11d28c02f9887edd0b5f77db7873e73e` (Free).
- Token: first vault entry failed (stored credential remained the
  revoked Run 4 token, verified 401); founder retry landed a new active
  token, ID `89137375091f18e5b5cd9d065219526a`. Scope check: zones list
  returned full zone details (Zone Read confirmed); founder accepted the
  broader scope in-run ("just go ahead with it", 2026-12-28). One
  read-only GET /zones was made for that check; no further Zone calls.
- Pre-deploy inventory: zero Workers on the account.
- Worker: `outtonight-staging-5`, id
  `b4507fcd73cc4c69b04fe74bcb68f485`, created 2026-12-28T08:15:13Z,
  deployed_on 2026-12-28T08:15:28Z, Version ID
  `e40ae49d-7383-43ad-a343-efc901fbe8c5`, endpoint
  `https://outtonight-staging-5.sabir-0899.workers.dev`.
- Gate 1 read-backs: redact_query_string=true; logs enabled /
  invocation_logs=true / persist=true / sampling 1; traces disabled;
  issues disabled; logpush=false; tail_consumers []; tags [];
  references all empty; subdomain.previews_enabled=false; Previews list
  total_count 0 (single page).
- Account observability: GET config → datasets []; GET datasets →
  [agents]; dataset-config and effective-config for cloudflare-workers →
  404 "Unknown dataset".
- Members: exactly 1 human member (the founder).
- GATE 1 GO issued by the founder 2026-12-28 after the §7.4 correction.
- Baseline: GraphQL workersInvocationsAdaptive sum, window from
  2026-12-28T08:15:00Z, observed ~08:24Z: requests 1, errors 0.
  Claude-sent requests: 0. Founder-sent requests: 0.
- Anomaly lookup (telemetry query API, allowlist reduction): 1 event —
  2026-12-28T08:15:31.5Z, fetch, GET, outcome ok, status 307, version
  e40ae49d…, path field null, search field absent, stored URL has no
  query delimiter (length 52). Source: UNKNOWN. Rule C applied.
- Abort ordered by the founder 2026-12-28. Gate 2 NOT RUN; no control,
  no canary, no tail, no Live session.
- Deletion: identity re-verified (name + id match); DELETE scripts →
  HTTP 200; GET Worker → 404 code 10007; scripts list [].
- Revocation: self-revocation DELETE /user/tokens/{id} → HTTP 403
  (9109); verify after → HTTP 200 (token still active). UNRESOLVED —
  founder dashboard revocation required; closing verification to be
  appended after Muse confirms HTTP 401.
- Local cleanup: run directory, `.open-next`, `.wrangler` removed. No
  canary material ever existed. No provider-side purge attempted.
- Closing verification (2026-12-28): founder revoked the Run 5 token in
  the Cloudflare dashboard; Muse's single verify request with the
  stored credential returned HTTP 401 "Invalid API Token" (pre-revocation
  it verified 200/active). Revocation item CLOSED; Run 5 teardown
  complete.
