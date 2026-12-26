# OutTonight — Founder Deployment Guide (Route A: founder-run SQL)
## Status: PREPARED — NOT YET AUTHORIZED FOR EXECUTION. SQL execution begins only on the founder's explicit approval of the finalized deployment manifest.

**Target — read this first**
- Project: OutTonight staging — Reference ID `kqppimoybwxbvuzxrdkz`, Canada Central (ca-central-1), URL `https://kqppimoybwxbvuzxrdkz.supabase.co`
- ⚠️ An older **Oregon (us-west-2)** project exists in the same account. It is excluded. Never run anything in it.
- You execute both files yourself in the Supabase SQL Editor. Muse holds no project credentials and cannot run, see, or verify anything inside your dashboard — your Step 2 and Step 4 results are the evidence.

**The frozen files** (private repo `howtocrm500-tech/outtonight-app`, source commit `e159ec5649b352596bed9d09b438377e8d92d32a` for both)

| # | File | Lines | SHA-256 |
|---|---|---|---|
| 1 | `supabase/schema.sql` | 586 | `a47d6d2a17fcb509cfd2419653220a54c9b8650b0e3afd610f11f2f7b8e7ab12` |
| 2 | `supabase/functions.sql` | 243 | `9bfc57b63dce04b14043066f058916639a3b859be4022aa1f3112b0070adb374` |

If a file's content ever differs from these hashes, STOP — it is not the tested file.

## Verify the files before you paste them (Windows PowerShell)
Do this once, before Step 1. It proves the file on your machine is byte-identical to the tested file.

```powershell
Invoke-WebRequest "https://raw.githubusercontent.com/howtocrm500-tech/outtonight-app/e159ec5649b352596bed9d09b438377e8d92d32a/supabase/schema.sql" -OutFile "$env:USERPROFILE\Downloads\schema.sql"
Get-FileHash "$env:USERPROFILE\Downloads\schema.sql" -Algorithm SHA256

Invoke-WebRequest "https://raw.githubusercontent.com/howtocrm500-tech/outtonight-app/e159ec5649b352596bed9d09b438377e8d92d32a/supabase/functions.sql" -OutFile "$env:USERPROFILE\Downloads\functions.sql"
Get-FileHash "$env:USERPROFILE\Downloads\functions.sql" -Algorithm SHA256
```

Expected `Hash` values (Get-FileHash prints uppercase; the comparison is case-insensitive):
- `schema.sql` → `A47D6D2A17FCB509CFD2419653220A54C9B8650B0E3AFD610F11F2F7B8E7AB12`
- `functions.sql` → `9BFC57B63DCE04B14043066F058916639A3B859BE4022AA1F3112B0070ADB374`

**If either hash differs, STOP** — do not paste that file anywhere; report the mismatch.
*Private-repo note:* the repository is private, so the download commands above may return a 404 instead of the file. If that happens, open the pinned link in Step 1 / Step 3 in your signed-in browser, choose **Raw**, save the file, and run the same `Get-FileHash` command on the saved file. Either way, paste the SQL Editor content from the **verified** file (open it, select all, copy).

---

## Step 0 — Verify target identity
1. Open the Supabase dashboard and select the project.
2. Go to **Project Settings → General** and confirm the **Reference ID** reads exactly: `kqppimoybwxbvuzxrdkz`
3. If it shows anything else — in particular the Oregon project — **STOP**. Do not execute anything anywhere.

## Step 1 — Deploy `schema.sql`
**Retrieve the exact file:** open
`https://github.com/howtocrm500-tech/outtonight-app/blob/e159ec5649b352596bed9d09b438377e8d92d32a/supabase/schema.sql`
(the commit is pinned in the URL, so you are looking at the frozen version) → **Raw** → select all → copy.

