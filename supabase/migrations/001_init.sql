-- ============================================================================
-- FitApp Zabi — Supabase migration 001: initial schema for accounts & sync
-- ============================================================================
-- HOW TO RUN THIS FILE
--   1. Open your Supabase project at https://supabase.com/dashboard
--   2. Go to "SQL Editor" in the left menu and click "New query".
--   3. Paste this ENTIRE file into the editor and click "Run".
--   4. You should see "Success. No rows returned". The tables, indexes and
--      security policies below are then live.
--
-- WHAT THIS CREATES
--   profiles         — one row per user, linked to their login (auth.users)
--   workout_logs     — completed workouts synced from the app
--   weight_logs      — weight entries synced from the app
--   personal_records — personal records synced from the app
--   water_logs       — daily water totals synced from the app (1 row/day)
--
-- SECURITY MODEL (important)
--   Row Level Security (RLS) is switched ON for every table. The policies
--   below mean a signed-in user can only ever read or write THEIR OWN rows
--   (rows where user_id — or id, for profiles — equals their auth.uid()).
--   The app talks to Supabase with the public "anon" key, which is safe to
--   ship in the app ONLY because RLS is on. Never disable RLS on these
--   tables, and NEVER put the service-role key in the app or in GitHub —
--   that key bypasses RLS completely.
--
-- This file is safe to run once on a fresh project. It is NOT re-runnable
-- as-is (the tables will already exist); future changes go in 002_*.sql.
-- ============================================================================

-- gen_random_uuid() is built into PostgreSQL 13+ (Supabase default), so no
-- extension needs to be enabled for the default ids below.

-- ----------------------------------------------------------------------------
-- profiles — one row per account, created by the app after sign-up
-- ----------------------------------------------------------------------------
create table public.profiles (
  id              uuid primary key references auth.users (id) on delete cascade,
  display_name    text,
  age             integer,
  sex             text,
  height_cm       numeric,
  weight_kg       numeric,
  goal            text,
  training_type   text,
  equipment       text,
  days_per_week   integer,
  session_minutes integer,
  injuries        text,
  updated_at      timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- workout_logs — one row per completed workout the user chooses to sync
-- ----------------------------------------------------------------------------
create table public.workout_logs (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references auth.users (id) on delete cascade,
  session_name text,
  minutes      integer,
  kcal_est     integer,
  completed_at timestamptz not null default now()
);

create index workout_logs_user_completed_idx
  on public.workout_logs (user_id, completed_at desc);

-- ----------------------------------------------------------------------------
-- weight_logs — one row per saved weight entry
-- ----------------------------------------------------------------------------
create table public.weight_logs (
  id        uuid primary key default gen_random_uuid(),
  user_id   uuid not null references auth.users (id) on delete cascade,
  weight_kg numeric not null,
  logged_on date not null default current_date
);

create index weight_logs_user_date_idx
  on public.weight_logs (user_id, logged_on desc);

-- ----------------------------------------------------------------------------
-- personal_records — one row per personal record the user saves
-- ----------------------------------------------------------------------------
create table public.personal_records (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users (id) on delete cascade,
  name       text not null,
  value      text not null,
  created_at timestamptz not null default now()
);

create index personal_records_user_created_idx
  on public.personal_records (user_id, created_at desc);

-- ----------------------------------------------------------------------------
-- water_logs — one row per user per day (the app upserts the day's total)
-- ----------------------------------------------------------------------------
create table public.water_logs (
  id        uuid primary key default gen_random_uuid(),
  user_id   uuid not null references auth.users (id) on delete cascade,
  glasses   integer not null default 0,
  logged_on date not null default current_date,
  unique (user_id, logged_on)
);

create index water_logs_user_date_idx
  on public.water_logs (user_id, logged_on desc);

-- ============================================================================
-- ROW LEVEL SECURITY — enable on every table
-- ============================================================================
alter table public.profiles         enable row level security;
alter table public.workout_logs     enable row level security;
alter table public.weight_logs      enable row level security;
alter table public.personal_records enable row level security;
alter table public.water_logs       enable row level security;

-- ----------------------------------------------------------------------------
-- Policies: profiles (row id IS the user's id)
-- ----------------------------------------------------------------------------
create policy "profiles: read own"
  on public.profiles for select
  using (id = auth.uid());

create policy "profiles: insert own"
  on public.profiles for insert
  with check (id = auth.uid());

create policy "profiles: update own"
  on public.profiles for update
  using (id = auth.uid())
  with check (id = auth.uid());

create policy "profiles: delete own"
  on public.profiles for delete
  using (id = auth.uid());

-- ----------------------------------------------------------------------------
-- Policies: workout_logs
-- ----------------------------------------------------------------------------
create policy "workout_logs: read own"
  on public.workout_logs for select
  using (user_id = auth.uid());

create policy "workout_logs: insert own"
  on public.workout_logs for insert
  with check (user_id = auth.uid());

create policy "workout_logs: update own"
  on public.workout_logs for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "workout_logs: delete own"
  on public.workout_logs for delete
  using (user_id = auth.uid());

-- ----------------------------------------------------------------------------
-- Policies: weight_logs
-- ----------------------------------------------------------------------------
create policy "weight_logs: read own"
  on public.weight_logs for select
  using (user_id = auth.uid());

create policy "weight_logs: insert own"
  on public.weight_logs for insert
  with check (user_id = auth.uid());

create policy "weight_logs: update own"
  on public.weight_logs for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "weight_logs: delete own"
  on public.weight_logs for delete
  using (user_id = auth.uid());

-- ----------------------------------------------------------------------------
-- Policies: personal_records
-- ----------------------------------------------------------------------------
create policy "personal_records: read own"
  on public.personal_records for select
  using (user_id = auth.uid());

create policy "personal_records: insert own"
  on public.personal_records for insert
  with check (user_id = auth.uid());

create policy "personal_records: update own"
  on public.personal_records for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "personal_records: delete own"
  on public.personal_records for delete
  using (user_id = auth.uid());

-- ----------------------------------------------------------------------------
-- Policies: water_logs
-- ----------------------------------------------------------------------------
create policy "water_logs: read own"
  on public.water_logs for select
  using (user_id = auth.uid());

create policy "water_logs: insert own"
  on public.water_logs for insert
  with check (user_id = auth.uid());

create policy "water_logs: update own"
  on public.water_logs for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "water_logs: delete own"
  on public.water_logs for delete
  using (user_id = auth.uid());

-- ============================================================================
-- Done. After running this, send Muse ONLY your Project URL and the anon
-- public key (Project Settings → API). NEVER share the service-role key or
-- your database password with anyone.
-- ============================================================================
