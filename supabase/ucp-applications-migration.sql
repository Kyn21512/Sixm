-- UCP application intake for SAMP Indonesia Directory
-- Run this migration once in Supabase SQL Editor.
create table if not exists public.ucp_applications (
  id uuid primary key default gen_random_uuid(),
  server_name text not null check (char_length(server_name) between 2 and 100),
  server_address text not null check (char_length(server_address) between 3 and 120),
  account_name text not null check (char_length(account_name) between 3 and 32 and account_name ~ '^[A-Za-z0-9_]+$'),
  email text not null check (char_length(email) between 5 and 254),
  character_name text not null check (char_length(character_name) between 3 and 48),
  character_gender text not null check (character_gender in ('Pria','Wanita')),
  background text not null check (char_length(background) between 10 and 1000),
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists ucp_applications_status_created_idx on public.ucp_applications(status, created_at desc);
alter table public.ucp_applications enable row level security;
revoke all on public.ucp_applications from anon, authenticated;
grant insert on public.ucp_applications to anon, authenticated;
grant select, update, delete on public.ucp_applications to authenticated;
drop policy if exists "Visitors submit pending UCP applications" on public.ucp_applications;
create policy "Visitors submit pending UCP applications" on public.ucp_applications
for insert to anon, authenticated with check (status = 'pending');
drop policy if exists "Admins read UCP applications" on public.ucp_applications;
create policy "Admins read UCP applications" on public.ucp_applications
for select to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists "Admins update UCP applications" on public.ucp_applications;
create policy "Admins update UCP applications" on public.ucp_applications
for update to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin')
with check ((select auth.jwt()->'app_metadata'->>'role') = 'admin');
drop policy if exists "Admins delete UCP applications" on public.ucp_applications
for delete to authenticated using ((select auth.jwt()->'app_metadata'->>'role') = 'admin');

-- Public visitors cannot read, change status, or delete submitted applications.
-- This table only stores requests; it does not create accounts on remote game servers.
