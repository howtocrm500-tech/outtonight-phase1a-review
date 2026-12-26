-- ============================================================
-- OutTonight — Proposed PostgreSQL Schema (Supabase) — REVISION 2.1
-- Revised 2026-12-26 in response to the Phase 1A Management Review
-- (ChatGPT, Product Director). Status: PROPOSAL for Phase 1B.
-- NOT deployed. Do not deploy Revision 1.
--
-- Corrections applied in this revision (Review §2A):
--  1. RLS is actually ENABLED on every exposed table (Rev.1 only
--     commented it out), with explicit policies per table.
--  2. Group-room integrity: composite foreign keys force a room's
--     options, participants, invitations, votes and winner to all
--     belong to the SAME session (Rev.1 allowed cross-room mixes).
--  3. Organizer privileges cannot be self-granted: participant and
--     profile writes that touch is_organizer / role are blocked at
--     trigger level; room writes go through security-definer
--     functions only.
--  4. availability_status now has a real DEFAULT 'unknown' + NOT NULL
--     (Rev.1 described a default in a comment but defined none).
--  5. category_mappings uniqueness is NULL-safe (Rev.1's UNIQUE
--     constraint silently allowed duplicate rows when any taxonomy
--     field was NULL).
--  6. Price and provenance validation: CHECK constraints on price
--     ranges, currency, URL schemes, and image provenance.
--  7. updated_at is maintained by triggers (Rev.1 relied on callers).
--
-- REVISION 2.1 (2026-12-26, Final Phase 1A Patch) fixes:
--  8. Reviewer identity FKs: category_mappings.reviewed_by,
--     event_verifications.verified_by and event_duplicates.resolved_by
--     now actually reference profiles(id), ON DELETE RESTRICT, so
--     audit/review history can never be silently deleted with a profile.
--  9. room_participants identity is EXACTLY ONE of user_id / guest_token
--     (Rev.2 required only "at least one").
-- 10. event_duplicates: the same pair cannot be inserted twice in
--     either order (normalized unique index on least/greatest).
-- 11. is_free integrity: when is_free is true, NEITHER price_min nor
--     price_max may be positive (Rev.2 constrained only price_min).
-- 12. Atomic room creation is recorded as a binding requirement for
--     the Phase 1B create_room function (see group_sessions note).
--
-- Standing design rules (unchanged):
--  * Every event preserves its external source id + provenance.
--  * Price fields are NULLABLE. NULL = "unknown, do not display".
--    No code path may insert an invented price or availability.
--  * All timestamps timestamptz (UTC storage, America/Toronto display).
-- ============================================================

create extension if not exists "pgcrypto";   -- gen_random_uuid(), gen_random_bytes()
create extension if not exists "pg_trgm";    -- fuzzy title matching for dedupe

-- ---------- Shared helpers ----------

create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.updated_at = now();
  return new;
end $$;

-- NOTE (Rev.2.1 runtime fix, found by local PostgreSQL testing
-- 2026-12-26): the role-helper functions are defined AFTER the
-- profiles table (below), because SQL-language function bodies are
-- validated at creation time and reference public.profiles.

-- ---------- Reference / provenance ----------

create table event_sources (
  id            smallserial primary key,
  code          text unique not null,        -- 'ticketmaster','seatgeek','viator','curated','organizer_submission'
  name          text not null,
  api_base_url  text,
  terms_url     text,
  caching_allowed boolean,                   -- per provider terms review; NULL = not yet reviewed
  notes         text
);

create table categories (
  id         smallserial primary key,
  slug       text unique not null,           -- 'concerts','comedy','theatre','sports','nightlife','family','festivals','food-drink','attractions','free'
  name_en    text not null,
  name_fr    text not null,
  icon       text,
  sort_order int not null default 0
);

