-- Bitinho cloud foundation: profiles, classes, assignments and learning progress.
-- Apply only in the new Supabase project, not an existing production database.

create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Estudante' check (char_length(display_name) <= 60),
  grade text check (grade in ('1-medio', '2-medio', '3-medio')),
  role text not null default 'student' check (role in ('student', 'teacher', 'developer')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.profiles(id) on delete restrict,
  name text not null check (char_length(name) between 2 and 80),
  grade text not null check (grade in ('1-medio', '2-medio', '3-medio')),
  invite_code text not null unique default upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8)),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.class_memberships (
  class_id uuid not null references public.classes(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (class_id, student_id)
);

create table if not exists public.assignments (
  id uuid primary key default gen_random_uuid(),
  class_id uuid not null references public.classes(id) on delete cascade,
  created_by uuid not null references public.profiles(id) on delete restrict,
  title text not null check (char_length(title) between 2 and 120),
  instructions text not null default '',
  language text not null check (language in ('html', 'python', 'javascript', 'pascal', 'canva', 'other')),
  exercise jsonb not null default '{}'::jsonb,
  published boolean not null default false,
  due_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.assignment_submissions (
  assignment_id uuid not null references public.assignments(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  answer text not null default '',
  submitted_at timestamptz not null default now(),
  primary key (assignment_id, student_id)
);

create table if not exists public.lesson_progress (
  student_id uuid not null references public.profiles(id) on delete cascade,
  lesson_id text not null check (char_length(lesson_id) between 1 and 120),
  completed boolean not null default false,
  stars smallint not null default 0 check (stars between 0 and 3),
  xp integer not null default 0 check (xp >= 0 and xp <= 1000000),
  updated_at timestamptz not null default now(),
  primary key (student_id, lesson_id)
);

create index if not exists classes_teacher_idx on public.classes(teacher_id);
create index if not exists memberships_student_idx on public.class_memberships(student_id);
create index if not exists assignments_class_published_idx on public.assignments(class_id, published);
create index if not exists submissions_student_idx on public.assignment_submissions(student_id, submitted_at desc);
create index if not exists lesson_progress_student_idx on public.lesson_progress(student_id, updated_at desc);

-- New accounts start as students. Staff roles are assigned privately by a developer.
create or replace function private.create_profile_for_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name, grade)
  values (
    new.id,
    coalesce(nullif(left(new.raw_user_meta_data ->> 'display_name', 60), ''), 'Estudante'),
    case when new.raw_user_meta_data ->> 'grade' in ('1-medio', '2-medio', '3-medio')
      then new.raw_user_meta_data ->> 'grade' else null end
  );
  return new;
end;
$$;
revoke all on function private.create_profile_for_new_user() from public, anon, authenticated;
drop trigger if exists bitinho_create_profile on auth.users;
create trigger bitinho_create_profile after insert on auth.users
  for each row execute function private.create_profile_for_new_user();

-- Security-definer helpers check class relationships without recursive RLS policies.
create or replace function private.is_teacher()
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.profiles p where p.id = (select auth.uid()) and p.role in ('teacher', 'developer')) $$;
create or replace function private.is_developer()
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.profiles p where p.id = (select auth.uid()) and p.role = 'developer') $$;
create or replace function private.owns_class(p_class_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.classes c where c.id = p_class_id and c.teacher_id = (select auth.uid())) $$;
create or replace function private.is_class_member(p_class_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.class_memberships m where m.class_id = p_class_id and m.student_id = (select auth.uid())) $$;
create or replace function private.can_view_student(p_student_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (
  select 1 from public.class_memberships m join public.classes c on c.id = m.class_id
  where m.student_id = p_student_id and c.teacher_id = (select auth.uid())
) $$;
create or replace function private.owns_assignment(p_assignment_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (
  select 1 from public.assignments a join public.classes c on c.id = a.class_id
  where a.id = p_assignment_id and c.teacher_id = (select auth.uid())
) $$;
create or replace function private.can_submit_assignment(p_assignment_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$ select exists (
  select 1 from public.assignments a join public.class_memberships m on m.class_id = a.class_id
  where a.id = p_assignment_id and m.student_id = (select auth.uid())
    and a.published = true and (a.due_at is null or a.due_at >= now())
) $$;
revoke all on function private.is_teacher() from public, anon, authenticated;
revoke all on function private.is_developer() from public, anon, authenticated;
revoke all on function private.owns_class(uuid) from public, anon, authenticated;
revoke all on function private.is_class_member(uuid) from public, anon, authenticated;
revoke all on function private.can_view_student(uuid) from public, anon, authenticated;
revoke all on function private.owns_assignment(uuid) from public, anon, authenticated;
revoke all on function private.can_submit_assignment(uuid) from public, anon, authenticated;
grant execute on function private.is_teacher() to authenticated;
grant execute on function private.is_developer() to authenticated;
grant execute on function private.owns_class(uuid) to authenticated;
grant execute on function private.is_class_member(uuid) to authenticated;
grant execute on function private.can_view_student(uuid) to authenticated;
grant execute on function private.owns_assignment(uuid) to authenticated;
grant execute on function private.can_submit_assignment(uuid) to authenticated;

-- The invite is checked on the server; students cannot insert their own membership row.
create or replace function public.join_class(p_invite_code text)
returns uuid language plpgsql security definer set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_class public.classes%rowtype;
  v_grade text;
begin
  if v_uid is null then raise exception 'Faça login para entrar em uma turma.'; end if;
  if not exists (select 1 from public.profiles p where p.id = v_uid and p.role = 'student') then
    raise exception 'Somente contas de aluno podem entrar em uma turma.';
  end if;
  select p.grade into v_grade from public.profiles p where p.id = v_uid;
  select c.* into v_class from public.classes c
    where c.invite_code = upper(pg_catalog.btrim(p_invite_code)) and c.active = true;
  if not found then raise exception 'Código de turma inválido ou turma inativa.'; end if;
  if v_grade is null or v_grade <> v_class.grade then
    raise exception 'A série da sua conta não corresponde à turma.';
  end if;
  insert into public.class_memberships (class_id, student_id)
    values (v_class.id, v_uid) on conflict (class_id, student_id) do nothing;
  return v_class.id;
end;
$$;
revoke all on function public.join_class(text) from public, anon;
grant execute on function public.join_class(text) to authenticated;

alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.class_memberships enable row level security;
alter table public.assignments enable row level security;
alter table public.assignment_submissions enable row level security;
alter table public.lesson_progress enable row level security;

create policy profiles_read_related on public.profiles for select to authenticated
  using (id = (select auth.uid()) or private.is_developer() or private.can_view_student(id));
create policy profiles_update_self on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

create policy classes_read_related on public.classes for select to authenticated
  using (teacher_id = (select auth.uid()) or private.is_class_member(id) or private.is_developer());
create policy classes_teacher_insert on public.classes for insert to authenticated
  with check (teacher_id = (select auth.uid()) and private.is_teacher());
create policy classes_teacher_update on public.classes for update to authenticated
  using (teacher_id = (select auth.uid()) or private.is_developer())
  with check ((teacher_id = (select auth.uid()) and private.is_teacher()) or private.is_developer());
create policy classes_teacher_delete on public.classes for delete to authenticated
  using (teacher_id = (select auth.uid()) or private.is_developer());

create policy memberships_read_related on public.class_memberships for select to authenticated
  using (student_id = (select auth.uid()) or private.owns_class(class_id) or private.is_developer());

create policy assignments_read_published_or_owned on public.assignments for select to authenticated
  using ((published and private.is_class_member(class_id)) or private.owns_class(class_id) or private.is_developer());
create policy assignments_teacher_insert on public.assignments for insert to authenticated
  with check (created_by = (select auth.uid()) and (private.owns_class(class_id) or private.is_developer()) and private.is_teacher());
create policy assignments_teacher_update on public.assignments for update to authenticated
  using (private.owns_class(class_id) or private.is_developer())
  with check ((private.owns_class(class_id) and private.is_teacher() and created_by = (select auth.uid())) or private.is_developer());
create policy assignments_teacher_delete on public.assignments for delete to authenticated
  using (private.owns_class(class_id) or private.is_developer());

create policy submissions_read_related on public.assignment_submissions for select to authenticated
  using (student_id = (select auth.uid()) or private.owns_assignment(assignment_id) or private.is_developer());
create policy submissions_student_insert on public.assignment_submissions for insert to authenticated
  with check (student_id = (select auth.uid()) and private.can_submit_assignment(assignment_id));
create policy submissions_student_update on public.assignment_submissions for update to authenticated
  using (student_id = (select auth.uid()) and private.can_submit_assignment(assignment_id))
  with check (student_id = (select auth.uid()) and private.can_submit_assignment(assignment_id));

create policy progress_read_related on public.lesson_progress for select to authenticated
  using (student_id = (select auth.uid()) or private.can_view_student(student_id) or private.is_developer());
create policy progress_student_insert on public.lesson_progress for insert to authenticated
  with check (student_id = (select auth.uid()));
create policy progress_student_update on public.lesson_progress for update to authenticated
  using (student_id = (select auth.uid())) with check (student_id = (select auth.uid()));

-- Explicit table grants complement RLS. Role cannot be changed by a browser client.
-- Submission times are assigned by Postgres and cannot be forged from the browser.
revoke all on public.profiles, public.classes, public.class_memberships, public.assignments,
  public.assignment_submissions, public.lesson_progress from anon, authenticated;
grant select on public.profiles to authenticated;
grant update (display_name) on public.profiles to authenticated;
-- Dados básicos da turma são legíveis; teacher_id e invite_code ficam restritos.
grant select (id, name, grade, active, created_at) on public.classes to authenticated;
grant insert (teacher_id, name, grade) on public.classes to authenticated;
grant update (name, grade, active) on public.classes to authenticated;
grant delete on public.classes to authenticated;
grant select on public.class_memberships to authenticated;
grant select, insert, update, delete on public.assignments to authenticated;
grant select on public.assignment_submissions to authenticated;
grant insert (assignment_id, student_id, answer) on public.assignment_submissions to authenticated;
grant update (answer) on public.assignment_submissions to authenticated;
grant select, insert, update on public.lesson_progress to authenticated;
