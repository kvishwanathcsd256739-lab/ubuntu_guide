-- Init DB schema migration for Ubuntu Smart Tutor
-- Creates profiles and user_progress tables with RLS and automated signup triggers.

-- 1. Create Profiles Table (user profiles)
create table if not exists public.profiles (
  id uuid references auth.users on delete cascade primary key,
  email text not null,
  display_name text,
  created_at timestamptz default timezone('utc'::text, now()) not null,
  updated_at timestamptz default timezone('utc'::text, now()) not null
);

-- 2. Create User Progress Table (stores student learning states)
create table if not exists public.user_progress (
  user_id uuid references auth.users on delete cascade primary key,
  xp integer default 0 not null,
  streak_count integer default 0 not null,
  last_active_date timestamptz,
  completed_lesson_ids jsonb default '[]'::jsonb not null,
  completed_lab_ids jsonb default '[]'::jsonb not null,
  unlocked_level_ids jsonb default '["level_01"]'::jsonb not null,
  concept_mastery jsonb default '{}'::jsonb not null,
  review_queue jsonb default '[]'::jsonb not null,
  created_at timestamptz default timezone('utc'::text, now()) not null,
  updated_at timestamptz default timezone('utc'::text, now()) not null
);

-- 3. Enable Row Level Security (RLS)
alter table public.profiles enable row level security;
alter table public.user_progress enable row level security;

-- 4. RLS Policies for Profiles
create policy "Users can select their own profile record" on public.profiles
  for select using (auth.uid() = id);

create policy "Users can insert their own profile record" on public.profiles
  for insert with check (auth.uid() = id);

create policy "Users can update their own profile record" on public.profiles
  for update using (auth.uid() = id);

-- 5. RLS Policies for User Progress
create policy "Users can select their own progress record" on public.user_progress
  for select using (auth.uid() = user_id);

create policy "Users can insert their own progress record" on public.user_progress
  for insert with check (auth.uid() = user_id);

create policy "Users can update their own progress record" on public.user_progress
  for update using (auth.uid() = user_id);

-- 6. Trigger to automatically generate records on Auth Sign Up
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, display_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'display_name', 'Linux Student')
  );

  insert into public.user_progress (user_id)
  values (new.id);

  return new;
end;
$$ language plpgsql security definer;

-- Recreate trigger if exists
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