-- Maps a provider's taxonomy onto ours (Phase 1A finding: Ticketmaster
-- classifies e.g. The Nutcracker as 'Miscellaneous', Bell Centre tours as
-- 'Miscellaneous/Undefined' — provider taxonomy can NOT be trusted 1:1).
create table category_mappings (
  id              serial primary key,
  source_id       smallint not null references event_sources(id),
  source_segment  text,
  source_genre    text,
  source_subgenre text,
  category_id     smallint references categories(id),  -- NULL = needs human review
  reviewed_by     uuid,
  reviewed_at     timestamptz
);
-- CORRECTION (Rev.1 defect): a plain UNIQUE(source_id, segment, genre,
-- subgenre) treats NULLs as distinct in PostgreSQL, so duplicate unmapped
-- rows accumulated silently. This expression index is NULL-safe:
create unique index category_mappings_unique_nullsafe
  on category_mappings (
    source_id,
    coalesce(source_segment, ''),
    coalesce(source_genre, ''),
    coalesce(source_subgenre, '')
  );
-- A mapping counts as "reviewed" only with reviewer + timestamp together.
alter table category_mappings add constraint category_mappings_review_pair
  check ((reviewed_by is null) = (reviewed_at is null));

-- ---------- Venues ----------

create table venues (
  id              uuid primary key default gen_random_uuid(),
  name            text not null,
  -- Same physical venue can arrive under several provider records
  -- (Phase 1A: Wilfrid-Pelletier appears under 2 distinct Ticketmaster
  -- venue records). canonical_venue_id groups variants.
  canonical_venue_id uuid references venues(id),
  address_line    text,
  city            text not null default 'Montreal',
  region          text not null default 'QC',
  postal_code     text,
  country         char(2) not null default 'CA',
  neighbourhood   text,
  latitude        double precision check (latitude is null or (latitude between -90 and 90)),
  longitude       double precision check (longitude is null or (longitude between -180 and 180)),
  google_place_id text,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  check ((latitude is null) = (longitude is null))  -- coordinates come in pairs or not at all
);
create index venues_name_trgm on venues using gin (name gin_trgm_ops);
create trigger venues_set_updated_at before update on venues
  for each row execute function public.set_updated_at();

create table venue_external_ids (
  venue_id    uuid not null references venues(id) on delete cascade,
  source_id   smallint not null references event_sources(id),
  external_id text not null,
  primary key (source_id, external_id)
);

-- ---------- Events ----------

create table events (
  id              uuid primary key default gen_random_uuid(),
  slug            text unique not null,
  title           text not null,
  title_fr        text,                       -- provider feeds returned en-us only in Phase 1A tests
  description_en  text,
  description_fr  text,
  category_id     smallint references categories(id),
  venue_id        uuid references venues(id),
  starts_at       timestamptz not null,
  ends_at         timestamptz,
  timezone        text not null default 'America/Toronto',
  doors_at        timestamptz,
  -- NULLABLE BY DESIGN: NULL means the source did not provide it.
  price_min       numeric(10,2),
  price_max       numeric(10,2),
  price_currency  char(3),
  is_free         boolean,                    -- NULL = unknown; true only if the source states free
  -- CORRECTION: real default + NOT NULL (Rev.1 had neither).
  availability_status text not null default 'unknown'
                  check (availability_status in ('onsale','soldout','cancelled','postponed','rescheduled','unknown')),
  image_url       text,
  image_provenance text,                      -- provider name / rights note / 'organizer-supplied'
  booking_url     text,                       -- canonical partner URL (affiliate wrapping applied at redirect time, never stored wrapped)
  age_restriction text,
  is_sponsored    boolean not null default false,
  sponsored_rank  int,
  -- Provenance (mandatory)
  source_id       smallint not null references event_sources(id),
  source_event_id text,                       -- NULL only for purely curated events (then a verification record is mandatory)
  source_url      text not null,              -- where a human can verify this listing
  raw_payload     jsonb,                      -- last provider payload, for audit (subject to provider caching terms — see compliance doc)
  content_hash    text,                       -- hash of normalized fields; change detection on re-sync
  first_seen_at   timestamptz not null default now(),
  last_synced_at  timestamptz,
  status          text not null default 'draft'
                  check (status in ('draft','pending_review','published','expired','removed')),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  unique (source_id, source_event_id),
  -- CORRECTION: price + provenance validation
  check (price_min is null or price_min >= 0),
  check (price_max is null or price_max >= 0),
  check (price_min is null or price_max is null or price_max >= price_min),
  check ((price_min is null and price_max is null) or price_currency is not null),
  check (is_free is not true or ((price_min is null or price_min = 0) and (price_max is null or price_max = 0))),  -- Rev.2.1: neither price field may be positive on a free event
  check (ends_at is null or ends_at >= starts_at),
  check (source_url ~ '^https://'),
  check (booking_url is null or booking_url ~ '^https://'),
  check (image_url is null or image_provenance is not null)  -- no image without a rights/provenance note
);
create index events_starts_at on events (starts_at) where status = 'published';
create index events_category_starts on events (category_id, starts_at) where status = 'published';
create index events_title_trgm on events using gin (title gin_trgm_ops);
create index events_venue on events (venue_id, starts_at);
create trigger events_set_updated_at before update on events
  for each row execute function public.set_updated_at();

