create table if not exists public.albums (
	id uuid primary key default gen_random_uuid(),
	title text not null,
	location text not null default '',
	sort_order integer not null default 0,
	created_at timestamptz not null default now()
);

create table if not exists public.photos (
	id uuid primary key default gen_random_uuid(),
	album_id uuid not null references public.albums(id) on delete cascade,
	storage_path text unique,
	source_url text,
	title text not null default '',
	alt_text text not null default '',
	sort_order integer not null default 0,
	created_at timestamptz not null default now(),
	constraint photos_exactly_one_source check (num_nonnulls(storage_path, source_url) = 1)
);

create table if not exists public.gallery_admins (
	user_id uuid primary key references auth.users(id) on delete cascade,
	created_at timestamptz not null default now()
);

create index if not exists photos_album_order_idx
	on public.photos (album_id, sort_order, created_at);

insert into public.albums (id, title, location, sort_order)
values
	('10000000-0000-4000-8000-000000000001', 'Nóra és Peti', 'Tihany · 2025', 0),
	('10000000-0000-4000-8000-000000000002', 'Kinga és Andris', 'Budapest · 2025', 1),
	('10000000-0000-4000-8000-000000000003', 'Lilla és Márk', 'Balaton-felvidék · 2024', 2),
	('10000000-0000-4000-8000-000000000004', 'Dóri és Bence', 'Eger · 2024', 3),
	('10000000-0000-4000-8000-000000000005', 'Anna és Gergő', 'Szentendre · 2024', 4),
	('10000000-0000-4000-8000-000000000006', 'Zsófi és Dávid', 'Budapest · 2023', 5)
on conflict (id) do nothing;

insert into public.photos (id, album_id, source_url, title, alt_text, sort_order)
values
	('20000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', 'https://images.unsplash.com/photo-1532712938310-34cb3982ef74?auto=format&fit=crop&w=1100&q=80', 'A kezdet', 'A menyasszony és a vőlegény egymásra néz.', 0),
	('20000000-0000-4000-8000-000000000002', '10000000-0000-4000-8000-000000000001', 'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?auto=format&fit=crop&w=1100&q=80', 'Együtt', 'Esküvői pár táncol az ünneplő vendégek között.', 1),
	('20000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-000000000001', 'https://images.unsplash.com/photo-1529636798458-92182e662485?auto=format&fit=crop&w=1100&q=80', 'Csendes pillanat', 'A menyasszony és a vőlegény meghitt pillanata.', 2),
	('20000000-0000-4000-8000-000000000004', '10000000-0000-4000-8000-000000000001', 'https://images.unsplash.com/photo-1519225421980-715cb0215aed?auto=format&fit=crop&w=1100&q=80', 'Az ígéret', 'Virágokkal díszített esküvői szertartás.', 3),
	('20000000-0000-4000-8000-000000000005', '10000000-0000-4000-8000-000000000001', 'https://images.unsplash.com/photo-1520857014576-2c4f4c972b57?auto=format&fit=crop&w=1100&q=80', 'Aranyóra', 'Esküvői pár romantikus portréja a szabadban.', 4),
	('20000000-0000-4000-8000-000000000006', '10000000-0000-4000-8000-000000000001', 'https://images.unsplash.com/photo-1519741497674-611481863552?auto=format&fit=crop&w=1100&q=80', 'A nagy nap', 'Meghitt pillanat egy esküvői szertartáson.', 5),
	('20000000-0000-4000-8000-000000000007', '10000000-0000-4000-8000-000000000002', 'https://images.unsplash.com/photo-1523438885200-e635ba2c371e?auto=format&fit=crop&w=1100&q=80', 'A találkozás', 'Kinga és Andris esküvőjének meghitt pillanata.', 0),
	('20000000-0000-4000-8000-000000000008', '10000000-0000-4000-8000-000000000002', 'https://images.unsplash.com/photo-1515934751635-c81c6bc9a2d8?auto=format&fit=crop&w=1100&q=80', 'A fogadalom', 'Esküvői szertartás egy meghitt pillanata.', 1),
	('20000000-0000-4000-8000-000000000009', '10000000-0000-4000-8000-000000000002', 'https://images.unsplash.com/photo-1537633552985-df8429e8048b?auto=format&fit=crop&w=1100&q=80', 'Ünneplés', 'Esküvői ünneplés és közös öröm.', 2),
	('20000000-0000-4000-8000-000000000010', '10000000-0000-4000-8000-000000000003', 'https://images.unsplash.com/photo-1530026405186-ed1f139313f8?auto=format&fit=crop&w=1100&q=80', 'Öröm', 'Esküvői pillanat a Balaton-felvidéken.', 0),
	('20000000-0000-4000-8000-000000000011', '10000000-0000-4000-8000-000000000003', 'https://images.unsplash.com/photo-1507504031003-b417219a0fde?auto=format&fit=crop&w=1100&q=80', 'Együtt', 'A pár együtt ünnepel a nagy napon.', 1),
	('20000000-0000-4000-8000-000000000012', '10000000-0000-4000-8000-000000000004', 'https://images.unsplash.com/photo-1513278974582-3e1b4a4fa21e?auto=format&fit=crop&w=1100&q=80', 'Szertartás', 'Esküvői szertartás egy bensőséges helyszínen.', 0),
	('20000000-0000-4000-8000-000000000013', '10000000-0000-4000-8000-000000000004', 'https://images.unsplash.com/photo-1464366400600-7168b8af9bc3?auto=format&fit=crop&w=1100&q=80', 'Aranyfény', 'Esküvői pillanat meleg esti fényben.', 1),
	('20000000-0000-4000-8000-000000000014', '10000000-0000-4000-8000-000000000005', 'https://images.unsplash.com/photo-1510076857177-7470076d4098?auto=format&fit=crop&w=1100&q=80', 'Első pillantás', 'A pár találkozása az esküvő napján.', 0),
	('20000000-0000-4000-8000-000000000015', '10000000-0000-4000-8000-000000000005', 'https://images.unsplash.com/photo-1478146896981-b80fe463b330?auto=format&fit=crop&w=1100&q=80', 'Tánc', 'A pár együtt táncol az esküvőn.', 1),
	('20000000-0000-4000-8000-000000000016', '10000000-0000-4000-8000-000000000006', 'https://images.unsplash.com/photo-1530099486328-e021101a494a?auto=format&fit=crop&w=1100&q=80', 'Megérkezés', 'Esküvői hangulatkép a nagy napról.', 0),
	('20000000-0000-4000-8000-000000000017', '10000000-0000-4000-8000-000000000006', 'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?auto=format&fit=crop&w=1100&q=80', 'Csendes pillanat', 'A pár meghitt pillanata az esküvőn.', 1)
