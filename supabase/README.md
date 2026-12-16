# Etapa 1 · Preparar o Supabase

Este passo cria o esqueleto online do Bitinho: perfis, turmas, convites, atividades, entregas e progresso. Ele ainda não publica o app. O login local de demonstração fica restrito ao computador local; em um endereço publicado, o app exige uma conexão válida ao Supabase.

## Guia começando do zero

Faça uma etapa de cada vez. Não precisa criar um arquivo `.exe`: o Bitinho será um site que também pode ser instalado no celular como aplicativo.

### 1. Criar o banco online

1. Entre em [supabase.com](https://supabase.com/) e faça login.
2. Crie uma organização, se o painel pedir, e depois escolha **New project**.
3. Dê o nome `Bitinho`, escolha uma senha forte para o banco e guarde-a em um lugar seguro. Essa senha não é a senha dos alunos.
4. Escolha uma região próxima do Brasil e aguarde o projeto terminar de criar.

### 2. Preparar as tabelas

1. Dentro do projeto, abra **SQL Editor** e escolha **New query**.
2. No computador, abra `supabase/migrations/001_cloud_foundation.sql`, copie o conteúdo inteiro e cole na consulta. Clique em **Run**.
3. Crie outra consulta e repita com `supabase/migrations/002_ai_review_quota.sql`.
4. Se o painel mostrar erro, pare e mande uma captura da mensagem. Não execute os comandos várias vezes sem antes conferir o erro.

### 3. Ligar este app ao banco

1. No Supabase, abra **Connect** para encontrar a **Project URL** e a **publishable key**. Em projetos antigos, o painel pode mostrar a chave legada `anon`; ela também serve como chave pública.
2. No arquivo `supabase/config.js`, preencha `url` com a Project URL e `publishableKey` com a publishable key.
3. Salve o arquivo. Essa chave é própria para o navegador; nunca use uma `secret` ou `service_role` nesse arquivo.

### 4. Publicar o site na Vercel

As mudanças ainda precisam estar no GitHub para a Vercel conseguir importá-las. Depois que a versão estiver enviada ao repositório:

1. Entre em [vercel.com](https://vercel.com/) com a mesma conta GitHub que tem acesso ao repositório `bitinho-app`.
2. No painel da Vercel, escolha **Add New… → Project**, encontre `bitinho-app` e clique em **Import**.
3. Como este projeto é HTML, CSS e JavaScript sem etapa de compilação, mantenha a pasta principal do repositório como **Root Directory** e não invente comando de build.
4. Clique em **Deploy**. A Vercel mostrará um endereço para abrir o site.
5. Para o login online funcionar no endereço publicado, confira a URL e a chave pública em `supabase/config.js` antes de enviar o código.

O endpoint de revisão por IA também precisa das variáveis secretas listadas mais abaixo. Podemos publicar e conferir o site primeiro, depois configurar a IA; as outras partes funcionam sem a chave do provedor de IA.

## Antes de começar

- Crie uma conta Supabase e um projeto novo para o Bitinho.
- Guarde a senha do banco em um gerenciador de senhas. Não envie senha, service role key ou secret key pelo chat.
- No painel do projeto, abra SQL Editor → New query.
- Copie e execute `migrations/001_cloud_foundation.sql`.
- Em outra consulta, execute `migrations/002_ai_review_quota.sql`. Ela cria a cota segura da IA, entrega os convites só à equipe e remove o acesso direto dos clientes à coluna de convite.
- Para publicar a versão 1.3.29, execute também `migrations/003_profile_avatars.sql`. Ela cria os campos de avatar, o bucket privado de fotos e as políticas para que professores vejam somente as fotos dos alunos das próprias turmas; desenvolvedores podem ver os perfis da plataforma.

## O que a migração prepara

- Toda conta nova começa como aluno. A pessoa não consegue se promover a professora ou desenvolvedora pelo formulário.
- Depois que a primeira conta for criada e confirmada, a equipe configura o papel inicial no SQL Editor do Supabase usando `provisionar-equipe.sql`. A mesma etapa serve para promover professores; o formulário do app não pode alterar esse papel.
- Professores veem alunos que entraram nas próprias turmas; alunos veem somente atividades publicadas para suas turmas.
- O ingresso em turma passa por join_class(codigo), que confere convite e série do aluno no servidor.
- A senha fica sob responsabilidade do Supabase Auth; o banco não armazena senha na tabela de perfis.
- Entregas e progresso são sinais de aprendizagem, não notas oficiais nesta primeira etapa.
- Capítulos concluídos depois do login online podem ser sincronizados; o histórico antigo do modo local não é enviado automaticamente.
- A cota da revisão com IA é exatamente 12 solicitações por aluno por janela de uma hora e fica no banco; o cliente não pode aumentar esse limite.
- O campo `last_seen_at` marca o acesso mais recente quando uma sessão online é aberta; a função limita atualizações repetidas a uma por 15 minutos.

## Como saber se a etapa foi aplicada

No painel Supabase, abra Table Editor e confirme as tabelas `profiles`, `classes`, `class_memberships`, `assignments`, `assignment_submissions` e `lesson_progress`. Confirme que Row Level Security está ligado em todas. A tabela privada que guarda a cota de IA não deve aparecer como acessível pelo navegador.

Depois, me diga apenas: “projeto Supabase criado e as migrações foram aplicadas”. Não cole senha, chave service role, chave secreta ou credenciais aqui. A ligação do cadastro/login, sincronização dos capítulos e área de turma já estão preparadas no app. Em seguida, configure URL e chave publicável em `supabase/config.js` e ajuste no Supabase a URL permitida para confirmação de e-mail.

## Definir quem é professor ou desenvolvedor

1. Crie a conta dessa pessoa pelo cadastro normal do Bitinho e confirme o e-mail.
2. No Supabase, abra SQL Editor e use o bloco correspondente de `provisionar-equipe.sql`.
3. Troque `SEU_EMAIL_AQUI` pelo e-mail da conta. Rode o bloco de desenvolvedor só para a conta principal da equipe; use o bloco de professor para o professor.
4. Confira se a consulta mostra o papel esperado.

Não coloque o comando de promoção dentro do app: ele exige acesso administrativo ao banco.

## Configurar a IA na Vercel

A pasta `api/revisar.js` contém a função serverless chamada pelo editor. Ela exige sessão válida de aluno no Supabase e a função `consume_ai_review_quota` da migração 002. A chamada é limitada a 12 revisões por aluno por janela de uma hora e a 8 mil caracteres por código. No painel Vercel, em Settings → Environment Variables, crie estas variáveis para o ambiente de Preview e Production:

| Variável | Valor |
| --- | --- |
| `SUPABASE_URL` | URL do projeto Supabase |
| `SUPABASE_PUBLISHABLE_KEY` | Chave pública/publishable do Supabase (nunca service role) |
| `AI_API_URL` | Endereço completo da API compatível com Chat Completions |
| `AI_API_KEY` | Chave secreta do provedor de IA |
| `AI_MODEL` | Nome do modelo habilitado na conta do provedor |

Depois de preencher as variáveis, faça um novo deploy para a função receber a configuração. A configuração do navegador em `supabase/config.js` continua usando apenas URL e chave publicável. Não use a `service_role` em nenhum arquivo do Bitinho.

Nunca coloque `AI_API_KEY` em `config.js`, HTML, JavaScript do navegador ou GitHub. Se as variáveis da IA não forem configuradas, o botão continua oferecendo a revisão guiada local já existente. Na primeira revisão online de cada sessão, o aluno recebe um aviso antes de enviar o código e pode cancelar. Cada solicitação confirmada envia o código do exercício ao provedor escolhido; use isso somente depois de informar os alunos e revisar as regras de privacidade da escola.

## Etapas do projeto

1. Banco, autenticação e perfis seguros.
2. Conectar o Bitinho ao Supabase e preservar o modo de desenvolvimento local enquanto migramos.
3. Turmas, convites, atividades e painel inicial do professor (implementado na v1.3.21; falta publicar e conectar o projeto Supabase).
4. Exercícios criados pelo professor e acompanhamento de entregas (primeira versão implementada; critérios automáticos, feedback do professor e edição de atividades ainda podem evoluir).
5. Conteúdo e trilhas de acordo com a série.
6. Integração de IA no servidor, com limite de uso e proteção do código enviado (endpoint implementado; precisa de uma API de IA e variáveis na Vercel).
7. Publicação do site e instalação como PWA.
8. Revisão de privacidade, permissões e preparação para uma turma piloto.

O plano gratuito é apropriado para aprender e fazer um piloto pequeno. Antes de usar com uma turma real, precisamos revisar permissões e privacidade, especialmente porque pode haver alunos menores de idade.
