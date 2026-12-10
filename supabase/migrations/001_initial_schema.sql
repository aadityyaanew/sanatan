-- Sanatan Dharma App: Initial PostgreSQL Schema, RLS Policies, Triggers & Storage

create extension if not exists "pgcrypto";

-- 1. User Profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Devotee',
  rashi text not null default 'mesha',
  preferred_language text not null default 'en' check (preferred_language in ('en', 'hi')),
  notifications_enabled boolean not null default true,
  role text not null default 'user' check (role in ('user', 'admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Daily Panchang
create table if not exists public.panchang_daily (
  id uuid primary key default gen_random_uuid(),
  date date not null unique,
  tithi text not null,
  paksha text not null,
  nakshatra text not null,
  yoga text not null,
  karana text not null,
  vara text not null,
  sunrise text not null,
  sunset text not null,
  rahukaal text not null,
  abhijit_muhurat text,
  samvat text,
  notes_en text,
  notes_hi text,
  created_at timestamptz not null default now()
);

-- 3. Rashi Horoscopes (12 Rashis: daily, weekly, monthly)
create table if not exists public.rashi_horoscopes (
  id uuid primary key default gen_random_uuid(),
  rashi_key text not null check (
    rashi_key in (
      'mesha', 'vrishabha', 'mithuna', 'karka', 'simha', 'kanya',
      'tula', 'vrishchika', 'dhanu', 'makara', 'kumbha', 'meena'
    )
  ),
  period text not null check (period in ('daily', 'weekly', 'monthly')),
  effective_date date not null,
  prediction_en text not null,
  prediction_hi text not null,
  lucky_number text not null default '9',
  lucky_color text not null default 'Saffron',
  remedy_en text,
  remedy_hi text,
  created_at timestamptz not null default now(),
  unique (rashi_key, period, effective_date)
);

-- 4. Bhagavad Gita Shlokas
create table if not exists public.gita_shlokas (
  id uuid primary key default gen_random_uuid(),
  chapter integer not null check (chapter between 1 and 18),
  verse integer not null check (verse >= 1),
  sanskrit text not null,
  transliteration text not null,
  meaning_en text not null,
  meaning_hi text not null,
  commentary_en text,
  commentary_hi text,
  created_at timestamptz not null default now(),
  unique (chapter, verse)
);

-- 5. Devotional Items (Mantras, Bhajans, Aartis)
create table if not exists public.devotional_items (
  id uuid primary key default gen_random_uuid(),
  category text not null check (category in ('mantra', 'bhajan', 'aarti')),
  title_en text not null,
  title_hi text not null,
  deity text not null,
  lyrics_sa text not null,
  lyrics_hi text not null,
  meaning_en text not null,
  audio_url text,
  duration_seconds integer not null default 180,
  is_featured boolean not null default false,
  created_at timestamptz not null default now()
);

-- 6. Guided Puja Instructions
create table if not exists public.puja_guides (
  id uuid primary key default gen_random_uuid(),
  title_en text not null,
  title_hi text not null,
  deity text not null,
  duration_minutes integer not null default 20,
  description_en text not null,
  description_hi text not null,
  samagri jsonb not null default '[]'::jsonb,
  steps jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

-- 7. Hindu Festival Calendar
create table if not exists public.festivals (
  id uuid primary key default gen_random_uuid(),
  name_en text not null,
  name_hi text not null,
  festival_date date not null,
  tithi text not null,
  significance_en text not null,
  significance_hi text not null,
  rituals_en text,
  rituals_hi text,
  created_at timestamptz not null default now()
);

-- 8. User Bookmarks
create table if not exists public.bookmarks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  item_type text not null check (item_type in ('shloka', 'devotional', 'puja', 'festival')),
  item_id uuid not null,
  title_snapshot text not null,
  created_at timestamptz not null default now(),
  unique (user_id, item_type, item_id)
);

-- 9. Notification Preferences
create table if not exists public.notification_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  panchang_time text not null default '06:00',
  rashi_enabled boolean not null default true,
  festival_reminder_days integer not null default 1,
  updated_at timestamptz not null default now()
);

-- Helper: Check if current user is an admin
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role = 'admin'
  );
$$;

-- Trigger: Auto-create profile and notification preferences on signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1), 'Devotee')
  )
  on conflict (id) do nothing;

  insert into public.notification_preferences (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Enable Row Level Security
alter table public.profiles enable row level security;
alter table public.panchang_daily enable row level security;
alter table public.rashi_horoscopes enable row level security;
alter table public.gita_shlokas enable row level security;
alter table public.devotional_items enable row level security;
alter table public.puja_guides enable row level security;
alter table public.festivals enable row level security;
alter table public.bookmarks enable row level security;
alter table public.notification_preferences enable row level security;

-- Profiles RLS
create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id or public.is_admin());

create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

-- Public Read + Admin Write for Content Tables
create policy "Public read panchang"
  on public.panchang_daily for select using (true);
create policy "Admin manage panchang"
  on public.panchang_daily for all
  using (public.is_admin()) with check (public.is_admin());

create policy "Public read horoscopes"
  on public.rashi_horoscopes for select using (true);
create policy "Admin manage horoscopes"
  on public.rashi_horoscopes for all
  using (public.is_admin()) with check (public.is_admin());

create policy "Public read gita shlokas"
  on public.gita_shlokas for select using (true);
create policy "Admin manage gita shlokas"
  on public.gita_shlokas for all
  using (public.is_admin()) with check (public.is_admin());

create policy "Public read devotional items"
  on public.devotional_items for select using (true);
create policy "Admin manage devotional items"
  on public.devotional_items for all
  using (public.is_admin()) with check (public.is_admin());

create policy "Public read puja guides"
  on public.puja_guides for select using (true);
create policy "Admin manage puja guides"
  on public.puja_guides for all
  using (public.is_admin()) with check (public.is_admin());

create policy "Public read festivals"
  on public.festivals for select using (true);
create policy "Admin manage festivals"
  on public.festivals for all
  using (public.is_admin()) with check (public.is_admin());

-- User Bookmarks RLS
create policy "Users manage own bookmarks"
  on public.bookmarks for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Notification Preferences RLS
create policy "Users manage own notification preferences"
  on public.notification_preferences for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Storage Buckets for Devotional Audio & Festival Media
insert into storage.buckets (id, name, public)
values ('devotional-audio', 'devotional-audio', true)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('festival-media', 'festival-media', true)
on conflict (id) do nothing;

create policy "Public read devotional-audio"
  on storage.objects for select
  using (bucket_id = 'devotional-audio');

create policy "Admin upload devotional-audio"
  on storage.objects for insert
  with check (bucket_id = 'devotional-audio' and public.is_admin());

create policy "Public read festival-media"
  on storage.objects for select
  using (bucket_id = 'festival-media');

create policy "Admin upload festival-media"
  on storage.objects for insert
  with check (bucket_id = 'festival-media' and public.is_admin());
