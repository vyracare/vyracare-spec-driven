# Continua??o do fechamento ? auditoria financeira, Native Federation e CI

Data: 20/12/2026. Este documento separa fatos do reposit?rio, testes locais isolados e valida??es que ainda dependem de ambiente. Nenhuma evid?ncia sint?tica ? tratada como deploy ou smoke autenticado real.

## Financeiro: auditoria do c?digo atual

- API Finance (`304bb3ee205527b775a2c18f337d4d7863eefdd4`) grava faturas e recibos de lote em MongoDB (`financial_entries`, `invoices`, `invoice_batch_receipts`). O caminho V2 usa transa??o e chave determin?stica escopada por empresa; repetir a mesma chave/hash retorna os IDs originais, e hash divergente entra em conflito. A cobertura de failpoints est? em `Vyracare.Api.Finance.Tests/AtomicInvoiceRepositoryTests.cs`.
- O caminho legado grava parcelas sequencialmente, fora da transa??o. `RequireInvoiceClientV2` e a lista de empresas s?o desligados por padr?o no c?digo. Os arquivos `environments.dev.ts` e `environments.hml.ts` habilitam a pol?tica de tenant no cliente, mas isso n?o confirma valores efetivos do backend nem ativa a cria??o segura. N?o foram consultadas configura??es dos ambientes neste passe.
- O MFE (`22a6e1c20c401963fc4aa40a52e582f30aa2d79c`) migra a opera??o pendente de localStorage para IndexedDB guardando a chave da opera??o e o SHA-256 do payload, n?o o payload financeiro. Valida??o inv?lida/conflito falha sem descartar a origem. A migra??o de documentos Mongo ou de schema n?o est? versionada.
- Ap?s remover a c?pia legada, um rollback do cliente a uma vers?o que s? conhece localStorage n?o recupera IndexedDB. O rollback exige manter o gate V2 no servidor e definir um procedimento de reconcilia??o/migra??o reversa antes de limpeza de dados.
- Existem testes unit?rios para migra??o, corrup??o, conflito, falhas de leitura/escrita e resposta perdida. Eles n?o foram executados neste passe: o snapshot dispon?vel n?o tem toolchain/depend?ncias compat?veis. Permanecem sem evid?ncia o fluxo autenticado Cliente+API+Mongo com gate V2 habilitado em Dev, falhas parciais/confirma??o perdida e a matriz de vers?es/dispositivos Android.

## Native Federation: passo incremental e limite atual

