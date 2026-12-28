# Hosted functions deployment — DEMONSTRATED (2026-12-26)

Second hosted SQL deployment for OutTonight Phase 1B, executed under separate founder authorization (Route B, delegated execution through the Secure Vault), following the hosted schema deployment recorded in `hosted-schema-deployment-2026-12-26.md`. Raw API responses: `hosted-functions-deployment-raw-2026-12-26.md`.

## Target — identity verified before execution

- Project ref `kqppimoybwxbvuzxrdkz`, name `outtonight`, region **`ca-central-1`**, status **ACTIVE_HEALTHY**, database **PostgreSQL 17.12** (17.12.0.012) — `GET /v1/projects/{ref}` returned **HTTP 200** with these values before any SQL ran.
- The Oregon project (us-west-2) was excluded and not accessed; the token was scoped to this single project.

## Credential

- Fresh temporary project-scoped token (`outtonight-functions-deploy-temp`), issued by the founder through the Secure Vault after the required scope was disclosed (Project-scoped resource access; Project group Admin — required for the identity read; Database group full — required for SQL execution and the read checks; Application services and Infrastructure: No access). The previous token had been revoked and was not reused. The token value was never visible to the agent (surrogate exchange) and appears in no file, log, or repository.
- Cleanup: the founder deleted the token after verification **[founder-reported, confirmed by the founder]**; a follow-up identity request with the stored credential at 2026-12-26T18:14:30Z returned **HTTP 401 "Invalid access token"** **[observed — recorded in the raw evidence file, §8]**, proving the stored credential is dead. The project's normal API keys were not touched.

## File executed

- `supabase/functions.sql`, source commit `e159ec5649b352596bed9d09b438377e8d92d32a`, **243 lines**, SHA-256 **`9bfc57b63dce04b14043066f058916639a3b859be4022aa1f3112b0070adb374`** — computed from the exact committed bytes and re-verified on the extracted file immediately before submission. The file was not edited, split, or reformatted.
- `supabase/schema.sql` was **not** re-executed; its hash is unchanged (`a47d6d2a17fcb509cfd2419653220a54c9b8650b0e3afd610f11f2f7b8e7ab12`).

## Execution

- **Exactly one** execution via `POST /v1/projects/kqppimoybwxbvuzxrdkz/database/query` at **2026-12-26T18:06:25Z** → **HTTP 201**, result `[]`.
- The Management API `database/query` endpoint is documented by Supabase as **experimental / Beta**; this limitation is recorded here as before.

## Hosted verification — read-only checks A–E, all matching expectations

Queries are Step 4(a)–(e) of the Founder Deployment Guide; actual returned rows are preserved in the raw evidence file.

- **A. All 13 public functions — PASS.** Exactly the 13 expected names returned: the five schema functions (`set_updated_at`, `protect_profile_role`, `current_profile_role`, `is_admin`, `is_editor_or_admin`) plus the eight functions-file functions (`create_room`, `join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `rotate_room_code`, `get_room_state`, `handle_new_user`).
- **B. Security configuration — PASS.** 13 rows: `prosecdef = true` for 12 functions, `false` only for `set_updated_at`; **all 13** carry the pinned empty search path (`proconfig = ["search_path=\"\""]`).
- **C. Authentication provisioning trigger — PASS.** Exactly one row: `on_auth_user_created` on `auth.users` calling `public.handle_new_user`. (No user was created and no sign-in was performed.)
- **D. EXECUTE privileges, seven room RPCs — PASS, exact matrix.** `create_room`: anon `false`, authenticated `true`. The other six (`join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `rotate_room_code`, `get_room_state`): anon `true`, authenticated `true`. The six anonymous grants are intentional — those functions enforce room-code / participant-token / organizer checks internally.
- **E. Full grant listing — PASS.** 42 ACL rows via `aclexplode(p.proacl)`, matching the frozen SQL exactly: client-role EXECUTE only where granted by the file (seven room RPCs per the matrix above; `current_profile_role`, `is_admin`, `is_editor_or_admin` to anon/authenticated/service_role); `handle_new_user`, `protect_profile_role`, and `set_updated_at` have **no** client-role EXECUTE (owner entry only).

No failures or discrepancies were observed in execution or in any check.

## Scope boundary

This task deployed `functions.sql` and ran the five read-only verification checks only. It did **not**: re-execute `schema.sql`; run local test SQL; create users or application data; test magic-link authentication; configure or test Google OAuth; run hosted room lifecycle or behavioural tests; or touch Vercel, deployment, Phase 2, monetization, or provider integrations.

## Gate status after this task

- Hosted Supabase verification: schema deployment + six structural checks **demonstrated** (earlier task); functions deployment + hosted function/permission checks A–E **demonstrated** (this task).
- **The final QA gate remains NOT COMPLETE** on the remaining items: live authentication round-trip and Google OAuth verification. No gate item is marked complete by this document alone; formal closure of the hosted-verification item is for the founder / Product Director review.
