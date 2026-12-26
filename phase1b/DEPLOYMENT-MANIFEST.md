# OutTonight — Hosted Deployment Manifest (for founder verification)
## Status: FILES FROZEN — nothing runs against the hosted database until the founder confirms this manifest

**Target project (verify in the dashboard before anything runs)**
- Supabase project ref: `kqppimoybwxbvuzxrdkz` — Canada Central (ca-central-1), founder-created
- Project URL: `https://kqppimoybwxbvuzxrdkz.supabase.co`
- ⚠️ An old **Oregon** project exists in the same account — it must NOT be used. First verification step below confirms the ref.

**Frozen source**: private repo `howtocrm500-tech/outtonight-app`, commit `e159ec5649b352596bed9d09b438377e8d92d32a` (the SQL files themselves last changed in commit `2671842`, the final remediation). Working tree is clean — the hashes below are the bytes in the repository, identical to the bytes that passed the local PostgreSQL 16 battery (34 checks), the concurrency suite, and CI.

## The exact files, in execution order

| # | File | Lines | SHA-256 | What it does (in words) |
|---|---|---|---|---|
| 1 | `supabase/schema.sql` | 586 | `a47d6d2a17fcb509cfd2419653220a54c9b8650b0e3afd610f11f2f7b8e7ab12` | Creates the two extensions it needs, all 18 tables of schema Rev. 2.1 with their constraints and indexes, the row-level-security policies, the updated-at and role-protection triggers, the three hardened RLS helper functions, and their EXECUTE grants |
| 2 | `supabase/functions.sql` | 243 | `9bfc57b63dce04b14043066f058916639a3b859be4022aa1f3112b0070adb374` | Creates the seven room functions (create, join, add option, vote, pick winner, rotate code, read state) with per-room row locking, the profile-provisioning function plus its trigger on the platform's users table, and their EXECUTE grants |

**Explicitly NOT deployed** (they never touch the hosted project): `supabase/rls-tests.sql`, `supabase/rls-tests-preamble.sql`, `supabase/concurrency-*.sql`, `supabase/concurrency-tests.sh` — local test batteries only. `scripts/staging-verify.sh` performs read-only checks after deployment; it changes nothing.

## Execution sequence (single pass, in this order, no substitutions)

0. **Identity check.** In the Supabase dashboard, open the project and confirm the Reference ID under Project Settings → General reads `kqppimoybwxbvuzxrdkz`. If it shows anything else — in particular the Oregon project — STOP.
1. **Run file #1 (`schema.sql`) once, in full**, in the SQL Editor. Expected: completes without errors.
   - *Verify in the dashboard:* Database → Tables shows **18 tables**; Database → Extensions shows `pg_trgm` enabled.
   - *Stop condition:* any error → stop, note the exact error, do NOT re-run blindly (the table creations are not repeat-safe; a partial run needs diagnosis first).
2. **Run file #2 (`functions.sql`) once, in full.** Expected: completes without errors.
   - *Verify in the dashboard:* Database → Functions shows **12 functions** in the public schema (3 helpers from file #1, 7 room functions, the profile-provisioning function, plus the updated-at trigger function); Database → Triggers shows the profile-provisioning trigger attached to the users table in the auth schema.
   - *Stop condition:* any error → stop and report before proceeding.
3. **Only after 1–2 verify clean** do the read-only hosted checks begin (anon-surface checks, then the live auth round-trip, then the hosted room loop) — each is a separate step in the completion report's execution plan, and none of them runs as part of this deployment.

## Freeze rule

These two files are frozen at the hashes above. **Any change to either file — even one character — changes its SHA-256 and voids this manifest**; a changed file goes back through the local battery and CI and gets a new manifest before it may run. What runs on the hosted database will be byte-identical to what was tested, or it does not run.

## What this deployment does NOT do

- No data is inserted: the schema deploys empty. (Demonstration events live in the app's fixture pipeline, not in SQL.)
- No users are created; no roles are granted to any person; no API keys are created, rotated, or read.
- Nothing is deployed to Vercel or anywhere public; the old Oregon project is untouched.
