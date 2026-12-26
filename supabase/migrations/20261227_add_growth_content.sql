-- Tables for Admin-managed Status Quotes, HD Wallpapers, and Devotional Ringtones

create table if not exists public.status_quotes (
  id uuid primary key default gen_random_uuid(),
  tag_en text not null,
  tag_hi text not null default '',
  quote_en text not null,
  quote_hi text not null default '',
  color_start text not null default '#9B0000',
  color_end text not null default '#D32F2F',
  created_at timestamptz not null default now()
);

create table if not exists public.wallpapers (
  id uuid primary key default gen_random_uuid(),
  title_en text not null,
  title_hi text not null default '',
  symbol text not null default 'ॐ',
  image_url text,
  color_start text not null default '#7C83FD',
  color_end text not null default '#4E54C8',
  created_at timestamptz not null default now()
);

create table if not exists public.ringtones (
  id uuid primary key default gen_random_uuid(),
  title_en text not null,
  title_hi text not null default '',
  tag text not null default 'Devotional',
  duration text not null default '0:30',
  audio_url text,
  color_start text not null default '#7B2CBF',
  color_end text not null default '#9C27B0',
  created_at timestamptz not null default now()
);

-- Enable RLS
alter table public.status_quotes enable row level security;
alter table public.wallpapers enable row level security;
alter table public.ringtones enable row level security;

-- Public read access
create policy "Public read status_quotes" on public.status_quotes for select using (true);
create policy "Public read wallpapers" on public.wallpapers for select using (true);
create policy "Public read ringtones" on public.ringtones for select using (true);

-- Authenticated write access (restrict to admin role in production)
create policy "Admin write status_quotes" on public.status_quotes for all using (auth.role() = 'authenticated');
create policy "Admin write wallpapers" on public.wallpapers for all using (auth.role() = 'authenticated');
create policy "Admin write ringtones" on public.ringtones for all using (auth.role() = 'authenticated');
