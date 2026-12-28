# OutTonight — Staging Execution 5 Evidence (Cloudflare/OpenNext, 2026-12-28)

Run 5 was executed under the founder's Run 5 execution order (2026-12-28),
baseline app PR #7 at commit
`ca79170eff7907ffa86055805419f1a8fe25c669` (base `main` @
`187ef289ce36c10ff11733b5f71d5ce00d909d57`). Verdict: **BLOCKED /
ABORTED BEFORE TEST TRAFFIC.** Query-redaction behavior: **NOT
DEMONSTRATED.** Gate 2: **NOT RUN.** No Supabase project was created,
inspected, or modified in this run; the application was built with no
Supabase environment values (its designed unconfigured path).

## 1. Preflight and local validation (rerun from the frozen commit)

- PR #7 verified open and unmerged, head exactly `ca79170…`, base
  `187ef289…`, exactly the five approved files changed vs `main`.
- Local validation from the frozen commit: `npm ci` PASS; Wrangler
  4.177.0 config-schema validation PASS; lint PASS; `tsc --noEmit` PASS;
  unit tests 53/53 PASS; OpenNext build PASS (adapter
  `@opennextjs/cloudflare` 1.21.2, Wrangler 4.177.0, exact pins).
- Pinned-source inspection confirmed the callback's designed
  `not_configured` path when no Supabase env values are present.

## 2. Credential record

- The Secure Vault capture failed once (the stored credential remained the
  revoked Run 4 token; Muse verified HTTP 401 from its side and
  stopped). The founder chose one retry; the new token landed and
  verified active (new token ID), seeing exactly the one expected account
  (`11d28c02f9887edd0b5f77db7873e73e`).
- Scope check: the token could list zone details (Zone Read present),
  broader than the order specified. Execution STOPPED at that gate; the
  founder explicitly accepted this token's scope for Run 5 ("just go
  ahead with it", 2026-12-28). Deviation recorded.
- One Zone endpoint was queried read-only (GET /zones) during that scope
  verification, despite the order's no-Zone-endpoint restriction.
  Deviation recorded unsoftened. No further Zone endpoint calls were
  made.
- The token's full policy list was never enumerated; its permission set
  beyond demonstrated operations is UNKNOWN (see the Gate 1 report §7.4
  correction, summarized in §4 below).

## 3. Deployment

- Pre-deployment inventory: the account held zero Workers;
  `outtonight-staging-5` did not exist.
- Deployed from the exact frozen commit (HEAD verified immediately
  before deploy): Worker `outtonight-staging-5`, id
  `b4507fcd73cc4c69b04fe74bcb68f485`, created 2026-12-28T08:15:13Z,
  deployed 2026-12-28T08:15:28Z, Version ID
  `e40ae49d-7383-43ad-a343-efc901fbe8c5`, endpoint
  `https://outtonight-staging-5.sabir-0899.workers.dev`.

## 4. Gate 1 (configuration evidence) — PASS, with one accepted limitation

- Worker read-back (GA Get Worker API): `redact_query_string=true`;
  observability enabled; logs enabled, `head_sampling_rate=1`,
  invocation logs enabled, persist enabled; traces disabled; issues
  disabled; `logpush=false`; no tail consumers; no tags; no domains,
  routes, or unexpected bindings.
- Preview controls, each verified separately: `preview_urls: false` in
  the deployed configuration; API read-back
  `subdomain.previews_enabled=false` (contrast Run 4: `true`); no Builds
  configuration exists (deployed via Wrangler/API, no Git-linked build);
  Preview listing fully paginated, zero resources.
- Account-level observability API limitation (accepted for this
  experiment, recorded without overclaiming): account config returned
  `datasets: []`; the dataset list exposed only `agents`; Workers
  Logs/Traces dataset-config and effective-config reads returned 404
  "Unknown dataset". No effective-config result was fabricated, and no
  conclusion was drawn about settings outside the API's exposed
  coverage.
