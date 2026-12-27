-- Table for Admin-managed Reels (vertical devotional videos)
create table if not exists public.reels (
  id uuid primary key default gen_random_uuid(),
  title_en text not null,
  title_hi text not null default '',
  caption text not null default '',
  video_url text not null,
  likes_count integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.reels enable row level security;

drop policy if exists "Public read reels" on public.reels;
create policy "Public read reels" on public.reels for select using (true);

drop policy if exists "Public like reels" on public.reels;
create policy "Public like reels" on public.reels for update using (true);

drop policy if exists "Authenticated write reels" on public.reels;
create policy "Authenticated write reels" on public.reels for all using (auth.role() = 'authenticated');