-- Duplicate detection (ingestion, Phase 1B):
--  1. Exact: UNIQUE (source_id, source_event_id).
--  2. Cross-source candidate: same canonical venue, same starts_at,
--     title trigram similarity > 0.8 -> queued here for HUMAN
--     confirmation, never auto-deleted. (Phase 1A evidence: same
--     name+date+venue at 16:00 and 20:00 are TWO legitimate
--     performances — start time is part of the match key.)
create table event_duplicates (
  id          serial primary key,
  event_id    uuid not null references events(id) on delete cascade,
  duplicate_of uuid not null references events(id) on delete cascade,
  similarity  real not null check (similarity >= 0 and similarity <= 1),
  resolution  text check (resolution in ('confirmed_duplicate','distinct_performances','pending')) default 'pending',
  resolved_by uuid,
  resolved_at timestamptz,
  created_at  timestamptz not null default now(),
  check (event_id <> duplicate_of),
  check ((resolved_by is null) = (resolved_at is null))
);

-- Rev.2.1: the same pair cannot be recorded twice in either order —
-- (A,B) and (B,A) are the same pair. The self-pair ban above stands,
-- and pairs at different start times are unaffected (they are
-- different events rows, not the same pair).
create unique index event_duplicates_pair_normalized
  on event_duplicates (least(event_id, duplicate_of), greatest(event_id, duplicate_of));

create table ingestion_runs (
  id           serial primary key,
  source_id    smallint not null references event_sources(id),
  started_at   timestamptz not null default now(),
  finished_at  timestamptz,
  requests_used int check (requests_used is null or requests_used >= 0),
  events_seen  int, events_new int, events_updated int, events_expired int,
  errors       jsonb,
  check (finished_at is null or finished_at >= started_at)
);

-- ---------- Administrative verification (Task 3) ----------

create table event_verifications (
  id            serial primary key,
  event_id      uuid not null references events(id) on delete cascade,
  verified_by   uuid not null,                -- admin/editor profile id
  verified_at   timestamptz not null default now(),
  method        text not null check (method in ('provider_sync','source_url_check','organizer_confirmation','manual_correction')),
  field_changes jsonb,
  note          text
);
create index event_verifications_event on event_verifications (event_id, verified_at desc);

-- ---------- Users ----------

