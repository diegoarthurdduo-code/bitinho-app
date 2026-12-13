-- Execute somente no SQL Editor do painel do Supabase, como administrador.
-- A conta precisa já existir em Authentication > Users.
-- Troque o e-mail de exemplo pelo e-mail exato da conta.

-- Para promover a conta principal dos desenvolvedores:
update public.profiles as p
set role = 'developer', updated_at = now()
from auth.users as u
where p.id = u.id
  and lower(u.email) = lower('SEU_EMAIL_AQUI');

-- Para promover uma conta de professor, use este bloco em separado
-- e substitua 'SEU_EMAIL_AQUI' pelo e-mail da conta do professor:
-- update public.profiles as p
-- set role = 'teacher', updated_at = now()
-- from auth.users as u
-- where p.id = u.id
--   and lower(u.email) = lower('SEU_EMAIL_AQUI');

-- Confira o resultado antes de fechar o painel:
-- select p.id, p.display_name, p.role from public.profiles as p
-- join auth.users as u on u.id = p.id
-- where lower(u.email) = lower('SEU_EMAIL_AQUI');