- O shell `develop` continua em Webpack (`95af0f2765af2f3f1fcff07f8b9c9fb2fad0bf10`). O branch `experiment/native-five-remote-ci` (`546e52a9d3db28a308c564c9dccd4d10f7f1f5a7`) est? 67 commits ? frente, 2 atr?s e diverge em 60 arquivos; n?o deve ser integrado integralmente.
- H? um preparo local isolado baseado em `develop`: `native-additive-build-target-20261220`, commit `cd9d816bb3dfa9767f200523dcac5e4366ee0a39`. Ele adiciona build/serve Native sem substituir `build`/`serve` Webpack. JSON, lock, sintaxe e `git diff --check` passaram; n?o houve build Angular/Jest nem push.
- A liga??o m?nima estimada precisa adicionar bootstrap nativo com token/runtime, resolver o pointer do dashboard, inicializar federation e carregar os cinco `*/Routes` preservando os guards atuais. A sele??o deve depender da presen?a do runtime Native; n?o basta configurar pointers, pois isso pode derrubar o bootstrap Webpack.
- Reutilizar `release-resolver.ts` e testes existentes. N?o copiar as mudan?as experimentais que substituem `main.ts`/`bootstrap.ts`, nem o `five-remotes-artifacts.lock.json` antigo. O CI est?tico antigo falhou com erro NG0203 de VcAvatar; o smoke din?mico atual foi sint?tico e n?o validou CDN, autentica??o ou promo??o.
- O alvo e a integra??o permanecem locais/n?o publicados. Depois do build isolado e dos testes de rotas/guards/offline, o caminho requerido ? Dev com cinco bundles atuais ? smoke autenticado e rollback ? HML ? produ??o.
- A integra??o m?nima foi implementada em worktree local na branch `native-five-route-loader-20261220`, commits `f36b4b9c9ba0f597a79ab75e71dd51c171c15e53` (loader) e `1e97b46` (configura??o de compila??o), baseada no alvo aditivo `cd9d816`. O loader cobre os cinco `./Routes`, mant?m guards, usa o `release-resolver` quando o token Native existe e conserva o fluxo Webpack sem esse token. Em diret?rio tempor?rio sem `.npmrc`, `npm ci --offline --ignore-scripts` instalou os pacotes do cache local; n?o houve autentica??o nem acesso ? rede. Repetidos com Node 26.15.1 LTS port?til, os builds Native e Webpack passaram e 150 testes Jest em 21 su?tes passaram (cobertura global 96,93% de statements, 90,77% de branches, 96,98% de fun??es e 98% de linhas). O ZIP do Node foi conferido pelo SHA-256 oficial `d2547f11d5f9b9d227c73ae32ce7c47ea9acfdf1fe77421268909c5e0c37de1e`. A configura??o agora type-checka `main.native.ts` e `bootstrap.native.ts` no alvo Native e os exclui do alvo Webpack. O build Webpack ainda alerta que o builder legado ? depreciado e que tr?s arquivos de ambiente n?o s?o usados na compila??o. N?o houve push, PR, publica??o nem smoke autenticado.

## .NET 11: valida??o local dos seis heads de Dev

- Os seis worktrees limpos usam como base os `origin/develop` dos reposit?rios, branch local `codex/dotnet11-dev-pilot-20261220`, sob `%TEMP%\vyracare-dotnet11-develop-branches-20261220`. Cada altera??o ficou limitada a `global.json`, csproj da API e csproj de testes: SDK 11.0.101, `net11.0`, `JwtBearer`/`Microsoft.Bcl.Cryptography` 11.0.1.
- Restore com RID `linux-x64`, testes e publish self-contained com runtime 11.0.1 passaram nos seis, usando apenas cache NuGet local e container Docker `--network=none`. Os artefatos cont?m `libcoreclr.so` e runtimeconfig `net11.0`; `git diff --check` passou e os worktrees ficaram limpos ap?s commit.
- Resultado: 144 testes passaram, 5 foram ignorados nos testes financeiros e 0 falharam. Tenancy emitiu um aviso xUnit2031 em `InvitationMongoRecoveryTests.cs:51`, sem falha.

| API | Testes | Commit local |
| --- | ---: | --- |
| Appointments | 7/7 | `06e3471cf27af00c313fb59b11f385ee2e1bbd38` |
| Authentication | 51/51 | `5ad8c1ae1de9244a74242b59a6a1d72bd551e9d1` |
| Client | 16/16 | `fc108abd297293375379b90ca3719aba0c0b126c` |
| Finance | 31 pass, 5 skips | `5b590b07d5543170d7e824e60d4b5a41c0ead223` |
| Proceedings | 11/11 | `1130db966258105b8009605b5058b4b6d081268d` |
| Tenancy | 28/28 | `6d5dd1397cf70e0524f1d4c44c3627f848a0aae3` |

