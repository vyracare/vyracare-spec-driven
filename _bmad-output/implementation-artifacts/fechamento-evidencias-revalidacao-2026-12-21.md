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
- [ ] Revalidar vínculos de empresas, convites e os dados autorizados de HML para produção. Esta rodada não consultou nem alterou dados de produção.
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
