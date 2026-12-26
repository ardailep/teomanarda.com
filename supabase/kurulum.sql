-- Teoman Arda Canbaz — İşler (eserler) için Supabase kurulumu
-- Supabase panelinde: SQL Editor > New query > bu dosyanın tamamını yapıştır > Run
--
-- Herkes eserleri GÖREBİLİR; yalnızca aşağıdaki e-posta ile giriş yapan hesap
-- ekleyebilir, düzenleyebilir ve silebilir.

-- 1) Eserler tablosu
create table if not exists public.works (
  id          uuid primary key default gen_random_uuid(),
  title       text not null,
  year        int,
  technique   text,
  dimensions  text,
  description text,
  image_path  text not null,
  created_at  timestamptz not null default now()
);

-- Bölüm (Heykeller, Resimler, Fotoğraflar...)
alter table public.works add column if not exists category text;

alter table public.works enable row level security;

-- Tabloyu siteye aç (yeni projelerde otomatik açılmıyor). Kimin ne yapabileceğini
-- yine aşağıdaki kurallar (RLS) belirler: yazma yalnızca sahibine açıktır.
grant select on public.works to anon, authenticated;
grant insert, update, delete on public.works to authenticated;
-- Yönetim paneli (Yonetim.bat) secret key ile çalışır; o da service_role rolünü kullanır
grant select, insert, update, delete on public.works to service_role;

drop policy if exists "works_herkes_okur"   on public.works;
drop policy if exists "works_sahip_ekler"   on public.works;
drop policy if exists "works_sahip_duzenler" on public.works;
drop policy if exists "works_sahip_siler"   on public.works;

create policy "works_herkes_okur" on public.works
  for select using (true);

create policy "works_sahip_ekler" on public.works
  for insert to authenticated
  with check ((auth.jwt() ->> 'email') = 'teoman.33.canbaz@gmail.com');

create policy "works_sahip_duzenler" on public.works
  for update to authenticated
  using      ((auth.jwt() ->> 'email') = 'teoman.33.canbaz@gmail.com')
  with check ((auth.jwt() ->> 'email') = 'teoman.33.canbaz@gmail.com');

create policy "works_sahip_siler" on public.works
  for delete to authenticated
  using ((auth.jwt() ->> 'email') = 'teoman.33.canbaz@gmail.com');

-- 2) Fotoğraflar için herkese açık depolama alanı (bucket)
insert into storage.buckets (id, name, public)
values ('works', 'works', true)
on conflict (id) do update set public = true;

drop policy if exists "works_foto_sahip_yukler"   on storage.objects;
drop policy if exists "works_foto_sahip_degistirir" on storage.objects;
drop policy if exists "works_foto_sahip_siler"    on storage.objects;

create policy "works_foto_sahip_yukler" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'works' and (auth.jwt() ->> 'email') = 'teoman.33.canbaz@gmail.com');

create policy "works_foto_sahip_degistirir" on storage.objects
  for update to authenticated
  using (bucket_id = 'works' and (auth.jwt() ->> 'email') = 'teoman.33.canbaz@gmail.com');

create policy "works_foto_sahip_siler" on storage.objects
  for delete to authenticated
  using (bucket_id = 'works' and (auth.jwt() ->> 'email') = 'teoman.33.canbaz@gmail.com');
