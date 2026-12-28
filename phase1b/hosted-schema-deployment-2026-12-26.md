# Hosted Schema Deployment — Evidence Report (2026-12-26)
## Route B (delegated execution via Secure Vault) · schema.sql ONLY · functions.sql NOT deployed

**Target project — identity verified before execution**
- Method: Supabase Management API, `GET /v1/projects/kqppimoybwxbvuzxrdkz`, authenticated with a founder-issued, **project-scoped** access token held in the Secure Vault (surrogate exchange; the token value was never visible to the agent, and appears nowhere in this report, the repositories, logs, or chat).
- API response: ref `kqppimoybwxbvuzxrdkz`, name `outtonight`, **region `ca-central-1` (now API-verified, previously founder-stated)**, status `ACTIVE_HEALTHY`, database PostgreSQL 17.12.
- The old Oregon project was not accessed; the token was scoped to this single project, and every request path named only this ref.
- History note: a first token attempt failed the identity check with HTTP 403 (`project_admin_read` missing — the token had been created with the "No access" preset). No SQL was executed with it. The founder replaced it with the project-scoped token above, after which the identity check returned HTTP 200.

**Frozen file executed**
- `supabase/schema.sql` from commit `e159ec5649b352596bed9d09b438377e8d92d32a`, extracted from the git object store (exact bytes), 586 lines, SHA-256 `a47d6d2a17fcb509cfd2419653220a54c9b8650b0e3afd610f11f2f7b8e7ab12` — matches the deployment manifest.
- Execution: single `POST /v1/projects/kqppimoybwxbvuzxrdkz/database/query` at **2026-12-26T17:20:18Z**, HTTP 201, executed **exactly once**, unedited. No other SQL was run against the project except the six read-only checks below. (Supabase documents this query endpoint as **experimental / Beta** in its Management API reference; it performed exactly as specified here. Raw API responses for every call in this report are preserved verbatim in `hosted-schema-deployment-raw-2026-12-26.md`, which also distinguishes directly observed outputs from founder-reported items.)

**Step 2 verification — actual hosted results (all six checks PASS)**
- (a) Tables: **18/18** — affiliate_clicks, categories, category_mappings, event_duplicates, event_sources, event_verifications, events, group_sessions, ingestion_runs, invitations, profiles, room_options, room_participants, saved_events, user_preferences, venue_external_ids, venues, votes.
- (b) RLS: **18/18 rows with relrowsecurity = true**.
- (c) Extensions: **pgcrypto 1.3** and **pg_trgm 1.6** present.
- (d) Schema functions: **5/5** — current_profile_role, is_admin, is_editor_or_admin, protect_profile_role, set_updated_at.
- (e) Triggers: **6/6** — events_set_updated_at (events), profiles_protect_role (profiles), profiles_set_updated_at (profiles), user_preferences_set_updated_at (user_preferences), venues_set_updated_at (venues), votes_set_updated_at (votes).
- (f) Named indexes: **10/10** — affiliate_clicks_event_time, category_mappings_unique_nullsafe, event_duplicates_pair_normalized, event_verifications_event, events_category_starts, events_starts_at, events_title_trgm, events_venue, room_one_organizer, venues_name_trgm.

**Discrepancies:** none. **Limitations:** the hosted database runs PostgreSQL 17 while the local battery ran on PostgreSQL 16; the schema deployed and verified cleanly on 17. Hosted *behavioural* verification (RLS policies in action, RPC surface, auth) is not covered by this report — it belongs to the functions deployment and later checks.

**Credential cleanup:** CONFIRMED 2026-12-26T17:29:35Z — the founder deleted the temporary token (`outtonight-schema-deploy-temp`) in the Supabase dashboard, and a follow-up identity call with the stored vault credential returned **HTTP 401 "Invalid access token"**, proving the token is dead. The vault entry now holds an invalidated value only. The project's normal API keys were never touched. The token reached the API only through the Secure Vault surrogate exchange; the agent never held its value. A search of both repositories finds no token value or fragment (`sbp_` sweep, 2026-12-26), and no token value appears in this report or the raw evidence file. No broader claim is made about systems outside the two repositories and this session's own tooling.

**Gate status after this report:** the final Phase 1B QA gate remains **NOT COMPLETE**. Item 1 (hosted Supabase verification) is **partially demonstrated**: schema half deployed and verified; `functions.sql` deployment and hosted function/permission verification still require separate founder authorization. Items 2 (live auth round-trip) and 3 (Google OAuth) remain undemonstrated.