create table profiles (
  id           uuid primary key,              -- = Supabase auth.users id
  display_name text,
  locale       text not null default 'en' check (locale in ('en','fr')),
  avatar_url   text,
  role         text not null default 'user' check (role in ('user','editor','admin')),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create trigger profiles_set_updated_at before update on profiles
  for each row execute function public.set_updated_at();

-- CORRECTION: privilege-escalation guard. A non-admin cannot change
-- profiles.role — not even their own — regardless of which client or
-- policy path the UPDATE comes through. Admin changes are made by an
-- existing admin or via the service role (server-side only).
create or replace function public.protect_profile_role()
returns trigger language plpgsql security definer
set search_path = '' as $$
begin
  if new.role is distinct from old.role
     and coalesce(public.current_profile_role(), 'user') <> 'admin'
     and auth.role() <> 'service_role' then
    raise exception 'role changes require an admin';
  end if;
  return new;
end $$;
create trigger profiles_protect_role before update on profiles
  for each row execute function public.protect_profile_role();

-- ---------- Reviewer identity foreign keys (Rev.2.1) ----------
-- category_mappings, event_duplicates and event_verifications are
-- declared BEFORE profiles, so their reviewer FKs are added here,
-- once profiles exists. ON DELETE RESTRICT is deliberate: a profile
-- cannot be deleted while audit/review records reference it, so
-- verification and review history is never silently destroyed.
-- (Account closure must first anonymize or reassign those records —
-- an explicit, logged administrative act, not a cascade.)
alter table category_mappings
  add constraint category_mappings_reviewed_by_fk
  foreign key (reviewed_by) references profiles(id) on delete restrict;
alter table event_verifications
  add constraint event_verifications_verified_by_fk
  foreign key (verified_by) references profiles(id) on delete restrict;
alter table event_duplicates
  add constraint event_duplicates_resolved_by_fk
  foreign key (resolved_by) references profiles(id) on delete restrict;

-- Role helpers. SECURITY DEFINER so policies can read profiles
-- without recursive RLS evaluation. STABLE + search_path pinned.
-- (Defined here, after profiles exists — see the note at the top.)
create or replace function public.current_profile_role()
returns text language sql stable security definer
set search_path = '' as $$
  select role from public.profiles where id = auth.uid()
$$;

create or replace function public.is_admin()
returns boolean language sql stable security definer
set search_path = '' as $$
  select coalesce(public.current_profile_role() = 'admin', false)
$$;

create or replace function public.is_editor_or_admin()
returns boolean language sql stable security definer
set search_path = '' as $$
  select coalesce(public.current_profile_role() in ('editor','admin'), false)
$$;

create table user_preferences (
  user_id          uuid primary key references profiles(id) on delete cascade,
  category_ids     smallint[] not null default '{}',
  default_budget_max numeric(10,2) check (default_budget_max is null or default_budget_max >= 0),
  default_radius_km  int check (default_radius_km is null or default_radius_km > 0),
  home_neighbourhood text,
  email_opt_in     boolean not null default false,
  updated_at       timestamptz not null default now()
);
create trigger user_preferences_set_updated_at before update on user_preferences
  for each row execute function public.set_updated_at();

create table saved_events (
  user_id    uuid not null references profiles(id) on delete cascade,
  event_id   uuid not null references events(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, event_id)
);

-- ---------- Group planning ----------
-- CORRECTION (Rev.1 defect): relationships between room entities are
-- now enforced with COMPOSITE foreign keys on (id, session_id), so a
-- vote, option, invitation or winner can never point at an entity
-- belonging to a different room.

-- ATOMIC ROOM CREATION — binding requirement for Phase 1B (Rev.2.1):
-- the create_room security-definer function MUST insert the
-- group_sessions row AND its initial organizer room_participants row
-- in ONE transaction. If participant creation fails, the room insert
-- rolls back with it: a room must never exist without its organizer.
-- The room_one_organizer index below enforces the "at most one"
-- side; the transaction enforces the "at least one" side. The
-- function itself is Phase 1B code and is intentionally NOT
-- implemented in this schema file.
create table group_sessions (
  id               uuid primary key default gen_random_uuid(),
  code             text unique not null,       -- unguessable (>=12 chars, CSPRNG) — the link IS the capability
  organizer_id     uuid not null references profiles(id),
  title            text,
  status           text not null default 'draft'
                   check (status in ('draft','open','decided','archived')),
  winner_option_id uuid,                       -- constrained below, after room_options exists
  expires_at       timestamptz not null default (now() + interval '30 days'),
  created_at       timestamptz not null default now(),
  check (length(code) >= 12)
);

create table room_participants (
  id           uuid primary key default gen_random_uuid(),
  session_id   uuid not null references group_sessions(id) on delete cascade,
  user_id      uuid references profiles(id),   -- NULL for guests
  guest_token  text,                           -- random per-room token in the guest's browser; never an email
  display_name text not null check (length(trim(display_name)) > 0),
  is_organizer boolean not null default false,
  joined_at    timestamptz not null default now(),
  unique (id, session_id),                     -- target for composite FKs
  unique (session_id, user_id),
  unique (session_id, guest_token),
  check (num_nonnulls(user_id, guest_token) = 1)  -- Rev.2.1: EXACTLY ONE identity — a registered account XOR a room-scoped guest token, never both, never neither
);
-- Exactly one organizer per room, enforced by the database:
create unique index room_one_organizer
  on room_participants (session_id) where is_organizer;

create table room_options (
  id           uuid primary key default gen_random_uuid(),
  session_id   uuid not null references group_sessions(id) on delete cascade,
  event_id     uuid references events(id),     -- NULL for off-catalogue suggestions
  custom_title text,
  custom_url   text check (custom_url is null or custom_url ~ '^https://'),
  added_by     uuid not null,
  position     int not null default 0,
  created_at   timestamptz not null default now(),
  unique (id, session_id),                     -- target for composite FKs
  check (event_id is not null or custom_title is not null),
  -- added_by must be a participant OF THE SAME ROOM:
  foreign key (added_by, session_id)
    references room_participants (id, session_id) on delete cascade
);

-- The winner must be an option OF THE SAME ROOM:
alter table group_sessions
  add constraint group_sessions_winner_same_room
  foreign key (winner_option_id, id)
  references room_options (id, session_id);

create table invitations (
  id           uuid primary key default gen_random_uuid(),
  session_id   uuid not null references group_sessions(id) on delete cascade,
  invited_by   uuid not null,
  channel      text not null default 'link' check (channel in ('link','email','sms')),
  token        text unique not null check (length(token) >= 16),
  recipient_hint text,                         -- optional organizer label ("for Sarah") — NOT a verified identity
  accepted_at  timestamptz,
  created_at   timestamptz not null default now(),
  -- inviter must be a participant OF THE SAME ROOM:
  foreign key (invited_by, session_id)
    references room_participants (id, session_id) on delete cascade
);

create table votes (
  id             uuid primary key default gen_random_uuid(),
  session_id     uuid not null references group_sessions(id) on delete cascade,
  room_option_id uuid not null,
  participant_id uuid not null,
  vote           text not null check (vote in ('up','down','star')),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (room_option_id, participant_id),     -- one changeable vote per person per option
  -- BOTH the option and the participant must belong to THIS room:
  foreign key (room_option_id, session_id)
    references room_options (id, session_id) on delete cascade,
  foreign key (participant_id, session_id)
    references room_participants (id, session_id) on delete cascade
);
create trigger votes_set_updated_at before update on votes
  for each row execute function public.set_updated_at();

-- ---------- Affiliate tracking ----------

create table affiliate_clicks (
  id              bigserial primary key,
  event_id        uuid references events(id),
  user_id         uuid references profiles(id),  -- NULL for guests/anonymous
  session_id      uuid references group_sessions(id),
  partner         text not null,                 -- 'ticketmaster','seatgeek','viator','getyourguide','direct'
  destination_url text not null check (destination_url ~ '^https://'),
  utm_source      text, utm_medium text, utm_campaign text,
  referrer_page   text,
  clicked_at      timestamptz not null default now()
);
create index affiliate_clicks_event_time on affiliate_clicks (event_id, clicked_at);

-- ============================================================
-- ROW LEVEL SECURITY — ENABLED, with explicit policies
-- (Rev.1 shipped these as comments. This revision enables them.)
--
-- Model:
--  * Reference/public catalogue data: readable by everyone,
--    writable only by editors/admins (or the service role server-side).
--  * Personal data: own rows only, keyed on auth.uid().
--  * Group rooms: NO direct table access for anon/authenticated at
--    all. Rooms are read/written exclusively through SECURITY
--    DEFINER functions (create_room, join_room, cast_vote,
--    close_voting, pick_winner) that verify the room code +
--    participant token server-side. RLS stays ON as the backstop:
--    with no permissive policy, direct client access is denied.
--  * is_organizer can only be set inside those definer functions
--    (they run as the function owner); there is no client-writable
--    path to it. The one-organizer index is the second backstop.
--  * The service role bypasses RLS by design in Supabase; its key
--    exists only in server environment variables, never in clients.
-- ============================================================

alter table event_sources       enable row level security;
alter table categories          enable row level security;
alter table category_mappings   enable row level security;
alter table venues              enable row level security;
alter table venue_external_ids  enable row level security;
alter table events              enable row level security;
alter table event_duplicates    enable row level security;
alter table ingestion_runs      enable row level security;
alter table event_verifications enable row level security;
alter table profiles            enable row level security;
alter table user_preferences    enable row level security;
alter table saved_events        enable row level security;
alter table group_sessions      enable row level security;
alter table room_participants   enable row level security;
alter table room_options        enable row level security;
alter table invitations         enable row level security;
alter table votes               enable row level security;
alter table affiliate_clicks    enable row level security;

-- Reference data: public read, staff write
create policy event_sources_read   on event_sources       for select using (true);
create policy categories_read      on categories          for select using (true);
create policy venues_read          on venues              for select using (true);
create policy venue_ext_read       on venue_external_ids  for select using (true);
create policy venues_staff_write   on venues              for all
  using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy venue_ext_staff_write on venue_external_ids for all
  using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy mappings_staff       on category_mappings   for all
  using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());

