# Hosted functions deployment — raw API evidence (2026-12-26)

Actual responses from the Supabase Management API (`api.supabase.com`), transcribed verbatim from the tool outputs of the execution session. Items are labelled **[observed]** (returned directly by the API to the agent) or **[founder-reported]** (performed by the founder in his own dashboard). No credential value appears anywhere in this file.

Route: founder-authorized Route B (delegated execution through the Secure Vault). The access token was project-scoped to `kqppimoybwxbvuzxrdkz` only and was delivered to requests through a surrogate exchange; the token value was never visible to the agent. Endpoint used for SQL: `POST /v1/projects/{ref}/database/query` — documented by Supabase as **experimental / Beta**.

## 1. Identity check — [observed]

`GET /v1/projects/kqppimoybwxbvuzxrdkz` → **HTTP 200**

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

## 2. Execution — [observed]

Frozen file extracted from the pinned commit's exact bytes and hash-verified immediately before submission (SHA-256 `9bfc57b63dce04b14043066f058916639a3b859be4022aa1f3112b0070adb374`, 243 lines). Submitted once via `POST /v1/projects/kqppimoybwxbvuzxrdkz/database/query` at **2026-12-26T18:06:25Z**:

```json
{ "http_status": 201, "result": [] }
```

## 3. Check A — all 13 public functions — [observed] HTTP 201, 13 rows

```json
[
  {"proname": "add_room_option"}, {"proname": "cast_vote"}, {"proname": "create_room"},
  {"proname": "current_profile_role"}, {"proname": "get_room_state"}, {"proname": "handle_new_user"},
  {"proname": "is_admin"}, {"proname": "is_editor_or_admin"}, {"proname": "join_room"},
  {"proname": "pick_winner"}, {"proname": "protect_profile_role"}, {"proname": "rotate_room_code"},
  {"proname": "set_updated_at"}
]
```

## 4. Check B — security configuration — [observed] HTTP 201, 13 rows

`prosecdef` is `true` for 12 functions and `false` only for `set_updated_at`; every row's `proconfig` is `["search_path=\"\""]`.

```json
[
  {"proname": "add_room_option",      "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "cast_vote",            "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "create_room",          "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "current_profile_role", "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "get_room_state",       "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "handle_new_user",      "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "is_admin",             "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "is_editor_or_admin",   "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "join_room",            "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "pick_winner",          "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "protect_profile_role", "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "rotate_room_code",     "prosecdef": true,  "proconfig": ["search_path=\"\""]},
  {"proname": "set_updated_at",       "prosecdef": false, "proconfig": ["search_path=\"\""]}
]
```

## 5. Check C — authentication provisioning trigger — [observed] HTTP 201, exactly 1 row

```json
[
  {"tgname": "on_auth_user_created", "table_schema": "auth", "on_table": "users",
   "function_schema": "public", "function_name": "handle_new_user"}
]
```

## 6. Check D — EXECUTE privileges, seven room RPCs — [observed] HTTP 201, 7 rows

```json
[
  {"proname": "add_room_option",  "anon_can_execute": true,  "authenticated_can_execute": true},
  {"proname": "cast_vote",        "anon_can_execute": true,  "authenticated_can_execute": true},
  {"proname": "create_room",      "anon_can_execute": false, "authenticated_can_execute": true},
  {"proname": "get_room_state",   "anon_can_execute": true,  "authenticated_can_execute": true},
  {"proname": "join_room",        "anon_can_execute": true,  "authenticated_can_execute": true},
  {"proname": "pick_winner",      "anon_can_execute": true,  "authenticated_can_execute": true},
  {"proname": "rotate_room_code", "anon_can_execute": true,  "authenticated_can_execute": true}
]
```

## 7. Check E — full grant listing (aclexplode) — [observed] HTTP 201, 42 rows

Every EXECUTE grant on the 13 functions. Client-role grants exist only where the frozen SQL grants them: the seven room RPCs (with `create_room` excluding `anon`), `current_profile_role`, `is_admin`, `is_editor_or_admin`. `handle_new_user`, `protect_profile_role`, and `set_updated_at` carry the owner (`postgres`) entry only — no client-role EXECUTE.

```json
[
  {"proname": "add_room_option", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "add_room_option", "grantee": "anon", "privilege_type": "EXECUTE"},
  {"proname": "add_room_option", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "add_room_option", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "cast_vote", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "cast_vote", "grantee": "anon", "privilege_type": "EXECUTE"},
  {"proname": "cast_vote", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "cast_vote", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "create_room", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "create_room", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "create_room", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "current_profile_role", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "current_profile_role", "grantee": "anon", "privilege_type": "EXECUTE"},
  {"proname": "current_profile_role", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "current_profile_role", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "get_room_state", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "get_room_state", "grantee": "anon", "privilege_type": "EXECUTE"},
  {"proname": "get_room_state", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "get_room_state", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "handle_new_user", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "is_admin", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "is_admin", "grantee": "anon", "privilege_type": "EXECUTE"},
  {"proname": "is_admin", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "is_admin", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "is_editor_or_admin", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "is_editor_or_admin", "grantee": "anon", "privilege_type": "EXECUTE"},
  {"proname": "is_editor_or_admin", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "is_editor_or_admin", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "join_room", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "join_room", "grantee": "anon", "privilege_type": "EXECUTE"},
  {"proname": "join_room", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "join_room", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "pick_winner", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "pick_winner", "grantee": "anon", "privilege_type": "EXECUTE"},
  {"proname": "pick_winner", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "pick_winner", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "protect_profile_role", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "rotate_room_code", "grantee": "postgres", "privilege_type": "EXECUTE"},
  {"proname": "rotate_room_code", "grantee": "anon", "privilege_type": "EXECUTE"},
  {"proname": "rotate_room_code", "grantee": "authenticated", "privilege_type": "EXECUTE"},
  {"proname": "rotate_room_code", "grantee": "service_role", "privilege_type": "EXECUTE"},
  {"proname": "set_updated_at", "grantee": "postgres", "privilege_type": "EXECUTE"}
]
```

## 8. Credential cleanup

- **[founder-reported]** The founder deleted the temporary project-scoped token (`outtonight-functions-deploy-temp`) in his Supabase dashboard after verification and confirmed the deletion to the agent.
- **[observed]** Post-revocation identity check with the stored credential, 2026-12-26T18:14:30Z: `GET /v1/projects/kqppimoybwxbvuzxrdkz` → **HTTP 401**, body `{"message":"Invalid access token"}`. The stored credential is dead. The project's normal API keys were not touched.