on conflict (id) do nothing;

alter table public.albums enable row level security;
alter table public.photos enable row level security;
alter table public.gallery_admins enable row level security;

create or replace function public.is_gallery_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
	select exists (
		select 1
		from public.gallery_admins
		where user_id = (select auth.uid())
	);
$$;

revoke all on public.gallery_admins from anon, authenticated;
revoke all on function public.is_gallery_admin() from public, anon;
grant execute on function public.is_gallery_admin() to authenticated;
grant select on public.albums, public.photos to anon, authenticated;
grant insert, update, delete on public.albums, public.photos to authenticated;

drop policy if exists "Albums are publicly readable" on public.albums;
create policy "Albums are publicly readable"
	on public.albums for select
	to anon, authenticated
	using (true);

drop policy if exists "Gallery admins can insert albums" on public.albums;
create policy "Gallery admins can insert albums"
	on public.albums for insert
	to authenticated
	with check (public.is_gallery_admin());

drop policy if exists "Gallery admins can update albums" on public.albums;
create policy "Gallery admins can update albums"
	on public.albums for update
	to authenticated
	using (public.is_gallery_admin())
	with check (public.is_gallery_admin());

drop policy if exists "Gallery admins can delete albums" on public.albums;
create policy "Gallery admins can delete albums"
	on public.albums for delete
	to authenticated
	using (public.is_gallery_admin());

drop policy if exists "Photos are publicly readable" on public.photos;
create policy "Photos are publicly readable"
	on public.photos for select
	to anon, authenticated
	using (true);

drop policy if exists "Gallery admins can insert photos" on public.photos;
create policy "Gallery admins can insert photos"
	on public.photos for insert
	to authenticated
	with check (public.is_gallery_admin());

drop policy if exists "Gallery admins can update photos" on public.photos;
create policy "Gallery admins can update photos"
	on public.photos for update
	to authenticated
	using (public.is_gallery_admin())
	with check (public.is_gallery_admin());

drop policy if exists "Gallery admins can delete photos" on public.photos;
create policy "Gallery admins can delete photos"
	on public.photos for delete
	to authenticated
	using (public.is_gallery_admin());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
	'wedding-gallery',
	'wedding-gallery',
	true,
	15728640,
	array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
set public = excluded.public,
	file_size_limit = excluded.file_size_limit,
	allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Wedding gallery images are publicly readable" on storage.objects;
create policy "Wedding gallery images are publicly readable"
	on storage.objects for select
	to anon, authenticated
	using (bucket_id = 'wedding-gallery');

drop policy if exists "Gallery admins can upload wedding images" on storage.objects;
create policy "Gallery admins can upload wedding images"
	on storage.objects for insert
	to authenticated
	with check (
		bucket_id = 'wedding-gallery'
		and public.is_gallery_admin()
	);

drop policy if exists "Gallery admins can update wedding images" on storage.objects;
create policy "Gallery admins can update wedding images"
	on storage.objects for update
	to authenticated
	using (
		bucket_id = 'wedding-gallery'
		and public.is_gallery_admin()
	)
	with check (
		bucket_id = 'wedding-gallery'
		and public.is_gallery_admin()
	);

drop policy if exists "Gallery admins can delete wedding images" on storage.objects;
create policy "Gallery admins can delete wedding images"
	on storage.objects for delete
	to authenticated
	using (
		bucket_id = 'wedding-gallery'
		and public.is_gallery_admin()
	);