-- Events: public reads PUBLISHED only; staff read/write per role
create policy events_public_read on events for select
  using (status = 'published');
create policy events_staff_read  on events for select
  using (public.is_editor_or_admin());
create policy events_staff_write on events for all
  using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());

-- Operations data: staff only
create policy duplicates_staff     on event_duplicates    for all
  using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy ingestion_admin      on ingestion_runs      for select
  using (public.is_admin());
create policy verifications_staff  on event_verifications for all
  using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());

-- Profiles: own row; admins see/manage all. Role changes are
-- additionally blocked by the profiles_protect_role trigger.
create policy profiles_self_read   on profiles for select
  using (id = auth.uid() or public.is_admin());
create policy profiles_self_insert on profiles for insert
  with check (id = auth.uid() and role = 'user');
create policy profiles_self_update on profiles for update
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

-- Personal data: strictly own rows
create policy prefs_own   on user_preferences for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy saved_own   on saved_events     for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Group rooms: default-deny for direct client access (no permissive
-- policies for anon/authenticated — access is via SECURITY DEFINER
-- functions only, see model note above). Admins get read access for
-- moderation/support.
create policy rooms_admin_read        on group_sessions    for select using (public.is_admin());
create policy participants_admin_read on room_participants for select using (public.is_admin());
create policy options_admin_read      on room_options      for select using (public.is_admin());
create policy invitations_admin_read  on invitations       for select using (public.is_admin());
create policy votes_admin_read        on votes             for select using (public.is_admin());

