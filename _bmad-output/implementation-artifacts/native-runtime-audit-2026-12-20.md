# Auditoria Native Federation: shell, cinco MFEs e pointers

Data da leitura: 20/12/2026. Esta auditoria é somente leitura; não houve alteração em IAM, secrets ou ambientes.

## Resultado por camada

| Camada | Estado confirmado | Evidência |
| --- | --- | --- |
| Cinco MFEs | Todos têm `@angular-architects/native-federation@22.3.2`, Angular Core 22.3.4 e targets `build-native`/`native-esbuild`; o `build` padrão ainda usa Webpack. | Leitura de `package.json` e `angular.json` da branch `main` nos cinco repositórios. |
| Artefatos e shell Native em Dev | O republish Native #50677318548 foi concluído após o CD Webpack automático; o index ativo SHA-256 é `5e34c1abee1e1f2877ef3fdfcef40659be5102548673be904076adff2e425500`. Os cinco pointers/entries respondem HTTP 200; 149 assets referenciados responderam HTTP 200. | Verificação pública pós-publish e [evidência detalhada](native-shell-dev-artifact-originpath-2026-12-20.md). |
| Shell `develop` | Usa `loadFederatedRoutes`/`NATIVE_FEDERATION` com fallback legado `loadRemoteModule`; Dev e HML apontam para os respectivos pointers Native. Produção ainda não tem configuração Native no shell. | `src/app/app.routes.ts` e environment files após merge do #179. |
| Shell Dev publicado | O PR [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) está integrado e o artefato validado foi publicado em Dev; os checks do build confiável passaram. | Merge `7c80c0934a9c7936a7d5ac79fd14a352b05f0c6e`; run [#50668258805](https://github.com/vyracare/vyracare-app-shell/actions/runs/50668258805); release [#50673438268](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50673438268). |
| HML e produção | Os domínios Native dedicados têm 10 pointers/entries válidos e os 298 assets do conjunto HML/produção foram verificados. O shell Native HML foi publicado; os cinco `nativeReleases` de produção continuam vazios no shell. | `scripts/native-shell-csp-origins.json`, environment files, workflows/builds e leitura HTTP de 20/12/2026. |

## Pointers Dev observados

| Remote esperado | Revisão | `remoteEntry.json` |
| --- | --- | --- |
| `vyracare-app-dashboard-mfe` | `a959d676-d445-40d0-82a8-098abcc9463c` | [pointer](https://d2pa8v44197z59.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-user-mfe` | `3d7768a4-1689-4af0-a360-bf8c30fe2bea` | [pointer](https://d2710smrq75ddz.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-profile-mfe` | `7f8b6321-8f14-4a62-93b2-bf8f0fe95184` | [pointer](https://d1lpmzrhig7ps0.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-proceedings-mfe` | `99cd3ff1-aeb9-49a5-a5f4-797691bafa8d` | [pointer](https://ditp5s2gar1bq.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-finance-mfe` | `1bdc1239-0dc4-46d2-84cf-c90c9d9c76e1` | [pointer](https://d1kcvdw68tlji9.cloudfront.net/pointers/dev/current.json) |

Cada `current.json` e o `nativeEntry` indicado foram lidos por HTTPS após o publish Native Dev. Os cinco manifests retornaram HTTP 200, declararam os `name` acima e expõem `./App` e `./Routes`; os 149 assets referenciados nos manifests também retornaram HTTP 200. Os caminhos são versionados sob `/releases/dev/<source>/<digest>/native/remoteEntry.json`; uma requisição a `/remoteEntry.json` na raiz do domínio remoto não é o caminho do pointer.

## HML e produção

Na branch `develop`, os cinco `pointerUrl`/`allowedOrigin` do shell HML foram configurados pelo PR [#179](https://github.com/vyracare/vyracare-app-shell/pull/179), integrado no merge `8ae97e5876a4917b878e1008904d669cfe6bebc7`. Em 20/12, os cinco pointers HML e os `nativeEntry` versionados atuais retornaram HTTP 200; os manifests declararam `vyracare-app-{dashboard,user,profile,proceedings,finance}-mfe` e expuseram `./App`/`./Routes`. O shell Native HML foi publicado pelo run [#50677677329](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50677677329); o index/hash público e os três caminhos principais foram verificados. Os domínios Native dedicados de HML e produção têm 10 pointers/entries válidos; os 298 assets referenciados pelos dez manifests haviam sido verificados com HTTP 200 e CORS para o `Origin` correspondente. O shell ainda não tem a configuração/build Native de produção, e não houve release Native de produção.

| Remote | Native HML | Native produção |
| --- | --- | --- |
| Dashboard | `d15yqd5pbrwdud.cloudfront.net` | `d3sds5ygadkhv7.cloudfront.net` |
| Usuários | `d2bd6w4o0b92ro.cloudfront.net` | `d4k830p3xjyw0.cloudfront.net` |
| Perfil | `d2o78hztoi8xc.cloudfront.net` | `d3n9hgo8cj0zs0.cloudfront.net` |
| Procedimentos | `d2r7wwi7l31m8c.cloudfront.net` | `d3rrv346gf00mj.cloudfront.net` |
| Financeiro | `d1iy4ytzngbghf.cloudfront.net` | `d1e1d7c97pcu7b.cloudfront.net` |

## PRs, CI e bloqueios

- [Shell PR #176](https://github.com/vyracare/vyracare-app-shell/pull/176) foi integrado em `develop`; o build confiável e Jest passaram no [run #50668258805](https://github.com/vyracare/vyracare-app-shell/actions/runs/50668258805), produzindo o artefato verificado descrito na evidência detalhada.
- O PR IaC #36 foi integrado e a role de leitura do CodeArtifact/AWS_ROLE_ARN do build foi aplicada/configurada. Separadamente, o PR IaC [#39](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/39) foi integrado e aplicado após plano remoto sem drift (`0 add, 6 change, 0 destroy`), corrigindo as roles de release Dev/HML/produção.
- O publish Native Dev [run #50673438268](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50673438268) terminou com sucesso; index, rotas públicas, pointers e remotes estão documentados na evidência detalhada. Não foi executado smoke autenticado.
- O merge #179 acionou o CD Webpack Dev [run #50676851981](https://github.com/vyracare/vyracare-app-shell/actions/runs/50676851981), que terminou com sucesso e mudou o origin padrão para `/20261220203750`; CloudFront está `Deployed`.
- O republish Native Dev [run #50677318548](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50677318548) terminou com sucesso usando o artefato do trusted build #50676234251: ID `17385974252`, digest `sha256:f26509fc236cb3b2c4a12044ae30a59a0766b1358f36b769aafe44b7ff1b9c85`. Index ativo SHA-256 `5e34c1abee1e1f2877ef3fdfcef40659be5102548673be904076adff2e425500`; `/`, `/login` e `/dashboard` retornam 200 com esse hash; os cinco Dev pointers/entries seguem HTTP 200.
- O merge #179 (`8ae97e5876a4917b878e1008904d669cfe6bebc7`) integrou a cadeia de build HML. Runs trusted Dev/HML #50676234251 e #50676234279, mais o check #50676355333, passaram; artefato HML ID `17386556387`, digest `sha256:113723cace0238cd58e5b09728443e1ffd847296d32bf3e2ce02c305b8343d90`.
- O release Native HML [run #50677677329](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50677677329) terminou com sucesso. Active SHA `0967313a306ebfe29ae9fe52e135397628f791495b353ad94d1f59a3aa094e1b`, invalidation `I49BBBBZEVL58WH0UACF3XAR2A`; distribuição `E21HSV0KJOY9DD` está `Deployed`, `OriginPath=/blue/20261220065111`; `/`, `/login` e `/dashboard` respondem HTTP 200 com esse hash. Os cinco pointers/entries atuais retornam HTTP 200 e os manifests têm nomes esperados com `./App`/`./Routes`.
- O PR documental anterior [spec-driven #191](https://github.com/vyracare/vyracare-spec-driven/pull/191) está integrado em `main` pelo merge `0255d31ef9a017e39608aaed89eb79f961a50bc3`.

## Próximos passos

1. Executar smoke autenticado no Dev com uma sessão/token válido, cobrindo o shell e as rotas dos cinco MFEs.
2. Executar smoke autenticado em HML e validar recuperação/rollback com sessão válida; o release e endpoints públicos foram verificados, sem sessão autenticada.
3. Implementar e revisar build Native/artefato imutável de produção do shell (os pointers Production dos cinco remotes existem e são saudáveis). Só após smoke HML, promover produção e confirmar smoke autenticado e rollback.

Estado atual: **5/5 MFEs servidos por pointers/entries Native em Dev e HML; Dev tem 149/149 assets HTTP 200 e o shell Native está publicado com index/hash verificados. HML também está publicado: cinco pointers/entries atuais e as rotas `/`, `/login`, `/dashboard` respondem HTTP 200 com o hash ativo. Smoke autenticado Dev e HML continua pendente. O shell ainda não tem config/build Native de produção e nenhum dispatch Native de produção foi feito.**

## Proteção e revisão no GitHub

A API organizacional /orgs/vyracare/rulesets respondeu HTTP 403 (Upgrade to GitHub Team). A leitura de 21 repositórios encontrou quatro proteções legadas de main com zero approvals exigidas e uma proteção (templates-angular) com uma aprovação; nos demais repositórios não foi encontrada proteção legada ou a leitura estava bloqueada. Rulesets de repositório acessíveis retornaram zero. O plano atual bloqueou a leitura/configuração de finance-mfe, api-tenancy, app-mobile e infra-mobile; os oito nomes/alvos originais não apareceram nesta leitura. A organização tem apenas lenin123, identidade do token atual, então o autor não pode aprovar o próprio PR e será necessário outro colaborador com escrita. Nenhuma política foi alterada; não criar alvos inferidos. GitHub informa que rulesets por repositório estão disponíveis em Free para repositórios públicos e rulesets organizacionais exigem Team.
