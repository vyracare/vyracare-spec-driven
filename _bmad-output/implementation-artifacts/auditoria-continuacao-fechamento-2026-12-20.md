# Continuação do fechamento — auditoria financeira, Native Federation e CI

Data: 20/12/2026. Este documento separa fatos do repositório, testes locais isolados e validações que ainda dependem de ambiente. Nenhuma evidência sintética é tratada como deploy ou smoke autenticado real.

## Financeiro: auditoria do código atual

- API Finance (`304bb3ee205527b775a2c18f337d4d7863eefdd4`) grava faturas e recibos de lote em MongoDB (`financial_entries`, `invoices`, `invoice_batch_receipts`). O caminho V2 usa transação e chave determinística escopada por empresa; repetir a mesma chave/hash retorna os IDs originais, e hash divergente entra em conflito. A cobertura de failpoints está em `Vyracare.Api.Finance.Tests/AtomicInvoiceRepositoryTests.cs`.
- O caminho legado grava parcelas sequencialmente, fora da transação. `RequireInvoiceClientV2` e a lista de empresas são desligados por padrão no código. Os arquivos `environments.dev.ts` e `environments.hml.ts` habilitam a política de tenant no cliente, mas isso não confirma valores efetivos do backend nem ativa a criação segura. Não foram consultadas configurações dos ambientes neste passe.
- O MFE (`22a6e1c20c401963fc4aa40a52e582f30aa2d79c`) migra a operação pendente de localStorage para IndexedDB guardando a chave da operação e o SHA-256 do payload, não o payload financeiro. Validação inválida/conflito falha sem descartar a origem. A migração de documentos Mongo ou de schema não está versionada.
- Após remover a cópia legada, um rollback do cliente a uma versão que só conhece localStorage não recupera IndexedDB. O rollback exige manter o gate V2 no servidor e definir um procedimento de reconciliação/migração reversa antes de limpeza de dados.
- Existem testes unitários para migração, corrupção, conflito, falhas de leitura/escrita e resposta perdida. Eles não foram executados neste passe: o snapshot disponível não tem toolchain/dependências compatíveis. Permanecem sem evidência o fluxo autenticado Cliente+API+Mongo com gate V2 habilitado em Dev, falhas parciais/confirmação perdida e a matriz de versões/dispositivos Android.

## Native Federation: passo incremental e limite atual

- O shell `develop` continua em Webpack (`95af0f2765af2f3f1fcff07f8b9c9fb2fad0bf10`). O branch `experiment/native-five-remote-ci` (`546e52a9d3db28a308c564c9dccd4d10f7f1f5a7`) está 67 commits à frente, 2 atrás e diverge em 60 arquivos; não deve ser integrado integralmente.
- Há um preparo local isolado baseado em `develop`: `native-additive-build-target-20261220`, commit `cd9d816bb3dfa9767f200523dcac5e4366ee0a39`. Ele adiciona build/serve Native sem substituir `build`/`serve` Webpack. JSON, lock, sintaxe e `git diff --check` passaram; não houve build Angular/Jest nem push.
- A ligação mínima estimada precisa adicionar bootstrap nativo com token/runtime, resolver o pointer do dashboard, inicializar federation e carregar os cinco `*/Routes` preservando os guards atuais. A seleção deve depender da presença do runtime Native; não basta configurar pointers, pois isso pode derrubar o bootstrap Webpack.
- Reutilizar `release-resolver.ts` e testes existentes. Não copiar as mudanças experimentais que substituem `main.ts`/`bootstrap.ts`, nem o `five-remotes-artifacts.lock.json` antigo. O CI estático antigo falhou com erro NG0203 de VcAvatar; o smoke dinâmico atual foi sintético e não validou CDN, autenticação ou promoção.
- O alvo e a integração permanecem locais/não publicados. Depois do build isolado e dos testes de rotas/guards/offline, o caminho requerido é Dev com cinco bundles atuais → smoke autenticado e rollback → HML → produção.
- A integração mínima foi implementada em worktree local na branch `native-five-route-loader-20261220`, commits `f36b4b9c9ba0f597a79ab75e71dd51c171c15e53` (loader) e `1e97b46` (configuração de compilação), baseada no alvo aditivo `cd9d816`. O loader cobre os cinco `./Routes`, mantém guards, usa o `release-resolver` quando o token Native existe e conserva o fluxo Webpack sem esse token. Em diretório temporário sem `.npmrc`, `npm ci --offline --ignore-scripts` instalou os pacotes do cache local; não houve autenticação nem acesso à rede. Repetidos com Node 26.15.1 LTS portátil, os builds Native e Webpack passaram e 150 testes Jest em 21 suítes passaram (cobertura global 96,93% de statements, 90,77% de branches, 96,98% de funções e 98% de linhas). O ZIP do Node foi conferido pelo SHA-256 oficial `d2547f11d5f9b9d227c73ae32ce7c47ea9acfdf1fe77421268909c5e0c37de1e`. A configuração agora type-checka `main.native.ts` e `bootstrap.native.ts` no alvo Native e os exclui do alvo Webpack. O build Webpack ainda alerta que o builder legado é depreciado e que três arquivos de ambiente não são usados na compilação. Não houve push, PR, publicação nem smoke autenticado.

