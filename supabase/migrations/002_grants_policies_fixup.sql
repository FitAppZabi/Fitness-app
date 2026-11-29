-- ============================================================================
-- FitApp Zabi — migration 002: grants + RLS policy fix-up (IDEMPOTENT)
-- ============================================================================
-- WHY: migration 001 created the tables, but this project's API roles have
-- no privileges on them yet (API returns 42501 "permission denied").
-- This script grants the API roles access and (re)creates every RLS policy.
-- It is SAFE TO RUN even if some parts already exist — it changes nothing
-- that is already correct. Run it ONCE in the SQL Editor.
-- ============================================================================

-- 1) Let the API roles (anon = signed-out, authenticated = signed-in) use
--    the schema and the five tables. RLS below still restricts every row.
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete
  on public.profiles, public.workout_logs, public.weight_logs,
     public.personal_records, public.water_logs
  to anon, authenticated;

-- 2) Make sure Row Level Security is ON for every table.
alter table public.profiles         enable row level security;
alter table public.workout_logs     enable row level security;
alter table public.weight_logs      enable row level security;
alter table public.personal_records enable row level security;
alter table public.water_logs       enable row level security;

-- 3) Recreate the policies (drop-if-exists first, so this never errors).
drop policy if exists "profiles: read own"   on public.profiles;
drop policy if exists "profiles: insert own" on public.profiles;
drop policy if exists "profiles: update own" on public.profiles;
drop policy if exists "profiles: delete own" on public.profiles;
create policy "profiles: read own"   on public.profiles for select using (id = auth.uid());
create policy "profiles: insert own" on public.profiles for insert with check (id = auth.uid());
create policy "profiles: update own" on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());
create policy "profiles: delete own" on public.profiles for delete using (id = auth.uid());

drop policy if exists "workout_logs: read own"   on public.workout_logs;
drop policy if exists "workout_logs: insert own" on public.workout_logs;
drop policy if exists "workout_logs: update own" on public.workout_logs;
drop policy if exists "workout_logs: delete own" on public.workout_logs;
create policy "workout_logs: read own"   on public.workout_logs for select using (user_id = auth.uid());
create policy "workout_logs: insert own" on public.workout_logs for insert with check (user_id = auth.uid());
create policy "workout_logs: update own" on public.workout_logs for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "workout_logs: delete own" on public.workout_logs for delete using (user_id = auth.uid());

drop policy if exists "weight_logs: read own"   on public.weight_logs;
drop policy if exists "weight_logs: insert own" on public.weight_logs;
drop policy if exists "weight_logs: update own" on public.weight_logs;
drop policy if exists "weight_logs: delete own" on public.weight_logs;
create policy "weight_logs: read own"   on public.weight_logs for select using (user_id = auth.uid());
create policy "weight_logs: insert own" on public.weight_logs for insert with check (user_id = auth.uid());
create policy "weight_logs: update own" on public.weight_logs for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "weight_logs: delete own" on public.weight_logs for delete using (user_id = auth.uid());

drop policy if exists "personal_records: read own"   on public.personal_records;
drop policy if exists "personal_records: insert own" on public.personal_records;
drop policy if exists "personal_records: update own" on public.personal_records;
drop policy if exists "personal_records: delete own" on public.personal_records;
create policy "personal_records: read own"   on public.personal_records for select using (user_id = auth.uid());
create policy "personal_records: insert own" on public.personal_records for insert with check (user_id = auth.uid());
create policy "personal_records: update own" on public.personal_records for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "personal_records: delete own" on public.personal_records for delete using (user_id = auth.uid());

drop policy if exists "water_logs: read own"   on public.water_logs;
drop policy if exists "water_logs: insert own" on public.water_logs;
drop policy if exists "water_logs: update own" on public.water_logs;
drop policy if exists "water_logs: delete own" on public.water_logs;
create policy "water_logs: read own"   on public.water_logs for select using (user_id = auth.uid());
create policy "water_logs: insert own" on public.water_logs for insert with check (user_id = auth.uid());
create policy "water_logs: update own" on public.water_logs for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "water_logs: delete own" on public.water_logs for delete using (user_id = auth.uid());

-- Done. You should see "Success. No rows returned".
