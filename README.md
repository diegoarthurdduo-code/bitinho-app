# Bitinho

Protótipo mobile (iPhone e Android) para aprender habilidades digitais com lições curtas.

## Estrutura

```
index.html            página e ordem de carregamento
styles.css            identidade visual (tokens de cor, tipografia, componentes)
app.js                motor do app: telas, exercícios, progresso, medalhas
content/
  programacao.js      HTML e Python
  informatica.js      Informática essencial
  ia.js               IA e produtividade
```

## Versão do app

A versão atual aparece discretamente no canto inferior do app. Ao preparar cada atualização que será enviada ao GitHub, atualize a versão no rodapé do perfil e nas notas de lançamento em `app.js`, além da meta `app-version` em `index.html`. Use o formato `vMAJOR.MINOR.PATCH` (por exemplo, `v1.0.3` para `v1.0.4`). Assim, depois do `git pull`, a versão visível confirma qual atualização está instalada.

## Como adicionar conteúdo

**Nova lição:** copie um objeto de `licoes` em qualquer arquivo de `content/`, troque o `id` (único) e o texto.

**Novo módulo ou trilha:** adicione um objeto em `modulos` ou `trilhas`. Use `emBreve: true` para mostrar um módulo ainda sem lições.

**Nova disciplina:** crie `content/minha-disciplina.js` com `window.BITINHO.disciplinas.push({ id, ordem, nome, icone, descricao, trilhas })`, depois inclua um `<script>` em `index.html` antes de `app.js`. Ícones disponíveis: `code`, `folder`, `sparkle` (outros em `app.js`, objeto `P`).

## Apostila

Cada linguagem (HTML e Python) tem 15 capítulos: cinco básicos, cinco intermediários e cinco avançados, gerados a partir de `conteudoApostila` em `app.js`. Cada capítulo traz Explicação, Exemplo (código com notas ligadas às linhas e etapas), Passo a passo, Dicas e cuidados, Revisão e mapa mental. Os capítulos avançados estão ligados às lições práticas 5–9 de HTML e 7–11 de Python. Para acrescentar entrada/saída e erros comuns a um capítulo, adicione uma entrada em `extrasApostila` com a chave `lang-b1`, `lang-i1` ou `lang-a1` (avançado). O progresso de leitura fica em `S.apostila`; capítulos avançados liberam acessórios próprios do Bitinho.

## Tipos de exercício

| tipo | campos principais |
| --- | --- |
| `multipla` | `enunciado`, `opcoes`, `certa` (índice), `porque` |
| `lacunas` | `modelo` com `{{0}}`, `{{1}}`…, `banco`, `respostas`, `lang` (`html`, `python` ou `frase`), `porque` |
| `ordenar` | `etapas` (já na ordem correta; o app embaralha), `lang`, `porque` |
| `desafio` | `aceita` (lista de expressões regulares), `solucao`, `dica`, `lang`, `porque` |
| `prever` | `codigo`, `opcoes` de resultado, `certa` (índice), `lang`, `porque` |
| `corrigir` | `codigo` com erro, `opcoes` de correção, `certa` (índice), `lang`, `porque` |

`pista` (opcional) aparece no primeiro erro. `porque` explica a resposta certa.

## Regras de progresso

- Cada lição libera a seguinte dentro da mesma trilha.
- Pontos são dados só na primeira conclusão (bônus de 10 sem erros).
- Estrelas: 3 sem erros, 2 com até 2 erros, 1 com mais.
- Sequência: um dia sem estudar não quebra a sequência. Depois disso ela recomeça, sem penalidade em pontos, e o melhor recorde é mantido.

## Para virar app nativo

A lógica de conteúdo (`content/*.js`) é dados puros e pode ser reaproveitada em React Native ou Flutter, ou empacotada com Capacitor.

## Versão 1.3.16

