-- Jalankan file ini di Supabase SQL Editor untuk menambahkan fitur rating/ulasan ke project yang sudah menjalankan schema.sql sebelumnya.
-- Aman dijalankan ulang (CREATE TABLE/INDEX IF NOT EXISTS dan DROP POLICY IF EXISTS).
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
