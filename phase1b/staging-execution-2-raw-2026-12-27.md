# OutTonight — Staging Run 2: Raw Execution Companion

**Date:** 2026-12-27 (America/Toronto) · Companion to `staging-execution-2-2026-12-27.md`
Metadata only: statuses, counts, field names, and timestamps. No credential values, authorization codes, cookie values, full authentication URLs, or raw platform logs appear in this file. Session times are Eastern (EST) as recorded during execution.

## Credential and identity checks

| Time (EST) | Check | Result |
|---|---|---|
| ~01:57 | Netlify stored credential (old connector) → `GET /api/v1/user` | HTTP 401 "Access Denied" (revoked run-1 PAT still stored; entries not landing) |
| ~01:58 | New connector `custom.netlify-api` registered; credential entered; `GET /api/v1/user` | **HTTP 200** — authenticates; account email and name matched the expected account |
| ~01:58 | Supabase stored credential → `GET /v1/projects` | 1 project visible: the Canadian project (mis-scoped token #2) — stopped before any use |
| ~02:01 | Same check after founder revoked the mis-scoped token | HTTP 401 "Invalid access token" — revocation verified |
| ~02:02 | Founder pasted a token in chat (second paste of the night) | Not used, not stored; flagged for revocation |
| ~02:08 | Supabase stored credential → `GET /v1/projects` | 1 project visible: `outtonight` (Canadian) — token scoped to the wrong project again; stopped |
| ~02:10 | Supabase stored credential → `GET /v1/projects` after correct entry | **Exactly 1 project: `outtonight-staging-2`, ref `gplyrdszqdscerntetsr`, ca-central-1, ACTIVE_HEALTHY** |
| ~02:10 | `GET /v1/projects/gplyrdszqdscerntetsr` (identity) | HTTP 200 — name, region, org `cxiiqtmdipdbvtikmajt`, PostgreSQL 17.12 confirmed |

## Database deployment and verification (staging project only)

| Step | Result |
|---|---|
| `POST` query endpoint with `schema.sql` (frozen extract) | HTTP 201, `[]` — applied once |
| `POST` query endpoint with `functions.sql` (frozen extract) | HTTP 201, `[]` — applied once, immediately after |
| Tables / RLS | 18 tables, `relrowsecurity` true on 18 |
| Extensions | pgcrypto 1.3, pg_trgm 1.6 |
| Expected functions present (by name) | 13 of 13 |
| SECURITY DEFINER / pinned `search_path` | 12 `prosecdef=true` (exception: `set_updated_at`); 13 with `proconfig = ["search_path=\"\""]` |
| ACL rows across the 13 functions (`aclexplode`) | 42 |
| Grant matrix (`has_function_privilege`) | `create_room`: anon=false, authenticated=true; `join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `rotate_room_code`, `get_room_state`: anon=true, authenticated=true |
| `on_auth_user_created` trigger (auth schema) | 1 |

## Netlify site and configuration

| Step | Result |
|---|---|
| `POST /api/v1/sites` name `outtonight-staging-2` | HTTP 201 — id `2e26b960-b117-4445-84e9-2c3642e10321` |
| Site read-back | `sso_login=true` (inherited account default) |
| `PUT` site `sso_login=false` (this site only) | HTTP 200; recheck `sso_login=false` |
| `GET /v1/projects/{ref}/api-keys` | HTTP 200 — anon key obtained in-process, never printed |
| Env POST with `scopes` field | HTTP 403 — "Upgrade your Netlify account to set specific scopes" |
| Env POST without `scopes` (account-scoped route) | HTTP 201 — keys: `NODE_VERSION`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `NEXT_PUBLIC_SUPABASE_URL` |
| Env read-back (names only) | All three keys present |
| Auth config `PATCH /v1/projects/{ref}/config/auth` | HTTP 200 |
| Auth config read-back | `site_url` = staging origin; allowlist = 2 entries, backslash count per entry = 1; `external_google_enabled=false`; `mailer_autoconfirm=false` |

## Deployment

| Step | Result |
|---|---|
| `npm ci` in clean export | Exit 0 (435 packages) |
| CLI deploy attempt 1 | Exit 1 — `EPERM: operation not permitted, chown '…/.config/netlify/config.json.tmp-…'` (local HOME quirk) |
| CLI deploy attempt 2 (run-local HOME) | **Exit 0** |
| Production URL | https://outtonight-staging-2.netlify.app |
| Unique deploy URL | https://6b30bae2cda75a645489edb2--outtonight-staging-2.netlify.app |
| Build packaging lines | `___netlify-server-handler/___netlify-server-handler.mjs` (Functions bundling); `___netlify-edge-handler-node-middleware` (Edge Functions bundling) |

## Phase A probes (deployed site)

| Probe | Result |
|---|---|
| `GET /en` | 200, 36,694 bytes |
| `GET /fr` | 200, 37,031 bytes |
| `GET /en/discover` | 404 (no such route in the app source: `[locale]` children are account, category, event, room, rooms, search, page) |
| `GET /en/definitely-not-a-page` | 404, default Next.js page |
| `POST /api/rooms` (no auth, `{}`) | 401, body exactly `{"error":"authentication_required"}` |
| `GET /auth/callback` | 307, `Location` = staging origin + `/en/account?auth_error=sign_in_failed` |
| `GET /auth/callback?code=<canary>&locale=fr` | 307, `Location` = staging origin + `/fr/account?auth_error=sign_in_failed`; canary string present in `Location`: **false** |
| Ref scan, `/en` HTML + 11 chunks | Canadian ref hits: 0 · staging ref hits: 0 (client bundle loads on interactive pages) |
| Ref scan, `/en/account` HTML + 13 chunks | Canadian ref hits: 0 · staging ref hits: 1 (configured Supabase URL in the client bundle) |
| Ref scan, `/en/rooms` HTML + 12 chunks | Canadian ref hits: 0 · staging ref hits: 0 |

Canary: 64-character synthetic value generated for this run only, stored in the run directory during execution and deleted with it at teardown. It was never a real credential.

## Phase A2 log-access attempts

| Attempt | Result |
|---|---|
| CLI `logs:function` / `logs:edge --help` | `logs:function` deprecated in favour of unified `netlify logs`; historical mode supports `--since`/`--until`, `--source functions|edge-functions`, per-function filters, `--json` |
| `netlify logs` (unlinked) | Error: "You must link a project before viewing logs" |
| `netlify logs` with `NETLIFY_SITE_ID` env | Same error |
| `netlify link --id <site_id>` (local export tree only) | Exit 0 — "Linked to outtonight-staging-2" |
| `netlify logs --source functions --function ___netlify-server-handler --since 2026-12-27T07:05:00Z --until 2026-12-27T07:40:00Z --json` | Exit 1 — "Failed to fetch logs: 401 Unauthorized" |
| Same, `--source edge-functions` | Exit 1 — same 401 |
| CLI `--debug` (function logs) | Request line shows `GET https://analytics.services.netlify.com/v2/sites/<site_id>/function_logs/___netlify-server-handler?from=1798355100000&to=1798357200000` → `401 Unauthorized` |
| CLI bundled source | Edge endpoint pattern: `/v2/sites/{site_id}/edge_function_logs` on the same analytics host |
| Direct request to the function-logs endpoint with the vault credential (host `analytics.services.netlify.com`) | HTTP 401 — the credential's registered hosts cover `api.netlify.com` only |

Analysis discipline: the log-analysis pipeline reported counts, field names, and boolean presence checks only; it never printed raw lines. It received zero lines because every fetch failed at authentication.

## Teardown (2026-12-27, ~02:38 EST)

| Step | Result |
|---|---|
| Netlify `DELETE /api/v1/sites/2e26b960-b117-4445-84e9-2c3642e10321` | Completed (empty success body; the helper's JSON parser raised on the empty body — deletion itself confirmed by the two independent checks below) |
| Netlify `GET` site by exact ID | **HTTP 404**, all site fields null |
| `GET https://outtonight-staging-2.netlify.app/en` | **HTTP 404** — Netlify "Not Found" page (request ID `01MAV6ZNFQEHYFA89SJ2CXB0WR`); the application is no longer served |
| Supabase identity guard (exact ref) | HTTP 200 — ref `gplyrdszqdscerntetsr`, name `outtonight-staging-2`, ca-central-1 (exact match before deletion) |
| Supabase `DELETE /v1/projects/gplyrdszqdscerntetsr` | **HTTP 200** — body echoes the deleted project: internal id 77355667, ref and name exact |
| Supabase identity re-check (exact ref) | **HTTP 403** — the project can no longer be resolved by the project-scoped token (same post-deletion pattern as run 1) |
| Local run directory | `~/workspace/outtonight/staging-run-2-2026-12-27/` deleted in full; verified absent. No `/tmp` run artifacts existed. No browser state was created in this run (Phase B never started) |

## Closing verification (2026-12-27, ~02:45–02:47 EST)

| Check | Before revocation | After founder revocation |
|---|---|---|
| Netlify credential → `GET /api/v1/user` | HTTP 200 (still active) | **HTTP 401** — revoked, verified |
| Supabase staging-2 token → `GET /v1/projects/gplyrdszqdscerntetsr` | HTTP 404 "Resource has been removed" (token authenticating; project gone) | **HTTP 401** "Invalid access token" — revoked, verified |

The operational record for staging run 2 is closed with these two verifications.

## Still outstanding (unchanged)

- Contents of Netlify's retained logs for the Phase A window — **undetermined** (see the Phase A2 section of the main report). The Phase A2 BLOCKED verdict, the NOT DEMONSTRATED authentication round-trip, and the open final QA gate are preserved.
