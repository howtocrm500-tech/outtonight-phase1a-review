# Hosted Schema Deployment — RAW API OUTPUTS (2026-12-26)
## Companion to `hosted-schema-deployment-2026-12-26.md` (the summary report)

This file preserves the **actual Management API responses as observed** during the Route B schema deployment, transcribed verbatim from the tool outputs of the executing session. It is distinct from the summary report: nothing here is paraphrased, and any item that rests on the founder's report rather than direct observation is labelled **[founder-reported]**; directly observed responses are labelled **[observed]**.

**Method note [observed]:** execution used `POST /v1/projects/{ref}/database/query` on the Supabase Management API. Supabase's own reference documents this endpoint as **experimental / Beta** ("This is an experimental endpoint. It is subject to change or removal in future versions… This endpoint is currently in its Beta stage." — supabase.com/docs/reference/api/v1-run-a-query). It performed exactly as specified for this deployment; the Beta status is recorded because it is a property of the route, and a future deployment may prefer a non-Beta route.

### 1. First identity attempt — under-scoped token [observed]
`GET /v1/projects/kqppimoybwxbvuzxrdkz` → HTTP 403
```json
{"message": "Missing required permission(s): project_admin_read", "error": {"missing_permissions": ["project_admin_read"]}}
```
No SQL was executed with that token. The founder replaced it with a project-scoped token (Project group: Admin; Database group: full; scoped to this single project).

### 2. Project identity — verified before execution [observed]
`GET /v1/projects/kqppimoybwxbvuzxrdkz` → HTTP 200
```json
{
  "id": "kqppimoybwxbvuzxrdkz",
  "ref": "kqppimoybwxbvuzxrdkz",
  "organization_id": "cxiiqtmdipdbvtikmajt",
  "organization_slug": "cxiiqtmdipdbvtikmajt",
  "name": "outtonight",
  "region": "ca-central-1",
  "created_at": "2026-12-25T00:44:55.56646Z",
  "status": "ACTIVE_HEALTHY",
  "database": {
    "host": "db.kqppimoybwxbvuzxrdkz.supabase.co",
    "version": "17.12.0.012",
    "postgres_engine": "17",
    "release_channel": "ga"
  }
}
```
Region `ca-central-1` and PostgreSQL **17.12** are from this response (API-verified, not founder-stated).

### 3. Schema execution [observed]
`POST /v1/projects/kqppimoybwxbvuzxrdkz/database/query` with the full frozen `supabase/schema.sql` (commit `e159ec5649b352596bed9d09b438377e8d92d32a`, 586 lines, SHA-256 `a47d6d2a17fcb509cfd2419653220a54c9b8650b0e3afd610f11f2f7b8e7ab12`) at **2026-12-26T17:20:18Z** → HTTP 201
```json
[]
```
Executed exactly once. (An empty array is the endpoint's normal response to DDL with no result rows.)

### 4. Step 2 verification — actual result rows [observed]
**(a) Tables** → HTTP 201, 18 rows: `affiliate_clicks, categories, category_mappings, event_duplicates, event_sources, event_verifications, events, group_sessions, ingestion_runs, invitations, profiles, room_options, room_participants, saved_events, user_preferences, venue_external_ids, venues, votes`

**(b) RLS** → HTTP 201, 18 rows, every row `"relrowsecurity": true` (affiliate_clicks, categories, category_mappings, event_duplicates, event_sources, event_verifications, events, group_sessions, ingestion_runs, invitations, profiles, room_options, room_participants, saved_events, user_preferences, venue_external_ids, venues, votes).

**(c) Extensions** → HTTP 201, 2 rows:
```json
[{"extname": "pg_trgm", "extversion": "1.6"}, {"extname": "pgcrypto", "extversion": "1.3"}]
```

**(d) Schema functions** → HTTP 201, 5 rows: `current_profile_role, is_admin, is_editor_or_admin, protect_profile_role, set_updated_at`

**(e) Triggers** → HTTP 201, 6 rows:
```json
[{"tgname": "events_set_updated_at", "on_table": "events"},
 {"tgname": "profiles_protect_role", "on_table": "profiles"},
 {"tgname": "profiles_set_updated_at", "on_table": "profiles"},
 {"tgname": "user_preferences_set_updated_at", "on_table": "user_preferences"},
 {"tgname": "venues_set_updated_at", "on_table": "venues"},
 {"tgname": "votes_set_updated_at", "on_table": "votes"}]
```

**(f) Named indexes** → HTTP 201, 10 rows: `affiliate_clicks_event_time, category_mappings_unique_nullsafe, event_duplicates_pair_normalized, event_verifications_event, events_category_starts, events_starts_at, events_title_trgm, events_venue, room_one_organizer, venues_name_trgm`

### 5. Token cleanup
- **[founder-reported]** The founder deleted the temporary token `outtonight-schema-deploy-temp` in the Supabase dashboard (the token row, showing "Last used 9 minutes ago" after the deployment, was seen in a founder-supplied screenshot immediately before deletion; the founder then confirmed "done").
- **[observed]** Follow-up identity call with the stored vault credential at 2026-12-26T17:29:35Z → HTTP 401:
```json
{"message": "Invalid access token"}
```
The stored credential is thereby proven dead. No token value, fragment, or other secret appears in this file or the summary report.
