# Staging Run 3 — Raw Check Outputs (companion, 2026-12-27/28)

Metadata and counts only. No credential values, no canary value, no full callback URLs, no raw log records.

## Preflight

- `git rev-parse origin/main` → `187ef289ce36c10ff11733b5f71d5ce00d909d57`
- `sha256sum` on the commit-extracted files → schema `a47d6d2a…e7ab12` (full hash in the main evidence), functions `9bfc57b6…adb374`
- Run 2 Netlify credential check → HTTP 401 · Run 2 Supabase token check → HTTP 401

## Identity gates

- Supabase `GET /v1/projects` → HTTP 200, exactly one project: ref `pqbgfasmqrccqrowzmph`, name `outtonight-staging-3`, region `ca-central-1`, status `ACTIVE_HEALTHY`, organization `cxiiqtmdipdbvtikmajt`
- Netlify `GET /api/v1/user` → HTTP 200 (founder's account)

## Database

- `exec-file schema.sql` → HTTP 201, result `[]`
- `exec-file functions.sql` → HTTP 201, result `[]`
- Tables/RLS/extensions query → `tables=18, rls_tables=18, extensions="pgcrypto 1.3, pg_trgm 1.6"`
- Functions query → `fn_count=13, secdef=12, pinned=13`
- ACL/trigger query → `acl_rows=42, auth_triggers=1`
- Grant matrix query → `create_room`: authenticated, postgres, service_role · `add_room_option`, `cast_vote`, `get_room_state`, `join_room`, `pick_winner`, `rotate_room_code`: anon, authenticated, postgres, service_role

## Netlify site and configuration

- `create-site outtonight-staging-3` → HTTP 201, id `addc9f82-e208-48ce-a5c8-da1c9c9cc25c`
- SSO update → HTTP 200, `sso_login=false`
- Env provisioning → HTTP 201, keys set: `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `NEXT_PUBLIC_SUPABASE_URL`, `NODE_VERSION`
- Auth config set → HTTP 200; read-back → site_url = staging origin; allowlist = two escaped callback patterns; `external_google_enabled=false`; `mailer_autoconfirm=false`

## Deployment

- CLI `deploy --build --prod` → exit 0; production URL `https://outtonight-staging-3.netlify.app`; unique deploy URL host prefix `6b31e3cf8abafbfd626a0bdd`; build time 1m 25.5s
- `GET /api/v1/sites/{id}/functions` → HTTP 200; function name `___netlify-server-handler` (Next.js Server Handler, `@netlify/plugin-nextjs@5.16.13`)

## Phase A probes

- `GET /en` → 200 · `GET /fr` → 200
- `POST /api/rooms` (no auth) → 401, body `{"error":"authentication_required"}`
- `GET /auth/callback?locale=en` → 307, Location path `/en/account?auth_error=sign_in_failed`, `X-Nf-Request-Id: 01MAXG12NGF98WDASXGVYXMNPQ`, server Date 2026-12-28T04:55:04Z (probe window 04:55:02.998Z–04:55:03.957Z)
- `GET /auth/callback?code=<canary>&locale=fr` → 307, Location path `/fr/account?auth_error=sign_in_failed` (canary absent from Location), `X-Nf-Request-Id: 01MAXG13H07DS0T6NG09W4T0D9`, server Date 2026-12-28T04:55:05Z (probe window 04:55:03.958Z–04:55:04.796Z)
- Isolation check: 2 HTML pages + 13 JS chunks fetched; Canadian ref hits `0`; staging ref hits `1`

## Phase A2 (founder-reported, Observability)

- §5.1 check 2: page accessible before callback traffic (founder-confirmed in the dashboard)
- Canary callback request located in the request-level records with the complete callback URL, including the full code query value, visible in the record → exposure demonstrated → BLOCKED

## Teardown

- Netlify `GET /api/v1/sites/{id}` after deletion → HTTP 404; site URL serves Netlify Not Found
- Supabase pre-delete identity → HTTP 200 (ref and name matched the guard); `DELETE /v1/projects/{ref}` → HTTP 200, internal id `77567765`; post-delete identity → HTTP 403
- Local run directory removed; `ls` confirms absence

## Revocation verification (2026-12-28, after founder revocation)

- Netlify `GET /api/v1/user` → HTTP 401
- Supabase `GET /v1/projects` → HTTP 401, body message "Invalid access token"