- Access inventory (as corrected by the founder's §7.4 addendum): the
  account has exactly one human member (the founder); the Run 5 API
  token is a separate machine-access principal whose confirmed
  permissions are those demonstrated in §2/§3/§4 of this evidence, with
  Zone Read confirmed and the remainder of its policy set not
  established.
- No test request, probe, or canary was sent during deployment or
  Gate 1.
- The founder reviewed the Gate 1 report (including the §7.4 correction)
  and issued GATE 1 GO on 2026-12-28.

## 5. Pre-Gate-2 baseline and anomaly investigation

- Pre-test invocation baseline (aggregate GraphQL
  workersInvocationsAdaptive sum, filtered to this script, window from
  2026-12-28T08:15:00Z, observed 2026-12-28 ~08:24Z): **requests 1,
  errors 0.** Muse had sent zero requests; the founder had sent zero
  requests. Under §6 of the execution order, Gate 2 stopped for founder
  review.
- Founder-ordered read-only historical investigation (persistent Workers
  Logs via the telemetry query API — the dataset the dashboard Query
  Builder reads — with a local field-allowlist reduction; no URL, query
  value, header, or IP retrieved into any report):
  - Exactly one invocation record found, corroborating the baseline.
  - Timestamp 2026-12-28T08:15:31.5Z — 3.2 seconds after deployment
    completed. Type fetch; method GET; outcome ok; response status 307;
    Worker version `e40ae49d…` (the Run 5 deploy).
  - The record's path field was not populated (null); the path is not
    directly observed.
  - The record's `search` field was absent, and the stored request URL
    contained no query delimiter (its length matches the Worker root
    URL). **No query string was present in that invocation; no query
    value was exposed in the retrieved record.**
  - Source classification: **UNKNOWN.** The permitted metadata is
    consistent with a deploy-time platform probe but does not identify
    the requester; no probe is asserted.
- Decision rule applied: Rule C (record found, no query value visible,
  source remains unknown). The founder then ordered the abort.

## 6. Abort and teardown

- Gate 2: NOT RUN. No Dashboard Live session, no `wrangler tail`, no
  `cf observability tail`, no control request, no canary request. No
  founder- or Claude-generated request was ever sent to the Worker.
- Worker deletion: identity re-verified immediately before deletion
  (name `outtonight-staging-5`, id `b4507fcd73cc4c69b04fe74bcb68f485`,
  version `e40ae49d…`); DELETE returned HTTP 200; post-deletion GET
  returned 404 (code 10007, "This Worker does not exist on your
  account"); the account's script list is empty. No other Worker or
  resource was deleted or modified.
- Credential revocation: **UNRESOLVED at the time of this record.** A
  token self-revocation attempt via the API returned HTTP 403 (the token
  lacks API Tokens Write permission); the token still authenticates.
  Revocation requires the founder's action in the Cloudflare dashboard,
  after which Muse will verify the expected HTTP 401 and append the
  closing verification. Teardown is therefore NOT claimed complete.
- Local cleanup: the local run directory (launcher, run-local HOME,
  scratch files), the app tree's `.open-next` and `.wrangler` build
  artifacts were removed; no synthetic canary material was ever created
  in this run. Local cleanup does not delete Cloudflare-retained logs;
  no provider-side log purge was attempted. Whether Cloudflare retained
  the unexplained invocation's record, and for how long, is governed by
  the unresolved ADR §11 retention questions.
- Run 4 evidence was not rewritten or amended. PR #7 was not merged; no
  approval review was submitted.

## 7. Final state

- Run 5 verdict: **BLOCKED / ABORTED BEFORE TEST TRAFFIC.**
- Query-redaction behavior on Cloudflare: **NOT DEMONSTRATED** (the
  persistent Workers Logs surface was shown to record invocations for
  this Worker, but no synthetic query value was ever sent, so no
  redaction behavior was tested).
- The eight ADR v2.4 §11 Cloudflare questions remain unsubmitted and
  unanswered.
- Final QA gate: OPEN. Live authentication round-trip and Google OAuth
  remain NOT DEMONSTRATED.

## 8. Closing verification — credential revocation (2026-12-28)

The founder revoked the Run 5 Cloudflare API token in the Cloudflare
dashboard and confirmed the revocation. Muse then performed a single
token verification request using the stored Secure Vault credential
(value never exposed): **HTTP 401, "Invalid API Token."** Before the
revocation the same credential verified HTTP 200 / active, so the 401 is
attributable to the revocation. The unresolved credential item in §6 is
therefore closed, and Run 5 teardown is complete: Worker deleted and
absence verified, token revoked and 401-verified, local cleanup done.
No other provider operation was performed for this verification.