## .NET 11: validação local dos seis heads de Dev

- Os seis worktrees limpos usam como base os `origin/develop` dos repositórios, branch local `codex/dotnet11-dev-pilot-20261220`, sob `%TEMP%\vyracare-dotnet11-develop-branches-20261220`. Cada alteração ficou limitada a `global.json`, csproj da API e csproj de testes: SDK 11.0.101, `net11.0`, `JwtBearer`/`Microsoft.Bcl.Cryptography` 11.0.1.
- Restore com RID `linux-x64`, testes e publish self-contained com runtime 11.0.1 passaram nos seis, usando apenas cache NuGet local e container Docker `--network=none`. Os artefatos contêm `libcoreclr.so` e runtimeconfig `net11.0`; `git diff --check` passou e os worktrees ficaram limpos após commit.
- Resultado: 144 testes passaram, 5 foram ignorados nos testes financeiros e 0 falharam. Tenancy emitiu um aviso xUnit2031 em `InvitationMongoRecoveryTests.cs:51`, sem falha.

| API | Testes | Commit local |
| --- | ---: | --- |
| Appointments | 7/7 | `06e3471cf27af00c313fb59b11f385ee2e1bbd38` |
| Authentication | 51/51 | `5ad8c1ae1de9244a74242b59a6a1d72bd551e9d1` |
| Client | 16/16 | `fc108abd297293375379b90ca3719aba0c0b126c` |
| Finance | 31 pass, 5 skips | `5b590b07d5543170d7e824e60d4b5a41c0ead223` |
| Proceedings | 11/11 | `1130db966258105b8009605b5058b4b6d081268d` |
| Tenancy | 28/28 | `6d5dd1397cf70e0524f1d4c44c3627f848a0aae3` |

