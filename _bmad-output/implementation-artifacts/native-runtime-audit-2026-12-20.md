# Auditoria Native Federation: shell, cinco MFEs e pointers

Data da leitura: 20/12/2026. Esta auditoria é somente leitura; não houve alteração em IAM, secrets ou ambientes.

## Resultado por camada

| Camada | Estado confirmado | Evidência |
| --- | --- | --- |
| Cinco MFEs | Todos têm `@angular-architects/native-federation@22.3.2`, Angular Core 22.3.4 e targets `build-native`/`native-esbuild`; o `build` padrão ainda usa Webpack. | Leitura de `package.json` e `angular.json` da branch `main` nos cinco repositórios. |
| Artefatos Native em Dev | Os cinco pointers retornam `environment: dev`; os cinco `nativeEntry` respondem HTTP 200 e expõem `./Routes` e `./App` sob o nome de remote esperado. | Revisões e links abaixo. |
| Shell `develop` | Ainda usa `loadRemoteModule`; não tem `loadRemoteRoutes`. Logo, o shell integrado atualmente não consome os cinco artefatos pelo Native Federation. | `src/app/app.routes.ts` lido da branch `develop` do shell. |
| Shell candidato | O PR [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) adiciona o loader, mas continua aberto e não foi publicado. | Head `48046cca3835226eb493b5a15eb2c2f906abfea8`. Check estático passou; build confiável está bloqueado por credenciais AWS, conforme abaixo. |
| HML e produção | Os registros `nativeReleases` do shell candidato estão sem `pointerUrl`, `allowedOrigin` e `fallbackEntry` para os cinco remotes. As rotas públicas candidatas de pointer retornam HTML da aplicação, não JSON de release. | Configuração versionada em `environments.hml.ts`/`environments.prod.ts` e leitura HTTP das rotas abaixo. |

## Pointers Dev observados

| Remote esperado | Revisão | `remoteEntry.json` |
| --- | --- | --- |
| `vyracare-app-dashboard-mfe` | `a959d676-d445-40d0-82a8-098abcc9463c` | [pointer](https://d2pa8v44197z59.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-user-mfe` | `3d7768a4-1689-4af0-a360-bf8c30fe2bea` | [pointer](https://d2710smrq75ddz.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-profile-mfe` | `7f8b6321-8f14-4a62-93b2-bf8f0fe95184` | [pointer](https://d1lpmzrhig7ps0.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-proceedings-mfe` | `99cd3ff1-aeb9-49a5-a5f4-797691bafa8d` | [pointer](https://ditp5s2gar1bq.cloudfront.net/pointers/dev/current.json) |
| `vyracare-app-finance-mfe` | `1bdc1239-0dc4-46d2-84cf-c90c9d9c76e1` | [pointer](https://d1kcvdw68tlji9.cloudfront.net/pointers/dev/current.json) |

Cada `current.json` e o respectivo `nativeEntry` foram lidos por HTTPS. Os cinco entries retornaram HTTP 200 e declararam os `name` acima, com exposes `./App` e `./Routes`. Isso comprova cinco artefatos Native acessíveis em Dev, mas não a seleção/execução deles pelo shell atual.

## HML e produção

No shell candidato, todos os cinco `pointerUrl`, `allowedOrigin` e `fallbackEntry` estão vazios nos dois ambientes. Foi feita uma leitura HTTP read-only dos caminhos candidatos `https://<distribuição-do-MFE>.cloudfront.net/pointers/hml/current.json` e `/pointers/production/current.json` para as cinco distribuições. As dez respostas foram HTTP 200 com `Content-Type: text/html` e corpo iniciado por `<!doctype html>`; são fallback SPA, não pointers Native válidos. Não foi confirmado pointer ou `remoteEntry.json` Native ativo em HML ou produção.

## PRs, CI e bloqueios

- [Shell PR #176](https://github.com/vyracare/vyracare-app-shell/pull/176), head `48046cca3835226eb493b5a15eb2c2f906abfea8`, está aberto. O [run 50661243614](https://github.com/vyracare/vyracare-app-shell/actions/runs/50661243614) passou no check estático do evento de PR. O [run 50661238014](https://github.com/vyracare/vyracare-app-shell/actions/runs/50661238014) falhou no push confiável no passo `configure-aws-credentials` com `Could not load credentials from any providers`, antes de CodeArtifact, `npm ci`, build ou Jest.
- [Infra PR #36](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/36), head `4c3382ea68684574b6a5de4a4185caa862957909`, foi integrado em `bdaf8f16ccb331ccd45dd045996a6d306e3fda4b` às 18:46:42Z de 20/12/2026. Não há revisão formal registrada: `reviewDecision` está vazio e a lista de reviews está vazia. O merge commit tem zero check runs e zero statuses; não há checks pós-merge reportados. O merge integrou IaC, mas a role não foi aplicada na AWS e o secret `AWS_ROLE_ARN` não foi criado/configurado, conforme estado confirmado pelo responsável.
- O PR documental anterior [spec-driven #191](https://github.com/vyracare/vyracare-spec-driven/pull/191) está integrado em `main` pelo merge `0255d31ef9a017e39608aaed89eb79f961a50bc3`.

## Próximos passos

1. Fazer o apply protegido da role OIDC já integrada pelo #36 e configurar `AWS_ROLE_ARN` no repositório do shell. Esses dois passos operacionais ainda bloqueiam o build que lê CodeArtifact; depois deles, repetir build e Jest.
2. Integrar e publicar o shell com Native loader primeiro em Dev; validar autenticação, guards, isolamento e os cinco remotes reais.
3. Configurar e publicar pointers JSON imutáveis em HML, validar o shell e os cinco remotes; repetir depois em produção com smoke e rollback.

Até esses passos, a classificação correta é: **5/5 MFEs com artefato Native servido em Dev; 0/5 consumidos por Native pelo shell `develop`; nenhum pointer Native HML/produção confirmado.**

## Estado operacional pós-merge da role do shell

O #36 não executou `terraform apply`, não configurou secret no repositório do shell e não disparou por si só uma nova execução do workflow #176. A execução mais recente desse branch continua sendo o [run 50661243614](https://github.com/vyracare/vyracare-app-shell/actions/runs/50661243614), check estático de PR com sucesso, e o [run 50661238014](https://github.com/vyracare/vyracare-app-shell/actions/runs/50661238014), push que falhou em `configure-aws-credentials` antes do CodeArtifact. Portanto, o bloqueio atual do caminho de build privado é operacional: apply da role e configuração do ARN secreto. O build real, os testes e a promoção ainda não foram validados.
