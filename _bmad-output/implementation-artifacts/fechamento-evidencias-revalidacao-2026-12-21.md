# Revalidação do fechamento — 21/12/2026

Este registro complementa os checklists anteriores. Em caso de divergência, os dados de execução citados aqui são mais recentes. Nenhum valor de secret foi lido e nenhum dado de produção foi migrado. A tentativa de deploy Financeiro em Dev publicou a versão Lambda 35 e moveu a alias `live` para ela antes de falhar ao configurar o API Gateway; o CORS anterior permaneceu ativo.

## Concluído e comprovado

- [x] Os PRs de documentação [#257](https://github.com/vyracare/vyracare-spec-driven/pull/257) e infra .NET [#44](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/44) foram integrados. O merge de #257 está registrado no commit `65e4328f0410d0a17ba9e46d13225660d6a8a684`.
- [x] Os environments `native-dev-webview` e `native-hml-webview` têm os nomes de secrets `NATIVE_*_TEST_EMAIL`, `NATIVE_*_TEST_PASSWORD` e `NATIVE_*_TEST_JWT`. Só os nomes foram listados; valores não foram acessados. O smoke faz login para obter JWT fresco e usa o JWT guardado como fallback.
- [x] Os builds Native da revisão shell `18f0edd57cf5c25cf4ce873e7ccead78666c504e` passaram para Dev [#50858181115](https://github.com/vyracare/vyracare-app-shell/actions/runs/50858181115), HML [#50858180770](https://github.com/vyracare/vyracare-app-shell/actions/runs/50858180770) e produção [#50858180723](https://github.com/vyracare/vyracare-app-shell/actions/runs/50858180723). Esses runs provam build do artefato, não promoção nos três ambientes.
- [x] O publisher Dev validou o artefato e seu digest, usou a role OIDC e concluiu a operação [#50859714210](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50859714210). O índice Dev ativo foi atualizado ao SHA-256 `04b71e3bcf0750e0847daaac496aa732a16d836a0881bd78aaa3e05e070fcffe`; a etapa do publisher confirmou as rotas públicas `/`, `/login` e `/dashboard`. A cópia anterior ficou preservada para rollback.
- [x] PR Financeiro [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) e PR de diagnóstico Android [#23](https://github.com/vyracare/vyracare-app-mobile/pull/23) estão integrados. Os testes do financeiro já registrados são sintéticos e não ativaram o armazenamento seguro no servidor.

## Ainda pendente

- [x] A auditoria pública Native [#50862596374](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50862596374) passou em 15/15 pointers/manifests: HTTP 200, cache e CORS para cinco remotes nos três ambientes. A repetição pós-publicação em produção também passou em [#50865601469](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50865601469). A auditoria valida disponibilidade/headers, não igualdade do conteúdo remoto com cada build source.

### Native Federation e Android

- [x] O smoke Android Dev [#50860369340](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50860369340) passou na repetição do job de emulador com o mesmo APK e artefato Native `18f0edd57cf5c25cf4ce873e7ccead78666c504e`. A tentativa anterior falhou por indisponibilidade transitória de rede/DNS no emulador, não por erro autenticado da API.
- [x] Após Dev passar, a mesma revisão foi publicada em HML pelo workflow [#50862246561](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50862246561); o índice HML ativo tem SHA-256 `73462e0a048d2312a00899c9bc9c50033d453f94173d7527d01e9e1ccc09cdd8`.
- [x] O smoke Android autenticado HML [#50862511683](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50862511683) passou após repetir somente o job do emulador: dashboard, pacientes, funcionários, procedimentos e financeiro renderizaram com manifesto Native e chamada autenticada. A primeira tentativa teve um GET do manifesto cancelado pelo WebView; a repetição passou nos cinco fluxos.
- [x] Após HML passar, a revisão foi publicada em produção pelo workflow [#50865184216](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50865184216). O índice ativo de produção é SHA-256 `1942e28772e24bda74f8889bf817e0b383ba4912ed47161edb8198f45cedcd85`; o índice anterior `4860c6eaf32e2edc934226f6650514b857f7c0a32e3aaafcf96a5d0e7e8a8f55` ficou preservado.
- [ ] Fazer smoke autenticado Android diretamente contra produção. Não há secret de conta de teste de produção configurado; os smokes autenticados atuais cobrem Dev e HML.
- [x] Verifiquei em S3 os backups dos índices anteriores nos três ambientes. Os objetos de rollback existem, usam cache imutável e o SHA-256 dos bytes lidos confere com o caminho: Dev `6cb11729…`, HML `08259e19…` e produção `4860c6ea…`.
- [x] Executei rollback e republicação sequenciais em Dev ([rollback #50871253554](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50871253554), [republicação #50871452335](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50871452335)), HML ([rollback #50871896683](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50871896683), [republicação #50872116332](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50872116332)) e produção ([rollback #50872562592](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50872562592), [republicação #50872745059](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50872745059)). Cada workflow verificou o hash ativo, o backup, a integridade dos recursos, a invalidação CloudFront e as rotas `/`, `/login` e `/dashboard`. Os índices foram restaurados aos hashes anteriores ao ensaio: Dev `04b71e3b…`, HML `73462e0a…` e produção `1942e287…`.

- [ ] A integração final do shell segue pendente: [PR #196](https://github.com/vyracare/vyracare-app-shell/pull/196) está aberto. O check do CI do release falhou ao assumir a role OIDC de leitura do CodeArtifact, cujo trust atual só inclui a branch Native de piloto. Abri [PR #49 de IAM](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/49) para confiar também em `release/v*`, mantendo a role somente leitura. `terraform fmt -check`, `terraform init -backend=false` e `terraform validate` passaram na configuração da PR; falta revisão independente e aplicação Terraform protegida. Depois, rerodar o CI e integrar o PR #196.

### CORS e APIs .NET

- [ ] O PR de CORS [#43](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/43) está integrado. A leitura AWS atual encontrou 25 APIs: 15 ainda permitem origem `*`, três APIs Finance têm origens explícitas e sete APIs CodeForge têm suas próprias origens explícitas.
- [ ] A primeira tentativa de aplicar CORS no Finance Dev ([workflow #50868157027](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50868157027)) falhou no Terraform Apply: API Gateway rejeitou `capacitor://localhost` (`Invalid format for origin`). O API Gateway conservou o CORS anterior (`https://dnhcnj7sdnfel.cloudfront.net` e `https://localhost`); a versão publicada 35 ficou associada à alias `live`. Um OPTIONS real para a origem CloudFront retornou 204 com `Access-Control-Allow-Origin` correto; uma origem arbitrária retornou 204 sem esse header. O endpoint permanece restrito, mas o CORS local Dev ainda aguarda o PR #45.
- [ ] Abri [PR infra .NET #45](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/45) para retirar `capacitor://localhost` das allowlists e ajustar os testes. O Android WebView usa a origem HTTPS `https://localhost`, mantida na configuração. Os checks `validate` [#50869224733](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50869224733) e `validate-dotnet11-release-path` [#50869224761](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50869224761) passaram. Falta revisão independente e merge; depois, repetir Dev antes de HML e produção.
- [ ] Todas as 18 Lambdas estão em `dotnet10` e pacote ZIP; os seis projetos API encontrados localmente ainda têm `TargetFramework=net10.0`. A Microsoft lista .NET 11 como STS suportado, mas a AWS lista apenas o runtime Lambda gerenciado `dotnet10`. O piloto .NET 11 real exige runtime próprio ou container e ainda não foi executado. Não confundir CI/RIE sintético com execução em Lambda.
- [ ] PR infra .NET #41 está integrado; o workflow [#50851773705](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50851773705) validou Terraform com provider mock e gates estáticos, sem alterar AWS. PR Auth [#130](https://github.com/vyracare/vyracare-api-authentication/pull/130) segue aberto; a integração RIE [#50786153742](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50786153742) passou, mas não implantou Lambda. Fazer o piloto isolado em Dev, provar rollback e observabilidade, e só então avaliar HML/produção.
- [ ] Aplicar a allowlist CORS por API primeiro em Dev, testar OPTIONS e chamadas autenticadas, depois HML e produção. Confirmar que origem de outro ambiente e origem arbitrária não passam no CORS; preservar os headers de idempotência do Financeiro.

### Financeiro, dados e governança

- [x] Falha parcial do lote e recuperação sintética passaram em [workflow #50661235081](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50661235081), com API/Mongo descartáveis: rejeitar a parcela 2/3 deixou zero faturas/recibos; repetir a mesma chave gravou um lote completo. O cenário não usa AWS nem dados reais.
- [x] Cliente e API Finance Dev passaram o smoke com confirmação perdida na [tentativa 2 do workflow #50054666273](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50054666273): a API confirmou três parcelas, o navegador perdeu a resposta 201 após o commit, a operação pendente sobreviveu a reload/migração local, uma consulta 404 manteve a chave e uma consulta 200 recuperou os três IDs; uma criação e duas consultas. O teste registrou apenas dados de tenant sintético em Dev.
- [ ] O PR #111 integrou o armazenamento IndexedDB criptografado e os testes de migração/corrupção, mas `financePendingEncryptedStorage=false` continua em todos os ambientes. Falta plano de ativação, cliente antigo, chave ausente/corrompida, concorrência e rollback com gates reais. Manter a migração desligada e validar navegador/Android antes de promover.
- [x] Migração autorizada HML→produção já concluída e documentada em [equalização de ambientes de 03/12](../../05-operations/equalizacao-ambientes-2026-12-03.md): somente Yasmin foi criada como administradora da T&Y, preservando Lenin/Tamela e os demais registros; empresas de teste não foram copiadas. Não repetir a migração. Continua pendente apenas a confirmação de login interativo pela própria Yasmin.
- [ ] Restaurar uma revisão obrigatória independente nas regras GitHub. A organização ainda precisa de uma segunda pessoa revisora elegível e de um plano/regra que aplique proteção nas repos privadas. Não foi feita autoaprovação nem bypass nesta rodada.
- [x] Apple/TestFlight permanece adiado conforme pedido anterior.

## Fontes de versão

- [Política de suporte .NET da Microsoft](https://learn.microsoft.com/en-us/dotnet/core/releases-and-support)
- [Runtimes AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)


### Revalidação adicional — 2026-12-21

- PR #49 de `vyracare-infra-pipes-angular` e PR #196 de `vyracare-app-shell` foram integradas em 18:48 UTC. O publish do shell em main passou no run [50873184849](https://github.com/vyracare/vyracare-app-shell/actions/runs/50873184849). O compose/publish do bundle web mobile passou em [50873388668](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50873388668).
- O publish do shell usou AWS Access Keys; o passo de OIDC foi ignorado. Portanto, o teste OIDC real pós-merge ainda não está comprovado.
- Os smokes autenticados Android Dev e HML passaram em [50860369340](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50860369340) e [50862511683](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50862511683), antes do último publish de shell. Os seis secrets de teste esperados estão configurados nos ambientes `native-dev-webview` e `native-hml-webview`; não registrar valores no documento.
- A inspeção do workflow Android encontrou comparação com nomes de workflow de build inexistentes. Foi aberta a PR [#30](https://github.com/vyracare/vyracare-app-mobile/pull/30) para alinhar os nomes observados nos runs reais. Depois de integração, repetir os smokes Android Dev e HML com artefatos correspondentes.
- Continuam abertas a PR [#45](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/45) (CORS) e a PR [#258](https://github.com/vyracare/vyracare-spec-driven/pull/258) (documentação). A revisão independente permanece necessária conforme a proteção de branches.


### Atualização do checklist — 2026-12-21 19:08 UTC

- A PR mobile [#30](https://github.com/vyracare/vyracare-app-mobile/pull/30) foi integrada às 19:05 UTC após os checks `mobile / contract`, `mobile / android` e `mobile / ios` passarem.
- O primeiro smoke pós-merge, [50876544623](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50876544623), confirmou o nome e hash do build e falhou ao localizar o índice dentro da estrutura `shell-releases/<ambiente>/<source-sha>/<package-sha256>/index.html`. O run não alterou publicação nem ponteiros.
- A PR mobile [#31](https://github.com/vyracare/vyracare-app-mobile/pull/31) corrige o padrão de busca. Checks estavam em andamento na última consulta.
- A PR de CORS [#45](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/45) foi integrada às 19:08 UTC. O deploy controlado de Finance Dev foi iniciado no run [50877042910](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50877042910); resultado ainda pendente.
- Os seis secrets de autenticação de smoke (e-mail, senha, JWT por ambiente) já estão presentes. Nenhum valor foi lido ou registrado.


### Correção e validação em andamento — 2026-12-21 19:20 UTC

- Correção da anotação anterior: os runs [50876544623](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50876544623) e [50877269486](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50877269486) usaram por engano o ID do artefato `mobile-shell-dist` com nome/hash do pacote Native e pararam na validação do metadata. Eles não chegaram a testar o layout de diretórios nem a autenticação Android.
- O run [50877639521](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50877639521) usou o artefato correto e validou/buildou o APK; a etapa do emulador Dev não passou: requests do ponteiro de release e da API de agenda foram cancelados antes da resposta. O preflight do login autenticado passou. O run [50879000141](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50879000141) está repetindo o smoke Dev após checagem pública do ponteiro e do preflight da API.
- Finance Dev foi implantado com sucesso em [50877042910](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50877042910). O preflight OPTIONS retorna 204 com a origem Dev permitida e sem `Access-Control-Allow-Origin` para origem externa.
- Finance HML foi implantado com sucesso em [50878092463](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50878092463), Lambda managed `dotnet10`, versão publicada 41. O preflight OPTIONS retorna 204 com a origem HML permitida e sem `Access-Control-Allow-Origin` para origem externa. O release HML `release/v2026.12.21.28` parte do mesmo SHA atual de `develop` (`583f8af515a769514a1f485f54307057059270c5`).
- .NET 11 permanece somente em validação estática/emuladores: a AWS documenta Lambda managed `dotnet10`, não `dotnet11`; a esteira genérica bloqueia custom .NET 11 fora de um workflow piloto isolado. O fluxo de Finance Dev/HML executado aqui usou .NET 10.


### Revalidação final desta rodada — 2026-12-21 19:30 UTC

- O workflow de produção Finance **PUBLISH** [#50879715622](https://github.com/vyracare/vyracare-api-finance/actions/runs/50879715622) concluiu com sucesso após o merge do PR [#72](https://github.com/vyracare/vyracare-api-finance/pull/72). A API Finance de produção identificada na AWS é `e60pd8ki1b`.
- O preflight real de produção para `https://d13ugmrrfi5a31.cloudfront.net` respondeu HTTP 204 e `Access-Control-Allow-Origin: https://d13ugmrrfi5a31.cloudfront.net`. A origem `https://example.invalid` recebeu HTTP 204 sem `Access-Control-Allow-Origin`. Isso comprova a política CORS do API Gateway, não autenticação funcional de usuário.
- Corrigindo a anotação de 19:20: o smoke Dev [#50879000141](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50879000141) concluiu e falhou no job do emulador, assim como [#50877639521](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50877639521). Ambos autenticaram no preflight e construíram o APK; o emulador registrou requests GET cancelados (`net::ERR_ABORTED`) para ponteiro e API antes de receber respostas. A rede do emulador reportou estado “not connected”; o smoke Android posterior ao último shell publish continua pendente.
- A inspeção encontrou uma referência ausente no log de rota Dev e um bloco de login duplicado em uma tentativa local de diagnóstico. Restaurei os scripts HML e acrescentei estado de página composto apenas por caminho, readyState e booleanos ao diagnóstico Dev. O PR mobile [#32](https://github.com/vyracare/vyracare-app-mobile/pull/32) está aberto; contrato e iOS passaram e o check Android ainda executa. O smoke não registra JWT nem texto de formulário.
- O pedido de passo a passo para os secrets foi conferido: os seis nomes de secrets (e-mail, senha e JWT em Dev e HML) já existem. Nenhum segredo foi lido ou alterado.
- As execuções Dev/HML do Finance continuam comprovadas em [#50877042910](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50877042910) e [#50878092463](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50878092463). O deploy de Dev/HML usou o workflow controlado e a produção foi publicada pelo PUBLISH da API.

### Pendências que continuam bloqueando fechamento

- Aguardar o check Android do PR mobile #32; se passar, repetir o smoke Dev e depois HML sobre os artefatos atuais. Corrigir a conectividade ou o carregamento WebView conforme a telemetria, sem ocultar falhas de rede.
- Confirmar a trust policy OIDC efetiva da role de leitura do CodeArtifact e executar o caminho de release sem Access Keys; a publicação do shell [#50873184849](https://github.com/vyracare/vyracare-app-shell/actions/runs/50873184849) usou Access Keys e pulou OIDC.
- Fazer o piloto isolado .NET 11 em Lambda real, mais rollback/observabilidade e validação das seis APIs. Os deploys de Finance desta rodada foram managed .NET 10.
- Validar o armazenamento financeiro criptografado e migração/rollback reais, mantendo o feature gate desligado até completar os cenários com clientes antigos e Android.
- Migração autorizada HML→produção concluída anteriormente e documentada em `05-operations/equalizacao-ambientes-2026-12-03.md`; não houve nova escrita de dados nesta rodada. O smoke autenticado de produção segue pendente porque não há credencial/secret de teste de produção.
- Resolver a governança de revisão independente: a organização precisa de um segundo revisor elegível antes de reativar a exigência. Apple/TestFlight continua adiado.

- Verificação HTTP de saúde executada agora para as seis APIs em cada ambiente (18 endpoints): todos responderam HTTP 200 em `/health`. A consulta AWS de runtime encontrou 18 funções VyraCare em `dotnet10` e pacote ZIP; isso confirma saúde básica e versão gerenciada configurada, não os fluxos autenticados de todos os recursos nem o piloto .NET 11.


### Android emulador: resultado e correção de rede — 2026-12-21 19:40 UTC

- O PR mobile [#32](https://github.com/vyracare/vyracare-app-mobile/pull/32) passou `mobile / contract`, `mobile / android` e `mobile / ios` e foi integrado no commit `dd2ca5d42edf49401b40ce2e57bc2e5e4587c974`.
- O novo run [#50881467558](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50881467558) validou metadados/digest do artefato Native correto, compilou o APK e autenticou a conta Dev. O job Android falhou no dashboard. Com o diagnóstico corrigido, os GETs e OPTIONS para o API Gateway e CloudFront mostraram `net::ERR_NAME_NOT_RESOLVED`; fontes também falharam por DNS. O DOM tinha `readyState=complete`, `app-root` presente e rota `/dashboard`. Isso localiza o problema no acesso de rede do emulador, antes de validar os remotes.
- O PR mobile [#33](https://github.com/vyracare/vyracare-app-mobile/pull/33) adiciona ativação de Wi‑Fi/dados e espera por rede Android validada nos smokes Dev/HML, com snapshot compacto caso a rede não fique disponível. Os checks ainda precisam terminar e o smoke deve ser repetido após integração.


### Ajuste do setup Android após o gate de rede — 2026-12-21 19:46 UTC

- O primeiro run com gate de rede, [#50883104179](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50883104179), falhou antes de testar o app porque Android 15 negou ao shell UID o broadcast protegido `android.intent.action.AIRPLANE_MODE` (SecurityException). O teste de remotes não começou.
- O PR [#34](https://github.com/vyracare/vyracare-app-mobile/pull/34) remove esse broadcast, adiciona espera pelo transporte ADB, mantém a ativação de Wi‑Fi/dados e a verificação de rede validada. Aguardar checks e repetir smoke em Dev antes de HML.

- Consulta somente leitura ao AWS IAM confirmou que a role `vyracare-app-shell-ci-codeartifact-read` ainda confia apenas no subject exato da branch `native-five-route-loader-20261220`; o padrão `release/v*` ainda não chegou à trust policy efetiva. O merge do PR #49 alterou o módulo Terraform, mas não aplicou a mudança à role. O módulo pede apply por administrador usando o backend/state Terraform protegido. Não fiz alteração manual direta no IAM.
- A organização GitHub lista apenas `lenin123` como membro. A API de proteção de branch para o repositório privado mobile respondeu HTTP 403 informando que o recurso exige upgrade do plano ou repositório público; o repositório spec-driven respondeu 404 “Branch not protected”. Revisão independente obrigatória continua bloqueada por plano e falta de um segundo membro elegível.


### Estado mais recente do Android e auditoria — 2026-12-21 19:54 UTC

- A auditoria manual dos cinco remotes Native nos três ambientes passou de novo em [#50884662015](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50884662015).
- O Android Dev [#50884594292](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50884594292) confirmou build do APK, artefato e login, mas o smoke ainda não chegou a navegar no app: o runner executa cada linha de `script:` como um comando separado e quebrou o loop multilinha de rede (`Syntax error: ... expecting "done"`).
- PR mobile [#35](https://github.com/vyracare/vyracare-app-mobile/pull/35) consolida a espera de rede em um comando único. Aguardar checks; depois repetir Dev e, somente após passar, HML.

### Atualização do smoke Android e instruções dos secrets — 2026-12-21 20:03 UTC

- O PR mobile [#35](https://github.com/vyracare/vyracare-app-mobile/pull/35) foi integrado no commit `69b98c3d4fc5f90d12e7db3ed545ab5c7bb34c22`. A correção removeu a quebra do loop de rede pelo runner.
- O smoke [#50885786271](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50885786271) validou metadados e digest do artefato, compilou/instalou o APK, passou no preflight de autenticação Dev e abriu a rota `/dashboard`. O emulador chegou a rede validada; apesar disso, o ponteiro CDN e a API de agenda ficaram sem resposta e as requisições foram canceladas (`net::ERR_ABORTED`). Não houve HTTP 200 observado para o ponteiro/API e o job não passou. A etapa HML foi ignorada, conforme a ordem Dev → HML.
- Verificação independente a partir do ambiente de trabalho: o ponteiro Dev respondeu HTTP 200; `/health` respondeu HTTP 200; o preflight OPTIONS da API respondeu HTTP 204 com `Access-Control-Allow-Origin: *`; a chamada de notificações sem bearer respondeu HTTP 401, como esperado sem sessão. Isso prova disponibilidade e preflight fora do emulador, mas não comprova que o WebView recebeu resposta nem que a conta de smoke tem autorização para o recurso de agenda.
- O console também registra resolução DNS falha para `updates.vyracare.invalid/native-diagnostic.json`. Esse host é deliberadamente inválido no APK diagnóstico para impedir atualização remota; não é o ponteiro Native Dev usado no teste. O registro fica separado do bloqueio de chamadas CDN/API do emulador.
- Os nomes dos seis secrets já estavam configurados nos environments; nenhum valor foi acessado. Para conferir: abra [Settings → Environments do repositório mobile](https://github.com/vyracare/vyracare-app-mobile/settings/environments), selecione `native-dev-webview` e confira os nomes `NATIVE_DEV_TEST_EMAIL`, `NATIVE_DEV_TEST_PASSWORD`, `NATIVE_DEV_TEST_JWT`; repita em `native-hml-webview` para `NATIVE_HML_TEST_EMAIL`, `NATIVE_HML_TEST_PASSWORD`, `NATIVE_HML_TEST_JWT`. O GitHub mascara valores existentes. Não copie os valores para chat, logs ou documentação. Se for necessário renovar a sessão, atualize o secret JWT correspondente com token recém-emitido no mesmo ambiente; login/senha devem permanecer apenas no GitHub.
- Próxima ação Android: diagnosticar por que o WebView no emulador não conclui a conexão (DNS/egress/timeout/API auth), repetir Dev e só então rodar HML com seu artefato atual. Nenhuma mudança de produção é necessária para esta falha observada.

### Instrumentação de diagnóstico WebView — 2026-12-21 20:06 UTC

- O PR mobile [#36](https://github.com/vyracare/vyracare-app-mobile/pull/36) adiciona, apenas no caminho de timeout Dev, probes GET autenticado da API observada e do pointer Dev. A saída contém somente status HTTP, ACAO e categoria do erro; o JWT não é impresso nem incluído no artefato.
- No momento deste registro, os checks `mobile / android`, `mobile / contract` e `mobile / ios` estavam em execução no run [#50887669042](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50887669042). Não considerar o diagnóstico aprovado até os checks terminarem e o smoke subsequente informar os resultados dos probes.

### Resultado Android Dev/HML e revalidação dos pointers de produção — 2026-12-21 20:30 UTC

- Os PRs de diagnóstico mobile [#36](https://github.com/vyracare/vyracare-app-mobile/pull/36) (probe seguro de pointer/API) e [#37](https://github.com/vyracare/vyracare-app-mobile/pull/37) (probe do `nativeEntry`) passaram Android, iOS e contrato e foram integrados nos commits `f238ea82cdeaa448c7e44bba8e082e92e8a0f1d4` e `0b7b7f70a1e5466b3a383fbcce74992f7b36f53f`.
- O smoke Android Dev [#50890077903](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50890077903) passou as cinco rotas com manifest CloudFront e API autenticada: Dashboard, pacientes, funcionários, procedimentos e financeiro. Antes dessa aprovação, o probe GET da tentativa [#50888068992](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50888068992) respondeu HTTP 200 para pointer e API a partir do próprio WebView; as requisições iniciadas durante a primeira navegação foram canceladas, evidenciando comportamento transitório de carregamento, não falha de CORS.
- Depois do Dev passar, o smoke Android HML [#50891256284](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50891256284) passou as mesmas cinco rotas autenticadas usando o artefato HML exato (run `50858595042`, artefato `17463037377`, SHA-256 `e5aba90e523092fd3d2c89230ad54aeab1b42da73a5d9878c2b32d07aef5759b`). O artefato Dev também foi validado por ID/digest antes do smoke.
- Produção teve smoke Android autenticado aprovado em [#50283155253](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50283155253), com PASS nas cinco rotas. A conferência pública em 21/12 encontrou os mesmos cinco revisions de pointer usados pelo workflow: `0be1cff5b93404a8f296fb64686ae421e8ce6113`, `f4e40cf06125332181aa2e6608e4cd2e93a89177`, `6868867832d5c9f970fd9ca8880d94e212a4eee9`, `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` e `99112c90a2d231d5a9b8a262c7df4485b0dca050`. Assim, os pointers ativos correspondem à versão testada; o smoke de produção não foi reexecutado nesta rodada.
- Os secrets Dev, HML e o nome do JWT de produção foram apenas verificados pelo nome. Valores não foram lidos, impressos ou alterados. O smoke Dev e HML foi autenticado nesta rodada.
- Fechamento Android: Dev e HML estão comprovados; produção está comprovada para os pointers que continuam ativos. Apple/TestFlight permanece adiado conforme decisão anterior. O registro não altera CORS, dados ou publicação de produção.
