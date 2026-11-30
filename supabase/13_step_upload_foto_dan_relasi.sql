-- =====================================================================
-- Tahap 13:
--   A) Unggah foto tempat (Supabase Storage) - opsional di form pemilik.
--   B) Relasi tabel yang rapi + view detail, supaya pemilik, pelanggan,
--      tempat, dan pesanan bisa di-query lengkap.
-- Jalankan SEKALI di Supabase > SQL Editor.
-- Prasyarat: skrip 01 - 12 sudah dijalankan.
-- Catatan: view memakai security_invoker (butuh Postgres 15+, standar di Supabase).
-- =====================================================================


-- =====================================================================
-- A) FOTO TEMPAT
-- =====================================================================

-- A1) Bucket publik 'venue-images': maks 5 MB, hanya JPG/PNG/WebP.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'venue-images', 'venue-images', true, 5242880,
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public             = excluded.public,
      file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- A2) Aturan akses: semua orang boleh MELIHAT foto (bucket publik),
--     tetapi hanya pengguna login yang boleh mengunggah / mengubah /
--     menghapus file di FOLDER MILIKNYA sendiri (<user_id>/nama-file).
drop policy if exists "foto tempat: lihat" on storage.objects;
create policy "foto tempat: lihat"
  on storage.objects for select
  using (bucket_id = 'venue-images');

drop policy if exists "foto tempat: unggah ke folder sendiri" on storage.objects;
create policy "foto tempat: unggah ke folder sendiri"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'venue-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "foto tempat: ubah milik sendiri" on storage.objects;
create policy "foto tempat: ubah milik sendiri"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'venue-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "foto tempat: hapus milik sendiri" on storage.objects;
create policy "foto tempat: hapus milik sendiri"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'venue-images'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- A3) Kolom baru: lokasi file di Storage (untuk membersihkan file lama saat
--     foto diganti). image_url tetap dipakai untuk menampilkan foto, dan
--     boleh kosong (foto opsional).
alter table public.venues
  add column if not exists image_path text not null default '';

alter table public.venues drop constraint if exists venues_image_url_check;
alter table public.venues
  add constraint venues_image_url_check
  check (image_url = '' or image_url ~* '^https?://');

grant insert (image_path) on public.venues to authenticated;
grant update (image_path) on public.venues to authenticated;


-- =====================================================================
-- B) RELASI TABEL
-- =====================================================================

-- B1) bookings.venue_id: penghubung resmi pesanan -> tempat.
--     (Kolom court_id lama bertipe text dan tidak punya foreign key.)
alter table public.bookings
  add column if not exists venue_id uuid references public.venues (id) on delete set null;

update public.bookings b
   set venue_id = v.id
  from public.venues v
 where b.venue_id is null
   and v.id::text = b.court_id;

create index if not exists bookings_venue_idx on public.bookings (venue_id);

-- Pesanan baru otomatis terisi venue_id dari court_id, jadi aplikasi
-- tidak perlu diubah.
create or replace function public.bookings_fill_venue()
returns trigger
language plpgsql
security definer set search_path = ''
as $$
begin
  if new.venue_id is null then
    select v.id into new.venue_id
      from public.venues v
     where v.id::text = new.court_id;
  end if;
  return new;
end;
$$;

drop trigger if exists bookings_fill_venue_trg on public.bookings;
create trigger bookings_fill_venue_trg
  before insert on public.bookings
  for each row execute function public.bookings_fill_venue();

-- B2) bookings.user_id -> profiles.id. Sebelumnya hanya ke auth.users,
--     sehingga data pelanggan tidak bisa di-embed lewat REST.
alter table public.bookings drop constraint if exists bookings_user_profile_fk;
alter table public.bookings
  add constraint bookings_user_profile_fk
  foreign key (user_id) references public.profiles (id) on delete cascade
  not valid;

do $$
begin
  alter table public.bookings validate constraint bookings_user_profile_fk;
exception when others then
  raise notice 'Ada pesanan tanpa profil; constraint tetap berlaku untuk data baru.';
end;
$$;


