-- ============================================================
-- OutTonight — Phase 1A Proposed PostgreSQL Schema (Supabase)
-- Status: PROPOSAL for Phase 1B. Not deployed.
-- Design rules enforced here:
--  * Every event preserves external source id + provenance.
--  * price_* and availability are NULLABLE. NULL = "unknown, do not display".
--    No code path may insert an invented price or availability state.
--  * Row Level Security (RLS) enabled on every user-facing table.
--  * All timestamps timestamptz (UTC storage, America/Toronto display).
-- ============================================================

create extension if not exists "pgcrypto";   -- gen_random_uuid()
create extension if not exists "pg_trgm";    -- fuzzy title matching for dedupe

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
  reviewed_at     timestamptz,
  unique (source_id, source_segment, source_genre, source_subgenre)
);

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
  latitude        double precision,
  longitude       double precision,
  google_place_id text,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);
create index venues_name_trgm on venues using gin (name gin_trgm_ops);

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
  is_free         boolean,                    -- NULL = unknown, true only if source states free
  availability_status text check (availability_status in ('onsale','soldout','cancelled','postponed','rescheduled','unknown')),
                                              -- stored only when the source states it; default 'unknown'
  image_url       text,
  image_provenance text,                      -- provider name / rights note / 'organizer-supplied'
  booking_url     text,                       -- canonical partner URL (affiliate wrapping applied at redirect time, not stored wrapped)
  age_restriction text,
  is_sponsored    boolean not null default false,
  sponsored_rank  int,
  -- Provenance (mandatory)
  source_id       smallint not null references event_sources(id),
  source_event_id text,                       -- NULL only for purely curated events (then curation record is mandatory)
  source_url      text not null,              -- where a human can verify this listing
  raw_payload     jsonb,                      -- last provider payload, for audit/debugging (respects provider caching terms)
  content_hash    text,                       -- hash of normalized fields; change detection on re-sync
  first_seen_at   timestamptz not null default now(),
  last_synced_at  timestamptz,
  status          text not null default 'draft'
                  check (status in ('draft','pending_review','published','expired','removed')),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  unique (source_id, source_event_id)
);
create index events_starts_at on events (starts_at) where status = 'published';
create index events_category_starts on events (category_id, starts_at) where status = 'published';
create index events_title_trgm on events using gin (title gin_trgm_ops);
create index events_venue on events (venue_id, starts_at);

-- Duplicate detection approach (implemented in ingestion, Phase 1B):
--  1. Exact: UNIQUE (source_id, source_event_id) — same provider can never duplicate.
--  2. Cross-source / performance match: candidate if same canonical venue,
--     same starts_at (or local date+time), and title trigram similarity > 0.8
--     -> merged via event_duplicates for human confirmation, never auto-deleted.
--     (Phase 1A evidence: same name+date+venue at 16:00 and 20:00 are TWO
--      legitimate performances — time MUST be part of the match key.)
create table event_duplicates (
  id          serial primary key,
  event_id    uuid not null references events(id) on delete cascade,
  duplicate_of uuid not null references events(id) on delete cascade,
  similarity  real not null,
  resolution  text check (resolution in ('confirmed_duplicate','distinct_performances','pending')) default 'pending',
  resolved_by uuid,
  resolved_at timestamptz,
  created_at  timestamptz not null default now()
);

-- Ingestion audit: every sync run and every field-level change of note.
create table ingestion_runs (
  id           serial primary key,
  source_id    smallint not null references event_sources(id),
  started_at   timestamptz not null default now(),
  finished_at  timestamptz,
  requests_used int,
  events_seen  int, events_new int, events_updated int, events_expired int,
  errors       jsonb
);

-- ---------- Administrative verification (Task 3) ----------

create table event_verifications (
  id            serial primary key,
  event_id      uuid not null references events(id) on delete cascade,
  verified_by   uuid not null,                -- admin profile id
  verified_at   timestamptz not null default now(),
  method        text not null check (method in ('provider_sync','source_url_check','organizer_confirmation','manual_correction')),
  field_changes jsonb,                        -- what was corrected, before/after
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
  created_at   timestamptz not null default now()
);

