# Checklists de Validacao

Este documento consolida as validacoes minimas para afirmar que a reconstrucao do ecossistema chegou a um estado utilizavel.

## Checklist de fundacao

- `.github` publicado com README de organizacao
- `vyracare-spec-driven` publicado
- reusable workflows publicados
- templates publicados

## Checklist de design system

- pacote publicado no CodeArtifact
- major `2.0.0` publicada, compativel com Angular 22; alinhar os consumers com o patch estavel mais recente antes de concluir a onda
- playground e testes executam em modo zoneless
- 43 suites e 153 testes aprovados na migracao Angular 22
- build da biblioteca, playground e Storybook aprovados
- auditoria das dependencias de producao sem vulnerabilidades conhecidas
- playground acessivel
- Storybook acessivel
- shell e MFEs conseguem instalar `@vyracare/design-system`
- componentes macro reutilizaveis existem no Design System, com testes, acessibilidade e responsividade
- shell e MFEs nao mantem copias locais de macros compartilhados

## Checklist da onda Angular 22 - shell e profile

- [x] migrations oficiais executadas em sequencia Angular 20 -> 21 -> 22
- [x] shell e profile usam Design System `2.0.0`
- [x] Module Federation atualizado para `22.0.0`
- [x] Zone.js removido do runtime e dos testes
- [x] instalacao limpa pelo lockfile aprovada
- [x] builds de desenvolvimento e producao aprovados
- [x] 143 testes aprovados entre shell e profile
- [x] `remoteEntry.js` responde e expoe `./Routes` e `./App`
- [x] auditoria de dependencias de producao sem vulnerabilidades conhecidas
- [x] pipeline do shell usa reusable workflow e instalacao deterministica
- [ ] migrar Webpack Module Federation para Application Builder/Native Federation apos prova em MFE piloto
- [ ] restaurar extracao agregada de licencas na migracao do builder
- [ ] corrigir fallback local de URLs profundas na migracao do dev-server
- [ ] reduzir o SCSS do cadastro de funcionario abaixo do warning budget

## Checklist de frontend

- shell acessivel em `dev`, `hml` e `prod`
- cada MFE publica `remoteEntry.js`
- shell resolve os remotos corretos por ambiente
- `environment.ts` e apenas local
- `environment.dev.ts` representa `develop`
- `environment.hml.ts` representa `release/*`
- `environment.prod.ts` representa `main`
- viewport de `320px`, `375px` e `430px` sem rolagem horizontal
- navbar compacto, busca global e menus flutuantes contidos na viewport
- barra inferior com `Inicio`, `Agenda`, `Pacientes` e `Menu`, com estado ativo e areas seguras
- `Menu` abre o sidebar como bottom sheet e permite fechamento por botao, backdrop e tecla Escape
- tabelas operacionais convertidas em cartoes rotulados no celular
- formularios em uma coluna e alvos de toque com no minimo `44px`
- modais mobile limitados a viewport e com rolagem interna

## Checklist de backend

- Lambdas criadas nos tres ambientes
- API Gateways criados nos tres ambientes
- rotas principais respondem `200`, `201`, `401` ou `409` conforme o caso de uso
- Swagger UI acessivel nas APIs publicadas
- `PayloadFormatVersion` das integrations em `2.0`

### Runtime .NET para Lambda

- [x] `.NET 11.0.1` STS e `.NET 10.0.16` LTS estao ativos na politica Microsoft consultada em 2026-12-21; ambos com fim de suporte em 2028-11-14
- [x] O runtime gerenciado AWS Lambda consultado continua sendo `dotnet10`; isso nao equivale a .NET 11 ser a versao mais recente da plataforma
- [x] As seis APIs foram promovidas em `dev -> hml -> prod`, e as 18 Lambdas continuam em `dotnet10`; os seis health checks, seis Swagger e seis preflights CORS passaram em cada ambiente
- [ ] Piloto de runtime proprio/contêiner para .NET 11, incluindo custo, cold start, patches, autorizacao, integracao real e rollback; nao iniciar promocao sem ADR e validacao funcional
- [ ] Validar fluxos autenticados das seis APIs em dev, hml e prod; health, Swagger e CORS nao provam cadastro, isolamento ou fluxos de negocio

