-- RIPETI / backend foundation DRAFT. Not applied or tested on a database.
-- Target: a dedicated Supabase project, never PattyPorky or APD Isola.
begin;
create schema ripeti_private;
revoke all on schema ripeti_private from public, anon, authenticated;
grant usage on schema ripeti_private to service_role;
create table public.ripeti_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 80),
  created_at timestamptz not null default now()
);
create table public.ripeti_tasks (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  title text not null check (char_length(title) between 1 and 200),
  due_on date,
  completed boolean not null default false,
  created_at timestamptz not null default now()
);
create index ripeti_tasks_owner_idx on public.ripeti_tasks(owner_id);
create table public.ripeti_tutors (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 80),
  subjects text[] not null default '{}',
  biography text not null default '',
  hourly_cents integer not null check(hourly_cents between 500 and 100000),
  approved boolean not null default false,
  online boolean not null default true
);
create table public.ripeti_bookings (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references auth.users(id),
  tutor_id uuid not null references public.ripeti_tutors(id),
  starts_at timestamptz not null,
  ends_at timestamptz not null check(ends_at > starts_at),
  gross_cents integer not null check(gross_cents >= 0),
  status text not null default 'requested' check(status in ('requested','confirmed','cancelled','completed')),
  created_at timestamptz not null default now(),
  check(student_id <> tutor_id)
);
create index ripeti_bookings_student_idx on public.ripeti_bookings(student_id);
create index ripeti_bookings_tutor_idx on public.ripeti_bookings(tutor_id);
-- Staff roles and age verification cannot be self-assigned by clients.
create table ripeti_private.staff_roles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 role text not null check(role in ('admin','moderator'))
);
create table ripeti_private.adult_verifications (
 user_id uuid primary key references auth.users(id) on delete cascade,
 provider_reference text not null unique,
 verified_at timestamptz not null,
 expires_at timestamptz not null check(expires_at > verified_at),
 revoked_at timestamptz
);
-- No social profile or messaging endpoint is exposed at this stage.
-- Age verification, reciprocal consent, blocks and reporting must be implemented
-- and tested server-side before enabling Connect.
alter table public.ripeti_profiles enable row level security;
alter table public.ripeti_tasks enable row level security;
alter table public.ripeti_tutors enable row level security;
alter table public.ripeti_bookings enable row level security;
alter table ripeti_private.staff_roles enable row level security;
alter table ripeti_private.adult_verifications enable row level security;
revoke all on public.ripeti_profiles, public.ripeti_tasks, public.ripeti_tutors, public.ripeti_bookings from public, anon, authenticated;
revoke all on all tables in schema ripeti_private from public, anon, authenticated;
grant select,insert,update on public.ripeti_profiles to authenticated;
grant select,insert,update,delete on public.ripeti_tasks to authenticated;
grant select on public.ripeti_tutors to anon,authenticated;
grant select on public.ripeti_bookings to authenticated;
grant select,insert,update,delete on public.ripeti_profiles, public.ripeti_tasks, public.ripeti_tutors, public.ripeti_bookings to service_role;
grant select,insert,update,delete on all tables in schema ripeti_private to service_role;
create policy ripeti_profile_read on public.ripeti_profiles for select to authenticated using ((select auth.uid())=user_id);
create policy ripeti_profile_insert on public.ripeti_profiles for insert to authenticated with check ((select auth.uid())=user_id);
create policy ripeti_profile_update on public.ripeti_profiles for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy ripeti_task_owner on public.ripeti_tasks for all to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
create policy ripeti_tutor_catalog on public.ripeti_tutors for select to anon,authenticated using (approved);
create policy ripeti_booking_participants on public.ripeti_bookings for select to authenticated using ((select auth.uid()) in (student_id,tutor_id));
-- Booking creation/changes and tutor approval only through validated server endpoints.
-- Before launch: atomic slot locking, trusted pricing, verified payment webhooks,
-- guardian authorizations, retention/deletion flows, rate limits and integration tests.
commit;