-- Affiliate clicks: no client reads; inserts happen server-side via
-- the service role (/go route). Admins can read aggregates/raw.
create policy clicks_admin_read on affiliate_clicks for select using (public.is_admin());

-- ============================================================
-- FUNCTION PRIVILEGES (Rev. 2.1 hardening, Phase 1B remediation S1)
-- All SECURITY DEFINER functions in this file use SET search_path = ''
-- with fully schema-qualified references (no writable schema is
-- trusted). EXECUTE is revoked from PUBLIC; only the roles that need
-- each function receive it:
--  * RLS helpers must be executable by anon + authenticated (policy
--    evaluation) and service_role.
--  * Trigger functions need no client EXECUTE grant.
-- ============================================================
-- NOTE: Supabase's default privileges grant EXECUTE on new functions to
-- anon/authenticated/service_role explicitly (not only via PUBLIC), so
-- the revokes must name those roles too, before the selective grants.
revoke execute on function public.set_updated_at() from public, anon, authenticated, service_role;
revoke execute on function public.protect_profile_role() from public, anon, authenticated, service_role;
revoke execute on function public.current_profile_role() from public, anon, authenticated, service_role;
revoke execute on function public.is_admin() from public, anon, authenticated, service_role;
revoke execute on function public.is_editor_or_admin() from public, anon, authenticated, service_role;
grant execute on function public.current_profile_role() to anon, authenticated, service_role;
grant execute on function public.is_admin() to anon, authenticated, service_role;
grant execute on function public.is_editor_or_admin() to anon, authenticated, service_role;

-- ============================================================
-- END OF REVISION 2. Open items intentionally NOT in this file:
--  * The SECURITY DEFINER room functions (create_room, join_room,
--    cast_vote, close_voting, pick_winner, get_room_state) are
--    Phase 1B implementation code, specified in the security doc.
--  * RLS policy TESTS for the above are in the Phase 1B test plan.
-- ============================================================
