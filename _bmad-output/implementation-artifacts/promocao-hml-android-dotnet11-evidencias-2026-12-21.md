# Evidência de promoção HML, smoke Android e piloto .NET 11 — 2026-12-21

## Promoção de Dev para HML

Os PRs de preparação de release foram integrados e os quatro artefatos foram publicados em homologação:

| Componente | PR develop → release | Execução `PR TO MAIN` | Resultado |
| --- | --- | --- | --- |
| Shell | [#201](https://github.com/vyracare/vyracare-app-shell/pull/201) | [#50920543275](https://github.com/vyracare/vyracare-app-shell/actions/runs/50920543275), tentativa 2 | CI, testes e deploy HML passaram |
| Dashboard MFE | [#73](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/73) | [#50920552004](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50920552004) | CI, testes e deploy HML passaram |
| Finance MFE | [#113](https://github.com/vyracare/vyracare-app-finance-mfe/pull/113) | [#50920563094](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50920563094) | CI, testes e deploy HML passaram |
| Finance API | [#75](https://github.com/vyracare/vyracare-api-finance/pull/75) | [#50920569921](https://github.com/vyracare/vyracare-api-finance/actions/runs/50920569921) | testes .NET e deploy Terraform HML passaram |

O shell falhou na primeira tentativa porque a role OIDC `vyracare-app-shell-ci-codeartifact-read` confiava somente em uma branch experimental. A role tinha a política inline `CodeArtifactReadOnly`, limitada à leitura do repositório de pacotes do Design System. A política como código em `vyracare-infra-pipes-angular/infra/iam/app-shell-ci/main.tf` já declara o subject `repo:vyracare/vyracare-app-shell:ref:refs/heads/release/v*`. O trust da role foi atualizado para corresponder a essa regra e preservar o subject experimental anterior. Na tentativa 2, a configuração OIDC, build, testes, deploy HML e abertura da PR para `main` passaram.

## Smoke Android autenticado contra HML

O [smoke #50918829041](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50918829041) passou contra a release anterior de shell (`50593020070`). Após a promoção atual, o [smoke #50922166090](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50922166090) também passou. O segundo teste confirmou:

- APK Android de diagnóstico montado a partir da release shell HML `50920543275`;
- origem de WebView `https://localhost`;
- registro sintético HML HTTP 201 e login HTTP 200;
- `GET /api/finance/entries` HTTP 200;
- lista financeira vazia apresentada no aplicativo.

O workflow não usa `NATIVE_HML_TEST_JWT`. Ele cria uma conta e uma organização sintéticas com credenciais aleatórias e autentica pelo formulário Android. O segredo de repositório `PAT_TOKEN`, usado para baixar o artefato privado do shell, já estava configurado. Não criar ou enviar JWT para este workflow.

O script não exclui o usuário nem a organização sintéticos ao terminar. As execuções `50918829041` e `50922166090` deixaram registros de teste em HML; a limpeza controlada permanece pendente.

Este smoke valida login e leitura financeira da release atual em HML. Não valida gravação de lançamentos, idempotência ou recuperação de resposta perdida contra a API HML.

## Piloto .NET 11 de autenticação e tenancy

A [PR #130](https://github.com/vyracare/vyracare-api-authentication/pull/130) foi integrada à branch experimental `experiment/dotnet11-authentication` (commit `a8b344faccbb0926e13de000be079e830e399f94`). Ela usa o segredo dedicado `TENANCY_READ_TOKEN` para checkout privado com somente `contents: read`, sem persistir credenciais, e acrescenta asserções de isolamento entre tenants.

As execuções [#50920984659](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50920984659), [#50920984297](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50920984297) e [#50920984256](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50920984256) passaram. São testes sintéticos sem deployment.

O piloto real AWS continua bloqueado: `vyracare-dotnet11-pilot-dev` não existe e a leitura de parâmetros SSM em `/vyracare/dotnet11-pilot/` retornou `AccessDenied`. Esses testes não comprovam runtime .NET 11 no Lambda.

## Pendências para produção

As PRs de release para `main` foram abertas: shell [#202](https://github.com/vyracare/vyracare-app-shell/pull/202), dashboard [#82](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/82), finance MFE [#114](https://github.com/vyracare/vyracare-app-finance-mfe/pull/114) e finance API [#76](https://github.com/vyracare/vyracare-api-finance/pull/76). Permanecem sem merge enquanto o fechamento aguarda os testes financeiros integrados de escrita/recuperação e o piloto AWS .NET 11.

A reexecução do smoke OTA do APK legado Dev, [run #50116182736](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50116182736), continua `queued` sem jobs atribuídos; o consumo do OTA por esse APK não está comprovado.

- [x] Publicar shell, dashboard, finance MFE e finance API em HML.
- [x] Validar Android WebView autenticado e leitura da lista financeira na release HML atual.
- [x] Corrigir trust OIDC do shell para o padrão de release definido no Terraform.
- [x] Passar os testes sintéticos locais de auth/tenancy .NET 11.
- [ ] Validar escrita financeira, idempotência e recuperação de resposta perdida em HML.
- [ ] Executar piloto de runtime .NET 11 no Lambda real.
- [ ] Consumir e validar OTA Dev no APK legado da Play Store.
- [ ] Limpar os registros sintéticos criados pelos dois smokes HML.
- [ ] Promover para produção, validar e equalizar os três ambientes.
- [ ] Reestabelecer regra de uma revisão independente; o autor `lenin123` não pode aprovar o próprio PR.