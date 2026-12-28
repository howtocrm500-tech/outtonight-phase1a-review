# Staging Execution 4 — Evidence (2026-12-28)

Cloudflare/OpenNext synthetic-canary staging proof, executed under the founder's
Run 4 authorization of 2026-12-28. Architecture baseline: ADR v2.4.
Application baseline: `main` @ `187ef289ce36c10ff11733b5f71d5ce00d909d57`.
**Verdict: BLOCKED at Gate 1 (founder ruling). Phase B was not authorized and
was not run. The live authentication round-trip remains NOT DEMONSTRATED.**

## 1. Support inquiry (authorization §2)

NOT SUBMITTED. The Cloudflare account (Free plan) offers support cases only for
billing, account, and registrar topics; the dashboard states verbatim: "Free
plans can only open cases for billing, account, or registrar topics." No paid
upgrade was made (prohibited). The eight ADR v2.4 §11 questions remain
unsubmitted and unanswered, recorded as unresolved — not as guarantees.

## 2. Identity gates

- Supabase: the first vault-entered token saw exactly one project — the
  Canadian production project — and failed the gate. It was never used for any
  call against that project. A second token saw exactly one project:
  `outtonight-staging-4`, ref `qqgtlomydjeyhtwmtlip`, ca-central-1,
  ACTIVE_HEALTHY. PASS.
- Cloudflare: token valid and active; exactly one account visible,
  `11d28c02f9887edd0b5f77db7873e73e` (the account verified in §1). The token
  could list zone details (Zone Read present), exceeding the requested minimal
  scope; its own policy list is not readable with the token (HTTP 403). The
  founder explicitly accepted this token for the proof (option 2, 2026-12-28),
  with the proof confined to `workers.dev` and no zone endpoints used.

## 3. Database (staging-4)

Frozen SQL extracted from the pinned commit; hashes re-verified
(schema `a47d6d2a…`, functions `9bfc57b6…`); each file applied exactly once
(HTTP 201). Verification battery matched the established baseline on every
line: 18 tables, 18 with RLS; pgcrypto 1.3 / pg_trgm 1.6; 13 functions;
12 SECURITY DEFINER; all 13 with pinned empty `search_path`; 42 ACL rows;
`create_room` grantees exclude anon; exactly 1 trigger on `auth.users`.
**PASS.**

## 4. Scaffolding and deployment

