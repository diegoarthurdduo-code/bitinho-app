-- Avatar privado sincronizado entre dispositivos.
-- Execute esta migration no SQL Editor do Supabase antes de publicar a versão 1.3.29.

alter table public.profiles
  add column if not exists avatar_path text,
  add column if not exists avatar_letter text check (avatar_letter is null or avatar_letter ~ '^[A-Z]$'),
  add column if not exists avatar_color text not null default '#6a3df0'
    check (avatar_color in ('#6a3df0', '#ed6a5a', '#e5a323', '#1c9b79', '#3478d4', '#d34e8b', '#344054', '#8b5cf6'));

grant update (display_name, avatar_path, avatar_letter, avatar_color) on public.profiles to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', false, 1048576, array['image/jpeg']::text[])
on conflict (id) do update set
  public = false,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists bitinho_avatars_read_related on storage.objects;
create policy bitinho_avatars_read_related on storage.objects for select to authenticated
  using (
    bucket_id = 'avatars'
    and (
      (storage.foldername(name))[1] = (select auth.uid())::text
      or private.is_developer()
      or exists (
        select 1 from public.profiles p
        where p.id::text = (storage.foldername(name))[1]
          and private.can_view_student(p.id)
      )
    )
  );

drop policy if exists bitinho_avatars_insert_own on storage.objects;
create policy bitinho_avatars_insert_own on storage.objects for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists bitinho_avatars_update_own on storage.objects;
create policy bitinho_avatars_update_own on storage.objects for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists bitinho_avatars_delete_own on storage.objects;
create policy bitinho_avatars_delete_own on storage.objects for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
