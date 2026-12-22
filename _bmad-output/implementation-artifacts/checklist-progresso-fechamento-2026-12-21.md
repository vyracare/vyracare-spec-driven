# Progresso do fechamento — 21/12/2026

Este registro atualiza o checklist de fechamento com verificações feitas nesta rodada. Uma resposta HTTP 200 comprova disponibilidade do recurso, não atualidade do código, autenticação completa ou operação de negócio. Nenhuma alteração de IAM, ponteiro, Lambda ou dado de produção foi feita nesta rodada.

## Verificado nesta rodada

- [x] A auditoria pública Native [#50785916616](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50785916616) passou em 15/15 combinações de cinco remotes e três ambientes, validando pointer, manifesto, cache e CORS.
- [x] A comparação de fonte usou os refs corretos do pacote Native: `develop` para Dashboard, User, Profile e Proceedings; `main` para Financeiro. Os cinco source heads do artifact [#50779018676](https://github.com/vyracare/vyracare-app-shell/actions/runs/50779018676) continuam atuais nesses refs. Em Dev, Dashboard `8c156422d77f9db83ebf00aff1b8854f767b592a`, User `abb0fce539021a736d2a624925d53727e7752f51`, Profile `e789e3286b3af198ee5ee82ec07c1065ca31ef4f` e Proceedings `33cc00684ea43b035d7a00bfd59b5f550a708d7b` coincidem com `develop`; Financeiro `87bacf390786a7fe4216bc59a7ca43a6cb84a495` coincide com `main`.
- [x] Em Dev, os bundles de Dashboard, User, Profile e Proceedings correspondem byte a byte ao artifact #507790. O pointer Financeiro ainda usa `6fa1dc6a3a5556d7465bc2916c0931221eed394f`; seu `remoteEntry.json` não corresponde ao bundle atual. HML e produção ainda apontam para SHAs anteriores nos cinco remotes.
- [x] Capturar os source refs e SHAs dos pointers públicos em uma leitura independente. A tabela abaixo registra o SHA embutido no path imutável de cada pointer, não o digest do ZIP.

| Remote | Ref fonte atual | Dev | HML | Produção |
|---|---|---|---|---|
| Dashboard | `develop` `8c156422d77f9db83ebf00aff1b8854f767b592a` | `8c156422d77f9db83ebf00aff1b8854f767b592a` | `0be1cff5b93404a8f296fb64686ae421e8ce6113` | `0be1cff5b93404a8f296fb64686ae421e8ce6113` |
| User | `develop` `abb0fce539021a736d2a624925d53727e7752f51` | `abb0fce539021a736d2a624925d53727e7752f51` | `99112c90a2d231d5a9b8a262c7df4485b0dca050` | `99112c90a2d231d5a9b8a262c7df4485b0dca050` |
| Profile | `develop` `e789e3286b3af198ee5ee82ec07c1065ca31ef4f` | `e789e3286b3af198ee5ee82ec07c1065ca31ef4f` | `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` | `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` |
| Proceedings | `develop` `33cc00684ea43b035d7a00bfd59b5f550a708d7b` | `33cc00684ea43b035d7a00bfd59b5f550a708d7b` | `a1b904ad33102ace4e6723bca7db29199830b583` | `6868867832d5c9f970fd9ca8880d94e212a4eee9` |
| Finance | `main` `87bacf390786a7fe4216bc59a7ca43a6cb84a495` | `6fa1dc6a3a5556d7465bc2916c0931221eed394f` | `f4e40cf06125332181aa2e6608e4cd2e93a89177` | `f4e40cf06125332181aa2e6608e4cd2e93a89177` |

- [x] Há roles Native de upload e promoção para os cinco remotes em Dev, HML e produção. A leitura das policies confirmou isolamento por app, prefixos de release por ambiente e atualização condicional do pointer. Nenhuma policy foi alterada.
- [x] Confirmar metadados do secret `PAT_TOKEN`: é um secret da organização com visibilidade `ALL`; os escopos do valor não são verificáveis pelo GitHub Actions secrets API. Ele não será reutilizado no novo publisher e não foi removido, pois outros workflows podem depender dele.
- [x] Confirmar o runtime do shell padrão: `main` ainda importa `loadRemoteModule` de `@angular-architects/module-federation` e não declara `@angular-architects/native-federation`. A integração Native está isolada nas branches de piloto; os pointers públicos, por si, não ativam o Native no app.
- [x] As 18 funções Lambda das seis APIs continuam em `dotnet10` e empacotamento ZIP, conferido por leitura na AWS em `us-east-1`.
- [x] O teste de integração Auth/Tenancy sintético [#50786153742](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50786153742) passou, incluindo cadastro de owners, login, vínculo de empresa e isolamento de funcionários entre tenants. O teste usa emuladores e dados sintéticos; não é implantação no Lambda real.
- [x] O PR experimental .NET [#41](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/41), head `729cd73996f63406a86194f53e4fa85fc0dcb1a2`, passou no CI [#50794917596](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50794917596). O CI validou Terraform e gates em provider AWS simulado; o PR inclui teste local de propagação de falha da CLI em update/delete do alias. Não houve chamada AWS, deploy ou prova de rollback real.
- [x] O PR .NET Auth [#130](https://github.com/vyracare/vyracare-api-authentication/pull/130) e o PR infra #41 foram movidos de rascunho para prontos para revisão. Ambos continuam abertos e sem revisão independente.
- [x] Conferir `package.json` nos refs de fonte dos seis projetos Angular: `@angular/core` está em `22.3.4`, e CLI/build/SSR em `22.3.2`. Esses são os patches estáveis mais recentes publicados para os respectivos pacotes nesta data; o Angular `22.4.0-next` é pre-release. A versão do framework foi equalizada; integrar o Native shell e validar runtime continuam pendentes. [Core](https://www.npmjs.com/package/%40angular%2Fcore), [CLI](https://www.npmjs.com/package/%40angular%2Fcli), [release Angular](https://github.com/angular/angular/releases).
- [x] O build do APK diagnóstico Android passou no run [#50790314642](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50790314642). O smoke autenticado de Dev parou no preflight porque `NATIVE_DEV_TEST_JWT` está expirado ou vence em até 30 segundos; o emulador não foi iniciado. Nenhum dado foi gravado.

## Pendências por frente

### Financeiro

- [x] CI do PR [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) concluído no run [#50794115783](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50794115783): builds Angular production/dev, 15 Jest suites/80 tests, 17 testes de operation-store e 8 browser-store passaram. A integração Playwright com API/Mongo sintéticos confirmou POSTs `500, 201, 201`, 3 invoices, 1 receipt e 2 lookups, incluindo GET final 200 após resposta perdida e retry. Esse resultado comprova o cenário sintético, não a API implantada nem uso com dados reais.
- [ ] Obter revisão independente e integrar #111 depois que todos os checks passarem.
- [x] A validação sintética de falha parcial, confirmação perdida, retry, migração v1→v2, adulteração e compatibilidade com cliente anterior passou no CI acima.
- [ ] Continua pendente testar concorrência e rollback integrado em Dev com a API implantada.
- [ ] Confirmar CORS, permissões e isolamento de tenant nos três ambientes com a versão candidata; repetir no Android WebView autenticado.
- [ ] Ativar gradualmente em Dev → HML → produção, só depois dos gates anteriores, com observabilidade e procedimento de rollback. Os gates de criação segura continuam desligados.

### Native Federation

- [ ] Publicar em Dev o Financeiro atual do artifact #507790 e validar o pointer. O caller Financeiro ainda fixa artifact antigo #506925 e chama o reusable `pilot-release-upload.yml@5e19c0b…`; a trust AWS das roles de upload e promoção exige `@4132bf17…`. O pin antigo não recebe `artifact-commit`, então não consegue atestar o SHA fonte do bundle atual. Os cinco callers Dev usam o pin `5e19c0b…`, enquanto suas trusts exigem `64156685…` no Dashboard e `4132bf17…` nos outros quatro; por isso, todos os publishers Dev precisam de um pin/trust compatível antes de futuras publicações. HML e produção têm callers alinhados às trusts, mas ainda usam artefatos antigos.
- [x] Preparado o PR Dev-only [#46](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/46), head `a44d7db10e2e968eafdeb29c252c0bfc736a63c8`, para aceitar aditivamente o reusable `5e19c0…` mantendo os pins anteriores e os subjects/escopos por remote. CI offline passou em Ubuntu e Windows no run [#50796904519](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50796904519). Nenhum IAM foi aplicado.
- [ ] Obter revisão, integrar o PR #46 e executar a atualização Dev pelo workflow IAM aprovado; depois confirmar a trust live antes de tentar upload. HML/produção não estão incluídos no PR.
- [ ] Atualizar os callers dos cinco MFEs para artefatos imutáveis atuais; disponibilizar um GitHub App token (preferido) ou fine-grained PAT com `Actions: read` somente no repositório `vyracare-app-shell`, por secret de organização restrito aos repositórios consumidores. O caller atual referencia `PAT_TOKEN || github.token`; como `PAT_TOKEN` é visível para `ALL`, não o usar no novo publisher.
- [x] Validar o APK candidato Native em Android Dev: run [#50797818781](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50797818781) passou com a shell imutável do source `1cb6dadc2d852f847b8d997e4b7c3a6e6292ef30`; Dashboard, User, Profile, Proceedings e Finance renderizaram após autenticação. A validação usou artefato versionado e não alterou pointer.
- [ ] Integrar o shell Native ao shell padrão e publicar o candidato aprovado. O smoke validou APK de candidato; ainda não comprovou que a URL padrão publicada carregue Native.
- [ ] Promover os mesmos artefatos Dev para HML e depois produção; os pointers atuais de HML e produção são de SHAs antigos. Validar cache, CORS, rollback condicional e permissões em cada ambiente.
- [ ] Repetir o smoke Android autenticado de HML após a integração do PR mobile [#23](https://github.com/vyracare/vyracare-app-mobile/pull/23). No run [#50799028833](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50799028833), autenticação e Dashboard/User passaram; Profile expirou aguardando GET 200 para remoteEntry e API. Uma leitura pública confirmou remoteEntry HML resolvido pelo pointer em HTTP 200 com CORS `*`; OPTIONS da API a partir de `https://localhost` retornou 204. O preflight autenticado `employees/manage?limit=1` passou, mas Profile consulta `limit=100`. O PR #23 adiciona captura sanitizada para separar status da API de falha de carregamento; CI [#50801905348](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50801905348) passou nos checks contract, Android e iOS. Revisão/integração ainda pendente; não houve promoção.

### .NET 11

- [ ] Obter revisão independente e integrar os PRs #130 e #41 nos branches corretos.
- [ ] Executar piloto de runtime .NET 11 em Lambda real (custom runtime/container), começando em Dev, com API Gateway, autenticação, MongoDB sintético, isolamento multi-tenant, observabilidade e rollback. O teste RIE atual é sintético e não prova execução AWS.
- [ ] Validar as seis APIs e 18 funções; promover Dev → HML → produção e confirmar runtime, artefato, alarmes e rollback em cada ambiente.
- [ ] Manter o fluxo gerenciado em .NET 10 até o piloto .NET 11 estar aprovado. Em 21/12/2026, a política da Microsoft lista .NET 11.0.1 como STS ativo; a documentação AWS consultada lista `dotnet10` gerenciado, sem `dotnet11`. [Política Microsoft](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core), [runtimes AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html).

## Revisão e fechamento

- [ ] Integrar as alterações somente após revisão independente. A organização retorna atualmente apenas `lenin123` como membro; a conta que criou um PR não pode aprovar a própria revisão. É preciso adicionar uma segunda pessoa revisora elegível antes de restaurar a exigência de uma aprovação nas oito regras temporárias.
- [ ] Revalidar os fluxos de empresa/convite e a paridade de dados HML → produção da solicitação anterior. Este passe não leu nem alterou esses dados, portanto não os marca como concluídos.
- [ ] Apple/TestFlight continua adiado conforme decisão anterior.

## Próximas ações

1. Obter revisão independente do PR Financeiro #111 e integrar após aprovação; o CI está verde.
2. Atualizar as credenciais de smoke em GitHub Environments; repetir Dev antes de HML.
3. Corrigir o pin/trust Dev Financeiro e testar a publicação imutável apenas em Dev.
4. Integrar o shell e sincronizar os cinco remotes; depois promover os mesmos SHAs para HML e produção.
5. Piloto .NET 11 real em Dev, depois HML e produção.
6. Adicionar revisor independente, integrar PRs e restaurar a política de aprovação única.
## Evidências adicionais — 21/12/2026

Esta seção atualiza os estados antigos acima quando houver conflito.

### Financeiro

- [x] OPTIONS público em `/api/finance/notifications/unread` validado nas três origens corretas: Dev `https://dnhcnj7sdnfel.cloudfront.net`, HML `https://d2ukbrzje889m2.cloudfront.net` e produção `https://d13ugmrrfi5a31.cloudfront.net` retornaram 204 e `Access-Control-Allow-Origin` correspondente. A origem `https://example.invalid` não recebeu `Access-Control-Allow-Origin`. GET anônimo retornou 401 com CORS correto nos três ambientes. Preflight listou GET/POST/PUT/PATCH/DELETE/OPTIONS e headers de autorização, conteúdo, idempotência e versão do cliente. Isso não valida operações autenticadas ou isolamento de tenant.
- [ ] O PR Financeiro #111 continua aberto, `CLEAN`, três checks verdes e sem revisão. A validação pública acima não substitui o teste integrado autenticado nem autoriza promoção.

### Native Federation e Android

- [x] O PR móvel [#23](https://github.com/vyracare/vyracare-app-mobile/pull/23) foi integrado em `4d6fb944a2e58ae38acea6601db17637a5abd772`; o CI [#50802594413](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50802594413) passou em contract, Android e iOS.
- [ ] O novo smoke Android HML [#50802664699](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50802664699) terminou com falha. Autenticação, Dashboard e User passaram. O diagnóstico sanitizado registrou respostas 200 de um endpoint de autenticação, do manifest da shell Profile e dos bundles, sem exceções JavaScript; ainda assim, expirou esperando o GET esperado `/api/auth/employees/manage`. O caminho observado do endpoint 200 foi redigido como `/api/auth/[redacted]`, portanto não comprova que a lista de funcionários respondeu 200. Investigar se o endpoint de listagem está ausente no artefato HML ou se a condição do smoke está incorreta. Não houve gravação de dados nem promoção.

### .NET 11

- [x] A revisão do gate de pacote encontrou e corrigiu um escape por symlink em diretório-pai. O PR infra [#42](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/42), head `fc110ad4417561a238352256d6d1e5380241f3fa`, exige uma raiz de workspace explícita, rejeita caminho resolvido fora dela e mantém symlinks internos válidos. 26 testes locais sem rede e os três checks remotos [release path](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50803456535), [guard](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50803456576) e [validate](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50803456551) passaram. O PR permanece em rascunho e não foi integrado. A verificação por caminho não impede substituição concorrente e não autentica o pacote.
- [ ] Revisar e integrar #42 antes de o gate fazer parte do fluxo efetivo; piloto AWS real permanece pendente.

### Revisão e governança

- [x] Consulta de membros da organização e de colaboradores nos seis repositórios (mobile, Financeiro, infra Angular, Authentication, infra .NET e spec-driven) retornou somente `lenin123`, que é também autor dos PRs. Não há conta independente disponível para aprovar os PRs abertos.
- [ ] Adicionar pelo menos uma segunda pessoa revisora com acesso de escrita aos repositórios; depois solicitar revisão dos PRs #46, #111, #130, #41, #42 e #254. Não contornar a revisão nem aprovar a própria alteração.
### Diagnóstico detalhado de Perfil HML

- [x] A inspeção do snapshot do smoke #50802664699 confirmou que o loader da rota `/cadastro/funcionarios` recebeu o manifest do Profile e os chunks com HTTP 200, sem exceções JavaScript. Não há GET `/api/auth/employees/manage` no loader; o único GET de autenticação observado (com caminho redigido) respondeu 200. Portanto, o teste não observou 403 nessa execução e também não comprovou que a listagem carregou.
- [x] O source apontado pelo pointer HML (`vyracare-app-profile-mfe@29bcd7d`) inicia a consulta em `EmployeeRegistrationPageComponent.ngOnInit()`, `search('')` chama `EmployeeService.listEmployees()` e a URL esperada é `/api/auth/employees/manage?limit=100`.
- [ ] O instrumento atual filtra requests pelo `loaderId` da navegação; a chamada da lista pode ter ocorrido em outro loader. Um diagnóstico restrito a contagem/booleanos da rota esperada em qualquer loader e presença do heading está sendo preparado, com testes offline, para distinguir carregamento do componente de desacoplamento do loader. Até essa evidência, o smoke HML continua falho e a página de funcionários não está validada.
### Próxima instrumentação HML

- [x] PR móvel [#24](https://github.com/vyracare/vyracare-app-mobile/pull/24), head `ea8d104`, criado para comparar contagens do GET de funcionários no loader da navegação e em qualquer loader e registrar somente presença/ausência do heading. `npm run check` local e `git diff --check` passaram; não expõe tokens, query strings ou conteúdo.
- [ ] CI [#50805310719](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50805310719) está pendente. Após todos os checks verdes, repetir smoke HML read-only com o artefato original #17404623227; sem merge ou promoção enquanto isso.
- [x] O CI do PR móvel #24 [#50805310719](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50805310719) passou em contract, Android e iOS. O smoke HML só executa quando `github.ref == refs/heads/main`; executá-lo na branch do PR o pularia, e executá-lo agora em `main` ainda usaria o script anterior. Nenhum dispatch ineficaz foi feito.
- [ ] Integrar #24 pelo fluxo normal de revisão e então repetir o smoke HML read-only com artifact #17404623227 para confirmar se o heading de Funcionários aparece e se a rota esperada ocorre no loader atual ou em outro loader.
- [x] PR móvel #24 foi integrado em `a8ad62fae959078b0465c8cb8b81da195cb369b8` pelo merge normal, sem bypass de revisão administrativa. Smoke HML atualizado [#50806326025](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50806326025) foi disparado em `main` com o artifact #17404623227, nome `native-hml-versioned-web-1cb6dadc2d852f847b8d997e4b7c3a6e6292ef30` e digest SHA-256 `75af937366701e2ab7e37763e06b177148fc010e7f2671292929c9e51342f65e`. O resultado ainda está pendente; HML não pode ser marcado validado até o job terminar.
### Smoke HML após integrar a instrumentação — 21/12/2026

- [x] O smoke read-only #50806326025, com script do PR #24 e o artifact HML exato #17404623227, terminou com falha em `/cadastro/funcionarios`: `employeesManageGetCounts.anyLoaderCount=0`, `navigationLoaderCount=0`, heading ausente e zero exceções JavaScript. Dashboard e User passaram. Logo, a listagem não foi requisitada e o problema não é um 403 observado nessa execução.
- [x] Comparação pública da versão HML confirmou `remoteEntry` e bundle expõem `./Routes`, `ROUTES` e `routes`. O shell do mesmo artifact registra `vyracare-app-profile-mfe`, pede `./Routes` e aceita ambas as exports. Não há mismatch de nome/export que justifique rebuild; a instrumentação ainda precisa distinguir redirect/guard, rota vazia ou rejeitada e fallback visual do shell.
- [ ] Corrigir ou explicar a falha de montagem do Profile antes de marcar o Android HML como validado. Não houve escrita em API ou promoção.
### Atualização de evidências — 21/12/2026 (execução posterior)

#### Financeiro

- [x] O PR do armazenamento pendente cifrado [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) foi integrado em `1e9acf6e4db2120fd79c7ac960b34625e988aaed`; os checks `operation-store`, `browser-store` e `angular-and-synthetic-integration` passaram. A integração usa API/Mongo sintéticos e cobre armazenamento, migração e recuperação de confirmação perdida.
- [ ] A chave `financePendingEncryptedStorage` segue `false` em Dev, HML e produção. A implementação está integrada, mas cifragem de novos registros não foi ativada. O adapter cifrado eleva o IndexedDB da versão 1 para 2, portanto a ativação depende da confirmação de uma barreira de servidor contra clientes antigos e de rollout Dev → HML → produção; nenhum ambiente foi alterado por este merge.
- [x] CORS público segue validado em `/api/finance/notifications/unread`: preflight 204 para as origens oficiais dos três ambientes; origem inválida sem permissão; GET anônimo 401. Isso não prova chamadas autenticadas nem isolamento de tenant.

#### Native Federation / Android

- [x] A instrumentação sanitizada do PR móvel [#25](https://github.com/vyracare/vyracare-app-mobile/pull/25) passou no CI Android, iOS e contract e foi integrada em `164a18b30d3f6d089a8e345c19fd0bb0e90573bf`.
- [ ] O smoke Android HML atualizado [#50809351553](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50809351553) está em execução com o artifact HML fixo #17404623227. A nova coleta distingue redirect/login, fallback do shell, presença do heading em qualquer rota e contagem de erros de console, sem conteúdo de tela ou dados pessoais. Até o término, Profile HML continua não validado.
- [x] O workflow HML recebeu `NATIVE_HML_TEST_JWT` mascarado no ambiente `native-hml-webview` e o preflight autenticado permitiu os testes de Dashboard e Usuários. O token não foi exposto nem registrado.

#### .NET e convites

- [x] Uma consulta AWS somente leitura em `us-east-1` encontrou 18 funções Lambda VyraCare, seis APIs em cada ambiente, todas `PackageType=Zip` e `Runtime=dotnet10`. Não há função VyraCare em .NET 11; promoção do piloto real ainda não ocorreu.
- [x] O head atual do tenancy `main` é `966eccbb293d500b811ecd0b5abd074f0dcdf1b9`. A implementação usa transação Mongo para aceitar convite e criar membership atomicamente e completa o convite pendente quando o usuário já possui membership ativa.
- [ ] Reexecutar a suíte de convites no head exato atual continua pendente. O teste `Exhausted_commit_retries_leave_the_invitation_recoverable` usa janela de 120 segundos e deve ser incluído na evidência; a branch piloto que não contém esse quarto teste não pode substituí-lo.
- [ ] O piloto .NET 11 e a validação de autorização/isolamento em ambiente AWS seguem pendentes para as seis APIs.

#### Governança e promoção

- [ ] Financeiro, Native e .NET ainda não têm evidência de promoção e validação final em Dev → HML → produção. Os merges acima não ativaram flags nem promoveram artefatos.
- [ ] Restauração de uma aprovação obrigatória nas oito regras continua pendente: há apenas `lenin123` como colaborador com escrita e o autor não pode aprovar a própria PR. Adicionar um revisor independente continua necessário.
### Atualização de execução — 21/12/2026 (diagnóstico HML e publicação Financeiro)

#### Android HML

- [x] Smoke [#50809351553](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50809351553) com o diagnóstico do PR #25 concluiu em falha: Dashboard e Usuários passaram; para `/cadastro/funcionarios`, a rota final observada foi `/`, login e fallback de erro não estavam visíveis, o heading e a tag do componente de Funcionários estavam ausentes, a lista não fez GET e houve 1 erro de console. O `remoteEntry` e bundles HML retornaram HTTP 200.
- [ ] Isso prova que o Profile não montou; ainda não identifica a mensagem/categoria do erro. PR móvel [#26](https://github.com/vyracare/vyracare-app-mobile/pull/26) adiciona classificação fechada do console e booleans de montagem sem texto bruto. Contract e iOS passaram; check Android estava pendente na última consulta. Depois do CI, repetir o mesmo smoke HML read-only antes de corrigir/publicar qualquer remote.

#### Publicação do Financeiro

- [x] O merge do Financeiro #111 acionou [PUBLISH #50810156993](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50810156993), concluído com sucesso. A evidência do workflow `cd-angular.yml` mostra que `branch-name=main` define `DEPLOY_ENV=prod` e invalida CloudFront em produção. Portanto o build de código do #111 foi publicado em produção antes de Dev/HML.
- [x] A configuração de produção no head após merge manteve `financePendingEncryptedStorage: false`; `entrySafeCreation` e `invoiceSafeCreation` também permanecem `false`. Não houve ativação da nova cifragem nem gravação de dados financeiros.
- [ ] Este foi um desvio da ordem Dev → HML → produção e a igualdade entre os três frontends não está comprovada. Não executar novas promoções até conferir ponteiros/releases por ambiente e definir o passo Dev e HML da mesma revisão. Não foi feito rollback automático porque a implementação permanece desativada e não há evidência de impacto funcional.

#### Estado .NET confirmado na AWS

- [x] Consulta somente leitura confirmou seis APIs e 18 funções Lambda (Dev/HML/Prod), todas ZIP em `dotnet10`; nenhuma foi atualizada para .NET 11. As PRs de piloto/infra não constituem promoção real.
### Fechamento dos diagnósticos atuais — 21/12/2026

- [x] PR móvel #27 foi integrado em 6c218d35d43ae26aba0d9f95971f896d7bf9173a depois de passar contract, Android e iOS. O smoke HML atualizado [#50813291284](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50813291284) está em execução com o artifact fixo #17404623227.
- [x] No SHA atual de tenancy, os testes Mongo descartáveis passaram: 24 testes gerais e quatro testes de falha/retry de commit, zero falhas. A execução não alterou AWS.
- [ ] A correção do Profile HML ainda não está identificada; aguardando o código Angular categorizado do smoke #50813291284.
- [ ] Promoções ainda precisam seguir Dev → HML → produção. O merge Financeiro #111 executou PUBLISH para Prod antecipadamente; a flag permanece false. A igualdade final entre ambientes requer validação de release e rota em cada um.
### Passo do smoke Android HML e credenciais — 21/12/2026

- [x] A primeira execução do smoke #50813291284 validou o Dashboard e depois falhou durante a limpeza temporária `adb forward --remove tcp:44243`. O erro de limpeza pode ter mascarado a rota seguinte; portanto não comprova que os cinco microfrontends passaram.
- [ ] A reexecução de #50813291284 continua em andamento. A validação do Profile/Funcionários e dos cinco remotes só pode ser marcada após observar o resultado final e os logs sanitizados.
- [x] O ambiente GitHub `native-hml-webview` já recebeu `NATIVE_HML_TEST_JWT`, mascarado, e o preflight autenticado foi aprovado. O valor é um JWT sujeito à expiração.
- [ ] Para Dev, a configuração recomendada é adicionar `NATIVE_DEV_TEST_EMAIL` e `NATIVE_DEV_TEST_PASSWORD` como environment secrets em `native-dev-webview`. O workflow faz login na API Dev, obtém um JWT novo em cada execução e verifica que a conta tem membership ativa e consegue ler `/api/auth/employees/manage?limit=1`. Não registrar credenciais em logs, chat ou repositório. Um JWT persistido é alternativa temporária porque expira.
### Evidência adicional Native HML — 21/12/2026

- [x] Consulta pública read-only em cada pointer HML (dashboard, user, profile, proceedings e finance) confirmou `environment=hml`; os cinco `nativeEntry` retornaram HTTP 200, `Content-Type: application/json; charset=utf-8`, `Access-Control-Allow-Origin: *` e `Cache-Control: public, max-age=86400, immutable` quando requisitados pela origem do shell HML.
- [ ] A resposta estática dos cinco manifests comprova disponibilidade dos artefatos e CORS, mas não substitui a navegação autenticada no Android nem prova que os cinco MFEs montam corretamente.
- [x] A tentativa 2 do smoke #50813291284 terminou por `net::ERR_NAME_NOT_RESOLVED` simultâneo nos hosts CloudFront e APIs; o Dashboard expirou sem chamadas bem-sucedidas. Isso é evidência de falha de DNS/rede do emulador naquela tentativa, não de um defeito funcional da rota.
- [ ] A tentativa 3 do mesmo run foi disparada em 21/12 e permanece em execução. Inspecionar o resultado antes de decidir se a falha do Profile é do aplicativo ou do runner.
### Última coleta HML e próximos controles — 21/12/2026

- [x] A tentativa 3 do smoke #50813291284 encerrou com timeout no Dashboard. A coleta sanitizada mostra resposta HTTP 200 para o pointer CDN e para leituras de notificações de agenda/financeiro, sem exceções JS; porém o teste não observou o `remoteEntry.json` e não completou a combinação CDN+API esperada. Isso mantém o diagnóstico do fluxo Native aberto.
- [ ] PR móvel [#28](https://github.com/vyracare/vyracare-app-mobile/pull/28) melhora a correlação de requests após cada navegação, registra contagens seguras para CDN/API e evita que cleanup de `adb forward` esconda o erro original. CI Android, iOS e contract está pendente; nenhum ambiente mudou.
- [x] Consulta AWS read-only aos três Lambdas Finance confirmou runtime `dotnet10`. O campo `Finance__RequireInvoiceClientV2`, a lista de tenants permitidos e a pausa de criação não estão definidos nas configurações ambientais atuais; portanto a barreira está desabilitada pela configuração padrão. Não habilitar cifragem no cliente antes do rollout coordenado dessa barreira.
### Compatibilidade oficial .NET 11 e Lambda — 21/12/2026

- [x] A política atual da Microsoft lista .NET 11 como STS, lançado em novembro de 2026 e suportado até novembro de 2028; .NET 10 é LTS e também suportado até novembro de 2028 ([Microsoft](https://learn.microsoft.com/en-us/dotnet/core/releases-and-support)).
- [x] A documentação AWS informa que runtimes gerenciados de linguagem são oferecidos quando a versão chega ao estágio LTS. A lista atual contém `dotnet10` e não `dotnet11`; .NET 12 aparece como runtime futuro indicativo ([AWS Lambda runtimes](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)).
- [x] O piloto Terraform atual usa `provided.al2023` e um nome/alias dedicado, isolado de API Gateway. A consulta AWS não encontrou função com `dotnet11` no nome. Portanto, a validação existente é um caminho custom-runtime isolado, não um piloto real das seis APIs públicas.
- [ ] A migração das seis APIs para .NET 11 exige custom runtime ou container e alteração própria de implantação/observabilidade/rollback. Até essa trilha ser comprovada, as APIs mantêm `dotnet10`; não classificar o piloto isolado como conclusão da modernização .NET.
### Instrumentação Android integrada e smoke corrigido — 21/12/2026

- [x] PR móvel [#28](https://github.com/vyracare/vyracare-app-mobile/pull/28) passou contract, Android e iOS e foi integrado pelo merge normal em `3071996452ac879e17c52bd16916c5eeb852140b`. A coleta deixa de depender da igualdade de `loaderId`, registra contagens de CDN/API por navegação e não deixa o cleanup do ADB mascarar o resultado.
- [x] A tentativa 3 de #50813291284 apresentou respostas 200 para o pointer HML e APIs de notificações, mas não observou o `remoteEntry.json` esperado antes do timeout. A causa funcional ainda não está resolvida; o PR #28 melhora a evidência para a próxima execução.
- [x] A execução #50817073932 foi bloqueada no preflight de proveniência porque eu combinei um run de Dev com o artifact HML. Nenhum emulador foi iniciado e essa execução não serve como evidência funcional.
- [ ] Nova execução #50817382181 está em andamento com o par correto: run HML #50722514602, artifact #17404623227, SHA-256 `75af937366701e2ab7e37763e06b177148fc010e7f2671292929c9e51342f65e`. Aguardar resultado e consultar os logs sanitizados.
### Proteção de rollback .NET e acompanhamento — 21/12/2026

- [x] PR do pipeline .NET [#41](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/41) passou CI e foi integrado pelo fluxo normal; os novos testes exercitam atualização/deleção do alias e propagação de falha via stub local, sem invocar AWS.
- [ ] O piloto continua isolado; a integração real do .NET 11 nas seis APIs permanece pendente e depende de pipeline custom-runtime/container, teste em Dev e promoção posterior.
- [ ] Smoke Android HML #50817382181, disparado com o par correto de run/artifact HML após o merge do PR móvel #28, ainda está em andamento.
### Atualização de execução — 21/12/2026 (smoke autenticado, Financeiro e CORS)

- [x] O ambiente `native-dev-webview` agora possui os secrets de e-mail e senha de teste, além do JWT; `native-hml-webview` também tem as três entradas. Os valores foram conferidos apenas por nome, sem ler ou registrar conteúdo.
- [x] Smoke Android Dev [#50821015730](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50821015730) e HML [#50821015663](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50821015663) passaram pela validação de proveniência do artifact e pelo preflight autenticado. Os builds de APK diagnóstico passaram e os dois jobs de emulador iniciaram; aguardar o resultado das cinco rotas antes de marcar a navegação como aprovada.
- [x] A instrumentação sanitizada adicional PR móvel [#29](https://github.com/vyracare/vyracare-app-mobile/pull/29) passou contract, Android e iOS no CI [#50820484032](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50820484032) e foi integrada em `0425feac92b95ec51c8478a031033c5bb0b3bcb6`. A coleta registra apenas categorias de frame Angular; não inclui stack bruto ou segredo.
- [x] O Financeiro frontend PR [#111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111) está integrado e o PUBLISH de produção [#50810156993](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50810156993) passou. As flags de nova persistência continuam desligadas; isso não prova paridade Dev/HML/Prod.
- [x] O workflow Financeiro sem deploy [#50821098951](https://github.com/vyracare/vyracare-api-finance/actions/runs/50821098951) passou restore com auditoria, testes, Mongo replica-set sintético, permissões/tenancy e pacote gerenciado .NET 10.
- [x] O workflow de persistência atômica [#50821136003](https://github.com/vyracare/vyracare-api-finance/actions/runs/50821136003) passou os cenários sintéticos: lote parcial, gate v2, transação indisponível sem gravação parcial, retry de commit ambíguo e confirmação perdida observada após commit. Não houve uso de dados reais nem chamadas de deploy.
- [x] OPTIONS no endpoint de gestão de funcionários retornou 204 em Dev, HML e produção, mas a leitura do API Gateway mostrou `AllowOrigins=["*"]` nos três. A política atual não separa origens por ambiente; não marquei CORS como concluído nem alterei produção. Origins do shell e do Capacitor precisam ser confirmadas e aplicadas via fonte de infraestrutura antes de reduzir a allowlist.
- [x] Consulta AWS novamente confirmou 18 Lambdas, seis APIs em cada ambiente, todas ZIP em `dotnet10`; a promoção para .NET 11 segue pendente.
- [ ] Os smokes Android #50821015730 (Dev) e #50821015663 (HML) ainda precisam concluir Dashboard, User, Profile, Proceedings e Financeiro. O Profile HML tinha falhado antes de montar e emitir o GET; consultar agora a categoria sanitizada de frame para identificar a origem do `NG0203`.
- [ ] Rodar e validar a rota Profile depois de corrigir o `NG0203`; não promover ponteiros ou afirmar fechamento enquanto o erro persistir.
- [ ] Confirmar CORS por ambiente a partir da origem real da Web e de Android/iOS WebView. A configuração AWS atual é wildcard, apesar dos preflights 204.
- [ ] A execução de tenancy no head atual [#50822194615](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50822194615) está em andamento; aguardar CI antes de marcar a validação atualizada.
- [ ] API GitHub para branch protection de repositório privado devolveu 403 com exigência de upgrade para GitHub Pro ou tornar o repo público; API de rulesets da organização devolveu 403 com upgrade para GitHub Team. A revisão obrigatória não pode ser restaurada sob a conta/plano atual. É necessário habilitar o plano compatível e adicionar um revisor independente elegível; não tentarei autoaprovação.
- [ ] PR de documentação #254 permanece aberto. Após fechar ou registrar como bloqueadas as execuções acima, revisar o checklist supersedido, integrar o documento e confirmar commit/push.

### Atualização de fechamento — diagnóstico e bloqueios atuais (21/12/2026)

#### Native Federation

- [x] O smoke Android Dev #50821015730 terminou em falha reproduzível no bootstrap. O artifact importava loadRemoteModule do módulo legado @angular-architects/module-federation, que não exportava esse nome no contexto Native. O smoke HML #50821015663 também terminou em falha: Profile não montou, apesar de os assets responderem 200. Os dois jobs haviam iniciado com proveniência e preflight autenticado válidos.
- [x] A correção de código c77de839bc9c648f7080398ade974a8b241fa5fa moveu o loader legado para o bootstrap Webpack e o injeta por token; as rotas não importam mais a implementação Webpack. O teste estático local e os testes de empacotamento passaram. Uma leitura do artifact Native Dev compilado não encontrou import nomeado de loadRemoteModule do pacote legado.
- [x] Builds e Jest do shell Native Dev, HML e produção passaram no commit c77de839bc9c648f7080398ade974a8b241fa5fa, nos runs [Dev #50825985025](https://github.com/vyracare/vyracare-app-shell/actions/runs/50825985025), [HML #50825985014](https://github.com/vyracare/vyracare-app-shell/actions/runs/50825985014) e [produção #50825985064](https://github.com/vyracare/vyracare-app-shell/actions/runs/50825985064). São builds sem deploy.
- [x] A matriz HML foi atualizada para os heads atuais e Node 26.15.1. O primeiro run #50826742559 falhou somente no Dashboard por alvos Angular incorretos. O mapeamento foi corrigido e o run [#50827075792](https://github.com/vyracare/vyracare-app-shell/actions/runs/50827075792) passou nas cinco aplicações: Dashboard, User, Profile, Proceedings e Financeiro. Os manifests foram conferidos para Angular 22.3.4. Nenhum bundle foi publicado ou apontado por CloudFront.
- [x] O PR shell [#194](https://github.com/vyracare/vyracare-app-shell/pull/194) está aberto como rascunho, com checks de build/teste Native e validação estática verdes. O estado de rascunho preserva a pendência do smoke autenticado.
- [ ] Smoke Android Dev/HML permanece bloqueado antes de alocar runner. O job [#50826646042](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50826646042) não executou etapa alguma; a anotação de checks informa: “recent account payments have failed or your spending limit needs to be increased”. Não é falha de JWT. É necessário resolver cobrança/limite da conta GitHub em Billing & plans e repetir o smoke com artifacts de shell c77de839bc9c648f7080398ade974a8b241fa5fa.
- [ ] A incompatibilidade Angular é uma hipótese para o NG0203 do Profile no artifact HML antigo: a fonte antiga 29bcd7d apontava Angular Core 22.3.0, enquanto shell e fontes atuais estão em 22.3.4. A causa ainda não foi confirmada em runtime. O build atualizado do Profile está pronto em artifact de validação, mas não foi publicado nem testado no emulador.
- [ ] Os pointers Dev, HML e produção continuam sem alteração. A integração do PR #194 e os smokes precisam ocorrer antes da promoção.

#### Financeiro, CORS e .NET

- [x] No backend Financeiro, os runs sem deploy [#50821098951](https://github.com/vyracare/vyracare-api-finance/actions/runs/50821098951) e [#50821136003](https://github.com/vyracare/vyracare-api-finance/actions/runs/50821136003) passaram: builds/testes em .NET 10, Mongo sintético, isolamento de tenant e casos de transação/commit ambíguo/confirmação perdida. Não houve chamada de produção ou uso de dados reais.
- [ ] A persistência cifrada continua desativada; rollout autenticado da MFE e da API em Dev continua pendente. CORS de API Gateway permanece wildcard nos três ambientes, então não foi marcado como concluído nem alterado. Origins WebView e configuração de origem por ambiente devem ser aplicadas via fonte IaC depois de validadas.
- [x] A execução atual do piloto tenancy [#50822194615](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50822194615) não iniciou job. A anotação do GitHub é a mesma falha de cobrança/limite do smoke Android. Isso não comprova falha de código.
- [ ] As 18 Lambdas continuam em dotnet10; nenhum piloto .NET 11 foi implantado nas seis APIs. O runner GitHub privado e a aprovação independente continuam bloqueadores. Manter .NET 10 até teste real em Lambda custom runtime/container e rollout sequencial.
- [ ] A exigência de aprovação obrigatória continua limitada pelo plano GitHub: a API retorna 403 ao consultar rulesets para repos privados, e somente lenin123 consta como pessoa com escrita. Não aprovar a própria PR nem contornar essa proteção.

#### Ações necessárias para fechar

1. Regularizar em GitHub **Settings → Billing and licensing → Payment information** e revisar o limite de Actions em **Budgets and alerts** para a conta lenin123. A anotação do job privado é a evidência do bloqueio. Depois, repetir os smokes Android Dev e HML sem reutilizar JWT expirado.
2. Integrar o PR shell #194 somente após smoke autenticado sem falhas.
3. Promover Native Dev → HML → produção, validando os mesmos source SHAs, CORS, cache e rollback em cada etapa.
4. Executar os testes autenticados e a ativação gradual do armazenamento financeiro, mantendo as flags desligadas até a barreira contra cliente antigo estar comprovada.
5. Concluir o piloto .NET 11 em Lambda custom runtime/container para seis APIs e 18 funções; promover somente depois de validar Dev e HML.
6. Adicionar pessoa revisora independente, integrar PRs e reavaliar a regra de uma aprovação. Apple/TestFlight segue adiado.


### Conferência final das evidências .NET 11 — 21/12/2026

- [x] Conferi os seis runs de validação de pacote ELF/RIE .NET 11 com os heads atuais de cada branch experimental. Authentication [#49415990502](https://github.com/vyracare/vyracare-api-authentication/actions/runs/49415990502), Appointments [#49362562953](https://github.com/vyracare/vyracare-api-appointments/actions/runs/49362562953), Client [#49362564404](https://github.com/vyracare/vyracare-api-client/actions/runs/49362564404), Finance [#49414916338](https://github.com/vyracare/vyracare-api-finance/actions/runs/49414916338), Proceedings [#49352048537](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/49352048537) e Tenancy [#49785061378](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/49785061378) terminaram com sucesso; em todos os seis casos, o SHA do run é igual ao head atual da branch de piloto.
- [ ] Esses seis resultados comprovam build/pacote e teste no fluxo sem deploy; **não** comprovam execução em Lambda AWS, integração das APIs implantadas, dados persistentes, observabilidade ou rollback real. As 18 Lambdas continuam em .NET 10 até o piloto AWS sequencial ser executado e aceito.
- [ ] O smoke Android e o piloto atual de tenancy continuam bloqueados antes da execução por aviso do GitHub Actions sobre falha recente de pagamento ou limite de gastos. O ajuste de orçamento feito em Actions não removeu esse bloqueio. Retomar após regularizar a área de cobrança/limite da conta que executa os workflows.
- [ ] O PR de documentação #254 segue aberto; as evidências acima foram registradas nesta branch para revisão e integração pelo fluxo normal.


### Reteste dos bloqueios de runner — 21/12/2026

- [x] Após o ajuste de orçamento informado pelo usuário, repeti o workflow Android [#50826646042](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50826646042) e o workflow de tenancy [.NET 11 #50822194615](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50822194615). Ambos voltaram a falhar antes do primeiro step; os jobs de emulador foram ignorados.
- [x] As annotations dos dois check-runs repetem a mensagem do GitHub: “recent account payments have failed or your spending limit needs to be increased”. Portanto, o novo orçamento de Actions não liberou o runner e o problema não é JWT nem código do projeto.
- [ ] Verificar e resolver a cobrança/limite na conta de faturamento da organização vyracare (e, se a tela indicar cobrança pessoal, em lenin123). Depois, repetir os workflows; não alterar secrets para tentar resolver esse bloqueio.


### Inventário CORS e origem real Capacitor — 21/12/2026

A configuração local do app não define `server.url` nem `iosScheme`; Android define `androidScheme=https`. O padrão Capacitor é `https://localhost` no Android e `capacitor://localhost` no iOS ([documentação Capacitor](https://capacitorjs.com/docs/cordova/migrating-from-cordova-to-capacitor)). Portanto, além do domínio CloudFront do ambiente, as duas origens nativas precisam ser consideradas. A origem da Web local observada no navegador é `http://localhost:4200` e deve ser aceita no Dev se o frontend local continuar usando a API Dev.

| API | Dev | HML | Produção |
|---|---|---|---|
| Authentication | `*` | `*` | `*` |
| Appointments | `*` | `*` | `*` |
| Client | `*` | `*` | `*` |
| Proceedings | `*` | `*` | `*` |
| Tenancy | `*` | `*` | `*` |
| Finance | `https://dnhcnj7sdnfel.cloudfront.net`, `https://localhost` | `https://d2ukbrzje889m2.cloudfront.net`, `https://localhost` | `https://d13ugmrrfi5a31.cloudfront.net`, `https://localhost` |

- [x] A leitura read-only de API Gateway confirmou a matriz das 18 APIs. Quinze ainda permitem `*`; Finance Dev/HML/Prod têm domínio Web correto e Android, mas não têm `capacitor://localhost`. Finance Dev também não lista `http://localhost:4200`.
- [x] A fonte Terraform compartilhada já aceita a variável `cors_allow_origins`, mas os dois roots mantêm `["*"]` como default. Quatro callers genéricos atuais não passam a variável; Finance passa apenas uma lista estática com origem de produção e Android; Authentication usa o root Terraform próprio e não parametriza origens por ambiente.
- [ ] Corrigir os defaults e o mapeamento da pipeline para aplicar por ambiente o CloudFront correspondente, `https://localhost` (Android) e `capacitor://localhost` (iOS), incluindo `http://localhost:4200` somente em Dev se o uso local for mantido. Preservar os headers de Financeiro `idempotency-key` e `x-invoice-client-version`.
- [ ] Validar OPTIONS e chamadas autenticadas para os seis APIs em cada ambiente, confirmar que origem de outro ambiente e origens arbitrárias não recebem CORS, e promover Dev → HML → produção. A leitura da configuração atual não altera AWS.
- [x] A documentação oficial AWS descreve allowOrigins como origens explícitas ou wildcard e informa que, quando CORS está configurado no API Gateway HTTP, os headers CORS da integração são ignorados ([AWS API Gateway CORS](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api-cors.html)). A fonte de verdade para a correção é Terraform/pipeline, não um ajuste manual somente no console.


### Implementação de CORS por ambiente preparada — 21/12/2026

- [x] PR de infraestrutura [#43](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/43), head `45f9878f628fa6678ff19efa969625f49e1f89a6), preparado com seleção fechada por ambiente. O default Terraform não aceita mais wildcard; a pipeline escolhe o CloudFront do ambiente, `https://localhost` (Android), `capacitor://localhost` (iOS) e, apenas em Dev, `http://localhost:4200`.
- [x] CI do head atual passou: CORS/format/validate/test [#50832553654](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50832553654), Terraform/runtime config [#50832571565](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50832571565), guard .NET 10 [#50832571723](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50832571723) e validações do release path .NET 11 [#50832571517](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50832571517). Os runs são sem deploy.
- [x] O workflow conserva o header extra de Financeiro `idempotency-key` e `x-invoice-client-version`. O input legado atual ainda é aceito, mas a nova política de ambiente tem precedência.
- [ ] PR #43 está pronto para revisão e tem os checks verdes, mas permanece aberto e sem aprovação independente. Integrar somente pelo fluxo normal após revisão.
- [ ] Depois do merge, aplicar primeiro em Dev, validar preflight e chamadas autenticadas nos seis APIs, conferir que HML/produção e origens arbitrárias não recebem CORS e então seguir HML → produção. AWS permanece inalterada; não marcar a correção CORS como implantada.


### Auditoria do armazenamento financeiro e instruções para smoke Android — 21/12/2026

- [x] A API Financeiro no branch `main` expõe política por tenant em `GET /api/finance/invoices/creation-policy`, exige `X-Invoice-Client-Version: 2` quando `Finance:RequireInvoiceClientV2` ou o tenant correspondente está configurado e permite pausar criação por tenant. O cliente v1 ainda pode criar invoices quando a barreira está desligada; o código documenta que retries v1 após resposta perdida podem gerar outro lote.
- [x] Leitura sem valores da configuração dos três Lambdas confirmou que nenhum deles tem variáveis `Finance__RequireInvoiceClientV2`, `Finance__RequireInvoiceClientV2ForTenants` ou `Finance__PauseInvoiceCreationForTenants`; portanto, as opções usam os defaults desligados. Nenhuma configuração AWS foi alterada.
- [x] A MFE contém adapter IndexedDB com AES-GCM e adaptador migratório que mantém verificação de cópia/confirmação, conflitos e limpeza. A própria fonte exige bloqueio server-side de clientes antigos antes de ativar a migração. Os testes do PR #111 são sintéticos; não validam perda real da chave, versão antiga em navegador real, falha parcial API/browser integrada nem rollback implantado.
- [ ] Validar recuperação segura após chave ausente/corrompida e rollback com dados de teste; definir UX que não descarte a operação pendente. Depois executar teste autenticado browser/API e Android por ambiente. Manter os flags do cliente e barreira do backend desligados até esse gate.
- [x] O PR CORS por ambiente [#43](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/43) está aberto, pronto para revisão, com quatro checks verdes; não houve apply. Até merge/aplicação e leitura independente, a matriz real do API Gateway permanece pendente. O Financeiro ainda não permite `capacitor://localhost`; 15 das 18 APIs inventariadas anteriormente seguem com wildcard.
- [x] Os environments `native-dev-webview` e `native-hml-webview` já contêm os secrets esperados de autenticação; a existência foi verificada sem ler valores. Como ambos têm e-mail e senha de teste, o workflow obtém JWT fresco por login. A configuração não precisava ser repetida e nenhum segredo foi exibido.


### Resultado atualizado do smoke Android autenticado — 21/12/2026

- [x] O smoke Dev [#50835034715](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50835034715) passou: verificação do artifact, build do APK, preflight autenticado e WebView com os cinco microfrontends.
- [x] O smoke HML [#50836037765](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50836037765) autenticou e recebeu HTTP 200 dos manifests, bundles e endpoints de notificações; falhou antes de montar Profile. O erro reportado foi Angular `NG0203`; não houve chamada ao endpoint de gestão de funcionários. Portanto, este run não confirma falha 403 nesse endpoint.
- [x] A comparação do pointer Native Profile encontrou Dev em `e789e3286b3af198ee5ee82ec07c1065ca31ef4f` (Angular 22.3.4) e HML ainda em `29bcd7dd3d6c9d2e0104ae3d1818443f0d0090e0` (Angular 22.3.0). É uma diferença concreta associada ao erro, mas a causa só será confirmada após atualizar HML e repetir o smoke.
- [x] PR [Profile #62](https://github.com/vyracare/vyracare-app-profile-mfe/pull/62) propõe atualizar somente o pointer HML para o artifact validado de Profile, usando If-Match com o ETag observado. O PR está aberto, mergeável, sem checks e sem review independente; nenhum pointer foi modificado.
- [ ] Concluir a revisão e integração normal do PR #62, executar a promoção condicional HML e repetir o smoke Android. Só marcar a causa corrigida se o microfrontend montar e o endpoint de funcionários for chamado com sucesso.
- [ ] O smoke Dev aprovado não comprova HML ou produção. As promoções dos demais remotes, CORS por ambiente e validação de produção continuam pendentes.

### Fechamento do Profile HML e reteste Android — 21/12/2026

- [x] Infra PR [#48](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/48) integrado no commit `498f644e3a4c3eaa218fc6f242f482f1ff65d4aa`. O verificador aceita somente `no-cache` ou o header imutável exato `public, max-age=86400, immutable`; CORS, MIME e digest SHA-256 continuam obrigatórios. Os testes locais do PR passaram em 10/10.
- [x] Profile PR [#65](https://github.com/vyracare/vyracare-app-profile-mfe/pull/65) integrado em `acb4305aa00a244e0c1bfc3d66f59e389c71a317`, atualizando os dois reusable workflows HML para o commit infra #48.
- [x] As duas trust policies OIDC HML foram atualizadas para os pins exatos de upload e promoção no commit infra #48. Releitura confirmou que account, audience `sts.amazonaws.com`, branch `experiment/native-federation-hml` e subject do environment `nf-oidc-hml-pilot` permaneceram iguais. A primeira tentativa do run [#50846975100](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50846975100) não assumiu a role; a retentativa autenticou, fez upload idempotente e promoveu com sucesso usando `If-Match`.
- [x] O pointer de Profile em HML foi promovido para o artefato imutável de fonte `e789e3286b3af198ee5ee82ec07c1065ca31ef4f`. O ETag mudou do esperado anterior `5635b654961c9bdf7a46c9056dc54e25` para `0404d5d7b9b9d9d53ee3025acff198f3`. A leitura posterior confirmou `environment=hml` e o caminho versionado de `remoteEntry.json`; nenhum pointer de Dev ou produção foi alterado neste passo.
- [x] A retentativa do smoke autenticado Android HML [#50836037765](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50836037765) passou. Os cinco microfrontends Dashboard, User, Profile, Proceedings e Finance renderizaram no WebView depois do login. O runner de emulador iniciou e não foi bloqueado por orçamento nessa execução.
- [ ] Essa validação não comprova a integração do shell Native na URL padrão nem a promoção dos demais artefatos. Continuam pendentes os pointers Dev/HML/produção dos outros remotes, CORS explícito em cada API e smoke de produção.
- [ ] A API CORS PR [#43](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/43) segue aberto sem revisão independente; nada foi aplicado aos API Gateways nesta execução. Não considerar a matriz CORS corrigida.
- [ ] O rollout de armazenamento financeiro permanece desligado até validação autenticada de cliente/API, chave ausente ou corrompida, concorrência, recuperação e rollback.
- [ ] A integração .NET 11 real nas Lambdas segue pendente. PR infra #41 está integrado; infra #42 está como draft e Auth #130 permanece aberto. As 18 funções continuam .NET 10; não houve deploy de piloto.
- [ ] O reteste Android bem-sucedido mostra que o limite de runner já não impediu esta execução. Ainda não comprova que todos os workflows .NET e todos os environments estejam liberados.
- [ ] A revisão obrigatória independente nas oito regras temporárias continua pendente: a organização ainda precisa de uma segunda pessoa elegível e de uma configuração/plano GitHub que permita rulesets para os repositórios privados. Nenhuma autoaprovação ou bypass foi feito.
- [ ] Paridade e vínculos de empresas/convites entre HML e produção ainda não foram revalidados nesta rodada. Apple/TestFlight continua adiado por decisão anterior.

#### Próxima sequência

1. Investigar o status das revisões e checks de CORS #43 e infra .NET #42; integrar somente após revisão apropriada.
2. Confirmar o smoke autenticado Native Dev com artifact atual e a página Profile de HML; manter o rollout financeiro fechado até seus gates.
3. Alinhar e publicar os outros remotes primeiro em Dev, depois HML e então produção, comparando proveniência, cache, CORS e rollback por ambiente.
4. Reexecutar o workflow .NET 11 sintético sem deploy agora que o runner Android iniciou; em seguida preparar um piloto real somente em Dev, com rollback, observabilidade e integração de API aprovados.
5. Revalidar empresas, convites e dados autorizados HML → produção; concluir a documentação e restaurar uma aprovação independente assim que conta/plano e segundo revisor permitirem.

### Reteste do runner e correção do estado documental — 21/12/2026

- [x] A retentativa do workflow sintético de .NET 11 Tenancy [#50822194615](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50822194615) passou em restore da API e testes, testes do projeto e publicação do pacote Linux self-contained. O workflow declara explicitamente que não faz deploy; portanto não muda o estado das 18 Lambdas, ainda em .NET 10.
- [x] O runner Android HML e o runner .NET Tenancy executaram com sucesso após a configuração de orçamento informada anteriormente. O aviso de cobrança/limite não bloqueou essas duas retentativas; não se conclui que todos os runners ou environments estejam liberados.
- [x] O checklist anterior PR #254 foi integrado em `a81709e67e349acd8d05a61bbafa6d6b91a67cfe`; a atualização HML/Android PR #255 foi integrada em `11ade4990bdb04c63d5c0aac23ee8a71c67df125`. Menções anteriores de #254 como aberto ficam supersedidas.
- [ ] A integração Native do shell está em `develop`; o PR #194 tem base `develop`, não `main`. A URL padrão continua sem Native Federation. PR automático #195 mira `release/v2026.12.21.31` e ainda não foi integrado; a promoção pela cadência de release permanece pendente.
- [ ] HML validou a renderização dos cinco remotes no APK diagnóstico, mas a proveniência atual dos cinco pointers ainda precisa ser comparada com seus source refs e os mesmos artefatos devem ser promovidos pela sequência Dev → HML → produção.
- [ ] Financeiro seguro, CORS por origem e ambiente, piloto .NET 11 real, paridade de empresas/dados e revisão obrigatória continuam pendentes conforme os itens abertos acima.

### Revalidação de secrets, CORS e deploy manual — 21/12/2026

- [x] Conferi apenas os nomes dos secrets, sem ler valores. Os environments `native-dev-webview` e `native-hml-webview` têm e-mail, senha e JWT de teste. O preflight do smoke usa e-mail/senha para obter JWT fresco; o JWT guardado é fallback. Não é necessário recadastrar valores.
- [x] Smoke Android autenticado Dev [#50835034715](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50835034715) e HML [#50836037765](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50836037765) passaram nos jobs de emulador, com os cinco MFEs renderizados.
- [x] Infra .NET PR [#43](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/43) foi integrado em `05500a9308ed4c0783294800b7480296f10490b1`. A fonte compartilhada agora seleciona origens CORS por ambiente e inclui Capacitor. O merge não executou Terraform nem publicou alterações no API Gateway.
- [x] PR [#44](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/44) prepara um dispatch manual de uma API por vez para Dev/HML, sem opção de produção. Removi `timeout-minutes` dos jobs que chamam reusable workflows porque essa chave não é permitida nesse tipo de job. A head atual é `0a931a996abde6a67134f99c25e5f470ada99fe7`.
- [ ] PR #44 segue aberto, sem revisão independente e sem checks de PR; nenhum deploy foi disparado por ele. Não integrar sem revisão apropriada.
- [x] Inventário atual de branches confirmou `develop` e branches release nos APIs Appointments, Authentication, Client, Proceedings e Tenancy. Em Finance não existe `develop`; o branch release mais novo existente é `release/v2026.12.21.27`, enquanto o último deploy HML registrado veio de `release/v2026.12.21.28`, atualmente ausente. A fonte de Finance para reaplicar CORS precisa ser restabelecida a partir de um commit aprovado antes de dispatch.
- [ ] Não aplicar CORS até o workflow de deploy estar integrado por revisão, as seis fontes Dev/HML estarem resolvidas e os testes OPTIONS/autenticados confirmarem a allowlist. Manter sequência Dev → HML → produção.

### Estado live adicional de CORS e Shell Native — revalidação atual

- [x] Leitura read-only de API Gateway v2 em `us-east-1` na conta `510253726006` encontrou 18 APIs: 15 ainda configuram origem `*`. As três APIs Finance têm origens explícitas para web, mas não incluem `capacitor://localhost`; Finance Dev também não inclui `http://localhost:4200`.
- [x] O código do PR infra .NET #43 já está em `main`, mas a leitura live confirma que nenhum apply de CORS foi feito depois do merge. Não marcar a implantação CORS como concluída.
- [x] O PR Shell #195 foi integrado no branch `release/v2026.12.21.31`; o `package.json` desse branch usa Native Federation. O `main` do shell ainda usa `@angular-architects/module-federation`. Portanto, a integração na linha principal e a promoção para produção continuam pendentes.
- [x] Pipeline HML do shell [#50852382117](https://github.com/vyracare/vyracare-app-shell/actions/runs/50852382117) falhou no passo de credenciais OIDC antes de build ou publicação, com `Not authorized to perform sts:AssumeRoleWithWebIdentity`. A etapa de publicação HML foi ignorada.
- [x] A role `vyracare-native-shell-hml` no IAM só confia no reusable `native-shell-release.yml@27dea56945a10bb322e870193bb2d2af755c86b0`, com subject de environment `native-shell-hml`. O pipeline `pr-to-main.yml` observado no branch de release chama `ci-angular.yml@main` e `cd-angular.yml@main`. O ARN consumido por `AWS_ROLE_ARN` é mascarado no log; a falha não identifica qual role foi apresentada, então a incompatibilidade é uma hipótese de mapeamento a confirmar, não autorização para ampliar trust.
- [ ] Confirmar o ARN armazenado em `AWS_ROLE_ARN` por comparação no console, sem enviar o valor ao chat. Separar a role de leitura CodeArtifact da role de publicação Native; não ampliar a trust da role de publicação para `ci-angular`.
- [ ] Corrigir a cadeia Native HML e produzir um artifact a partir do source aprovado do branch de release. Validar artifact, pointer e smoke HML antes de abrir promoção para `main`.
- [ ] CORS segue pendente de deploy sequencial Dev → HML → produção, com validação OPTIONS/autenticada e allowlist por ambiente.

### Compatibilidade IndexedDB durante a preparação do armazenamento cifrado — 21/12/2026

- [x] Corrigir o risco de quebrar clientes IndexedDB v1: armazenamento cifrado em banco separado, sem elevar o schema legado.
- [x] Preservar pendências legadas: cópia v1→cifrado confirmada; cópia de origem permanece até resolução; remoção ordenada impede reaparecimento após interrupção.
- [x] TypeScript 6.0.3 passou e a suíte Chromium serializada passou 8/8; `git diff --check` passou. O teste do adaptador passou 2/2. Evidência local, ainda sujeita aos checks remotos e Jest do PR.
- [x] PR Finance [#115](https://github.com/vyracare/vyracare-app-finance-mfe/pull/115) aberto contra `develop`; o run de CI [#50932828153](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50932828153) passou nos jobs de store, Chromium e Angular/Jest com API/MongoDB sintéticos.
- [ ] Concluir revisão independente e integrar o PR #115 pelo fluxo normal.
- [ ] Definir e testar recuperação acionável para chave ausente/corrompida e falhas parciais. Manter gates desligados até essa validação.
- [ ] Testar cliente e API juntos com resposta perdida e reconciliação em Dev; validar Android e rollback; depois HML → produção.
- [ ] Somente após promoção por etapas, avaliar a ativação de `financePendingEncryptedStorage`, `invoiceSafeCreation` e barreira server-side de clientes antigos. Nenhum flag mudou nesta etapa.

### Reteste do harness financeiro após separar o IndexedDB — 21/12/2026

- [x] Identificada a falha no run [#50931890263](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50931890263): o teste consultava o banco legado e não o banco separado usado pelo adapter cifrado.
- [x] Commit `fa66885a962dca2f15265714d8311b772286df33` atualiza as verificações de persistência e remoção para `vyracare-finance-pending-encrypted`; alteração enviada ao PR Finance #115.
- [x] O run de CI [#50932828153](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50932828153) passou nos três jobs: store, Chromium e Angular/Jest com API e MongoDB sintéticos. O cenário confirmou rollback do lote rejeitado, retry idempotente e reconciliação de resposta perdida após reload.
- [ ] Integrar o PR #115 após revisão apropriada. CI verde não substitui revisão independente nem validação em ambiente.
- [ ] Depois da revisão independente, integrar o PR #115. Ainda faltam validação autenticada em ambiente, recuperação operacional, Android/rollback e promoção sequencial; nenhum ambiente foi alterado.

### Revalidação de integrações e promoção — 21/12/2026

- [x] Shell PR [#194](https://github.com/vyracare/vyracare-app-shell/pull/194) foi integrado em `develop`; a promoção automática [#195](https://github.com/vyracare/vyracare-app-shell/pull/195) também foi integrada no branch `release/v2026.12.21.31`. Isso não prova integração do Native Shell em `main` nem publicação em produção.
- [x] Infra PR CORS [#43](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/43) foi integrado no commit `05500a9308ed4c0783294800b7480296f10490b1`. O merge não aplica Terraform; continuam necessários os deploys e testes OPTIONS/autenticados por ambiente.
- [x] Infra PR [#44](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/44) foi integrado no commit `3f6d3d658bb6abc2f22f618b1f0e37049cd99d16`, adicionando workflow manual limitado a Dev/HML. Nenhum dispatch de API foi executado; as seis APIs ainda não foram promovidas por esse workflow.
- [ ] Native Federation: levar o shell da linha de release até `main`, verificar source/digest/pointer dos cinco remotes e cumprir Dev → HML → produção com smoke autenticado em cada etapa.
- [ ] CORS: executar o apply controlado em Dev, validar preflight e autorização, repetir em HML e só então produção. Não confundir PR integrado com configuração live.
- [ ] .NET 11: o workflow manual agora está integrado, mas falta piloto real em Dev das seis APIs, validações e promoção sequencial. Não há evidência de Lambdas em .NET 11 nesta atualização.


### Execução sequencial Dev → HML — atualização em 22/12/2026

- [x] Aplicada a política CORS em Dev para as seis APIs pelo workflow controlado: Appointments [#50934414099](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50934414099), Authentication [#50935020779](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50935020779), Client [#50935697868](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50935697868), Finance [#50936334464](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50936334464), Proceedings [#50936893872](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50936893872) e Tenancy [#50937474769](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50937474769). Cada Lambda publicou versão no alias `live`; health check foi 200 e preflight OPTIONS 204 para a origem Dev `https://dnhcnj7sdnfel.cloudfront.net`. As seis continuam em `dotnet10`; estes runs não são piloto .NET 11.
- [x] Smoke autenticado Native Android Dev repetido com o artifact Dev mais recente [#50911496119](https://github.com/vyracare/vyracare-app-shell/actions/runs/50911496119), run [#50939408047](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50939408047): passou APK, autenticação e carregamento dos cinco microfrontends. O run anterior [#50938159311](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50938159311) falhou porque recebeu um artifact de shell mais antigo, vindo de um build de produção; não houve falha de CORS nem alteração de pointer. Nenhuma promoção Native foi feita nesta repetição.
- [x] Corrigida a cobertura de branches do PR financeiro #115 com sete cenários de migração; commit `cae5eb728fb531a7df146097402139703d33eb5d`. Jest local passou em 16 suites/94 testes, cobertura global de branches 80,46%; build e testes do workflow remoto estão registrados no run [#50940366659](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50940366659) e a integração sintética em [#50940374117](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50940374117), ambos ainda em execução no momento desta atualização. O PR continua aberto, sem revisão independente; flags permanecem desligados.
- [ ] HML começou pelo deploy de Appointments no run [#50940580039](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50940580039), ainda em execução no momento desta atualização. Os cinco APIs HML restantes, seus health checks e preflights ainda precisam de conclusão antes de qualquer produção.
- [ ] Continuam pendentes em todas as frentes a integração Native ao shell padrão, piloto real .NET 11, revisão independente dos PRs, recuperação operacional do financeiro e promoção/validação em HML e produção.

### HML fechado para as seis APIs — 22/12/2026

- [x] Appointments HML: workflow [#50940580039](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50940580039), API `dvlrcs8lg0`, Lambda `dotnet10`, health 200 e OPTIONS 204 para a origem HML.
- [x] Authentication HML: workflow [#50941083972](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50941083972), API `jkvfvgsw4l`, Lambda `dotnet10`, health 200 e OPTIONS 204 para POST `/api/auth/login`.
- [x] Client HML: workflow [#50941684412](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50941684412), API `1vd2y2p3ni`, Lambda `dotnet10`, health 200 e OPTIONS 204 para GET `/api/client/patients`.
- [x] Finance HML: workflow [#50942167091](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50942167091), API `u93rhr9p30`, Lambda `dotnet10`, health 200 e OPTIONS 204. O response permite `idempotency-key` e `x-invoice-client-version`.
- [x] Proceedings HML: workflow [#50942703345](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50942703345), API `lsh2vmjq8k`, Lambda `dotnet10`, health 200 e OPTIONS 204.
- [x] Tenancy HML: workflow [#50943139906](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/50943139906), API `3f4mxyjcub`, Lambda `dotnet10`, health 200 e OPTIONS 204 para POST `/api/tenancy/tenants/test/invitations`.
- [ ] Smoke Android autenticado HML [#50943918680](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50943918680) está em execução com o artifact HML versionado e verificado; produção continua bloqueada até seu resultado.
- [ ] Os seis serviços ainda não são .NET 11. O workflow de deploy usado mantém o runtime `dotnet10`; a promoção CORS não é evidência de migração de runtime.

### Revalidacao final dos secrets e smoke Android HML — 22/12/2026

- [x] Confirmei, sem ler ou expor valores, que os environments native-dev-webview e native-hml-webview no repositorio vyracare-app-mobile possuem NATIVE_DEV_TEST_EMAIL, NATIVE_DEV_TEST_PASSWORD, NATIVE_DEV_TEST_JWT, NATIVE_HML_TEST_EMAIL, NATIVE_HML_TEST_PASSWORD e NATIVE_HML_TEST_JWT. Nao e necessario recadastrar secrets. Para manutencao futura: Settings → Environments → selecionar o ambiente → Environment secrets → Add environment secret; inserir o nome correspondente e colar o valor diretamente no GitHub.
- [x] Smoke Android HML autenticado [#50943918680](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50943918680) concluido com sucesso em 22/12/2026 UTC. O job autenticou a conta de teste, construiu APK diagnostico e validou Dashboard, User, Profile, Proceedings e Finance no WebView do emulador.
- [x] A evidencia substitui o estado em execucao registrado anteriormente para esse workflow. Smoke Android Dev tambem esta verde em [#50939408047](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50939408047). Isso valida Dev e HML; producao ainda nao foi testada.
- [ ] O shell Native ainda precisa chegar ao branch principal e a URL web padrao. O PR Shell #202 esta aberto, com checks verdes, mas sem revisao independente; a configuracao do build padrao ainda usa o bootstrap legado.
- [ ] A publicacao de CORS em Dev/HML foi verificada, mas producao nao foi promovida. A API Financeiro continua sem allowlist para capacitor://localhost e http://localhost:4200 em Dev, conforme a auditoria anterior.
- [ ] O PR Finance #115 tem CI verde, mas aguarda revisao independente e merge. Recuperacao acionavel de chave/dado corrompido, rollback implantado e testes reais autenticados dos tres ambientes continuam pendentes; flags permanecem desligados.
- [ ] Nenhuma Lambda foi migrada para .NET 11: as seis APIs Dev/HML verificadas seguem em dotnet10. O PR de infraestrutura .NET 11 #42 foi integrado, mas falta piloto real em Dev, observabilidade/rollback e promocao sequencial.
- [ ] Permanecem pendentes a paridade final de empresas/convites, a promocao/validacao de producao e uma revisao independente obrigatoria nas oito regras. Apple/TestFlight segue adiado.
### Auditoria dos pointers Native e do piloto real .NET 11 — 22/12/2026

- [x] Auditoria read-only dos 15 pointers atuais (cinco MFEs em Dev, HML e produção): os 15 documentos responderam, cada um declarou o ambiente correto, cada remoteEntry foi baixado com sucesso, expôs ./Routes e declarou Angular como singleton estrito.
- [x] Os cinco remotes Dev estão em Angular 22.3.4. Os cinco remotes HML e os cinco de produção estão em Angular 22.3.0. HML e produção estão funcionais no smoke anterior, mas não equalizados com o artifact Dev atual.
- [x] No branch main do shell, angular.json usa src/main.ts no build padrão e src/main.native.ts somente no alvo build-native. main.ts importa bootstrap.ts, que injeta o loader legado @angular-architects/module-federation. O PR Shell #202 está verde e aberto, mas sua única mudança é timeoutMs em environments.dev.ts; ele não integra Native ao build web padrão.
- [x] O workflow de release Native .NET atualmente disponível para execução valida Terraform e pacotes em modo sintético; não faz deploy. O módulo Terraform isolado documenta uma Lambda descartável vyracare-dotnet11-pilot-dev, separada das seis APIs e sem API Gateway.
- [x] Verificação read-only AWS: a conta não tem a Lambda de piloto. A identidade local_aws_user recebeu AccessDenied para ssm:DescribeParameters ao consultar /vyracare/dotnet11-pilot-dev/. Não consultei valores de parâmetros nem alterei IAM.
- [ ] Para executar o piloto real, ainda faltam uma role de provisionamento e acesso IAM autorizado, bucket privado/versionado para o pacote, três parâmetros SSM SecureString dedicados e suas chaves KMS, configuração de state Terraform remoto e workflow de deploy isolado. Depois: publicar apenas a função de piloto, executar smoke e provar rollback do alias. As seis APIs atuais permanecem em dotnet10.
- [ ] Native Federation permanece parcialmente concluído: os cinco remotes estão carregando e Android passou em Dev/HML; falta integrar o Native ao build web padrão do shell, alinhar os artifacts por Dev → HML → produção, testar a URL web e executar smoke autenticado de produção. Nenhum pointer foi alterado nesta auditoria.
- [ ] Não promovi produção: o gate de igualdade ainda não passou, o shell web padrão segue legado e não há smoke autenticado de produção no workflow atual.
### Auditoria Native automatizada e CORS live de produção — 22/12/2026

- [x] Auditoria automatizada read-only [#50947578315](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50947578315) passou: testes da auditoria e verificação dos cinco remotes públicos nos três ambientes.
- [x] A auditoria dos 15 remoteEntry.json atuais confirmou nome de remote, versão Angular e exposição de ./Routes. Dev usa 22.3.4; HML e produção usam 22.3.0.
- [x] A leitura atual do API Gateway confirmou CORS explícito em todas as 6 APIs Dev e 6 HML para as origens web do shell e https://localhost. As APIs Dev também permitem http://localhost:4200. O smoke Android autenticado Dev/HML passou.
- [ ] A leitura atual de produção encontrou wildcard em cinco APIs: Authentication (bj6riwfeni), Appointments (clsyv1me94), Client (4uh1kerr9a), Proceedings (ya4lnham1d) e Tenancy (kq720t2ryg). Financeiro (e60pd8ki1b) já permite o shell de produção https://d13ugmrrfi5a31.cloudfront.net e https://localhost. Produção ainda não foi alterada.
- [ ] A esteira genérica existente aplica Terraform da API junto com o deploy da Lambda; o workflow manual CORS atual limita-se a Dev/HML. Falta uma etapa de produção com revisão/gate explícito que aplique a allowlist sem promover runtime/código não validado.
- [ ] Os pointers Native funcionais não comprovam que o shell web publicado os usa: o build padrão de main continua Webpack. A migração do shell e dos MFEs para os builders Native padrão, com publicação gradual e rollback real, continua pendente.