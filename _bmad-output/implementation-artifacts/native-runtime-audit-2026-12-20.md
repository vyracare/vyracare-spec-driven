# Auditoria Native Federation: shell, cinco MFEs e pointers

Data da leitura: 20/12/2026. Esta auditoria é somente leitura; não houve alteração em IAM, secrets ou ambientes.

## Resultado por camada

| Camada | Estado confirmado | Evidência |
| --- | --- | --- |
| Cinco MFEs | Todos têm `@angular-architects/native-federation@22.3.2`, Angular Core 22.3.4 e targets `build-native`/`native-esbuild`; o `build` padrão ainda usa Webpack. | Leitura de `package.json` e `angular.json` da branch `main` nos cinco repositórios. |
| Artefatos e shell Native em Dev | O publish Native #50673438268 foi concluído. Os cinco pointers e `nativeEntry` versionados respondem HTTP 200; manifests têm os nomes esperados e expõem `./App` e `./Routes`. Os 149 assets referenciados pelos manifests responderam HTTP 200. | Verificação pública pós-publish e [evidência detalhada](native-shell-dev-artifact-originpath-2026-12-20.md). |
| Shell `develop` | Usa `loadFederatedRoutes`/`NATIVE_FEDERATION` com fallback legado `loadRemoteModule`; as rotas podem selecionar Native quando o pointer de ambiente está configurado. | `src/app/app.routes.ts` lido da branch `develop` do shell após merge do #176. |
| Shell Dev publicado | O PR [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) está integrado e o artefato validado foi publicado em Dev; os checks do build confiável passaram. | Merge `7c80c0934a9c7936a7d5ac79fd14a352b05f0c6e`; run [#50668258805](https://github.com/vyracare/vyracare-app-shell/actions/runs/50668258805); release [#50673438268](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50673438268). |
| HML e produção | Os domínios Native dedicados têm 10 pointers/entries válidos e 298/298 assets verificados. Os cinco `nativeReleases` nas configurações HML/produção do shell seguem vazios, então esses ambientes ainda não carregam os remotes via shell Native. | `scripts/native-shell-csp-origins.json`, `environments.hml.ts`/`environments.prod.ts` e leitura HTTP pós-publish de 20/12/2026. |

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

Na branch `develop`, os cinco `pointerUrl`, `allowedOrigin` e `fallbackEntry` do shell permanecem vazios em HML e produção. Os domínios legados dos MFEs servem fallback SPA nesses caminhos; a cadeia Native usa domínios CloudFront dedicados e separados, já listados em `scripts/native-shell-csp-origins.json`. Nos domínios dedicados, os cinco pointers HML e cinco de produção retornaram HTTP 200 `application/json`; todos os `nativeEntry` retornaram HTTP 200 com nome/`./App`/`./Routes` esperados. Os 298 assets referenciados pelos dez manifests responderam HTTP 200 com CORS ao `Origin` do shell correspondente. O PR shell [#179](https://github.com/vyracare/vyracare-app-shell/pull/179) adiciona a configuração dos cinco pointers HML e o build imutável do shell HML; está aberto, sem dispatch HML.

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
- O PR shell [#179](https://github.com/vyracare/vyracare-app-shell/pull/179) adiciona a cadeia de build/pacote HML do shell sem publicar no ambiente. Os runs trusted Dev/HML [#50676234251](https://github.com/vyracare/vyracare-app-shell/actions/runs/50676234251) e [#50676234279](https://github.com/vyracare/vyracare-app-shell/actions/runs/50676234279) passaram, assim como o check estático [#50676355333](https://github.com/vyracare/vyracare-app-shell/actions/runs/50676355333). O artefato HML tem ID `17386556387` e digest `sha256:113723cace0238cd58e5b09728443e1ffd847296d32bf3e2ce02c305b8343d90`; nenhum dispatch HML foi realizado.
- O PR documental anterior [spec-driven #191](https://github.com/vyracare/vyracare-spec-driven/pull/191) está integrado em `main` pelo merge `0255d31ef9a017e39608aaed89eb79f961a50bc3`.

## Próximos passos

1. Executar smoke autenticado no Dev com uma sessão/token válido, cobrindo o shell e as rotas dos cinco MFEs.
2. Revisar/integrar #179 após checar seus artefatos imutáveis; merge em `develop` aciona o CD Webpack Dev existente e pode sobrescrever o index Native Dev, então planejar/validar a recuperação Native Dev antes de qualquer merge. Depois do merge, despachar HML separadamente, verificar index e os cinco remotes no browser e executar smoke autenticado/rollback. Nenhuma publicação HML foi feita.
3. Após HML passar no smoke, criar/validar a build Native de produção do shell (os pointers Production existem e são saudáveis), revisar separadamente e promover produção com smoke autenticado e rollback.

Estado atual: **5/5 MFEs servidos por pointers/entries Native em Dev, com 149/149 assets HTTP 200; shell Native publicado em Dev. HML/produção têm pointers/entries Native dedicados e 298/298 assets HTTP 200, mas o shell `develop` ainda não aponta para eles; PR #179 prepara build/config HML e permanece sem dispatch. Smoke autenticado continua pendente.**
