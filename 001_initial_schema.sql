-- NEXORA initial database schema for Supabase
-- Run this in the Supabase SQL Editor for a new project.
-- All user-owned tables have Row Level Security enabled.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '' check (char_length(full_name) <= 80),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.opportunities (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 3 and 180),
  category text not null check (category in ('Scholarship','Job','Internship','Grant','Competition','Training')),
  summary text not null default '' check (char_length(summary) <= 1200),
  provider text not null default '' check (char_length(provider) <= 180),
  source_url text not null,
  deadline date,
  country text not null default 'Uganda',
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint opportunities_source_url_valid check (source_url ~ '^https?://')
);

create table if not exists public.saved_opportunities (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  opportunity_id uuid not null references public.opportunities(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, opportunity_id)
);

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 140),
  due_date date not null,
  notes text not null default '' check (char_length(notes) <= 1000),
  completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists reminders_set_updated_at on public.reminders;
create trigger reminders_set_updated_at before update on public.reminders
for each row execute function public.set_updated_at();

-- Create a profile automatically when Supabase Auth creates a user.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (
    new.id,
    coalesce(left(new.raw_user_meta_data ->> 'full_name', 80), '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.opportunities enable row level security;
alter table public.saved_opportunities enable row level security;
alter table public.reminders enable row level security;

-- Profiles: users can read and update only their own profile.
drop policy if exists "profile_select_own" on public.profiles;
create policy "profile_select_own" on public.profiles
for select to authenticated using ((select auth.uid()) = id);

drop policy if exists "profile_update_own" on public.profiles;
create policy "profile_update_own" on public.profiles
for update to authenticated using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

-- Published opportunity listings are readable; only trusted administrators
-- should publish or edit them through a protected server/admin workflow.
drop policy if exists "published_opportunities_read" on public.opportunities;
create policy "published_opportunities_read" on public.opportunities
for select to anon, authenticated using (is_published = true);

-- Saved opportunities: each signed-in user controls only their own rows.
drop policy if exists "saved_select_own" on public.saved_opportunities;
create policy "saved_select_own" on public.saved_opportunities
for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "saved_insert_own" on public.saved_opportunities;
create policy "saved_insert_own" on public.saved_opportunities
for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "saved_delete_own" on public.saved_opportunities;
create policy "saved_delete_own" on public.saved_opportunities
for delete to authenticated using ((select auth.uid()) = user_id);

-- Reminders: each signed-in user controls only their own reminders.
drop policy if exists "reminders_select_own" on public.reminders;
create policy "reminders_select_own" on public.reminders
for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "reminders_insert_own" on public.reminders;
create policy "reminders_insert_own" on public.reminders
for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "reminders_update_own" on public.reminders;
create policy "reminders_update_own" on public.reminders
for update to authenticated using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists "reminders_delete_own" on public.reminders;
create policy "reminders_delete_own" on public.reminders
for delete to authenticated using ((select auth.uid()) = user_id);

-- Explicit least-privilege grants. RLS still decides which rows are visible.
grant select, update on public.profiles to authenticated;
grant select on public.opportunities to anon, authenticated;
grant select, insert, delete on public.saved_opportunities to authenticated;
grant select, insert, update, delete on public.reminders to authenticated;