create table user_preferences (
  user_id          uuid primary key references profiles(id) on delete cascade,
  category_ids     smallint[] not null default '{}',
  default_budget_max numeric(10,2),
  default_radius_km  int,
  home_neighbourhood text,
  email_opt_in     boolean not null default false,
  updated_at       timestamptz not null default now()
);

create table saved_events (
  user_id    uuid not null references profiles(id) on delete cascade,
  event_id   uuid not null references events(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, event_id)
);

-- ---------- Group planning ----------

create table group_sessions (
  id               uuid primary key default gen_random_uuid(),
  code             text unique not null,       -- unguessable (e.g. 12-char base62 from gen_random_bytes) — the link IS the capability
  organizer_id     uuid not null references profiles(id),
  title            text,
  status           text not null default 'draft'
                   check (status in ('draft','open','decided','archived')),
  winner_option_id uuid,                       -- FK added after room_options
  expires_at       timestamptz not null default (now() + interval '30 days'),
  created_at       timestamptz not null default now()
);

create table room_participants (
  id           uuid primary key default gen_random_uuid(),
  session_id   uuid not null references group_sessions(id) on delete cascade,
  user_id      uuid references profiles(id),   -- NULL for guests
  guest_token  text,                           -- random per-room token stored in guest's browser; never an email
  display_name text not null,
  is_organizer boolean not null default false,
  joined_at    timestamptz not null default now(),
  unique (session_id, user_id),
  unique (session_id, guest_token)
);

create table room_options (
  id           uuid primary key default gen_random_uuid(),
  session_id   uuid not null references group_sessions(id) on delete cascade,
  event_id     uuid references events(id),     -- NULL for off-catalogue suggestions
  custom_title text,
  custom_url   text,
  added_by     uuid not null references room_participants(id),
  position     int not null default 0,
  created_at   timestamptz not null default now(),
  check (event_id is not null or custom_title is not null)
);
alter table group_sessions
  add constraint group_sessions_winner_fk
  foreign key (winner_option_id) references room_options(id);

create table invitations (
  id           uuid primary key default gen_random_uuid(),
  session_id   uuid not null references group_sessions(id) on delete cascade,
  invited_by   uuid not null references room_participants(id),
  channel      text not null default 'link' check (channel in ('link','email','sms')),
  token        text unique not null,           -- same capability model as room code; single-room scope only
  recipient_hint text,                         -- optional label the organizer gives ("for Sarah") — NOT a verified identity
  accepted_at  timestamptz,
  created_at   timestamptz not null default now()
);

create table votes (
  id             uuid primary key default gen_random_uuid(),
  room_option_id uuid not null references room_options(id) on delete cascade,
  participant_id uuid not null references room_participants(id) on delete cascade,
  vote           text not null check (vote in ('up','down','star')),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (room_option_id, participant_id)      -- one changeable vote per person per option
);

-- ---------- Affiliate tracking ----------

create table affiliate_clicks (
  id              bigserial primary key,
  event_id        uuid references events(id),
  user_id         uuid references profiles(id),  -- NULL for guests/anonymous
  session_id      uuid references group_sessions(id),
  partner         text not null,                 -- 'ticketmaster','seatgeek','viator','getyourguide','direct'
  destination_url text not null,
  utm_source      text, utm_medium text, utm_campaign text,
  referrer_page   text,
  clicked_at      timestamptz not null default now()
);
create index affiliate_clicks_event_time on affiliate_clicks (event_id, clicked_at);

-- ---------- RLS posture (statements, Phase 1B implements policies) ----------
-- alter table profiles          enable row level security;  -- user reads/updates own row only; role changes admin-only
-- alter table user_preferences  enable row level security;  -- own row only
-- alter table saved_events      enable row level security;  -- own rows only
-- alter table events            enable row level security;  -- public read where status='published'; writes service-role/admin only
-- alter table group_sessions    enable row level security;  -- NO direct public read: access via security-definer function checking room code + participant token
-- alter table room_participants enable row level security;  -- same scoped-function model
-- alter table votes             enable row level security;  -- participants of that room only, via scoped function
-- alter table affiliate_clicks  enable row level security;  -- insert via server route only; read admin only
-- alter table event_verifications enable row level security; -- admin/editor only