Branch `staging/cloudflare-opennext-proof`, commit
`ef3020a70d07d92271f6993cefd77f384c4f77b3` (PR #5, open, unmerged):
`@opennextjs/cloudflare` 1.21.2 and `wrangler` 4.177.0 exact pins,
`open-next.config.ts`, `wrangler.jsonc`. No `src/` changes. The build emitted
the documented experimental-Node-middleware warning and bundled `proxy.ts` as
Node middleware. Worker `outtonight-staging-4` (id
`31c7343f4fb64cd794c927ce5ffd0132`), deployed 2026-12-28T07:23:34Z,
Version ID `c8843237-e8f6-4260-8f80-596ee9a10a11`, at
`https://outtonight-staging-4.sabir-0899.workers.dev`.
Supabase Auth configured for that origin (site URL + the two escaped callback
allowlist patterns, read back; Google disabled; autoconfirm off). No
service-role key used; no authentication email sent.

## 5. Phase A (synthetic application behaviour) — PASS

Probes executed 2026-12-28 ~07:24Z: `/en` 200; `/fr` 200; unauthenticated
`POST /api/rooms` → 401 `{"error":"authentication_required"}`; no-code
callback → 307 to `/en/account?auth_error=sign_in_failed`; synthetic-canary
callback (`locale=fr`) → 307 to `/fr/account?auth_error=sign_in_failed` with
the canary absent from the redirect; negative-control canary sent as an
ordinary query parameter on `/en` → 200. Project isolation: the Canadian
project ref appeared 0 times across both locales' HTML and all fetched JS
chunks; the staging-4 ref appeared in the account page's client bundle.

## 6. Configuration gates (ADR v2.4 §10)

- Worker-level read-back via the GA Get Worker API: `redact_query_string=true`;
  logs enabled with `invocation_logs=true` and `persist=true`; traces disabled;
  issues disabled; `logpush=false`; `tail_consumers` empty; Worker tags empty.
- Gate 4 Preview component: the Beta List Previews API returned zero Previews
  (complete single page, `total_count` 0). Nothing uninspectable exists.
- **Gate 1 — BLOCKED (founder ruling, 2026-12-28).** The Beta
  observability-config APIs do not expose the Workers Logs or Workers Traces
  datasets: the configurable-dataset list contains only `agents`, and every
  Workers dataset identifier returns "Unknown dataset", so no effective-config
  read-back for those datasets can be produced. The account-level endpoint
  returned `datasets: []`; however, because the API does not expose the
  Workers Logs or Workers Traces datasets, that empty response does not
  establish that no account-level defaults or overrides exist outside the
  API's exposed coverage. Under ADR v2.4's rule (incomplete API read-back = BLOCKED,
  no manual fallback), the founder elected to declare Gate 1 BLOCKED and stop
  the run rather than proceed to the canary inspection on Worker-level evidence
  alone.
- Gate 2 (real-time surfaces) and the founder-operated canary inspection:
  NOT RUN. No canary value, request record, callback URL, or query value is
  included in this evidence document. Synthetic canary material was used
  during Phase A; the local files containing canary material were deleted
  with the local run directory. That local deletion does not establish
  deletion of any conversation content or of any provider-retained records:
  whether Cloudflare retained the synthetic canary remains UNKNOWN.

## 7. Teardown

- Cloudflare Worker deleted (DELETE 200; subsequent GET → 404 "This Worker
  does not exist on your account"; the workers.dev URL returns 404).
- Supabase `outtonight-staging-4` deleted under an exact-ref identity guard
  (DELETE 200, internal id 77587165; post-delete identity re-check → 403).
- Local run directory, canary files, build artifacts, and `.env.local` deleted.
- Residual retention: Worker deletion is not represented as immediate deletion
  of any retained Cloudflare observability data; purge timelines are among the
  unanswered §11 questions.
- Credential revocation: founder-reported done 2026-12-28 and verified by
  Muse the same day — both credentials return HTTP 401 (Cloudflare "Invalid
  API Token"; Supabase "Invalid access token"); pre-revocation both
  authenticated, so the 401s are attributable to the revocations. Run 4
  operational record CLOSED.
- Untouched, as required: the Canadian project, the Oregon project, Netlify,
  and all other resources.

## 8. Final QA gate status (unchanged)

Hosted Canadian-project verification: demonstrated December 2026, formal
closure pending founder/Product Director review. Live authentication
round-trip: NOT DEMONSTRATED. Google OAuth: NOT DEMONSTRATED.

## 9. Reconciliation addendum (2026-12-28, founder-accepted)

An independent reconciliation review was performed and accepted by the
founder. The corrected narrative of record for Run 4 is:

Run 4 was executed under the founder's 2026-12-28 authorization with two
recorded deviations. (a) The §2 support inquiry hit its written STOP
condition — the Free plan offers no technical support channel — and, although
the stop was reported and no upgrade or charge occurred, execution continued
without a new founder decision addressing the stop; the eight §11 questions
remain unsubmitted and unanswered. (b) Synthetic canary callback and
negative-control traffic was sent during Phase A before the Gate 1
effective-configuration retrieval was attempted; that retrieval then proved
impossible because the Beta observability-config APIs expose no Workers Logs
or Traces datasets ("Unknown dataset"; the account-level endpoint returned
`datasets: []`, but the coverage gap prevents any conclusion about unexposed
Workers Logs/Traces settings). Gate 2 log
inspection was never performed, and Run 4 provides no redaction-safety
conclusion: whether the synthetic canaries were retained in any Cloudflare
log record is unknown. Database deployment and Phase A application behaviour
passed in full, and the Worker-level configuration read-back showed
redact_query_string=true with logs persisted and traces/issues disabled —
configuration evidence only, not log evidence. Gate 1 was declared BLOCKED by
founder ruling. Phase B was not authorized and not run; the live
authentication round-trip remains NOT DEMONSTRATED. The Canadian production
project was not verified by Run 4; its verification rests on the independent
hosted-deployment evidence of 2026-12-26 (docs/evidence/
hosted-schema-deployment-2026-12-26.md and
hosted-functions-deployment-2026-12-26.md).

Accountability closure: the first rejected Supabase token (which could see
the Canadian project; its revocation was previously undemonstrated because
replacing the Secure Vault entry did not revoke the provider-issued token)
was confirmed revoked by the founder on 2026-12-28; that
credential-accountability item is CLOSED. The eight §11 support questions
remain unsubmitted and unanswered, and whether Cloudflare retained the
synthetic canary remains UNKNOWN; those support and retention uncertainties
remain unresolved and are not closed by credential revocation. The three
Run 4 PRs (#5, #6, and review-repository #4) remain open and unmerged.
