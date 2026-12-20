# Continuidade do fechamento — segurança, Native Federation e consumidores

Data: 20/12/2026. Este registro contém apenas verificações de leitura e alterações locais ainda não publicadas.

## Segurança da autenticação de pacote

- A configuração npm temporária de CodeArtifact ainda existe em `C:\Users\lenin\AppData\Local\Temp\vyracare-codeartifact-npm-auth-20261220\npmrc`. A verificação leu somente existência, tamanho e data do arquivo; o conteúdo e o token não foram lidos nem reproduzidos.
- O prazo de expiração informado pelo AWS CLI em uma execução anterior é 20/12/2026 20:32 (-03:00). Na verificação deste passe, a expiração ainda era futura.
- Nenhuma chamada AWS, remoção de arquivo, commit, push ou publicação foi feita neste passe. A tentativa anterior de remoção foi bloqueada pela revisão automática e não foi contornada.
- Antes de qualquer escrita remota, um administrador AWS deve negar/revogar o acesso CodeArtifact da identidade que emitiu o token, e o arquivo temporário deve ser removido pelo usuário ou administrador da máquina. Depois disso, conferir que o arquivo não existe e emitir uma nova credencial somente se necessária, com duração e escopo mínimos.

## Native Federation

- A comparação remota atual de `experiment/native-five-remote-ci` contra `develop` (`95af0f2765af2f3f1fcff07f8b9c9fb2fad0bf10`) confirmou que a experiência (`546e52a9d3db28a308c564c9dccd4d10f7f1f5a7`) está 67 commits à frente, 2 atrás e diverge em 60 arquivos. Não existe PR aberto do shell para integrar essa branch.
- O manifesto atual da experiência declara Node `>=26.15.1 <27`, Angular `22.3.4`, Native Federation `^22.3.0` e `@module-federation/enhanced` `^2.9.5`. A versão de Angular/Node deixou de ser o motivo para rejeitá-la; o tamanho e a divergência continuam impedindo uma integração integral segura.
- O shell em `develop` continua usando Webpack. O smoke dinâmico anterior `#50609280832` compilou os cinco remotos nos dois formatos e passou em Chromium, mas não publicou artefatos nem mudou ambiente. O caminho pendente segue sendo um alvo Native aditivo, preservação do build Webpack e promoção isolada com proveniência/ETag.

### Ponteiros públicos de Dev

Os cinco `current.json` responderam HTTP 200 nesta checagem. O SHA do bundle no ponteiro não corresponde ao HEAD atual da branch `develop` do respectivo MFE:

| MFE | SHA publicado no ponteiro | HEAD atual de `develop` | Estado |
| --- | --- | --- | --- |
| Finance | `f4e40cf06125332181aa2e6608e4cd2e93a89177` | `963096288358f9a2f314fef824a1ef9076ef6b02` | Antigo |
| User | `99112c90a2d231d5a9b8a262c7df4485b0dca050` | `813115d803996f748da4e9d1d31311972d974627` | Antigo |
| Proceedings | `a1b904ad33102ace4e6723bca7db29199830b583` | `b4f16f47528a66b7d0d98909aad1a0cd265c51f4` | Antigo |
| Profile | `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` | `ea2c3c3e40e9284e59488d0e73bcc197f985e3db` | Antigo |
| Dashboard | `0be1cff5b93404a8f296fb64686ae421e8ce6113` | `ad9fe008697feb1fc3eba1c78053806d4e338297` | Antigo |

Portanto, HTTP 200 confirma disponibilidade dos ponteiros, não atualização para os fontes atuais. Os ponteiros Native de HML e produção continuam sem valores configurados na branch experimental.

## Design System

- Seis clones limpos temporários (shell, dashboard, user, profile, proceedings e finance) têm somente `package.json` e `package-lock.json` alterados para `@vyracare/design-system@^2.2.1`; cada diff tem 5 inserções/5 remoções e `git diff --check` passou.
- Foi tentada uma instalação limpa offline do shell com Node 26.15.1, npm 11.6.2 e um arquivo de configuração vazio; ela falhou com `ENOTCACHED` porque o tarball 2.2.1 não está no cache local. A chamada não usou rede nem a credencial pendente. Nenhum consumidor foi compilado contra o pacote 2.2.1 e nenhuma alteração de consumidor foi commitada ou enviada. A adoção e a validação em ambiente continuam pendentes.
- O `node_modules` do checkout comum do shell também não serve como evidência: nele há Angular 22.2.6, Design System 2.0.0 e nenhum Native Federation, enquanto o manifesto rastreado pede Angular 22.3.4. Não foi usado para declarar build Native válido.

## Estado remoto de PRs observado

- Sem PR aberto: shell, Financeiro MFE, API Financeira e Mobile.
- A infraestrutura .NET mantém o PR #19 como rascunho para preparar runtime próprio .NET 11. Os dois checks `validate` observados passaram, mas o PR não contém piloto em Lambda nem está pronto para integração.
- O teste de revisão da App #77 permanece aberto com `reviewDecision: REVIEW_REQUIRED`. A App registrou um review `APPROVED`, mas isso não satisfez a regra; é necessária uma identidade revisora elegível. O autor não pode aprovar o próprio PR, e as aprovações que contam precisam vir de pessoas com acesso write/admin. [Regras de revisão do GitHub](https://docs.github.com/en/pull-requests/how-tos/review-pull-requests/reviewing-proposed-changes-in-a-pull-request).
- Os inventários anteriores continuam indicando 18 Lambdas das seis APIs em `dotnet10`; este passe não executou chamadas AWS nem alterou runtime.
- A consulta à lista de membros da organização encontrou apenas `lenin123`; os PRs #19 e #77 também foram abertos por `lenin123`. Hoje não há uma segunda identidade humana na organização para aprovar o trabalho do proprietário. Restaurar uma aprovação exige convidar um revisor independente ou confirmar que outra conta existente, fora desta listagem, terá acesso de escrita aos repositórios.

## Regras temporárias de aprovação

- A consulta somente leitura ao endpoint de proteção de branch confirmou `required_approving_review_count: 0` em `develop` e `main` de shell, dashboard, API client e API proceedings (oito regras). Ainda não foi feita a restauração para uma aprovação.

## Próximos passos bloqueados e ordem

1. Neutralizar a credencial temporária e confirmar que o arquivo npmrc foi removido.
2. Revalidar a instalação limpa de `@vyracare/design-system@2.2.1`, criar PRs pequenos para os seis consumidores e validar builds/CI.
3. Integrar Native Federation incrementalmente no shell, publicar artefatos atuais somente em Dev, testar autenticação e reversão e então promover Dev → HML → produção.
4. Disponibilizar um SDK .NET 11 reproduzível e runtime próprio isolado sem alterar os deployments .NET 10 atuais; validar piloto, observabilidade e rollback antes de qualquer promoção.
5. Concluir fluxos financeiros integrados e a matriz Android, com fixtures sintéticos e aprovação de cada ambiente.
6. Disponibilizar uma pessoa revisora independente e restaurar uma aprovação nas oito regras temporárias do GitHub.
