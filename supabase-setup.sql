-- =====================================================================
--  SHUEB.DEV — Supabase setup
--  Supabase Dashboard → SQL Editor → New query → ei pura file paste → RUN
--  Owner email ta nicher is_owner() function e deya ache (tor gmail).
--  Onno email e login korte chaile shudhu oikhane change korbi.
-- =====================================================================

create extension if not exists pgcrypto;

-- Owner check (shudhu ei email upload/edit/delete korte parbe)
create or replace function public.is_owner() returns boolean
language sql stable as $$
  select coalesce(auth.jwt() ->> 'email', '') = 'hussainmuhammadshueb8@gmail.com'
$$;

-- ---------- TABLES ----------
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  summary text default '',
  status text default 'building' check (status in ('building','live','planned','paused')),
  progress int check (progress between 0 and 100),
  tags text[] default '{}',
  latest_update text default '',
  link text default '',
  repo text default '',
  sort int default 0,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.photos (
  id uuid primary key default gen_random_uuid(),
  title text default '',
  caption text default '',
  category text default '',
  location text default '',
  url text not null,
  path text default '',
  width int,
  height int,
  created_at timestamptz default now()
);

create table if not exists public.tracks (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  artist text default '',
  kind text default 'cover' check (kind in ('cover','favorite')),
  audio_url text default '',
  path text default '',
  link text default '',
  note text default '',
  created_at timestamptz default now()
);

-- ---------- API ACCESS ----------
grant usage on schema public to anon, authenticated;
grant select on public.projects, public.photos, public.tracks to anon, authenticated;
grant insert, update, delete on public.projects, public.photos, public.tracks to authenticated;
grant execute on function public.is_owner() to anon, authenticated;

-- ---------- SECURITY (everyone reads, only owner writes) ----------
alter table public.projects enable row level security;
alter table public.photos   enable row level security;
alter table public.tracks   enable row level security;

do $$
declare t text;
begin
  foreach t in array array['projects','photos','tracks'] loop
    execute format('drop policy if exists "public read" on public.%I', t);
    execute format('drop policy if exists "owner write" on public.%I', t);
    execute format('create policy "public read" on public.%I for select using (true)', t);
    execute format('create policy "owner write" on public.%I for all to authenticated using (public.is_owner()) with check (public.is_owner())', t);
  end loop;
end $$;

-- ---------- STORAGE BUCKET for photos + audio ----------
insert into storage.buckets (id, name, public)
values ('media', 'media', true)
on conflict (id) do update set public = true;

drop policy if exists "media public read"  on storage.objects;
drop policy if exists "media owner insert" on storage.objects;
drop policy if exists "media owner update" on storage.objects;
drop policy if exists "media owner delete" on storage.objects;
create policy "media public read"  on storage.objects for select using (bucket_id = 'media');
create policy "media owner insert" on storage.objects for insert to authenticated with check (bucket_id = 'media' and public.is_owner());
create policy "media owner update" on storage.objects for update to authenticated using (bucket_id = 'media' and public.is_owner());
create policy "media owner delete" on storage.objects for delete to authenticated using (bucket_id = 'media' and public.is_owner());

-- ---------- STARTER PROJECTS (pore site theke edit/delete korte parbi) ----------
insert into public.projects (title, summary, status, tags, latest_update, sort)
select * from (values
  ('SHUEBYTE TV', 'A live-TV launcher app for my parents'' Android TV box in Bangladesh — built and managed remotely from the UK.', 'building', array['Android','APK','Remote'], 'Channel list and launcher screen working on the TV box.', 1),
  ('Shueb Vision', 'Passport-photo maker and signature cleaner in one simple Android app.', 'building', array['Android','Image processing'], 'Signature background cleaner done; passport sizes next.', 2),
  ('Lunar Warriors SMP', 'A public Minecraft survival server for my Bangladeshi friends.', 'live', array['Minecraft','Server admin'], 'Server online — friends are playing.', 3),
  ('Shuebyte AI', 'A funny Gemini-powered adda bot for our friends'' Messenger group chat.', 'building', array['Gemini API','Node.js','Bot'], 'Personality and replies being tuned.', 4),
  ('Morzad School Result System', 'Result management web app (PWA) for Morzad Govt. Primary School.', 'planned', array['PWA','Web app'], 'Planning features with the head teacher.', 5),
  ('Shueb''s Laboratory', 'My Discord community for study, cybersecurity and development.', 'live', array['Discord','Community'], 'Server open for members.', 6)
) as v(title, summary, status, tags, latest_update, sort)
where not exists (select 1 from public.projects);

-- ---------- SOCIAL LINKS (v2) ----------
create table if not exists public.links (
  id uuid primary key default gen_random_uuid(),
  platform text default 'website',
  label text default '',
  url text not null,
  sort int default 0,
  created_at timestamptz default now()
);
grant select on public.links to anon, authenticated;
grant insert, update, delete on public.links to authenticated;
alter table public.links enable row level security;
drop policy if exists "public read" on public.links;
drop policy if exists "owner write" on public.links;
create policy "public read" on public.links for select using (true);
create policy "owner write" on public.links for all to authenticated using (public.is_owner()) with check (public.is_owner());