1. In the target project's **SQL Editor**, open a new query, paste the complete file, and **Run** it **once, in full**.
2. **Expected results:** the run completes with no errors, and the project now has: **18 public tables** with **RLS enabled on all 18**; extensions **pgcrypto** and **pg_trgm** enabled; **5 public functions** from this file (`set_updated_at`, `protect_profile_role`, `current_profile_role`, `is_admin`, `is_editor_or_admin`).
3. **Any SQL error = STOP.** Note the exact error message. Do **not** re-run the file — its table creations are not repeat-safe; a partial run must be diagnosed first. Report the error before doing anything else.

## Step 2 — Verify the schema deployment (read-only)
Run each query below in the SQL Editor. These queries only read system catalogues; they change nothing.

**(a) All 18 tables** — expect exactly these 18 names:
```sql
select tablename from pg_tables where schemaname = 'public' order by 1;
```
`affiliate_clicks, categories, category_mappings, event_duplicates, event_sources, event_verifications, events, group_sessions, ingestion_runs, invitations, profiles, room_options, room_participants, saved_events, user_preferences, venue_external_ids, venues, votes`

**(b) RLS on every table** — expect 18 rows, every `relrowsecurity` = `true`:
```sql
select relname, relrowsecurity from pg_class
where relnamespace = 'public'::regnamespace and relkind = 'r' order by 1;
```

**(c) Both extensions** — expect 2 rows:
```sql
select extname from pg_extension where extname in ('pgcrypto', 'pg_trgm') order by 1;
```

**(d) The 5 schema functions** — expect 5 rows:
```sql
select proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and proname in ('set_updated_at','protect_profile_role','current_profile_role','is_admin','is_editor_or_admin')
order by 1;
```

**(e) Triggers** — expect 6 rows with these names:
```sql
select t.tgname, c.relname as on_table
from pg_trigger t
join pg_class c on c.oid = t.tgrelid
join pg_namespace n on n.oid = c.relnamespace
where not t.tgisinternal
  and n.nspname = 'public'
  and c.relname in ('venues','events','profiles','user_preferences','votes')
order by 1;
```
`events_set_updated_at, profiles_protect_role, profiles_set_updated_at, user_preferences_set_updated_at, venues_set_updated_at, votes_set_updated_at`

**(f) Indexes** — expect **exactly 10 rows**, the explicitly created indexes:
```sql
select indexname from pg_indexes
where schemaname = 'public'
  and indexname in ('affiliate_clicks_event_time','category_mappings_unique_nullsafe','event_duplicates_pair_normalized','event_verifications_event','events_category_starts','events_starts_at','events_title_trgm','events_venue','room_one_organizer','venues_name_trgm')
order by 1;
```
*Optional, for the record* — every public index (this returns more than 10: indexes backing primary keys and unique constraints also exist, which is expected and fine):
```sql
select indexname from pg_indexes where schemaname = 'public' order by 1;
```

**Then STOP and report the Step 2 results. Proceed to Step 3 only after this verification is confirmed.**

## Step 3 — Deploy `functions.sql` (only after Step 2 is confirmed)
**Retrieve the exact file:** open
`https://github.com/howtocrm500-tech/outtonight-app/blob/e159ec5649b352596bed9d09b438377e8d92d32a/supabase/functions.sql`
→ **Raw** → select all → copy.

1. New SQL Editor query, paste the complete file, **Run once, in full**.
2. **Expected results:** no errors; **8 more public functions** (`create_room`, `join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `rotate_room_code`, `get_room_state`, `handle_new_user`); trigger **`on_auth_user_created`** attached to `auth.users`, so a new sign-up automatically gets a profile with role **`user`**; EXECUTE permissions exactly as frozen — in particular, **anonymous users cannot execute `create_room`** (granted to `authenticated` and `service_role` only), while the other **six** room RPCs (`join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `rotate_room_code`, `get_room_state`) are executable by anonymous guests **by design**: each one enforces its room-code, participant-token, or organizer-token check internally, so the grant is a doorway, not a bypass.
3. **Any error = STOP and diagnose.** Never blindly re-run.

## Step 4 — Verify all 13 functions and their permissions (read-only)
Successful execution alone is **not** proof of security — these checks are the proof.

