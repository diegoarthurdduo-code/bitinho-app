-- Cota compartilhada entre instâncias serverless para revisões de IA.
-- Aplicar depois de 001_cloud_foundation.sql.

create table if not exists private.ai_review_limits (
  user_id uuid primary key references auth.users(id) on delete cascade,
  window_started timestamptz not null,
  request_count integer not null default 0 check (request_count >= 0)
);
revoke all on private.ai_review_limits from public, anon, authenticated;

alter table public.profiles add column if not exists last_seen_at timestamptz;

create or replace function public.touch_last_seen()
returns timestamptz
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_seen timestamptz;
begin
  if v_uid is null then raise exception 'Faça login para atualizar sua atividade.'; end if;
  update public.profiles p
    set last_seen_at = pg_catalog.now()
    where p.id = v_uid and (p.last_seen_at is null or p.last_seen_at <= pg_catalog.now() - interval '15 minutes')
    returning p.last_seen_at into v_seen;
  if v_seen is null then select p.last_seen_at into v_seen from public.profiles p where p.id = v_uid; end if;
  return v_seen;
end;
$$;
revoke all on function public.touch_last_seen() from public, anon;
grant execute on function public.touch_last_seen() to authenticated;

create or replace function public.consume_ai_review_quota()
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_allowed boolean := false;
begin
  if v_uid is null then raise exception 'Faça login para usar a revisão.'; end if;
  select p.role into v_role from public.profiles p where p.id = v_uid;
  if v_role <> 'student' then raise exception 'A revisão está disponível para contas de aluno.'; end if;

  insert into private.ai_review_limits as limits (user_id, window_started, request_count)
    values (v_uid, pg_catalog.now(), 1)
  on conflict (user_id) do update
    set window_started = case
          when limits.window_started <= pg_catalog.now() - interval '1 hour' then pg_catalog.now()
          else limits.window_started end,
        request_count = case
          when limits.window_started <= pg_catalog.now() - interval '1 hour' then 1
          when limits.request_count >= 12 then 13
          else limits.request_count + 1 end
  returning request_count <= 12 into v_allowed;
  return v_allowed;
end;
$$;
revoke all on function public.consume_ai_review_quota() from public, anon;
grant execute on function public.consume_ai_review_quota() to authenticated;

-- Convites só são entregues ao professor responsável (ou à equipe desenvolvedora).
create or replace function public.get_owned_class_invite_codes()
returns table (class_id uuid, invite_code text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_role text;
begin
  if v_uid is null then raise exception 'Faça login para consultar turmas.'; end if;
  select p.role into v_role from public.profiles p where p.id = v_uid;
  if v_role not in ('teacher', 'developer') then raise exception 'Somente a equipe pode consultar convites.'; end if;
  return query
    select c.id, c.invite_code from public.classes c
    where c.teacher_id = v_uid or v_role = 'developer';
end;
$$;
revoke all on function public.get_owned_class_invite_codes() from public, anon;
grant execute on function public.get_owned_class_invite_codes() to authenticated;

-- O convite não é selecionável diretamente pelos clientes, inclusive por alunos.
revoke select, insert, update, delete on public.classes from authenticated;
grant select (id, name, grade, active, created_at) on public.classes to authenticated;
grant insert (teacher_id, name, grade) on public.classes to authenticated;
grant update (name, grade, active) on public.classes to authenticated;
grant delete on public.classes to authenticated;
