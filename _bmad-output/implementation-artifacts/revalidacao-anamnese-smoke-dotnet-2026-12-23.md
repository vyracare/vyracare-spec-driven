---
title: Revalidação da anamnese, smokes e patch de dependências .NET
type: closeout-evidence
status: web-and-android-smokes-passed-dev-hml-production
date: 2026-12-23
---

## Ficha complementar de contraindicações

- A implementação da MFE está no PR [#78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78), integrado em `8340536d4c6a1ca73a0327b18eebb3594749bc21`.
- O contrato tipado do cliente/API está no PR [#62](https://github.com/vyracare/vyracare-api-client/pull/62), integrado em `a426d057128cf63ad1380235e664ea347374a75b`.
- O formulário da branch `main` contém os cinco grupos e as 13 perguntas solicitadas, numeradas, com opções Sim/Não e campo de detalhes obrigatório quando houver resposta positiva.
- O smoke sintético de gravação das contraindicações passou no [run #51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731).
- A MFE User foi publicada pelo Native Federation nas três faixas a partir do mesmo commit `ac274a056c1c7c70cda04e63196101b055704349`: [Dev #51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191), [HML #51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616) e [produção #51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615). Os três workflows concluíram build, upload e promoção com sucesso.

## Autenticação e Native Federation

- Conferi apenas nomes/metadados dos secrets no repositório `vyracare-app-mobile`, sem ler valores. Os Environments `native-dev-webview`, `native-hml-webview` e `native-production-webview` têm os secrets de e-mail, senha e JWT próprios de cada faixa (`NATIVE_{DEV,HML,PRODUCTION}_TEST_*`). Não é necessário recadastrar os JWTs.
- Dev e HML usam e-mail/senha para obter uma sessão fresca quando o workflow inicia; o JWT salvo é fallback e pode expirar. Não reutilizar conta entre ambientes.
- Para revisar/rotacionar manualmente: abra [Settings → Environments](https://github.com/vyracare/vyracare-app-mobile/settings/environments), selecione `native-dev-webview`, `native-hml-webview` ou `native-production-webview` e role até **Environment secrets**. Use **Update** para um secret existente ou **Add environment secret** para um novo, mantendo nome/valor da mesma faixa. Nomes JWT exatos: `NATIVE_DEV_TEST_JWT`, `NATIVE_HML_TEST_JWT`, `NATIVE_PRODUCTION_TEST_JWT`; não inclua `Bearer` nem aspas. Como e-mail/senha já estão configurados, não é preciso atualizar JWT para o smoke atual.
- Para executar o smoke web manualmente: **Actions** → **Native Federation authenticated web smoke** → **Run workflow** → branch `main` → escolha `dev`; após sucesso repita para `hml` e `production`. O workflow seleciona os secrets do Environment correspondente.
- Os smokes autenticados web passaram para cinco rotas em [Dev #51293513406](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51293513406), [HML #51331579762](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51331579762) e [produção #51331847971](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51331847971).
- O diagnóstico Android Dev passou em [run #51332253394](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51332253394); o smoke Android HML foi repetido após a nova publicação e passou em [run #51339844055](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51339844055); e Android produção passou em [run #51334518250](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51334518250). Os três construíram/validaram a sessão de teste e exercitaram as cinco MFEs no emulador. Os diagnósticos não ativam OTA nem publicam o app nas lojas.
- Passos manuais para revisar/rotacionar os secrets estão em [native-android-smoke-secrets-2026-12-21.md](native-android-smoke-secrets-2026-12-21.md). Os valores nunca devem ir para chat, logs ou documentação.

## Atualização de segurança do template .NET

- PR [#27](https://github.com/vyracare/template-dot-net-api/pull/27), commit `ccd8ba0`, atualizou JwtBearer para 10.0.16 e fixou `Microsoft.Bcl.Cryptography` em 10.0.16.
- `dotnet restore` passou com SDK 10.0.405; `dotnet list package --vulnerable --include-transitive` não encontrou vulnerabilidades conhecidas.
- `dotnet build` foi tentado, mas o template genérico contém identificadores literais `[name-generic]` e `[resource-generic]`, que só compilam após a geração de uma API concreta. A CI do PR passou e o PR foi integrado em `79140e6c8c2af259e9c87cc103ea6c073d38059a`.
- O patch atualiza o template e não altera APIs implantadas. O piloto de runtime .NET 11 nas seis APIs Lambda permanece pendente.

## Reexecução do CI Financeiro após liberação do Actions

- O [PR Finance MFE #134](https://github.com/vyracare/vyracare-app-finance-mfe/pull/134), com a correção do destino `develop` inexistente no fluxo auxiliar, foi integrado no commit `5c299e73225c125b093fb3d1de2d58d0c1163ff4`.
- No [PR Finance MFE #136](https://github.com/vyracare/vyracare-app-finance-mfe/pull/136), `operation-store` e `browser-store` passaram, mas o teste de integração Angular/API/Mongo ficou sem saída após o build e excedeu o limite de 35 minutos em [run #51325246618](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51325246618). O job foi reexecutado isoladamente; a nova tentativa ainda está em andamento. O PR não foi integrado nem promovido.
- A nova publicação do shell HML [run #51336601300](https://github.com/vyracare/vyracare-app-shell/actions/runs/51336601300) e do dashboard HML [run #51336679744](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/51336679744) passou; o smoke web autenticado HML pós-publicação [run #51339844237](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51339844237) também passou.

## Pendências abertas após esta revalidação

- [x] Smokes autenticados web e Android em Dev, HML e produção passaram; Android HML pós-publicação passou em #51339844055.
- [ ] Fechar a reexecução do teste de integração do Finance MFE #136; o último job ainda está em andamento. Validar também migração/recuperação/rollback do armazenamento de pendências e cenários de falha parcial antes de ativar flags.
- [ ] Produção Native aguarda revisão independente nos shell #224 e dashboard #106; outros PRs Native do user #83, profile #76 e proceedings #66 também exigem revisão. Não houve bypass nem promoção de produção desses PRs.
- [ ] Completar o piloto .NET 11 nas seis APIs. O piloto isolado em Lambda e a verificação sintética de `/health` passaram, mas as seis APIs seguem sem promoção de runtime; observabilidade/rollback e validações autenticadas/isolamento ainda são necessárias. A leitura CloudTrail continua negada pela IAM e o PR de infraestrutura #53 aguarda revisão.
- [x] A configuração de secrets dos três ambientes está presente; não há ação manual de credenciais necessária para os smokes. O procedimento de conferência/rotação está documentado acima.
- [x] A auditoria read-only das proteções `main` encontrou exatamente uma aprovação obrigatória nos oito repositórios `vyracare-app-dashboard-mfe`, `vyracare-app-shell`, `vyracare-app-proceedings-mfe`, `vyracare-app-profile-mfe`, `vyracare-app-user-mfe`, `vyracare-infra-pipes-angular`, `vyracare-infra-pipes-dot-net` e `templates-angular`.
- [ ] Os PRs Native/infra atuais de produção são de autoria `lenin123`, então essa conta não pode aprová-los. A identidade `codex` tem somente leitura nos repositórios; para integrar os PRs é preciso adicionar/atribuir outra pessoa com acesso de escrita como revisora independente.
- [ ] Apple/TestFlight continua adiado por decisão anterior.

## Rechecagem de builds e validações locais — 23/12/2026 13:48 UTC

- [x] Builds locais dos candidatos Native Federation `22.3.3` passaram para User, Profile, Proceedings e Finance usando Node 26.15.1; Shell e Dashboard já têm CI e publicação HML aprovados nesta rodada. User e Profile ainda apresentam avisos de orçamento CSS de 615 B e 774 B, respectivamente; não são falhas de build.
- [x] O pacote `@angular-architects/native-federation` `22.3.3` foi confirmado publicado no npm registry; isso confirma a disponibilidade do pacote, mas não promove os PRs por si só.
- [x] Oito testes locais de persistência/migração do Financeiro passaram no Chromium: sobrevivência a encerramento abrupto, IndexedDB, migração entre abas, rejeição de dados adulterados/corrompidos e preservação de operação pendente.
- [x] O workflow de rollback Financeiro #135 passou a validação offline em [run #51295689956](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51295689956). Os jobs `validate-target` e `rollback` foram ignorados por ser um evento de PR; não comprova reversão real em Dev.
- [ ] O job integrado do Finance MFE #136 foi cancelado pelo timeout configurado de 35 minutos em [run #51325246618](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51325246618), no passo de navegador/API/Mongo. Os builds e jobs de armazenamento passaram, mas os testes de navegador não produziram resultado; o diagnóstico permanece pendente.
- [ ] Os PRs que levam os candidatos Native a `main` continuam sem revisão independente, e o piloto .NET 11 ainda depende de acesso AWS mínimo e de integração da infraestrutura. As provas locais/CI não substituem aprovação, promoção ou rollback de ambiente.
## Publicação da persistência de contraindicações pela API Client — 23/12/2026

- [x] O contrato e o mapeamento Mongo da API Client cobrem os 13 booleanos nullable e o texto `details`; os handlers de criação/edição e os testes associados foram integrados no PR [#62](https://github.com/vyracare/vyracare-api-client/pull/62).
- [x] A promoção da API Client passou na sequência por Dev [#51215621436](https://github.com/vyracare/vyracare-api-client/actions/runs/51215621436), HML [#51216269031](https://github.com/vyracare/vyracare-api-client/actions/runs/51216269031) e produção [#51217254920](https://github.com/vyracare/vyracare-api-client/actions/runs/51217254920). Os três jobs concluíram Terraform Apply e publicação/atualização do alias `live` com sucesso. São os artefatos em sequência do PR de publicação [#66](https://github.com/vyracare/vyracare-api-client/pull/66); os SHAs dos commits de cada faixa são distintos por merges de release.
- [x] Consulta somente leitura das 18 Lambdas de negócio das seis APIs mostrou `dotnet10` em Dev, HML e produção. A Lambda isolada `vyracare-dotnet11-pilot-dev` está em `provided.al2023`. Portanto, as APIs foram publicadas com a persistência da ficha, mas a migração do runtime de negócio para .NET 11 continua pendente.
- [ ] Os runs de publicação comprovam entrega da API, não um CRUD autenticado específico das contraindicações em produção. A evidência de gravação sintética da MFE consta no run mobile #51201399731; os testes autenticados de Dev/HML permanecem registrados nas seções anteriores.