**(a) All 13 public functions** — expect 13 rows (5 from `schema.sql`, 8 from `functions.sql`):
```sql
select proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and proname in ('set_updated_at','protect_profile_role','current_profile_role','is_admin','is_editor_or_admin',
                  'create_room','join_room','add_room_option','cast_vote','pick_winner','rotate_room_code','get_room_state','handle_new_user')
order by 1;
```

**(b) Security configuration** — expect 13 rows. `prosecdef` must be `true` for **12** of them (all except `set_updated_at`), and every row's `proconfig` must show `search_path=""` (the pinned empty search path):
```sql
select proname, prosecdef, proconfig from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and proname in ('set_updated_at','protect_profile_role','current_profile_role','is_admin','is_editor_or_admin',
                  'create_room','join_room','add_room_option','cast_vote','pick_winner','rotate_room_code','get_room_state','handle_new_user')
order by 1;
```

**(c) The provisioning trigger** — expect 1 row, on `auth.users`:
```sql
select t.tgname,
       tn.nspname as table_schema,
       c.relname as on_table,
       fn.nspname as function_schema,
       p.proname as function_name
from pg_trigger t
join pg_class c on c.oid = t.tgrelid
join pg_namespace tn on tn.oid = c.relnamespace
join pg_proc p on p.oid = t.tgfoid
join pg_namespace fn on fn.oid = p.pronamespace
where t.tgname = 'on_auth_user_created'
  and not t.tgisinternal;
```
Expect exactly 1 row: `tgname` = `on_auth_user_created`, `table_schema` = `auth`, `on_table` = `users`, `function_schema` = `public`, `function_name` = `handle_new_user` — the trigger exists, sits on the platform's users table, and calls the right function.

**(d) EXECUTE privileges — the decisive checks.** Expect exactly this matrix over all seven room RPCs: `create_room` → anon `false`, authenticated `true`; each of the other six (`join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `rotate_room_code`, `get_room_state`) → anon `true`, authenticated `true`. The six anonymous grants are intentional — those functions verify the room code, participant token, or organizer token inside the function before changing anything:
```sql
select proname,
       has_function_privilege('anon', p.oid, 'EXECUTE')          as anon_can_execute,
       has_function_privilege('authenticated', p.oid, 'EXECUTE') as authenticated_can_execute
from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and proname in ('create_room','join_room','add_room_option','cast_vote','pick_winner','rotate_room_code','get_room_state')
order by 1;
```

**(e) Full grant listing (for the record)** — every grant on the 13 functions, to compare against the frozen SQL:
```sql
select p.proname,
       acl.grantee::regrole::text as grantee,
       acl.privilege_type
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
cross join lateral aclexplode(p.proacl) as acl
where n.nspname = 'public'
  and p.proname in ('set_updated_at','protect_profile_role','current_profile_role','is_admin','is_editor_or_admin',
                    'create_room','join_room','add_room_option','cast_vote','pick_winner','rotate_room_code','get_room_state','handle_new_user')
order by p.proname, acl.grantee;
```

## Step 5 — STOP for founder confirmation
After both files are executed and verified, **stop**. Do not begin authentication testing, Google OAuth configuration, or any additional hosted tests — each needs its own authorization.

**Return this evidence checklist** (your results are the hosted evidence; Muse cannot see your dashboard):
- [ ] Step 0: Reference ID confirmed `kqppimoybwxbvuzxrdkz`
- [ ] Step 1: `schema.sql` ran with no errors (or the exact error, if any)
- [ ] Step 2: (a) 18 tables · (b) RLS true ×18 · (c) 2 extensions · (d) 5 functions · (e) 6 triggers · (f) 10 named indexes
- [ ] Step 3: `functions.sql` ran with no errors (or the exact error, if any)
- [ ] Step 4: (a) 13 functions · (b) 12 definer + `search_path=""` on all 13 · (c) trigger on `auth.users` · (d) anon cannot execute `create_room`; the six guest-capability RPCs (`join_room`, `add_room_option`, `cast_vote`, `pick_winner`, `rotate_room_code`, `get_room_state`) are anon-executable · (e) grant listing captured

Then wait for the next authorization.