Referencias: [politica de suporte .NET](https://dotnet.microsoft.com/en-us/platform/support/policy), [runtimes Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html).
## Checklist de dados e parametros

- `vyracare_db_dev` existente
- `vyracare_db_hml` existente
- `vyracare_db` existente
- parametros `/vyracare/shared/mongo-*` existentes
- parametros `/vyracare/shared/jwt-signing-*` existentes
- JSON dos parametros valido e sem BOM

## Checklist de pipelines

### Toolchains

- projetos Node possuem `.nvmrc` em `24.15.0` e `engines.node` em `>=24.15.0 <25`
- workflows Angular e mobile instalam Node `24.15.0`
- APIs e template .NET possuem `global.json` em `10.0.404`
- workflows .NET instalam SDK `10.0.404`
- instalacoes limpas usam os lockfiles versionados sem divergencia

### Angular

- PR para `develop` roda CI
- `develop` publica `dev` e abre PR para `release/<versionamento>`
- `release/*` roda CI, publica `hml` e abre PR para `main`
- `main` publica `prod`

### .NET

- PR para `develop` roda CI
- job de teste falha antes do build quando necessario
- `develop` publica `dev` e abre PR para `release/<versionamento>`
- `release/*` roda CI, publica `hml` e abre PR para `main`
- `main` publica `prod`

## Checklist da promoção sequencial do Finance MFE — 2026-12-20

- [x] [PR #104](https://github.com/vyracare/vyracare-app-finance-mfe/pull/104) integrada em develop; CI open-pr-develop e suíte sintética [run #50661235081](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50661235081) aprovados
- [x] Dev publicado pela [run #50661823396](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50661823396)
- [x] [PR #105](https://github.com/vyracare/vyracare-app-finance-mfe/pull/105) promoveu develop para release/v2026.12.20.46; HML publicado pela [run #50662096938](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50662096938)
- [x] [PR #106](https://github.com/vyracare/vyracare-app-finance-mfe/pull/106) promoveu a release para main; Prod publicado pela [run #50662631065](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50662631065)
- [x] HEAD de remoteEntry.js retorna HTTP 200 em [Dev](https://d3o6c5c7jpe5f0.cloudfront.net/remoteEntry.js), [HML](https://dfbztyfkhd77y.cloudfront.net/remoteEntry.js) e [Prod](https://d13ueuillnqp0s.cloudfront.net/remoteEntry.js)
- [x] Publicação limitada ao conteúdo de teste/workflow; feature gates permanecem sem alteração
- [ ] Regras de aprovação obrigatória configuradas e revisão formal de aprovador verificada
- [ ] Smoke test autenticado em Dev, HML e Prod
- [ ] Validar os fluxos autenticados no app Android/WebView

A evidência detalhada está em [_bmad-output/implementation-artifacts/financeiro-promocao-sequencial-dev-hml-prod-2026-12-20.md](_bmad-output/implementation-artifacts/financeiro-promocao-sequencial-dev-hml-prod-2026-12-20.md). HTTP 200 do artefato remoto não substitui validação autenticada.

## Checklist Native Federation Dev — 2026-12-20

- [x] Build dos cinco bundles correntes no [run #50692536632](https://github.com/vyracare/vyracare-app-shell/actions/runs/50692536632); pacote duplo validado com SHAs fixos
- [x] [PRs #40–#44](https://github.com/vyracare/vyracare-infra-pipes-angular/pulls) integrados: cache versionado, ETag condicional, validação de cache imutável e trust OIDC fixada
- [x] Os dez papéis OIDC do piloto aceitam o SHA exato do reusable workflow; claims de repo, branch, environment e audience foram preservados
- [x] Workflows Native fixados no SHA vigente e PRs dos cinco remotes integrados nas branches isoladas do piloto
- [x] Dashboard, User, Profile e Proceedings publicados em Dev; ponteiros e `native/remoteEntry.json` responderam HTTP 200 com CORS e cache imutável
- [x] Publicar Finance em Dev; run #50695869019, tentativa 5, passou; pointer e remoteEntry retornaram HTTP 200
- [x] PRs #21 e #22 do app mobile integraram emissão de JWT recente para smoke e correção da rota de entrada Android
- [ ] Cadastrar `NATIVE_DEV_TEST_EMAIL`/`NATIVE_DEV_TEST_PASSWORD` em `native-dev-webview` e `NATIVE_HML_TEST_EMAIL`/`NATIVE_HML_TEST_PASSWORD` em `native-hml-webview`, usando contas de teste separadas e ativas
- [ ] Após os smokes, promover os cinco remotes em `dev → homologação → produção` e validar shell/ponteiros em cada ambiente
- [ ] Reconciliar drift Terraform do CloudFront; não aplicar plano amplo que remova cache policy ou função ativa

O [relatório Native atualizado](../_bmad-output/implementation-artifacts/native-five-current-bundles-build-2026-12-20.md) contém as evidências, links das execuções e o passo a passo dos secrets de smoke por ambiente.
## Checklist de fechamento e evidencias atuais — 2026-12-21

- [x] Seis APIs .NET promovidas em dev, hml e prod; workflows de deploy e promocao listados no [relatorio de fechamento](../_bmad-output/implementation-artifacts/fechamento-evidencias-dev-hml-prod-2026-12-21.md)
- [x] Em cada ambiente, as seis URLs de health e Swagger retornaram HTTP 200; os preflights CORS responderam HTTP 204 com origem permitida
- [x] Piloto isolado do Dashboard Native Federation em Dev: build/test, upload imutavel, verificacao de claims OIDC e promocao do ponteiro passaram na [run #50712229514](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50712229514)
- [x] Rollback do piloto Dashboard concluido na [run #50713126752](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50713126752); pointer restaurado para commit `8c156422d77f9db83ebf00aff1b8854f767b592a`, remoteEntry respondeu HTTP 200 com CORS wildcard e cache `public, max-age=86400, immutable`; inputs temporarios removidos
- [ ] Completar Native Federation dos cinco remotes com shell em HML e produção; validar contratos, auth, cache, navegação, rollback e Android. Auditoria da `main` (21/12): Shell segue com builder Webpack e sem alvo Native; os cinco MFEs têm `build-native` opcional, mas também preservam Webpack como build padrão
- [ ] Validar o upload e a promocao usando AssumeRole OIDC real. O piloto verificou claims, mas os jobs de mutacao do bucket usaram Access Keys e as etapas de role OIDC ficaram skipped
- [ ] Executar smoke Android autenticado em Dev e HML. Os environments hoje têm apenas secrets JWT; a run #50763074640 falhou porque o JWT Dev estava expirado. Configure os quatro secrets de login do relatório Native para o workflow emitir JWT fresco em cada execução
- [ ] Resolver o download cross-repo de artefato no workflow mobile (falha associada ao `PAT_TOKEN`) e gerar artefato de shell com a correcao de loader antes de repetir o smoke
- [ ] Concluir financeiro de ponta a ponta: armazenamento seguro foi coberto por teste de migração IndexedDB v1→v2 no PR #111, mas seguem pendentes compatibilidade com cliente antigo, recuperação/rollback, falha parcial, integração API autenticada, permissões/isolamento e Android
- [x] Manifestos dos seis fronts declaram Angular Core 22.3.4 e CLI/build/SSR 22.3.2, versões estáveis mais recentes verificadas em 21/12/2026
- [x] `package-lock.json` dos seis repositórios resolve Core 22.3.4 e CLI/build/SSR 22.3.2 nos SHAs registrados na auditoria
- [x] Workflows `PUBLISH` nos seis SHAs atuais passaram `npm ci` e `npm run build`: Shell #50614112870, Dashboard #50613314926, User #50613453199, Profile #50613763175, Proceedings #50613595156 e Finance #50736132343
- [ ] Executar as suítes de teste completas (Jest/Karma) dos seis repos; `PUBLISH` comprova build/deploy, não a cobertura unitária de cada app
- [ ] Repor uma regra de aprovacao obrigatoria. A API GitHub bloqueou rulesets/protecao nas repos privadas no plano atual; requer plano elegivel ou alternativa suportada
- [ ] Revisar avisos de Actions que executam sob Node.js 24 embora declarem Node.js 20; atualizar actions sem quebrar reusable workflows
- [x] Apple/TestFlight permanece adiado conforme decisao do usuario

O detalhe dos bloqueios e resultados parciais esta no relatorio vinculado. Nao considerar a solucao totalmente fechada ate confirmar os itens funcionais e multiambiente acima.

## Checklist funcional minimo

- cadastro na autenticacao funciona
- login funciona
- shell consome a auth correta por ambiente
- shell carrega os MFEs corretos por ambiente
- APIs de client e proceedings respondem por gateway

## Checklist de governanca

- commits em portugues
- naming dos repositorios consistente
- naming dos recursos AWS consistente
- nenhuma credencial sensivel versionada
- READMEs dos repositorios centrais atualizados
- `.terraform.lock.hcl` versionado nos modulos Terraform executaveis
- nenhum diretorio `bin`, `obj`, `.terraform` ou `publish*` versionado
- especificacao atualizada para refletir o estado entregue e suas decisoes
- testes e builds proporcionais ao risco aprovados
- commits criados e enviados em todos os repositorios alterados
- impedimentos de push registrados explicitamente quando um remoto ou permissao nao existir

### Financeiro: lançamentos idempotentes — 2026-12-21

- [x] API Finance implementa `Idempotency-Key` opcional, gravação Mongo transacional, replay seguro por tenant, conflito HTTP 409 e consulta sem cache; PR [#69](https://github.com/vyracare/vyracare-api-finance/pull/69), integrado em `fdd9167`.
- [x] CI do PR #69 passou para testes replica-set, prova transacional, CI .NET e pacote gerenciado; publicação Dev pós-merge passou no [run #50731299342](https://github.com/vyracare/vyracare-api-finance/actions/runs/50731299342).
- [x] MFE envia/persiste chave, reconcilia resposta perdida e bloqueia payload divergente; PR #108, commit `f3f05ba`, CI final #50733510235 passou.
- [x] MFE publicado em Dev, HML e Prod após PRs #108, #109 e #110; runs #50733908051, #50734967637 e #50736132343 passaram. Os três `remoteEntry.js` retornaram 200.
- [x] API Finance publicada em Dev, HML e Prod após PRs #69, #70 e #71; health 200, rota protegida sem JWT 401 e preflight CORS 204 com `idempotency-key` nos três ambientes.
- [ ] Validar cliente/API autenticados com criação, replay, conflito de payload, isolamento tenant, confirmação perdida, recuperação e rollback. `entrySafeCreation` permanece desligado em Dev/HML/Prod.
- [x] PR #111 testa migração real de IndexedDB v1 sem store `keys` para v2 com regravação cifrada; foi integrado em `main` no merge `1e9acf6e4db2120fd79c7ac960b34625e988aaed`, e os checks `operation-store`, `browser-store` e `angular-and-synthetic-integration` passaram no [run #50794115783](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50794115783). Isso não publicou nem habilitou `entrySafeCreation`.
- [ ] Fluxo financeiro autenticado cliente/API segue pendente: criação, replay, payload conflitante, isolamento tenant, confirmação perdida, recuperação e rollback; `entrySafeCreation` continua desligado nos três ambientes.
- [x] Nomes de secrets para smokes WebView existem nos environments `native-dev-webview`, `native-hml-webview` e `native-production-webview`; os valores não foram lidos. Os smokes ainda precisam executar autenticação e validação após desbloqueio do GitHub Actions.

Detalhes: [`financeiro-idempotencia-lancamentos-api-2026-12-21.md`](../_bmad-output/implementation-artifacts/financeiro-idempotencia-lancamentos-api-2026-12-21.md).

### Auditoria Native e rollback — 2026-12-21

- [x] Run #50761178621 concluiu testes offline do empacotador e Chromium smoke, sem upload de artefato nem publicação; a execução usou a branch base do experimento, não o head do PR #191
- [x] Duas leituras estáveis confirmaram que os cinco pins atuais são históricos e divergem dos heads correntes; preservar os registros até reconstruir e verificar novos artefatos por SHA
- [x] PR [#191](https://github.com/vyracare/vyracare-app-shell/pull/191) foi integrado somente em `experiment/native-five-remote-ci` no merge `6d4ad84f21df0dd2a5f79c11969ba89ae3336390`; `package-tests` passou, enquanto captura/build foram ignorados naquela execução. Isso não integrou o piloto em `main` nem publicou bundles.
- [x] `pilot-release-promote.yml` é um piloto restrito a Dev. O teste de rollback desse fluxo usa store em memória; o rollback real do Dashboard Dev na run #50713126752 continua válido, mas não comprova rollback geral nem em HML/Prod
- [x] PRs [#216](https://github.com/vyracare/vyracare-app-shell/pull/216) e [#218](https://github.com/vyracare/vyracare-app-shell/pull/218) corrigiram, na branch experimental, as refs de origem para branches existentes e a validação do empacotador. Os testes unitários, de pacote e Angular passaram.
- [x] A execução manual [#51255857878](https://github.com/vyracare/vyracare-app-shell/actions/runs/51255857878) capturou duas vezes os cinco heads, construiu e verificou proveniência dos Native bundles e passou o smoke Chromium dos cinco remotes, com checagem de Financeiro. `plan_dual_release=false` e `upload_artifact=false`: nenhum bundle foi enviado ou publicado.
- [x] O snapshot daquela execução apontou todos os cinco heads como `historical-pin` em relação aos commits do lock: Dashboard `develop` `38dbe95ed40c5f354859fef6178d2545884b1c7f`; User `main` `ac274a056c1c7c70cda04e63196101b055704349`; Profile `main` `06229924073cd0201c0262c959dc1a1304348179`; Proceedings `main` `a1d790d39429afc029b34f5f1406f1ec945e729f`; Finance `main` `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2`.
- [x] O PR [#220](https://github.com/vyracare/vyracare-app-shell/pull/220) corrigiu a execução dual-format ao chamar `build-webpack:dev` em vez do alvo Native e validar o diretório de saída; integrado apenas em `experiment/native-five-remote-ci` no commit `eccf5cd6d928ad3d4fdc85d1389a037ca394e01c`. Todos os checks do PR passaram.
- [x] O run manual [#51259077369](https://github.com/vyracare/vyracare-app-shell/actions/runs/51259077369) passou build Native e Webpack dos cinco remotes, planos de publicação versionada locais e smokes Chromium dos dois formatos. `plan_dual_release=true`, `upload_artifact=false`: nenhum upload ou deploy ocorreu.
- [ ] Ainda falta integrar o conjunto Native em `main`, capturar/pinar um release imutável, exercitar upload e promoção com OIDC real, validar shell/MFEs autenticados em HML e produção, Android, cache e rollback. Manter `NAO PUBLICAR` até esses gates passarem.

### Fluxos guardados de rollback Native Dev — 2026-12-23

- [x] Criados fluxos manuais de rollback com preflight fail-closed nos cinco MFEs, serializados com o publisher Dev e usando `pilot-release-promote.yml` pinado, com `expected: current`.
- [x] A validação exige run anterior concluído com sucesso em `main`, publisher Native Dev, SHA exato e um único `angular-dist` não expirado, não vazio e pertencente ao run selecionado.
- [x] Sete testes locais passaram em cada MFE (35/35); `git diff --check` passou nos cinco worktrees.
- [x] YAML dos cinco workflows e o contrato de grupo, bucket, role, distribuição e reusable workflow foram verificados localmente.
- [x] CI offline dos PRs em quatro repositórios públicos passou ([Dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/51295640115), [User](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51295653644), [Profile](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/51295668323), [Procedimentos](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/51295677268)); os jobs de preflight/deploy foram ignorados no evento de PR.
- [x] Os cinco alvos históricos foram lidos pela API do GitHub; todos ainda tinham um artefato retido durante a inspeção. Esses runs são exemplos temporários, não pins permanentes.
- [ ] Integrar os PRs [Dashboard #102](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/102), [User #82](https://github.com/vyracare/vyracare-app-user-mfe/pull/82), [Profile #75](https://github.com/vyracare/vyracare-app-profile-mfe/pull/75), [Procedimentos #65](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/65) e [Financeiro #135](https://github.com/vyracare/vyracare-app-finance-mfe/pull/135) após revisão e checks aplicáveis. Nenhum rollback foi despachado nem ponteiro alterado.
- [ ] Desbloquear billing dos repositórios privados, validar o preflight de artefato e executar uma reversão controlada em Dev; depois verificar ponteiro, `remoteEntry.js` e smoke web/Android. O dispatch somente leitura Mobile [#51293513406](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51293513406) e CI privado Finance [#51295689956](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51295689956) foram recusados pré-runner (`runner_id: 0`). O orçamento de US$ 10 da organização não removeu o bloqueio.
- [ ] Implementar e verificar retenção segura de artefatos/pointers, recuperação e rollback em HML e produção antes de considerar os gates multiambiente concluídos.

Detalhes: [`native-dev-rollback-guard-2026-12-23.md`](../_bmad-output/implementation-artifacts/native-dev-rollback-guard-2026-12-23.md).

### Piloto .NET 11: OIDC para repositório privado — 2026-12-23

- [x] O PR [#53 de infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53) restringe a trust OIDC ao repositório exato e à branch exata `develop`, sem depender de GitHub Environment privado indisponível no plano atual. Commit `7e787ca`; workflow [#51251802773](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51251802773) passou.
- [x] Plano Terraform remoto com `develop`: somente atualização in-place da role `aws_iam_role.pilot_deploy`, zero recursos para criar ou destruir. Nenhuma alteração foi aplicada à AWS nesta etapa.
- [x] Validação local do módulo: `terraform fmt -check`, `terraform validate` e seis testes Terraform passaram; oito testes Python passaram e quatro testes dependentes de shell Unix foram ignorados no Windows.
- [ ] Obter revisão independente e integrar o PR #53; só depois aplicar a atualização da trust na role e provar `AssumeRoleWithWebIdentity` em workflow real da branch `develop`.
- [x] O PR [#55 da API Tenancy](https://github.com/vyracare/vyracare-api-tenancy/pull/55) foi integrado em `main` no commit `ebdd0164b41520faf4cb6c6afcb942a99683b315`; agora `global.json` seleciona SDK `11.0.101` e o projeto/testes estão em `net11.0`.
- [x] Validação local pós-merge em SDK temporário 11.0.101: restores com auditoria de dependências passaram, 28 testes passaram e `dotnet publish -c Release -r linux-x64 --self-contained false` gerou 38 arquivos. O teste em `InvitationMongoRecoveryTests.cs:51` ainda emite aviso xUnit2031, sem falhar a suíte.
- [x] A validação manual em main [#51262910265](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51262910265) passou restore, testes e geração de artefato Linux sem deploy. Isso comprova o pacote da Tenancy, não publicação em Lambda.
- [ ] O CI do PR [#51247409004, tentativa 3](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51247409004/attempts/3) e o `PUBLISH` [#51259438744](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51259438744) foram recusados pré-runner pelo limite/pagamento e não implantaram. O Mobile #51238787538 tentativa 5 e o smoke Dev #51260768995 também foram recusados pré-runner. Ver [_bmad-output/implementation-artifacts/github-actions-billing-recheck-2026-12-23.md](_bmad-output/implementation-artifacts/github-actions-billing-recheck-2026-12-23.md).
- [ ] O `PUBLISH` de Tenancy ainda chama o pipeline genérico que instala SDK `10.0.404`, enquanto `main` seleciona SDK `11.0.101` e `net11.0`; esse workflow não é um caminho de deploy .NET 11. Implementar e validar a esteira de piloto OIDC antes de publicar qualquer build Tenancy.
- [ ] Obter revisão independente e integrar o PR [#53 de infraestrutura](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53), depois aplicar a trust OIDC e provar `AssumeRoleWithWebIdentity` em workflow real da branch `develop`.
- [x] O environment `dotnet11-dev-pilot` foi criado em `vyracare-api-tenancy` com política de branch personalizada limitada a `develop`, compatível com a trust OIDC planejada.
- [ ] A branch `develop` ainda não contém workflow de deploy do piloto; nenhuma execução usou esse environment nem comprovou `AssumeRoleWithWebIdentity`.
- [x] A trust atual da role AWS corresponde ao repositório `vyracare-api-tenancy`, environment `dotnet11-dev-pilot` e branch `develop`. A PR #53 foi atualizada para preservar as três condições e o CI [#51357296635](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51357296635) passou; permanece `REVIEW_REQUIRED`.
- [x] Rechecagem IAM read-only: `ssm:DescribeParameters` e `access-analyzer:ListAnalyzers` agora são permitidos; os três parâmetros SecureString exclusivos do piloto existem. Nenhum valor foi lido.
- [ ] `cloudtrail:DescribeTrails` continua negado para `local_aws_user`. Essa consulta de auditoria segue pendente; nenhuma política IAM foi alterada nesta rechecagem.
- [ ] Executar o piloto real .NET 11 em Lambda, validar as seis APIs, autorização, isolamento por empresa, integrações, falhas e rollback; promover somente `dev -> hml -> prod` e só após esses gates. A validação local de Tenancy não comprova deploy nem o runtime .NET 11 em AWS.

Detalhes do smoke Native: [`native-current-heads-bundle-smoke-2026-12-23.md`](../_bmad-output/implementation-artifacts/native-current-heads-bundle-smoke-2026-12-23.md).

### Revalidação do Financeiro e promoção Native — 2026-12-23

- [x] O PR Financeiro [#136](https://github.com/vyracare/vyracare-app-finance-mfe/pull/136) contém o bump Native Federation para `22.3.3` e limites de tempo nos processos do harness de integração.
- [x] O primeiro teste integrado Financeiro [#51325246618](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51325246618) chegou ao browser/API/Mongo e foi cancelado após 35 minutos; builds, Jest, stores e Mongo descartável passaram. Não foi bloqueio de pagamento.
- [x] Após limitar processos e timeouts do Playwright, o CI [#51349899719](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51349899719) passou nos três jobs. A suíte sintética cobriu parcelas e idempotência, retry e recuperação, cliente antigo (HTTP 426), retirada, pró-labore, compra, confirmação perdida reconciliada sem duplicação, CORS e isolamento entre tenants.
- [ ] Os testes usam API e Mongo descartáveis; ainda falta o smoke autenticado no ambiente real. As quatro flags financeiras não apareceram no mapa `Environment.Variables` das Lambdas Dev/HML/Prod, então confirmar o provider de configuração efetivo antes de habilitar o rollout.
- [ ] O `PUBLISH` do Financeiro em `main` [#51336242127](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51336242127) concluiu deploy de produção para o commit `5c299e7`. O PR #136 continua aberto e sem decisão de review. Não integrá-lo diretamente em `main` antes do percurso Dev → HML → Prod: o workflow atual de `main` publica em produção.
- [x] Shell [#224](https://github.com/vyracare/vyracare-app-shell/pull/224) e Dashboard [#106](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/106) passaram builds Native versionados para Dev/HML/Prod e jobs de publicação HML nas execuções `#51336601300` e `#51336679744`.
- [ ] Shell #224 e Dashboard #106 permanecem `REVIEW_REQUIRED`; User #83, Profile #76 e Procedimentos #66 também aguardam revisão independente. Builds e smoke HML não substituem integração do conjunto candidato nem promoção final.
- [x] Smoke autenticado Web passou em Dev [#51293513406](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51293513406), HML [#51339844237](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51339844237) e Prod [#51331847971](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51331847971).
- [x] Smoke Native autenticado no emulador Android passou em Dev [#51332253394](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51332253394), HML [#51339844055](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51339844055) e Prod [#51334518250](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51334518250).
- [x] Os nomes dos secrets de smoke estão presentes nos environments `native-dev-webview` e `native-hml-webview`; os valores não foram lidos ou alterados.
- [ ] Ainda falta validar em aparelho físico a aplicação do OTA WebView. Os emuladores não provam que uma instalação existente baixou e aplicou o bundle atualizado.