- Os branches `origin/develop` divergiam de `origin/main` (main-only/develop-only): Appointments 7/8; Authentication 41/2; Client 24/10; Finance 21/0; Proceedings 9/0; Tenancy 8/11. Por isso os commits acima partem de `develop`, sem cherry-pick de código de `main`.
- Isso valida o código e o pacote local para a primeira etapa, mas não a execução AWS: não houve push, PR, CI remoto, runtime customizado no Lambda, observabilidade, rollback ou promoção. As 18 funções dos ambientes continuam em `dotnet10`. O PR de infraestrutura [.NET #19](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19) permanece Draft.

## CI OIDC e proteção de PR

- O [PR #35](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/35) ajusta o workflow Angular reutilizável para escolher OIDC sempre que `AWS_ROLE_ARN` estiver presente e usar access keys apenas como fallback sem role. O diff afeta os jobs de build e testes.
- Na consulta de 20/12, o PR #35 estava aberto, sem checks e sem review. Não foi integrado; por mudar a seleção de credenciais, precisa de revisão independente e CI antes do merge.
- A revisão automatizada do PR #77 não satisfez a regra de GitHub. As oito proteções temporárias permanecem com zero aprovações; restaurar uma aprovação exige revisor humano elegível. A organização listava somente `lenin123`, então o autor não tem outra identidade humana disponível para aprovar seus próprios PRs.

## Design System 2.2.1: preparação local dos consumidores

- Os seis consumidores têm branches locais `codex/design-system-2.2.1-align-20261220`; cada `package.json` e `package-lock.json` foi atualizado para `@vyracare/design-system` 2.2.1 e passou `git diff --check` antes do commit.
- O tarball publicado 2.2.1 não está no cache npm. Há um pacote-fonte 2.2.1 local vindo da release, mas seu SHA-512 não coincide com a integridade gravada nos locks publicados. Foi usado somente em diretórios temporários, com resolução local de pacote e `npm ci --offline --ignore-scripts`; `.npmrc` e credenciais não foram copiados. Os builds Native e Webpack passaram nos seis projetos e Jest passou em todos (340 testes no total). Os builds Webpack ainda emitem avisos do builder legado depreciado e sobre arquivos compilados sem uso. Isso verifica compatibilidade com a fonte local de 2.2.1, mas não substitui a validação do tarball exato do CodeArtifact.

| Projeto | Build local | Testes | Aviso de compilação |
| --- | --- | ---: | --- |
| Shell | Webpack + Native | 150/150 | Webpack legado depreciado; três arquivos de ambiente não usados |
| Dashboard | Webpack + Native | 37/37 | fonte CSS acima do orçamento por 3,66 kB no Native; avisos do builder/arquivos sem uso no Webpack |
| User | Webpack + Native | 38/38 | SCSS acima do orçamento por 615 bytes no Native; avisos do builder/arquivos sem uso no Webpack |
| Profile | Webpack + Native | 30/30 | SCSS acima do orçamento por 774 bytes no Native; avisos do builder/arquivos sem uso no Webpack |
| Proceedings | Webpack + Native | 19/19 | avisos do builder/arquivos sem uso no Webpack |
| Finance | Webpack + Native | 66/66 | avisos do builder/arquivos sem uso no Webpack |

- Os seis commits de consumidores foram enviados em branches remotas limpas. Os respectivos PRs estão abertos para revisão:

| Consumidor | Commit local |
| --- | --- |
| Shell | `62ecb22` |
| Dashboard | `945c0d4` |
| User | `9d3d1a9` |
| Profile | `5b4e6e5` |
| Proceedings | `8d2fe39` |
| Finance | `81cfece` |

## PRs abertos para integração — 20/12/2026

As branches abaixo foram publicadas sem force push. O `.npmrc` preexistente dos repositórios Angular não foi alterado por esses commits. Na última leitura do GitHub, quatro PRs de MFE exibiam um check verde cada; os demais ainda não reportavam checks. Ausência de checks não é aprovação.

| Frente | PR | Estado observado |
| --- | --- | --- |
| Shell Native Federation | [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) | Aberto; nenhum check reportado |
| Shell / Design System | [#177](https://github.com/vyracare/vyracare-app-shell/pull/177) | Aberto; nenhum check reportado |
| Dashboard / Design System | [#72](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/72) | Aberto; 1 check verde |
| Finance MFE / Design System | [#99](https://github.com/vyracare/vyracare-app-finance-mfe/pull/99) | Aberto; nenhum check reportado |
| Proceedings MFE / Design System | [#51](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/51) | Aberto; 1 check verde |
| Profile MFE / Design System | [#56](https://github.com/vyracare/vyracare-app-profile-mfe/pull/56) | Aberto; 1 check verde |
| User MFE / Design System | [#63](https://github.com/vyracare/vyracare-app-user-mfe/pull/63) | Aberto; 1 check verde |
| Appointments API / .NET 11 | [#23](https://github.com/vyracare/vyracare-api-appointments/pull/23) | Aberto; run [50636155118](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50636155118) passou em testes, isolamento/notificações com Mongo sintético e empacotamento, sem deploy |
| Authentication API / .NET 11 | [#125](https://github.com/vyracare/vyracare-api-authentication/pull/125) | Aberto; workflow sem deploy adicionado no PR, mas ainda sem check; dispatch retorna 404 até o arquivo existir na branch padrão |
| Client API / .NET 11 | [#57](https://github.com/vyracare/vyracare-api-client/pull/57) | Aberto; run [50636159713](https://github.com/vyracare/vyracare-api-client/actions/runs/50636159713) passou em testes, isolamento autenticado com Mongo sintético e empacotamento, sem deploy |
| Finance API / .NET 11 | [#64](https://github.com/vyracare/vyracare-api-finance/pull/64) | Aberto; run [50635737306](https://github.com/vyracare/vyracare-api-finance/actions/runs/50635737306) passou em testes, isolamento, transação sintética e empacotamento, sem deploy |
| Proceedings API / .NET 11 | [#62](https://github.com/vyracare/vyracare-api-proceedings/pull/62) | Aberto; workflow sem deploy adicionado no PR, mas ainda sem check; dispatch retorna 404 até o arquivo existir na branch padrão |
| Tenancy API / .NET 11 | [#50](https://github.com/vyracare/vyracare-api-tenancy/pull/50) | Aberto; workflow sem deploy adicionado no PR, mas ainda sem check; dispatch retorna 404 até o arquivo existir na branch padrão |
| Documentação | [#185](https://github.com/vyracare/vyracare-spec-driven/pull/185) | Aberto; nenhum check reportado |

## Bloqueio de credencial e operações remotas

- O arquivo temporário do CodeArtifact continua presente em `C:\Users\lenin\AppData\Local\Temp\vyracare-codeartifact-npm-auth-20261220\npmrc` (1.442 bytes; última gravação 20/12/2026 11:32:55 UTC). Seu conteúdo não foi lido. A expiração registrada anteriormente ainda era futura na última verificação; não houve tentativa de usar o token, removê-lo por outro caminho ou chamar AWS.
- Instalações autenticadas do CodeArtifact e operações AWS continuam pausadas até um administrador negar o acesso da identidade emissora e o arquivo ser removido manualmente. Os pushes Git acima não contêm o `.npmrc` temporário nem alteram `.npmrc` rastreado; a credencial não foi usada. A AWS explica que tokens não têm logout no npm; para cortar um token antes da expiração, atualiza-se uma política IAM para negar acesso (ou altera-se a política da IAM user, se o token veio de credenciais long-lived). Depois, confirmar a ausência sem ler o conteúdo e retomar instalações limpas/CI. [Tokens e revogação](https://docs.aws.amazon.com/codeartifact/latest/ug/tokens-authentication.html), [comandos npm](https://docs.aws.amazon.com/codeartifact/latest/ug/npm-commands.html).

## Checklist atualizado

- [ ] Remover/revogar a credencial CodeArtifact temporária e confirmar o npmrc ausente.
- [x] Preparar commits locais que alinham os manifests e locks de seis consumidores ao Design System 2.2.1; `git diff --check` passou nos seis.
- [x] Testar builds Native dos seis projetos e 340 testes Jest com pacote-fonte local 2.2.1; testar também o build Webpack do shell. O tarball CodeArtifact exato ainda não foi validado.
- [ ] Validar instalação limpa, build e testes dos seis consumidores com o tarball 2.2.1 do CodeArtifact, integrar via CI e promover. PRs de Design System abertos: shell [#177](https://github.com/vyracare/vyracare-app-shell/pull/177), dashboard [#72](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/72), financeiro [#99](https://github.com/vyracare/vyracare-app-finance-mfe/pull/99), procedimentos [#51](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/51), perfil [#56](https://github.com/vyracare/vyracare-app-profile-mfe/pull/56) e usuários [#63](https://github.com/vyracare/vyracare-app-user-mfe/pull/63). O PR Native do shell é separado: [#176](https://github.com/vyracare/vyracare-app-shell/pull/176).
- [x] Validar localmente o loader e as configurações de compilação Native/Webpack: build Native, build Webpack e 150 testes Jest passaram; entradas Native são type-checkadas no alvo Native.
- [ ] Integrar o commit Native incremental por PR, executar CI em Node suportado e publicar/testar os cinco remotos atuais em Dev.
- [ ] Validar financeiro cliente+API+Mongo autenticado com V2 efetivo, versões antigas, resposta perdida, recuperação e rollback em Dev; depois HML e produção.
- [x] Retargetar os seis heads de `origin/develop`, rodar restore/test/publish com runtime .NET 11.0.1 e criar commits locais (144 pass, 5 skips, 0 falhas). [Commits e resultados](auditoria-continuacao-fechamento-2026-12-20.md#net-11-validação-local-dos-seis-heads-de-dev).
- [x] Adicionar validação remota .NET 11 sem deploy aos seis PRs: appointments/client/finance usam seus pilotos sintéticos, e authentication/proceedings/tenancy incluem workflow read-only de restore/test/publish.
- [x] Executar os pilotos remotos sem deploy de appointments, client e finance: runs [#50636155118](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50636155118), [#50636159713](https://github.com/vyracare/vyracare-api-client/actions/runs/50636159713) e [#50635737306](https://github.com/vyracare/vyracare-api-finance/actions/runs/50635737306) concluíram com sucesso.
- [ ] Executar CI remoto dos PRs authentication [#125](https://github.com/vyracare/vyracare-api-authentication/pull/125), proceedings [#62](https://github.com/vyracare/vyracare-api-proceedings/pull/62) e tenancy [#50](https://github.com/vyracare/vyracare-api-tenancy/pull/50) após integrar os respectivos workflows na branch padrão; o dispatch atual retorna 404 porque o workflow só existe no head do PR.
- [ ] Revisar/integrar os seis PRs e executar o piloto de runtime customizado no Lambda; depois promover Dev → HML → produção com observabilidade e rollback.
- [ ] Fazer revisão independente e CI do PR #35; integrar OIDC somente depois de verificação.
- [ ] Concluir Native e .NET 11 nos ambientes em ordem Dev → HML → produção, com observabilidade, versões e rollback comprovados.
- [ ] Restaurar uma aprovação obrigatória nas oito regras após definir uma identidade revisora elegível.
- [ ] Fazer smoke autenticado e validar rollback da exclusão definitiva de funcionário em produção com identidade de teste autorizada; reconciliar os fixtures sintéticos remanescentes em Dev/HML.
- [ ] Completar a matriz Android de versões antigas, mudanças reais de conexão e recuperação financeira em produção.
