create table public.mixmaster_recipes (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 fields text[] not null default array['','','','','','']::text[] check (cardinality(fields)=6 and array_position(fields,null) is null),
 recognized_text text not null default '',
 verified boolean not null default false,
 photo_path text check (photo_path is null or photo_path = user_id::text || '/' || id::text || '.jpg'),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index mixmaster_recipes_user_created on public.mixmaster_recipes(user_id, created_at desc);
alter table public.mixmaster_recipes enable row level security;
revoke all on public.mixmaster_recipes from anon;
grant select, insert, update, delete on public.mixmaster_recipes to authenticated;
create policy "own recipe read" on public.mixmaster_recipes for select to authenticated using ((select auth.uid())=user_id);
create policy "own recipe insert" on public.mixmaster_recipes for insert to authenticated with check ((select auth.uid())=user_id);
create policy "own recipe update" on public.mixmaster_recipes for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create policy "own recipe delete" on public.mixmaster_recipes for delete to authenticated using ((select auth.uid())=user_id);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('recipe-photos','recipe-photos',false,8388608,array['image/jpeg']);
create policy "own photo read" on storage.objects for select to authenticated using (bucket_id='recipe-photos' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy "own photo upload" on storage.objects for insert to authenticated with check (bucket_id='recipe-photos' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy "own photo update" on storage.objects for update to authenticated using (bucket_id='recipe-photos' and (storage.foldername(name))[1]=(select auth.uid())::text) with check (bucket_id='recipe-photos' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy "own photo delete" on storage.objects for delete to authenticated using (bucket_id='recipe-photos' and (storage.foldername(name))[1]=(select auth.uid())::text);