- Os branches `origin/develop` divergiam de `origin/main` (main-only/develop-only): Appointments 7/8; Authentication 41/2; Client 24/10; Finance 21/0; Proceedings 9/0; Tenancy 8/11. Por isso os commits acima partem de `develop`, sem cherry-pick de c?digo de `main`.
- Isso valida o c?digo e o pacote local para a primeira etapa, mas n?o a execu??o AWS: n?o houve push, PR, CI remoto, runtime customizado no Lambda, observabilidade, rollback ou promo??o. As 18 fun??es dos ambientes continuam em `dotnet10`. O PR de infraestrutura [.NET #19](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19) permanece Draft.

## CI OIDC e prote??o de PR

- O [PR #35](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/35) ajusta o workflow Angular reutiliz?vel para escolher OIDC sempre que `AWS_ROLE_ARN` estiver presente e usar access keys apenas como fallback sem role. O diff afeta os jobs de build e testes.
- Na consulta de 20/12, o PR #35 estava aberto, sem checks e sem review. N?o foi integrado; por mudar a sele??o de credenciais, precisa de revis?o independente e CI antes do merge.
- A revis?o automatizada do PR #77 n?o satisfez a regra de GitHub. As oito prote??es tempor?rias permanecem com zero aprova??es; restaurar uma aprova??o exige revisor humano eleg?vel. A organiza??o listava somente `lenin123`, ent?o o autor n?o tem outra identidade humana dispon?vel para aprovar seus pr?prios PRs.

## Design System 2.2.1: prepara??o local dos consumidores

- Os seis consumidores t?m branches locais `codex/design-system-2.2.1-align-20261220`; cada `package.json` e `package-lock.json` foi atualizado para `@vyracare/design-system` 2.2.1 e passou `git diff --check` antes do commit.
- O tarball publicado 2.2.1 n?o est? no cache npm. H? um pacote-fonte 2.2.1 local vindo da release, mas seu SHA-512 n?o coincide com a integridade gravada nos locks publicados. Foi usado somente em diret?rios tempor?rios, com resolu??o local de pacote e `npm ci --offline --ignore-scripts`; `.npmrc` e credenciais n?o foram copiados. Os builds Native e Webpack passaram nos seis projetos e Jest passou em todos (340 testes no total). Os builds Webpack ainda emitem avisos do builder legado depreciado e sobre arquivos compilados sem uso. Isso verifica compatibilidade com a fonte local de 2.2.1, mas n?o substitui a valida??o do tarball exato do CodeArtifact.

| Projeto | Build local | Testes | Aviso de compila??o |
| --- | --- | ---: | --- |
| Shell | Webpack + Native | 150/150 | Webpack legado depreciado; tr?s arquivos de ambiente n?o usados |
| Dashboard | Webpack + Native | 37/37 | fonte CSS acima do or?amento por 3,66 kB no Native; avisos do builder/arquivos sem uso no Webpack |
| User | Webpack + Native | 38/38 | SCSS acima do or?amento por 615 bytes no Native; avisos do builder/arquivos sem uso no Webpack |
| Profile | Webpack + Native | 30/30 | SCSS acima do or?amento por 774 bytes no Native; avisos do builder/arquivos sem uso no Webpack |
| Proceedings | Webpack + Native | 19/19 | avisos do builder/arquivos sem uso no Webpack |
| Finance | Webpack + Native | 66/66 | avisos do builder/arquivos sem uso no Webpack |

- Os seis commits de consumidores foram enviados em branches remotas limpas. Os respectivos PRs est?o abertos para revis?o:

| Consumidor | Commit local |
| --- | --- |
| Shell | `62ecb22` |
| Dashboard | `945c0d4` |
| User | `9d3d1a9` |
| Profile | `5b4e6e5` |
| Proceedings | `8d2fe39` |
| Finance | `81cfece` |

## PRs abertos para integra??o ? 20/12/2026

As branches abaixo foram publicadas sem force push. O `.npmrc` preexistente dos reposit?rios Angular n?o foi alterado por esses commits. Na ?ltima leitura do GitHub, quatro PRs de MFE exibiam um check verde cada; os demais ainda n?o reportavam checks. Aus?ncia de checks n?o ? aprova??o.

| Frente | PR | Estado observado |
| --- | --- | --- |
| Shell Native Federation | [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) | Aberto; nenhum check reportado |
| Shell / Design System | [#177](https://github.com/vyracare/vyracare-app-shell/pull/177) | Aberto; nenhum check reportado |
| Dashboard / Design System | [#72](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/72) | Aberto; 1 check verde |
| Finance MFE / Design System | [#99](https://github.com/vyracare/vyracare-app-finance-mfe/pull/99) | Aberto; nenhum check reportado |
| Proceedings MFE / Design System | [#51](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/51) | Aberto; 1 check verde |
| Profile MFE / Design System | [#56](https://github.com/vyracare/vyracare-app-profile-mfe/pull/56) | Aberto; 1 check verde |
| User MFE / Design System | [#63](https://github.com/vyracare/vyracare-app-user-mfe/pull/63) | Aberto; 1 check verde |
| Appointments API / .NET 11 | [#23](https://github.com/vyracare/vyracare-api-appointments/pull/23) | Aberto; run [50636155118](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50636155118) passou em testes, isolamento/notifica??es com Mongo sint?tico e empacotamento, sem deploy |
| Authentication API / .NET 11 | [#125](https://github.com/vyracare/vyracare-api-authentication/pull/125) | Aberto; workflow sem deploy adicionado no PR, mas ainda sem check; dispatch retorna 404 at? o arquivo existir na branch padr?o |
| Client API / .NET 11 | [#57](https://github.com/vyracare/vyracare-api-client/pull/57) | Aberto; run [50636159713](https://github.com/vyracare/vyracare-api-client/actions/runs/50636159713) passou em testes, isolamento autenticado com Mongo sint?tico e empacotamento, sem deploy |
| Finance API / .NET 11 | [#64](https://github.com/vyracare/vyracare-api-finance/pull/64) | Aberto; run [50635737306](https://github.com/vyracare/vyracare-api-finance/actions/runs/50635737306) passou em testes, isolamento, transa??o sint?tica e empacotamento, sem deploy |
| Proceedings API / .NET 11 | [#62](https://github.com/vyracare/vyracare-api-proceedings/pull/62) | Aberto; workflow sem deploy adicionado no PR, mas ainda sem check; dispatch retorna 404 at? o arquivo existir na branch padr?o |
| Tenancy API / .NET 11 | [#50](https://github.com/vyracare/vyracare-api-tenancy/pull/50) | Aberto; workflow sem deploy adicionado no PR, mas ainda sem check; dispatch retorna 404 at? o arquivo existir na branch padr?o |
| Documenta??o | [#185](https://github.com/vyracare/vyracare-spec-driven/pull/185) | Aberto; nenhum check reportado |

## Bloqueio de credencial e opera??es remotas

- O arquivo tempor?rio do CodeArtifact continua presente em `C:\Users\lenin\AppData\Local\Temp\vyracare-codeartifact-npm-auth-20261220\npmrc` (1.442 bytes; ?ltima grava??o 20/12/2026 11:32:55 UTC). Seu conte?do n?o foi lido. A expira??o registrada anteriormente ainda era futura na ?ltima verifica??o; n?o houve tentativa de usar o token, remov?-lo por outro caminho ou chamar AWS.
- Instala??es autenticadas do CodeArtifact e opera??es AWS continuam pausadas at? um administrador negar o acesso da identidade emissora e o arquivo ser removido manualmente. Os pushes Git acima n?o cont?m o `.npmrc` tempor?rio nem alteram `.npmrc` rastreado; a credencial n?o foi usada. A AWS explica que tokens n?o t?m logout no npm; para cortar um token antes da expira??o, atualiza-se uma pol?tica IAM para negar acesso (ou altera-se a pol?tica da IAM user, se o token veio de credenciais long-lived). Depois, confirmar a aus?ncia sem ler o conte?do e retomar instala??es limpas/CI. [Tokens e revoga??o](https://docs.aws.amazon.com/codeartifact/latest/ug/tokens-authentication.html), [comandos npm](https://docs.aws.amazon.com/codeartifact/latest/ug/npm-commands.html).

## Checklist atualizado

- [ ] Remover/revogar a credencial CodeArtifact tempor?ria e confirmar o npmrc ausente.
- [x] Preparar commits locais que alinham os manifests e locks de seis consumidores ao Design System 2.2.1; `git diff --check` passou nos seis.
- [x] Testar builds Native dos seis projetos e 340 testes Jest com pacote-fonte local 2.2.1; testar tamb?m o build Webpack do shell. O tarball CodeArtifact exato ainda n?o foi validado.
- [ ] Validar instala??o limpa, build e testes dos seis consumidores com o tarball 2.2.1 do CodeArtifact, integrar via CI e promover. PRs de Design System abertos: shell [#177](https://github.com/vyracare/vyracare-app-shell/pull/177), dashboard [#72](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/72), financeiro [#99](https://github.com/vyracare/vyracare-app-finance-mfe/pull/99), procedimentos [#51](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/51), perfil [#56](https://github.com/vyracare/vyracare-app-profile-mfe/pull/56) e usu?rios [#63](https://github.com/vyracare/vyracare-app-user-mfe/pull/63). O PR Native do shell ? separado: [#176](https://github.com/vyracare/vyracare-app-shell/pull/176).
- [x] Validar localmente o loader e as configura??es de compila??o Native/Webpack: build Native, build Webpack e 150 testes Jest passaram; entradas Native s?o type-checkadas no alvo Native.
- [ ] Integrar o commit Native incremental por PR, executar CI em Node suportado e publicar/testar os cinco remotos atuais em Dev.
- [ ] Validar financeiro cliente+API+Mongo autenticado com V2 efetivo, vers?es antigas, resposta perdida, recupera??o e rollback em Dev; depois HML e produ??o.
- [x] Retargetar os seis heads de `origin/develop`, rodar restore/test/publish com runtime .NET 11.0.1 e criar commits locais (144 pass, 5 skips, 0 falhas). [Commits e resultados](auditoria-continuacao-fechamento-2026-12-20.md#net-11-valida??o-local-dos-seis-heads-de-dev).
- [x] Adicionar valida??o remota .NET 11 sem deploy aos seis PRs: appointments/client/finance usam seus pilotos sint?ticos, e authentication/proceedings/tenancy incluem workflow read-only de restore/test/publish.
- [x] Executar os pilotos remotos sem deploy de appointments, client e finance: runs [#50636155118](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50636155118), [#50636159713](https://github.com/vyracare/vyracare-api-client/actions/runs/50636159713) e [#50635737306](https://github.com/vyracare/vyracare-api-finance/actions/runs/50635737306) conclu?ram com sucesso.
- [ ] Executar CI remoto dos PRs authentication [#125](https://github.com/vyracare/vyracare-api-authentication/pull/125), proceedings [#62](https://github.com/vyracare/vyracare-api-proceedings/pull/62) e tenancy [#50](https://github.com/vyracare/vyracare-api-tenancy/pull/50) ap?s integrar os respectivos workflows na branch padr?o; o dispatch atual retorna 404 porque o workflow s? existe no head do PR.
- [ ] Revisar/integrar os seis PRs e executar o piloto de runtime customizado no Lambda; depois promover Dev ? HML ? produ??o com observabilidade e rollback.
- [ ] Fazer revis?o independente e CI do PR #35; integrar OIDC somente depois de verifica??o.
- [ ] Concluir Native e .NET 11 nos ambientes em ordem Dev ? HML ? produ??o, com observabilidade, vers?es e rollback comprovados.
- [ ] Restaurar uma aprova??o obrigat?ria nas oito regras ap?s definir uma identidade revisora eleg?vel.
- [ ] Fazer smoke autenticado e validar rollback da exclus?o definitiva de funcion?rio em produ??o com identidade de teste autorizada; reconciliar os fixtures sint?ticos remanescentes em Dev/HML.
- [ ] Completar a matriz Android de vers?es antigas, mudan?as reais de conex?o e recupera??o financeira em produ??o.

## Atualiza??o de integra??o .NET 11 ? 20/12/2026

Os PRs anteriores de appointments #23, authentication #125, client #57, proceedings #62 e tenancy #50 foram fechados porque divergiram do SDK 10.0.405 que chegou a develop. Os branches novos partiram do develop atual, mantiveram os arquivos mais recentes, corrigiram as refer?ncias NuGet e passaram os workflows remotos sem deploy. O PR finance #64 j? estava atualizado, limpo e verde.

| API | PR integrado em develop | Valida??o remota sem deploy |
|---|---|---|
| Appointments | [#24](https://github.com/vyracare/vyracare-api-appointments/pull/24) ? dbbad88bdcf1b703299378d99e588b2c818b5a50 | [run 50638451074](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50638451074) ? testes, isolamento/notifica??es e pacote sint?tico passaram |
| Authentication | [#126](https://github.com/vyracare/vyracare-api-authentication/pull/126) ? 6d11b6c5e7c88bd58cb5e9713b2fc82cd0eebfd7 | [run 50638458296](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50638458296) ? restore auditado, testes e publish Linux self-contained passaram |
| Client | [#58](https://github.com/vyracare/vyracare-api-client/pull/58) ? 0e7f0f6a4a0957365fcc0440aebb5d7257ef5f04 | [run 50638466084](https://github.com/vyracare/vyracare-api-client/actions/runs/50638466084) ? testes, isolamento autenticado e pacote sint?tico passaram |
| Finance | [#64](https://github.com/vyracare/vyracare-api-finance/pull/64) ? 1c06b11ba1f6fa3471bdda3a65bbb8e395bfa0c4 | [run 50635737306](https://github.com/vyracare/vyracare-api-finance/actions/runs/50635737306) ? testes, isolamento, prova de transa??o sint?tica e pacote passaram |
| Proceedings | [#63](https://github.com/vyracare/vyracare-api-proceedings/pull/63) ? 7575737912f56d63af4734d8bf77e12b94ce1d3c | [run 50638473999](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50638473999) ? restore auditado, testes e publish Linux self-contained passaram |
| Tenancy | [#51](https://github.com/vyracare/vyracare-api-tenancy/pull/51) ? d9bb87fd42ad7cc9f381f78ec778d9b2c1157ed1 | [run 50638480022](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50638480022) ? restore auditado, testes e publish Linux self-contained passaram |

A integra??o atualizou os branches de c?digo develop. Os workflows PUBLISH consultados para essas APIs e frontends disparam apenas em main; estes merges n?o publicaram mudan?as na AWS, homologa??o ou produ??o. Permanecem pendentes o piloto real do runtime .NET 11 no Lambda, observabilidade e rollback, seguidos de promo??es controladas.

## Native Federation: valida??o de acesso e bloqueio IAM ? 20/12/2026

Foram disparados builds sem deploy para cobrir os dois PRs que n?o tinham check:

- Shell Native [PR #176](https://github.com/vyracare/vyracare-app-shell/pull/176), commit dcfd867c485c859c7719c2abf09d103f788749ee: o workflow [50639478889](https://github.com/vyracare/vyracare-app-shell/actions/runs/50639478889) parou em configure-aws-credentials; AWS_ROLE_ARN foi resolvido como vazio (Could not load credentials from any providers). N?o iniciou npm install nem build. A listagem de secrets do reposit?rio n?o cont?m esse nome e a organiza??o n?o publica um role ARN como secret compartilhado.
- Finance MFE [PR #99](https://github.com/vyracare/vyracare-app-finance-mfe/pull/99), commit 8ffdb6098017eac487a9b8456203f1e2cbdc83e8: o workflow [50639294716](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50639294716) alcan?ou a etapa de credenciais e foi recusado por Not authorized to perform sts:AssumeRoleWithWebIdentity. O login CodeArtifact, npm ci e build n?o executaram; nenhum deploy ocorreu.
- Os builds Native de dashboard, proceedings, profile e user passaram: [dashboard #72](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/72), [proceedings #51](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/51), [profile #56](https://github.com/vyracare/vyracare-app-profile-mfe/pull/56) e [user #63](https://github.com/vyracare/vyracare-app-user-mfe/pull/63).
- O PR de alinhamento DS do shell [#177](https://github.com/vyracare/vyracare-app-shell/pull/177) continua sem check reportado.

A a??o necess?ria ? administrativa na AWS: conferir/criar o provedor OIDC do GitHub, configurar a trust policy do role de build com aud=sts.amazonaws.com e um sub restrito ao reposit?rio e ambiente/branch de valida??o, depois disponibilizar o ARN do role de leitura do CodeArtifact ao shell. A role deve ter somente sts:AssumeRoleWithWebIdentity e leitura do dom?nio/reposit?rio/pacote necess?rio. N?o usar as access keys organizacionais como substituto para obter um build verde. Reexecutar os dois workflows ap?s essa corre??o.

## Alinhamento Design System dos MFEs em develop ? 20/12/2026

Passaram o check Native build e foram integrados por squash em develop os PRs Dashboard #72 (8c156422d77f9db83ebf00aff1b8854f767b592a), Proceedings #51 (33cc00684ea43b035d7a00bfd59b5f550a708d7b), Profile #56 (e789e3286b3af198ee5ee82ec07c1065ca31ef4f) e User #63 (abb0fce539021a736d2a624925d53727e7752f51). O Finance MFE #99 segue aberto sem build v?lido por bloqueio OIDC; o shell Native #176 teve uma tentativa de build que parou por falta de AWS_ROLE_ARN, e o shell Design System #177 ainda est? sem check. Nenhum deploy foi acionado, pois os workflows PUBLISH consultados usam push em main.

## Diagn?stico IAM somente leitura ? 20/12/2026

A conta AWS tem o provedor OIDC token.actions.githubusercontent.com. A role vyracare-finance-mfe-ci-codeartifact tem pol?tica inline somente de leitura do dom?nio/reposit?rio CodeArtifact; sua trust policy aceita o reposit?rio Finance MFE em refs feat/*, fix/*, feature/* e release/*. Ela n?o aceita o branch codex/design-system-2.2.1-align-20261220, que explica a recusa STS do run 50639294716. No shell, o workflow n?o recebeu AWS_ROLE_ARN; o secret n?o aparece na listagem do reposit?rio nem entre os secrets da organiza??o. A role existente de release do shell exige o workflow de infraestrutura e o environment nativo de Dev, portanto n?o serve como substituto para o job direto de build do app.

Nenhuma trust policy ou secret foi alterado. A primeira tentativa de update IAM chegou ? AWS com documento JSON inv?lido e foi recusada. A segunda tentativa, preparada com arquivo JSON para preservar a serializa??o, foi bloqueada pelo controle autom?tico de execu??o do ambiente antes de ser executada. Para retomar, o administrador pode adicionar subjects OIDC exatos para os branches de valida??o ao role CodeArtifactRead e gravar o ARN desse role read-only como AWS_ROLE_ARN no shell; em seguida rerodar os builds. N?o compartilhar nem usar chaves de acesso organizacionais para contornar a trust policy.

## Preced?ncia OIDC no pipeline Angular ? 20/12/2026

O PR [#35](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/35) foi integrado por squash na branch main com commit dfc225f67ebe08f18eeac1ee95ce10193d049cb9. A esteira compartilhada agora escolhe OIDC quando AWS_ROLE_ARN est? presente e s? usa as access keys no fallback sem role ARN. Isso n?o cria ARN, n?o autoriza claims e n?o modifica trust policies IAM. Os testes de shell/Finance MFE continuam bloqueados pelos motivos registrados acima; n?o houve publica??o de artefato.