A área Praticar agora tem uma aba própria na navegação e abre o editor em tela cheia. Os controles, mensagens, explicações, botões de cópia e download receberam uma hierarquia visual mais forte, com cores da identidade do Bitinho.

## Versão 1.3.15

A leitura dos capítulos ganhou tipografia maior, cartões com destaque por seção e ações com hierarquia visual mais clara.

## Versão 1.3.14

A área Praticar ganhou revisão guiada com sugestão de correção separada do editor. Para usar um modelo de IA, configure `window.BITINHO_IA_ENDPOINT` com um endpoint próprio que aceite `linguagem`, `exercicio`, `objetivo` e `codigo`, e retorne JSON com `explicacao`, `codigoCorrigido` e `passos`. A chave do provedor deve ficar no servidor, nunca no navegador. Sem endpoint, o app usa dicas locais. Os mapas mentais foram removidos e a leitura da Apostila e do editor ficou maior.

## Versão 1.3.13

A Apostila ganhou uma área Praticar em tela cheia para HTML e Python, com verificação didática, prévia isolada de HTML, cópia e download de código. Python não é executado no navegador.

## Versão 1.3.12

As mudanças de página, os toques nos botões e as notificações agora usam animações mais lentas e fluidas.

## Versão 1.3.11

O card “Continue aprendendo” voltou ao visual anterior. As ações e transições entre páginas ficaram mais suaves.

## Versão 1.3.10

O card “Continue aprendendo” ganhou hierarquia mais clara, progresso legível, botão destacado e tipografia de sistema no estilo iOS.

## Versão 1.3.9

Barras de navegação voltam ao fundo normal. Botões mantêm brilho e resposta ao toque em intensidade reduzida.

## Versão 1.3.8

Barras e botões ganharam reflexos de vidro que acompanham o toque ou o cursor, com movimento sutil ao interagir.

## Versão 1.3.7

Barras de navegação e botões ganharam um efeito de vidro translúcido, mantendo o restante das telas sem esse efeito.

## Versão 1.3.6

A tela inicial destaca o próximo passo de estudo e oferece retomada rápida da Apostila. Os capítulos apresentam título e progresso no topo, revisão antes das ações finais, prática em destaque e navegação mais clara para o capítulo seguinte.

## Versão 1.3.5

Na criação da conta, o aluno seleciona a 1ª, 2ª ou 3ª série do Ensino Médio. A escolha fica salva no perfil para uso futuro na organização do conteúdo.

## Versão 1.3.4

O cadastro e o login aceitam somente endereços de e-mail válidos terminados em `@gmail.com`.

## Versão 1.3.3

A personalização do Bitinho agora abre ao tocar no mascote da tela inicial. A barra inferior foi reduzida para quatro abas.

## Versão 1.3.0

A Apostila passa a oferecer 15 capítulos por linguagem: 5 básicos, 5 intermediários e 5 avançados, incluindo novos mapas mentais e exemplos anotados. Cada capítulo avançado se conecta a uma lição prática desbloqueável e libera um visual novo para o Bitinho. As lições novas trazem exercícios de previsão de saída e correção de código junto aos formatos existentes. Gabarito e explicação aparecem depois da resposta.

## Versão 1.2.2

Os cards das skins do Bitinho agora têm fundos mais coloridos, brilho e animações de hover. As skins bloqueadas podem ser selecionadas para mostrar um aviso de acesso negado e as instruções para desbloqueá-las: concluir o capítulo correspondente da apostila ou resolver o desafio exclusivo. A área de visualização do mascote foi mantida.

## Versão 1.2.1

A tela inicial conta com fundo interativo e reações do Bitinho. O mascote continua visível mesmo quando há uma foto de perfil, que fica na aba Perfil. A aba **Cantinho do Bitinho** reúne 20 visuais que são desbloqueados ao concluir capítulos de HTML e Python, além de cinco exercícios especiais que liberam skins exclusivas. Os acessórios e o progresso são salvos por conta neste aparelho. A tela de login também exibe a identidade da Codexa.