-- =====================================================================
-- C) VIEW DETAIL
--    security_invoker: hasilnya mengikuti RLS pengguna yang membaca,
--    jadi tidak membuka data baru bagi siapa pun.
-- =====================================================================

-- C1) venue_details: tempat + data pemilik + statistik pesanan.
--     Hanya tempat milik sendiri (pemilik) atau semua (admin).
create or replace view public.venue_details
with (security_invoker = true) as
select
  v.*,
  o.full_name as owner_name,
  o.email     as owner_email,
  o.phone     as owner_phone,
  o.role      as owner_role,
  r.full_name as reviewed_by_name,
  (select count(*) from public.bookings b
    where b.venue_id = v.id)                                         as booking_count,
  (select count(*) from public.bookings b
    where b.venue_id = v.id
      and b.status not in ('dibatalkan', 'ditolak'))                 as active_booking_count,
  (select coalesce(sum(b.total_price), 0) from public.bookings b
    where b.venue_id = v.id
      and b.status not in ('dibatalkan', 'ditolak'))::bigint         as gross_revenue
from public.venues v
left join public.profiles o on o.id = v.owner_id
left join public.profiles r on r.id = v.reviewed_by
where v.owner_id = auth.uid() or public.is_admin();

-- C2) booking_details: pesanan + tempat + pemilik tempat + akun pelanggan.
--     Baris yang tampil tetap dibatasi RLS bookings (milik sendiri,
--     pesanan di tempat sendiri, atau semua untuk admin). Data profil
--     orang lain hanya terisi untuk admin.
create or replace view public.booking_details
with (security_invoker = true) as
select
  b.*,
  v.name     as venue_name,
  v.category as venue_category,
  v.city     as venue_city,
  v.owner_id as owner_id,
  o.full_name as owner_name,
  o.email     as owner_email,
  o.phone     as owner_phone,
  c.full_name as customer_account_name,
  c.email     as customer_email,
  c.role      as customer_role
from public.bookings b
left join public.venues   v on v.id = b.venue_id
left join public.profiles o on o.id = v.owner_id
left join public.profiles c on c.id = b.user_id;

-- C3) user_overview: profil + ringkasan aktivitas. Non-admin hanya melihat
--     dirinya sendiri; admin melihat semua pengguna.
create or replace view public.user_overview
with (security_invoker = true) as
select
  p.id,
  p.email,
  p.full_name,
  p.phone,
  p.role,
  (select count(*) from public.venues v
    where v.owner_id = p.id)                                         as venue_count,
  (select count(*) from public.venues v
    where v.owner_id = p.id and v.status = 'disetujui')              as approved_venue_count,
  (select count(*) from public.bookings b
    where b.user_id = p.id)                                          as booking_count,
  (select coalesce(sum(b.total_price), 0) from public.bookings b
    where b.user_id = p.id
      and b.status not in ('dibatalkan', 'ditolak'))::bigint         as total_spent,
  (select count(*) from public.reviews r
    where r.user_id = p.id)                                          as review_written_count
from public.profiles p;

revoke all on public.venue_details, public.booking_details, public.user_overview
  from anon, authenticated;
grant select on public.venue_details, public.booking_details, public.user_overview
  to authenticated;


-- =====================================================================
-- CONTOH QUERY (jalankan di SQL Editor sebagai admin / service role)
-- =====================================================================
-- Semua tempat beserta pemiliknya:
--   select name, status, owner_name, owner_email, booking_count, gross_revenue
--   from public.venue_details order by created_at desc;
--
-- Pesanan lengkap: siapa yang pesan, di tempat mana, milik siapa:
--   select booking_code, booking_date, status, total_price,
--          customer_account_name, customer_email, venue_name, owner_name
--   from public.booking_details order by created_at desc;
--
-- Siapa saja pemilik dan seberapa aktif:
--   select full_name, email, venue_count, approved_venue_count
--   from public.user_overview where role = 'pemilik';
--
-- Lewat REST (PostgREST), embed otomatis berkat foreign key baru:
--   /rest/v1/bookings?select=*,venue:venues!venue_id(name,owner:profiles!owner_id(full_name))
--   /rest/v1/venues?select=*,owner:profiles!owner_id(full_name,email,phone)