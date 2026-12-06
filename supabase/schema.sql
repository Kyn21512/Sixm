-- SAMP Indonesia Directory — Supabase schema
-- Jalankan sekali di Supabase SQL Editor. Semua tabel memakai RLS.
create extension if not exists pgcrypto;

create table if not exists public.community_servers (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 100),
  address text not null check (char_length(address) between 3 and 120),
  gamemode text not null default '',
  language text not null default 'Indonesian',
  website text not null default '',
  discord text not null default '',
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  verified boolean not null default false,
  submitted_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists community_servers_status_created_idx on public.community_servers(status, created_at desc);

create table if not exists public.server_reports (
  id uuid primary key default gen_random_uuid(),
  server_id uuid references public.community_servers(id) on delete set null,
  reason text not null check (char_length(reason) between 3 and 120),
  details text not null default '' check (char_length(details) <= 1500),
  status text not null default 'open' check (status in ('open','closed')),
  created_at timestamptz not null default now()
);
create index if not exists server_reports_status_created_idx on public.server_reports(status, created_at desc);

alter table public.community_servers enable row level security;
alter table public.server_reports enable row level security;
revoke all on public.community_servers from anon, authenticated;
revoke all on public.server_reports from anon, authenticated;
grant select, insert on public.community_servers to anon;
grant select, insert, update, delete on public.community_servers to authenticated;
grant insert on public.server_reports to anon, authenticated;
grant select, update, delete on public.server_reports to authenticated;

-- Public visitors can only read approved entries.
create policy "Public reads approved community servers" on public.community_servers
for select to anon, authenticated using (status = 'approved');

-- Public submissions are always pending and unverified.
create policy "Public submits pending servers" on public.community_servers
for insert to anon, authenticated with check (status = 'pending' and verified = false);

-- Admin access is based on app_metadata, which users cannot edit themselves.
create policy "Admins read all community servers" on public.community_servers
for select to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
create policy "Admins insert community servers" on public.community_servers
for insert to authenticated with check ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
create policy "Admins update community servers" on public.community_servers
for update to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin')
with check ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
create policy "Admins delete community servers" on public.community_servers
for delete to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin');

-- Anyone may submit a report; only admins may read or manage reports.
create policy "Visitors submit server reports" on public.server_reports
for insert to anon, authenticated with check (status = 'open');
create policy "Admins read server reports" on public.server_reports
for select to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
create policy "Admins update server reports" on public.server_reports
for update to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin')
with check ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
create policy "Admins delete server reports" on public.server_reports
for delete to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin');

-- IMPORTANT: assign admin role from a trusted server / Supabase Dashboard only:
-- auth.users.raw_app_meta_data must contain {"role":"admin"}.
-- Never put a service_role/secret key in index.html or admin.html.


-- Ulasan pemain untuk server (dimoderasi sebelum tampil ke publik).
create table if not exists public.server_reviews (
  id uuid primary key default gen_random_uuid(),
  server_name text not null check (char_length(server_name) between 2 and 100),
  server_address text not null check (char_length(server_address) between 3 and 120),
  rating smallint not null check (rating between 1 and 5),
  comment text not null check (char_length(comment) between 3 and 1000),
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now()
);
create index if not exists server_reviews_status_created_idx on public.server_reviews(status, created_at desc);
create index if not exists server_reviews_address_idx on public.server_reviews(server_address);
alter table public.server_reviews enable row level security;
revoke all on public.server_reviews from anon, authenticated;
grant select, insert on public.server_reviews to anon, authenticated;
grant select, update, delete on public.server_reviews to authenticated;

drop policy if exists "Public reads approved server reviews" on public.server_reviews;
create policy "Public reads approved server reviews" on public.server_reviews
for select to anon, authenticated using (status = 'approved');
drop policy if exists "Public submits pending server reviews" on public.server_reviews;
create policy "Public submits pending server reviews" on public.server_reviews
for insert to anon, authenticated with check (status = 'pending');
drop policy if exists "Admins read all server reviews" on public.server_reviews;
create policy "Admins read all server reviews" on public.server_reviews
for select to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists "Admins update server reviews" on public.server_reviews;
create policy "Admins update server reviews" on public.server_reviews
for update to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin')
with check ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists "Admins delete server reviews" on public.server_reviews;
create policy "Admins delete server reviews" on public.server_reviews
for delete to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
