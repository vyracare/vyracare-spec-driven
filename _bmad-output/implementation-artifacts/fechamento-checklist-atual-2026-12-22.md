# Fechamento VyraCare — checklist atualizado (22–23/12/2026)

Este documento mantém o registro cronológico de 22 e 23/12/2026. A seção mais recente, “Checklist ativo consolidado”, é a fonte de verdade quando um item histórico divergir. A sequência permanece Dev → HML → produção. HTTP 200, build e integração sintética não comprovam, isoladamente, uma operação autenticada real.

## Evidências acrescentadas em 22/12/2026
- [x] No Dashboard, o environment GitHub `dev` passou a permitir `develop` e `main`; a allowlist anterior continha apenas `develop`. Na leitura imediatamente antes da mudança, esse environment não tinha secrets nem variables.
- [x] A sonda OIDC do Dashboard [run #50989499346](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50989499346), disparada em `develop`, verificou com sucesso assinatura e claims exatas do token do environment Dev. Esse verificador não chama STS nem faz publicação. [ ] A sonda em `main` [run #50988587349](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50988587349) passou pela proteção do environment, mas falhou fechando porque o script exige `GITHUB_REF=refs/heads/develop`; nenhum STS foi chamado. Ainda falta um teste de STS com uma role cujo trust corresponda ao contexto `main` pretendido.

- [x] A PR de infraestrutura Angular [#52](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/52) foi integrada em 22/12, commit `5c27c5caf16b74908241c544f4332e5f4241fbe7`. Os três checks passaram; as esteiras Angular agora usam Node `26.15.1`, alinhado ao `engines.node` declarado pelos seis fronts.
- [x] Em uma cópia limpa do Dashboard `main`, com Node `26.15.1` e `npm ci`, os 9 suites / 37 testes passaram. Essa evidência é específica do Dashboard; ainda não comprova os outros cinco fronts.
- [x] Triagem e correção do audit do Dashboard concluídas sem downgrade do Angular: PR [#87](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/87), integrada em `develop`, release e `main`. Em instalação limpa com Node 26.15.1, `npm ci`, `npm test` (9 suítes/37 testes) e `npm run build:native` passaram; `npm audit` e `npm audit --omit=dev` retornaram zero vulnerabilidades. Dev [#50974169031](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50974169031), HML [#50974488783](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50974488783) e produção [#50975002787](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50975002787) publicaram com sucesso.
- [ ] Testes executados anteriormente em checkouts locais desatualizados não são evidência da branch remota atual e não devem ser usados para marcar os outros fronts/APIs como verificados.
- [x] A auditoria AWS read-only confirmou que `logs:DescribeLogGroups` está disponível; 18 grupos das APIs têm retenção de 14 dias. O grupo de log da sonda de Financeiro não tem retenção configurada.
- [x] Em 22/12, a identidade local recebeu acesso de leitura restrito à auditoria AWS. DescribeParameters, LookupEvents e ListAnalyzers em us-east-1 foram executados com exit code 0; foi lida apenas a lista de nomes de parâmetros, sem consultar valores. A política está no grupo dedicado VyraCareCloseoutAuditReadOnly, somente para local_aws_user.
- [x] A listagem read-only de nomes em 22/12 confirmou `NATIVE_PRODUCTION_TEST_EMAIL`, `NATIVE_PRODUCTION_TEST_PASSWORD` e `NATIVE_PRODUCTION_TEST_JWT` no environment `native-production-webview`; nenhum valor foi lido. A presença dos secrets não garante credenciais válidas: o preflight atual de produção retornou HTTP 401.
- [x] Recuperação durável de parcelas validada localmente contra a API HML publicada: fonte Finance `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2`, Node `26.15.1`, comando `node experiments/invoice-operation/run-form-browser.cjs`, resultado 1/1. O teste confirmou commit das três parcelas antes de descartar a resposta, recuperação após recarregar o formulário e migração da chave do IndexedDB criptografado. Marker sintético: `smokefin-hml-recovery-2302180b1d13`. Nenhuma escrita foi feita em produção.
- [ ] A execução equivalente pelo workflow privado de Finance em HML permanece bloqueada antes de iniciar job por aviso de cobrança/limite de uso do GitHub Actions, runs [#51205223291](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51205223291) e [#51208475031](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51208475031). A execução local acima valida o cliente e a API HML, mas não remove esse bloqueio de automação.


## Evidências concluídas nesta interação

### Shell Native e esteira Angular

- [x] O PR de infraestrutura [#51](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/51), commit `4a40b3da643b238789ec774b5ee42a254c5ed3c0`, integra o resolvedor de saída Native/Angular e valida `remoteEntry.json` e bundles Native.
- [x] O shell Native foi integrado e publicado na ordem Dev → HML → produção: [PR #203](https://github.com/vyracare/vyracare-app-shell/pull/203), [PR #204](https://github.com/vyracare/vyracare-app-shell/pull/204), [PR #205](https://github.com/vyracare/vyracare-app-shell/pull/205); publicação de produção [#50958287340](https://github.com/vyracare/vyracare-app-shell/actions/runs/50958287340). `/`, `/login`, `/dashboard`, `/remoteEntry.json` e o `main-*.js` do shell responderam HTTP 200 nos ambientes verificados.
- [x] Os cinco MFEs usam o builder Native como `build` padrão em `develop`. PRs integrados: [Dashboard #83](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/83), [Usuários #69](https://github.com/vyracare/vyracare-app-user-mfe/pull/69), [Perfil #66](https://github.com/vyracare/vyracare-app-profile-mfe/pull/66), [Atendimentos #56](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/56) e [Financeiro #117](https://github.com/vyracare/vyracare-app-finance-mfe/pull/117).
- [x] Publicação Dev dos cinco MFEs passou nos runs [Dashboard #50959453115](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50959453115), [Usuários #50959464539](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50959464539), [Perfil #50959475271](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50959475271), [Atendimentos #50959486712](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50959486712) e [Financeiro #50961769623](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50961769623).
- [x] Dashboard, Usuários, Perfil e Atendimentos passaram HML e produção. HML: [Dashboard #50960020880](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50960020880), [Usuários #50960031754](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50960031754), [Perfil #50960042635](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50960042635) e [Atendimentos #50960053783](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50960053783). A publicação inicial de Usuários falhou ao buscar Google Fonts e fez rollback; a nova tentativa passou.
- [x] Produção passou para Dashboard [#50961178992](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50961178992), Usuários [#50961191299](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50961191299), Perfil [#50961201224](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50961201224) e Atendimentos [#50961213297](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50961213297).
- [x] Os pointers `/pointers/dev/current.json` e `/pointers/hml/current.json` e cada `nativeEntry` alvo responderam HTTP 200 para os cinco MFEs Dev/HML. Em produção, `/remoteEntry.json` e `/native/remoteEntry.json` responderam HTTP 200 para os cinco MFEs. Isso confirma disponibilidade dos artefatos, sem provar carregamento autenticado de cada rota.
- [x] Auditoria dos manifests dos seis repositórios Front (shell + cinco MFEs): Angular Core `22.3.4`, Angular CLI `22.3.2` e TypeScript `6.0.3`; Finance declara `~6.0.3`. O código está alinhado na mesma linha de Angular 22.

### Financeiro

- [x] O PR financeiro [#115](https://github.com/vyracare/vyracare-app-finance-mfe/pull/115) foi integrado em `develop`; o PR [#117](https://github.com/vyracare/vyracare-app-finance-mfe/pull/117) tornou Native o build padrão.
- [x] O PR [#119](https://github.com/vyracare/vyracare-app-finance-mfe/pull/119), commit `b31d3dcc7ae99314a010a1c2ad5f55bccdf9d403`, corrigiu o harness sintético para encontrar a saída Native `dist/native-finance/browser` e a saída histórica Webpack.
- [x] A integração sintética com API de teste, MongoDB descartável e navegador passou em [run #50960845696](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50960845696). Não houve acesso à base real.
- [x] O run atualizado da operação sintética no release atual, [#50962006157](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50962006157), passou nos três jobs.
- [x] O PR de produção [#121](https://github.com/vyracare/vyracare-app-finance-mfe/pull/121) foi aprovado e integrado em `main` (`b0d62c54df1302dd6d8ea6e66ab59d187e69b48a`); a publicação Dev/HML/produção passou em [runs #50961769623](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50961769623), [#50963156456](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50963156456) e [#50965167687](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50965167687).

### Smoke Android autenticado

- [x] O PR mobile [#40](https://github.com/vyracare/vyracare-app-mobile/pull/40) foi integrado no commit `48f14028ea5131e6dffec9f35b294f8b6575f51c`; os checks Android, iOS e contrato passaram. O commit `e02d18c` corrigiu os cinco endereços CloudFront de produção, e os manifests alvo verificados respondem HTTP 200.
- [x] O workflow suporta login de teste para gerar JWT recente e mantém JWT como fallback; o fallback de produção atual está expirado. O artefato Native de produção foi alinhado ao shell run `50911496048`.
- [x] Reexecução atual do smoke Android autenticado de Dev passou em [run #50976825834](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50976825834), consumindo o artefato versionado do shell Dev do run `50911496119`; autenticou e carregou os cinco MFEs no WebView.
- [x] Reexecução atual do smoke Android autenticado HML passou em [run #50976825830](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50976825830), consumindo o artefato versionado do shell HML do run `50911496237`; autenticou e carregou Dashboard, Usuários, Perfil, Atendimentos e Financeiro no WebView.
- [ ] O environment `native-production-webview` tem `NATIVE_PRODUCTION_TEST_JWT`, mas o preflight da [run #50965717088](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50965717088) confirmou que ele expirou. `NATIVE_PRODUCTION_TEST_EMAIL` e `NATIVE_PRODUCTION_TEST_PASSWORD` ainda não existem; precisam ser cadastrados para obter uma sessão fresca.
- [x] Os environments `native-dev-webview` e `native-hml-webview` já têm os secrets de email, senha e JWT necessários; os valores não foram lidos.

Passos para cadastrar os dois secrets de produção:

1. Abrir `https://github.com/vyracare/vyracare-app-mobile/settings/environments`.
2. Abrir o environment `native-production-webview`.
3. Em **Environment secrets**, escolher **Add environment secret**.
4. Criar `NATIVE_PRODUCTION_TEST_EMAIL` com o email da conta de teste de produção.
5. Repetir para `NATIVE_PRODUCTION_TEST_PASSWORD` com a senha dessa conta.
6. Usar uma conta com membership ativa e permissão de leitura das cinco áreas. Não enviar os valores pelo chat.

O workflow autentica a conta por HTTPS, mascara o token e usa a sessão temporária no emulador. O JWT atual está expirado, então o fallback não serve até ser renovado.

- [x] As seis APIs passaram workflows de validação sem deploy, disparados agora em `main` com SDK .NET 10.0.405: [Authentication #50975530600](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50975530600), [Finance #50975531182](https://github.com/vyracare/vyracare-api-finance/actions/runs/50975531182), [Proceedings #50975531322](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50975531322), [Client #50975531078](https://github.com/vyracare/vyracare-api-client/actions/runs/50975531078), [Tenancy #50975530464](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50975530464) e [Appointments #50975531106](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50975531106). Todos concluíram com sucesso; Finance, Client e Appointments também passaram seus fluxos com MongoDB sintético. Isso não comprova chamadas autenticadas reais às APIs AWS em Dev/HML/produção nem substitui o smoke Android/web.

## Checklist restante para fechar

### Financeiro

- [x] Integração sintética e publicação Native passaram em Dev, HML e produção: [#50961769623](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50961769623), [#50963156456](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50963156456) e [#50965167687](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50965167687).
- [x] Smokes autenticados diretos da API Dev/HML cobriram recebimento Pix/dinheiro, compra, pró-labore, parcelas, resposta perdida/retry idempotente e isolamento entre duas empresas sintéticas; os detalhes e limites estão em [finance-authenticated-smoke-dev-hml-2026-12-22.md](./finance-authenticated-smoke-dev-hml-2026-12-22.md).
- [x] O fluxo browser + API de recuperação de parcelas passou contra HML em execução local: 1/1, Node `26.15.1`, source `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2`, marker `smokefin-hml-recovery-2302180b1d13`. A primeira resposta foi descartada depois do commit e o navegador recuperou as três parcelas já persistidas.
- [ ] Permanecem a retirada (`Withdrawal`), falha parcial injetada na AWS, execução autenticada pelo workflow privado, validação de armazenamento corrompido/cliente antigo/rollback e ativação gradual das flags.
- [ ] Validar migração de dados no cliente antigo, armazenamento corrompido, recuperação e rollback com uma versão anterior; manter flags de ativação desligadas até essa evidência passar.
- [x] Validar a leitura autenticada do Financeiro em Android WebView: Dev [#51160981486](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51160981486), HML [#51162189772](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51162189772) e produção [#51180420169](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180420169) carregaram `/financeiro` e confirmaram GET autenticado à API; não houve escrita de dados no Android. Escrita autenticada pela UI/WebView ainda não foi validada.

### Native Federation e versões Angular

- [x] Integrar o PR mobile #40; os checks Android, iOS e contrato passaram.
- [x] Smokes Android autenticados atuais de Dev e HML passaram em [#50976825834](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50976825834) e [#50976825830](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50976825830), incluindo os cinco MFEs e APIs autenticadas. A primeira tentativa de produção [#50965412572](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50965412572) foi bloqueada pela allowlist; a segunda [#50965717088](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50965717088) chegou ao preflight, mas falhou porque o JWT expirou.
- [ ] Executar smoke web autenticado nas rotas dos cinco MFEs em Dev → HML → produção.
- [x] Auditoria remota atual [#50975996445](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/50975996445) passou em 15/15 combinações (cinco MFEs × Dev/HML/produção): pointer e entry HTTP 200; pointer revalidável sem `immutable`; entry versionada em caminho por ambiente com SHA de 64 hex e `immutable`/max-age de ao menos um dia; CORS e manifest `./App`/ `./Routes` válidos.
- [x] Auditoria AWS read-only de 22/12 mapeou os 15 buckets usados como origem dos remotes Native via CloudFront. Dev: Dashboard vyracare-nf-dev-pilot-9c54b2e817ae, Usuários vyracare-nf-dev-pilot-cc2e6c6c2493, Atendimentos vyracare-nf-dev-pilot-b38321f3b59b, Financeiro vyracare-nf-dev-pilot-fb085ea084f9, Perfil vyracare-nf-dev-pilot-cd54b933d673. HML: Atendimentos vyracare-nf-hml-pilot-d0b923b3ef82, Dashboard vyracare-nf-hml-pilot-8ea349db4f45, Financeiro vyracare-nf-hml-pilot-a8945ecf1e3d, Usuários vyracare-nf-hml-pilot-9aadec9cd05f, Perfil vyracare-nf-hml-pilot-7741da52016f. Produção: Perfil vyracare-nf-production-pilot-22d66251d837, Financeiro vyracare-nf-production-pilot-f2d7ed6513e8, Usuários vyracare-nf-production-pilot-ecc3e443d5c9, Atendimentos vyracare-nf-production-pilot-269ffaac3902, Dashboard vyracare-nf-production-pilot-a01bb103f8ff.
- [x] Nos 15 buckets Native, versionamento está habilitado, criptografia do lado do servidor usa AES256 e os quatro controles de bloqueio de acesso público estão ativos. Nenhum dos 15 buckets tem configuração de lifecycle.
- [x] Histórico de versões dos pointers pointers/{ambiente}/current.json: os cinco de Dev têm versões anteriores; em HML, somente Perfil tem duas versões e os outros quatro têm uma; em produção, cada um dos cinco tem uma versão. Nenhum delete marker foi encontrado.
- [x] Em Dev, as cinco versões anteriores dos pointers foram baixadas read-only e cada nativeEntry anterior respondeu HTTP 200. A troca real do pointer e o smoke durante rollback ainda não foram executados.
- [ ] Falta política de lifecycle/expiração para os artefatos Native, então versões antigas ficam retidas sem prazo e podem elevar custo. O rollback real ainda não foi exercitado; os pointers de produção com uma versão não comprovam que há versão anterior restaurável.
- [x] Auditoria AWS read-only de 22/12 cobriu os 30 roles Native de upload/promote (5 MFEs × 3 ambientes × 2 funções). Os 10 roles Dev agora mantêm o trust experimental anterior e incluem uma statement separada para `main`, com `aud=sts.amazonaws.com`, subject exato, GitHub Environment e reusable workflow SHA completo. Os 20 roles HML/produção foram atualizados para autorizar main e preservar as branches experimentais, com aud=sts.amazonaws.com, subject, GitHub Environment e SHA completo do workflow reutilizável. O subject incorreto de upload HML do User foi corrigido. O Financeiro usa o subject observado `repo:vyracare@232079025/vyracare-app-finance-mfe@1455344612:environment:<environment>`.
- [x] Escopo efetivo dos 30 roles: cada role atua em um único bucket Native e uma única distribuição CloudFront. Upload grava somente em `releases/{ambiente}/*`, exige `s3:if-none-match=*` e não tem `DeleteObject`/`DeleteObjectVersion`; promote grava apenas `pointers/{ambiente}/current.json` e também não tem ações de delete. Leitura/validação dos objetos e consulta da distribuição ficam limitadas aos recursos daquele remote.
- [x] As 15 allowlists de deployment environments do GitHub foram consultadas via API. Os cinco environments Dev `nf-oidc-pilot` agora permitem `main` e suas branches experimentais anteriores. HML e produção permitem main e as respectivas branches de experimento para todos os cinco MFEs.
- [x] Os workflows Native de Dev foram integrados em `main` para os cinco MFEs e assumiram as roles restritas por OIDC. Os builds duplos, uploads imutáveis e promoções condicionais passaram em Dev, HML e produção. Os pointers dos três ambientes correspondem aos mesmos commits de main; a validação autenticada Android/web e o rollback real seguem em itens separados.
- [x] Amostra dos roles de publicação/promote do Dashboard em Dev/HML/produção: roles de upload leem/escrevem apenas releases/{ambiente}/*; roles de promote leem/escrevem apenas o objeto pointer do ambiente; não foi concedido DeleteObject nesses roles amostrados. O trust OIDC está limitado ao subject autorizado, ao GitHub Environment e ao SHA/ref do reusable workflow. HML e produção também autorizam main pelas allowlists e trust statements atualizados.
- [x] A auditoria de IAM e branch allowlists cobre os 30 roles e os 15 GitHub Environments dos cinco MFEs; as permissões são restritas e não concedem delete. Os 30 roles autorizam main e as branches experimentais explicitamente configuradas, com condições de environment e SHA do reusable workflow. A leitura de SSM, CloudTrail e Access Analyzer funciona.
- [x] Reauditoria read-only dos 15 pointers S3 em 22/12 confirmou que Dev, HML e produção apontam aos mesmos commits de main, com nativeEntry HTTP 200:

| MFE | Dev | HML | Produção |
|---|---|---|---|
| Dashboard | da0317f38f39 | da0317f38f39 | da0317f38f39 |
| Usuários | 9fced89a87ea | 9fced89a87ea | 9fced89a87ea |
| Perfil | a2b5242d8aae | a2b5242d8aae | a2b5242d8aae |
| Atendimentos | 52c0acc21790 | 52c0acc21790 | 52c0acc21790 |
| Financeiro | eba945250afb | eba945250afb | eba945250afb |
- [x] Os workflows PUBLISH de main passaram com os commits atuais: Dashboard [#50975002787](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50975002787), Usuários [#50961191299](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50961191299), Perfil [#50961201224](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50961201224), Atendimentos [#50961213297](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50961213297) e Financeiro [#50965167687](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50965167687). Isso não atualiza os pointers Native; o publish do Dashboard foi confirmado no CloudFront legado, separado da origem Native.
- [x] Os commits atuais dos cinco MFEs foram publicados pelo fluxo Native autorizado em Dev, HML e produção. Smokes Android Dev passaram; HML passou em uma execução anterior, mas a repetição de 22/12 falhou ao cancelar o GET do manifesto Dashboard. Smoke web e rollback real continuam pendentes.
- [x] Confirmado: manifests do Finance estão em Angular `22.3.4` e o build Angular de produção passou no [run #50965167687](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50965167687).

### .NET e Lambda

- [x] A política da Microsoft marca .NET `11.0.1` como STS ativo e `.NET 10.0.16` como LTS ativo. [Fonte Microsoft](https://dotnet.microsoft.com/pt-br/platform/support/policy).
- [x] A AWS só disponibiliza managed runtimes Lambda quando a versão .NET chega à fase LTS. A lista atual oferece `dotnet10`, não `dotnet11`; portanto `.NET 10` é o runtime Lambda suportado mais novo. Não provisionar piloto .NET 11 em Lambda gerenciada. [Fonte AWS](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html).
- [x] Os seis projetos principais em `main` declaram `net10.0` e `Microsoft.AspNetCore.Authentication.JwtBearer 10.0.16`: [Authentication](https://github.com/vyracare/vyracare-api-authentication/blob/main/Vyracare.Auth.csproj), [Finance](https://github.com/vyracare/vyracare-api-finance/blob/main/Vyracare.Api.Finance.csproj), [Proceedings](https://github.com/vyracare/vyracare-api-proceedings/blob/main/Vyracare.Api.Proceedings.csproj), [Client](https://github.com/vyracare/vyracare-api-client/blob/main/Vyracare.Api.Client.csproj), [Tenancy](https://github.com/vyracare/vyracare-api-tenancy/blob/main/Vyracare.Tenancy.csproj) e [Appointments](https://github.com/vyracare/vyracare-api-appointments/blob/main/Vyracare.Api.Appointments.csproj).
- [x] A reauditoria AWS encontrou 18 Lambdas das seis APIs (Dev, HML e produção), todas em `dotnet10`. Os publishes mais recentes de cada API passaram em `main`; a API Finance também tem os pilotos .NET 10 de validação sem deploy [#50821098951](https://github.com/vyracare/vyracare-api-finance/actions/runs/50821098951) e [#50821136003](https://github.com/vyracare/vyracare-api-finance/actions/runs/50821136003).
- [x] O acesso de leitura para SSM, CloudTrail e Access Analyzer foi validado em us-east-1 com a política read-only do grupo VyraCareCloseoutAuditReadOnly. Os 18 grupos de log das APIs têm retenção de 14 dias; o grupo da sonda Finance permanece sem retenção configurada.
- [ ] Validar autenticação, autorização, isolamento por empresa, integrações, logs/metrics e falhas parciais em cada API e ambiente. As versões de runtime já estão no alvo suportado; não há promoção major pendente.

### Tenants, convites e dados

- [ ] Repetir em contas não produtivas de cada ambiente o fluxo convite → aceite → membership ativa → JWT novo → autorização e isolamento.
- [ ] Confirmar paridade de empresas, memberships e perfis autorizados sem copiar contas de teste ou secrets de HML para produção.

### CORS e acesso

- [x] Preflight CORS `OPTIONS` das cinco APIs retornou `204` em Dev, HML e produção para a origem web de cada ambiente; também retornou `204` para `https://localhost` nas cinco APIs de produção. Os headers permitem `authorization` e `content-type`. Em produção, quatro APIs retornam origem `*` e Financeiro retorna a origem CloudFront do shell.
- [x] Chamadas GET autenticadas aos cinco MFEs passaram no smoke Android Dev e HML.
- [ ] Falta repetir as chamadas autenticadas em produção após renovar a sessão e executar smoke web autenticado nas origens Dev, HML e produção.
- [x] Auditoria read-only dos 30 roles e das 15 branch allowlists concluída; trusts e permissões são estreitos e não concedem delete. A integração de main foi validada nos três ambientes; seguem pendentes validação autenticada web/Android de HML e produção, rollback real e lifecycle.

### Governança do GitHub

- [ ] A organização `vyracare` está no plano GitHub Free, com 17 repositórios públicos, 4 privados e somente um membro (`lenin123`). O plano Free de organização permite branch protection em repositórios públicos, mas não nos privados; para os privados será preciso GitHub Team ou Enterprise Cloud. Não tornar os repositórios públicos para contornar isso. [Documentação do GitHub](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches).
- [ ] Depois da mudança de plano, configurar uma aprovação obrigatória e verificar as regras via API e uma PR de teste. `lenin123` pode aprovar PRs de outros autores, mas GitHub não permite que aprove uma PR criada pela própria conta; é necessário adicionar ao menos um segundo revisor independente para esse caso.

Apple/TestFlight continua adiado.

## Evidência de Native Federation Dev — 22/12/2026

- [x] PRs #91, #92 e #93 do Dashboard foram integradas para descobrir o output real do Angular, empacotar Webpack e Native Federation juntos e gerar hashes/proveniência. Commits main: `68b274d`, `9d2fbe7` e `2edcaf9`.
- [x] A execução [50995215298](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50995215298) concluiu build Webpack, build Native Federation, validação do pacote, upload OIDC imutável e promoção condicional do ponteiro em Dev.
- [x] O ponteiro Dev contém a revisão `2edcaf9ed996fef13533e1b4dbd1dfd2e77e9010`; a entrada Native é `https://d2pa8v44197z59.cloudfront.net/releases/dev/2edcaf9ed996fef13533e1b4dbd1dfd2e77e9010/80a569b68436d13792eab44329547f4f38b5cab9b8b663bc3ef7b6fa814f5b3a/native/remoteEntry.json`.
- [x] Leituras HTTPS da entrada `native/remoteEntry.json` e do `native/importmap.json` retornaram 200; o manifesto é v4 e declara dois módulos expostos. As entradas Webpack `remoteEntry.js` e `index.html` do mesmo pacote retornaram 200 com MIME JavaScript e HTML.
- [ ] Promoções HML e produção concluídas e os cinco pointers publicados. Smoke autenticado Android anterior passou em HML; a repetição #51023353512 falhou no GET do manifesto Dashboard (net::ERR_ABORTED), embora as APIs de Agenda e Financeiro retornassem 200. Rollback real e smoke web permanecem pendentes.
- [x] Secrets de teste Android Dev e HML existem nos Environments `native-dev-webview` e `native-hml-webview`, incluindo e-mail, senha e JWT. Em `native-production-webview`, existe somente `NATIVE_PRODUCTION_TEST_JWT`; faltam `NATIVE_PRODUCTION_TEST_EMAIL` e `NATIVE_PRODUCTION_TEST_PASSWORD` para o smoke renovar a sessão.
## Evidência complementar de Native Federation Dev — 22/12/2026

- [x] Os workflows Native Dev foram integrados em quatro MFEs: Usuários PR [#72](https://github.com/vyracare/vyracare-app-user-mfe/pull/72), Perfil [#69](https://github.com/vyracare/vyracare-app-profile-mfe/pull/69), Atendimentos [#59](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/59) e Financeiro [#122](https://github.com/vyracare/vyracare-app-finance-mfe/pull/122). Com o Dashboard, todos os cinco remotes possuem build duplo, proveniência, upload imutável e promoção condicional em Dev.
- [x] Os runs passaram: Usuários [#50998457887](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50998457887), Perfil [#50998573134](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50998573134), Atendimentos [#50998807646](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50998807646) e Financeiro [#50998877026](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50998877026). Cada build, upload e promote terminou em sucesso.
- [x] Os pointers Dev dos cinco MFEs correspondem aos commits atuais de `main`; `/native/remoteEntry.json` e `/native/importmap.json` retornaram HTTP 200 para todos.
- [x] O smoke Android autenticado de Dev [#50999496397](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50999496397) passou: o WebView carregou Dashboard, Usuários, Perfil, Atendimentos e Financeiro, validando a entrada Native e a API autenticada de cada rota. O APK diagnóstico usou o artefato versionado do shell Dev `50911496119` e artifact `17485548528`.
- [ ] HML e produção já receberam os mesmos cinco commits de main; trusts e allowlists foram atualizados. Permanecem o smoke Android HML após investigação do GET cancelado, o smoke web autenticado e o smoke Android de produção (aguarda email e senha de teste renováveis em native-production-webview). Não copiar tokens de Dev/HML.
## Atualização de fechamento — evidências finais de 22/12/2026

Esta seção substitui afirmações anteriores de que HML/produção Native ainda estavam pendentes. Os itens abaixo refletem as verificações mais recentes. HTTP 200 valida a entrega do manifesto; não prova, por si só, que a rota renderiza corretamente com uma sessão real.

### Native Federation e promoção ordenada

- [x] A correção de ETag do workflow compartilhado foi integrada por [infra PR #55](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/55), merge e048a1393bd01df0a518bbf9099f8fd8abeba3de; [CI #51016832529](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/51016832529) passou.
- [x] Os cinco consumidores fixaram esse workflow: Dashboard [PR #98](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/98) (da0317f38f39), Usuários [#76](https://github.com/vyracare/vyracare-app-user-mfe/pull/76) (9fced89a87ea), Perfil [#73](https://github.com/vyracare/vyracare-app-profile-mfe/pull/73) (a2b5242d8aae), Atendimentos [#63](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/63) (52c0acc21790) e Financeiro [#126](https://github.com/vyracare/vyracare-app-finance-mfe/pull/126) (eba945250afb); os checks principais de build/test passaram e os PRs foram integrados.
- [x] Após atualizar os trusts OIDC e allowlists, as cinco publicações Dev passaram: [Dashboard #51021601175](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/51021601175), [Usuários #51020996117](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51020996117), [Perfil #51021003526](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/51021003526), [Atendimentos #51021010892](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/51021010892) e [Financeiro #51021018806](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51021018806).
- [x] Em seguida, as cinco publicações HML passaram: [Dashboard #51022334751](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/51022334751), [Usuários #51022342659](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51022342659), [Perfil #51022350129](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/51022350129), [Atendimentos #51022358408](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/51022358408) e [Financeiro #51022366925](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51022366925).
- [x] Por último, as cinco publicações de produção passaram: [Dashboard #51023594541](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/51023594541), [Usuários #51023601815](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51023601815), [Perfil #51023610505](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/51023610505), [Atendimentos #51023618628](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/51023618628) e [Financeiro #51023626258](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51023626258).
- [x] Read-back dos 15 arquivos pointers/{environment}/current.json confirmou exatamente os cinco SHAs acima em Dev, HML e produção; os 15 nativeEntry responderam HTTP 200 em 22/12/2026.
- [x] Os 20 trusts de HML/produção agora aceitam main com subject e reusable workflow SHA corretos, além das branches experimentais existentes. Foi corrigido também o subject HML de upload do MFE Usuários. As 15 allowlists de GitHub environments incluem main e a branch de experimento.
- [ ] A repetição de smoke Android HML [#51023353512](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51023353512) falhou duas vezes no Dashboard: o GET ao manifesto Native foi cancelado (net::ERR_ABORTED); os GETs autenticados de notificações de Agenda e Financeiro retornaram 200, sem exceções JavaScript. Um smoke HML anterior [#51019692441](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51019692441) passou. Investigar a navegação/cancelamento e obter uma execução HML estável antes de fechar esse item.
- [ ] Smoke web autenticado nas rotas dos cinco MFEs ainda não foi executado de forma comprovada nos três ambientes.
- [ ] A política de lifecycle para retenção de artefatos e o rollback real com smoke durante a reversão ainda não foram configurados/exercitados.
- [ ] Smoke Android de produção aguarda NATIVE_PRODUCTION_TEST_EMAIL e NATIVE_PRODUCTION_TEST_PASSWORD no environment native-production-webview. Há apenas um JWT expirado. O passo a passo permanece acima; não compartilhar os valores no chat.
- [ ] O check legado open-pr-develop falhou nos PRs de Usuários, Perfil, Atendimentos e Financeiro porque esses repositórios não possuem branch develop. Isso não falhou os checks principais nem impediu a promoção; decidir depois se a regra deve ser condicionada à existência dessa branch ou removida dos fluxos que usam main.

### Financeiro

- [x] O Native Finance foi publicado nos três ambientes com ponteiros equalizados (runs acima).
- [ ] Continuam pendentes testes com sessão real para recebimentos e pagamentos, falha parcial, resposta perdida, retry idempotente, reconciliação e isolamento por empresa em Dev e HML.
- [ ] Continuam pendentes migração/recuperação de dados em cliente antigo, armazenamento corrompido, rollback de versão e validação de operações financeiras autenticadas no Android. Os testes sintéticos existentes não substituem esses fluxos reais.

### APIs .NET e tenancy

- [x] Os seis projetos e as 18 Lambdas permanecem em .NET 10 / dotnet10, atualmente o runtime gerenciado AWS Lambda suportado mais novo. A promoção de .NET 11 para Lambda gerenciada não é elegível enquanto a AWS não oferecer esse runtime; não há upgrade de runtime executável pendente sem trocar o modelo de hosting.
- [ ] Ainda falta smoke autenticado real das seis APIs, com logs/metrics, autorização, isolamento por empresa, integrações e falhas parciais em Dev, HML e produção. Builds e testes sintéticos não fecham esse item.
- [ ] Ainda falta comprovar em cada ambiente o fluxo convite → aceite → membership ativa → JWT novo → autorização/isolamento e confirmar paridade das empresas e perfis autorizados sem migrar contas de teste.

### GitHub e Apple

- [ ] A API de rulesets da organização retornou 403 porque a organização está no GitHub Free. As regras de aprovação obrigatória nos oito repositórios não podem ser reativadas nesse plano para os repositórios privados; a configuração exige plano que ofereça branch protection para privados e um segundo revisor para PRs criados por lenin123. Não é possível aprovar a própria PR.
- [x] Apple/TestFlight permanece adiado, conforme decisão anterior do usuário.


## Fechamento desta interação — 22/12/2026

Esta seção é a evidência mais recente e substitui as pendências de smoke Android Dev/HML registradas acima. O timeout do resolver Native passou de 5 para 15 segundos para absorver respostas lentas no cold start do WebView. A mudança foi integrada no shell por [PR #206](https://github.com/vyracare/vyracare-app-shell/pull/206) (main `881d4040b63d3a484c2179102bae1776823904d4`) e retroportada por [PR #208](https://github.com/vyracare/vyracare-app-shell/pull/208) (`dd9ceb8913707a593b82ea1462dbaa908da71382)).

### Shell, Android e Live Update

- [x] Os builds versionados da revisão corrigida passaram em Dev [#51029155558](https://github.com/vyracare/vyracare-app-shell/actions/runs/51029155558), HML [#51029155479](https://github.com/vyracare/vyracare-app-shell/actions/runs/51029155479) e produção [#51029155508](https://github.com/vyracare/vyracare-app-shell/actions/runs/51029155508).
- [x] Smoke Android autenticado HML, usando o artefato Native HML dessa revisão, passou em [run #51029462261](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51029462261): build do APK diagnóstico, autenticação e teste dos cinco MFEs no WebView concluíram com sucesso.
- [x] O primeiro smoke Dev [#51029762556](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51029762556) recebeu um SHA-256 incompleto (63 caracteres; faltou o zero final) e foi interrompido antes de construir o APK. Com o digest integral de 64 caracteres, o smoke [#51032412099](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51032412099) passou: artefato verificado, APK construído, sessão autenticada e os cinco MFEs testados no Android WebView.
- [x] A esteira Live Update publicou os canais, nessa ordem final, usando os builds versionados correspondentes: Dev [#51031428705](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51031428705), HML [#51031674726](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51031674726) e produção [#51031915826](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51031915826). Os manifests de canal foram lidos após a publicação e cada bundle retornou HTTP 200:
  - Dev: `manual-51031428705-1`
  - HML: `manual-51031674726-1`
  - Produção: `manual-51031915826-1`
- [x] Depois da promoção ordenada, os três canais apontam para o bundle da mesma revisão do shell.
- [ ] Exceção operacional: a publicação automática de `main`, run do shell [#51028294521](https://github.com/vyracare/vyracare-app-shell/actions/runs/51028294521), acionou um Live Update de produção antes dos builds HML/Dev desta rodada. Produção foi republicada por último e os manifests finais estão alinhados, mas ainda precisamos ajustar/validar o gatilho automático para impedir futuras promoções fora da sequência Dev → HML → produção.
- [ ] Smoke Android autenticado de produção aguarda cadastrar `NATIVE_PRODUCTION_TEST_EMAIL` e `NATIVE_PRODUCTION_TEST_PASSWORD` em `native-production-webview`; o JWT existente expirou. Não enviar credenciais no chat.

### Itens que continuam pendentes

- [ ] Smoke web autenticado nas rotas dos cinco MFEs em Dev, HML e produção.
- [ ] Financeiro: operações reais de recebimento e pagamento, idempotência/retry após resposta perdida, falha parcial, reconciliação, isolamento de empresa e fluxo Android autenticado em Dev/HML.
- [ ] Financeiro: compatibilidade com versão antiga, armazenamento corrompido, recuperação de dados e rollback.
- [ ] Native Federation: definir retenção/lifecycle seguro dos artefatos antigos e executar rollback real com smoke durante e após a reversão.
- [ ] APIs .NET 10: smoke autenticado das seis APIs nos três ambientes, com autorização, isolamento por empresa, integrações, falhas parciais e observabilidade. Os 18 Lambdas continuam em `dotnet10`, runtime gerenciado mais recente oferecido pela AWS; .NET 11 não está disponível como runtime Lambda gerenciado.
- [ ] Tenancy: comprovar convite → aceite → membership ativa → JWT renovado → autorização/isolamento em cada ambiente e confirmar paridade de empresas/perfis sem copiar dados de teste para produção.
- [ ] Governança GitHub: a organização continua no Free e com um único membro. Aprovação obrigatória em repositórios privados depende de plano compatível e de um revisor independente para PRs criadas por `lenin123`; a API de rulesets não permitiu concluir a configuração.
- [x] Apple/TestFlight continua adiado conforme decisão do usuário.


## Atualização de segurança Live Update — 22/12/2026

- [x] Os GitHub Environments `dev`, `hml` e `production` do repositório mobile agora permitem deployments somente a partir da branch `main`. A API confirmou `custom_branch_policies=true`, policy `main` em cada environment e zero aprovadores configurados.
- [x] A publicação foi repetida após a restrição e passou na sequência: Dev [#51035304272](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51035304272), HML [#51035563072](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51035563072), produção [#51035815393](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51035815393). Read-back dos manifests e HEAD dos bundles retornaram HTTP 200:
  - Dev: `manual-51035304272-1`
  - HML: `manual-51035563072-1`
  - Produção: `manual-51035815393-1`
- [ ] A policy limita a branch de origem, mas não força a sequência de aprovações/testes Dev → HML → produção. O shell ainda pode disparar publicação de produção quando publica `main`; implementar e provar a condição de promoção ordenada continua pendente.
- [ ] Aprovação de deployment nos três Environments segue sem configurada. Um workflow disparado pela própria conta revisora não pode ser aprovado por essa mesma conta; não ativar uma regra que bloqueie a publicação sem um segundo revisor independente.
- [ ] Para produção, faltam `NATIVE_PRODUCTION_TEST_EMAIL` e `NATIVE_PRODUCTION_TEST_PASSWORD` em `native-production-webview`; o JWT existente está expirado.
- [ ] .NET 11 continua sendo a versão STS mais recente e .NET 10 é LTS. A AWS oferece `dotnet10` como runtime gerenciado, mas aceita imagens/container customizados. O piloto .NET 11 e sua esteira/observabilidade/rollback continuam pendentes; a escolha entre adotar STS via imagem própria e manter LTS gerenciado deve ser registrada antes de promover a mudança para produção. [Política Microsoft](https://dotnet.microsoft.com/en-us/platform/support/policy) · [runtimes Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html) · [imagens .NET Lambda](https://docs.aws.amazon.com/lambda/latest/dg/csharp-image.html)


## Atualização — revalidação do piloto .NET 11 e setup de smokes Android — 22/12/2026

### Piloto .NET 11

- [x] Reexecutei, na branch `codex/dotnet11-dev-pilot-20261220`, os seis workflows declarados como **no deployment**. Todos concluíram com sucesso: Auth [#51037752065](https://github.com/vyracare/vyracare-api-authentication/actions/runs/51037752065), Client [#51037753460](https://github.com/vyracare/vyracare-api-client/actions/runs/51037753460), Appointments [#51037752988](https://github.com/vyracare/vyracare-api-appointments/actions/runs/51037752988), Finance [#51037752948](https://github.com/vyracare/vyracare-api-finance/actions/runs/51037752948), Proceedings [#51037752155](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/51037752155) e Tenancy [#51037751910](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51037751910). Os fluxos executaram restore com auditoria, testes e geração/validação de pacote sintético, sem atualizar AWS.
- [ ] Uma consulta AWS somente leitura na credencial atualmente ativa do CLI, região `us-east-1`, retornou `ResourceNotFoundException` para `vyracare-dotnet11-pilot-dev`. Portanto, não há evidência de Lambda candidata implantada nessa conta/região; não rodar apply/deploy antes de configurar state remoto, OIDC, bucket versionado, parâmetros SecureString/KMS e a validação do endpoint do piloto.
- [ ] Permanecem necessários um piloto real isolado em Dev, smoke autenticado da API, observabilidade, exercício de rollback e só então decisão de promoção. Não promover para HML/produção apenas com os seis workflows sintéticos.

### Configuração de secrets para repetir o smoke Android

O smoke Android autenticado de Dev [#51032412099](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51032412099) e o de HML [#51029462261](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51029462261) já passaram nesta revisão. Para cadastrar/renovar os JWTs de teste necessários a novas execuções, usar secrets **do environment**, nunca valores no repositório ou no chat:

1. Abrir [Environments do repositório mobile](https://github.com/vyracare/vyracare-app-mobile/settings/environments).
2. Abrir `native-dev-webview`; em **Environment secrets**, escolher **Add environment secret** (ou atualizar a chave existente) e salvar `NATIVE_DEV_TEST_JWT` com um JWT de teste válido de Dev.
3. Abrir `native-hml-webview` e salvar `NATIVE_HML_TEST_JWT` com um JWT de teste válido de HML.
4. Não usar um token Dev em HML, nem copiar token para conversa/issue/log. Depois de salvar, disparar os smokes Android correspondentes e registrar os run IDs.
5. Para o smoke de produção ainda diferente desse fluxo, o environment `native-production-webview` precisa de `NATIVE_PRODUCTION_TEST_EMAIL` e `NATIVE_PRODUCTION_TEST_PASSWORD`; usar conta de teste dedicada, jamais enviar esses valores no chat.


## Correções e evidências de fechamento — 22/12/2026

### Pré-requisitos observados no AWS CLI

- [x] A credencial AWS configurada no CLI pode consultar STS e a conta possui um provider OIDC para GitHub Actions.
- [ ] Na mesma conta/região `us-east-1`, a Lambda `vyracare-dotnet11-pilot-dev` não existe; também não existem os dois papéis IAM de execução/deploy com os nomes previstos no módulo isolado.
- [ ] O bucket calculado para o artefato do piloto não teve acesso confirmado por `HeadBucket`. A leitura da lista sob `/vyracare/dotnet11-pilot-dev/` retornou AccessDenied. Não inferir que os parâmetros não existem: a credencial atual não pôde listá-los.
- [ ] Não aplicar Terraform até confirmar bucket/versão imutável, backend remoto e lock, parâmetros SecureString/KMS, trust OIDC com subject/environment/branch exatos e permissões mínimas de deploy. A existência do provider OIDC sozinha não libera o piloto.

### Secrets do smoke Android

O workflow `android-native-hml.yml` usa `preflight-native-smoke-jwt.mjs`. Em cada environment, é suficiente fornecer um JWT compacto válido e ainda não expirado **ou** configurar e-mail e senha juntos para o workflow obter um token novo via login. Um par incompleto (somente e-mail ou somente senha) falha. Em qualquer opção, o token precisa conter membership ativa de empresa e passar `GET employees/manage?limit=1` na API auth desse ambiente.

- Dev: `NATIVE_DEV_TEST_JWT`, ou o par `NATIVE_DEV_TEST_EMAIL` + `NATIVE_DEV_TEST_PASSWORD`.
- HML: `NATIVE_HML_TEST_JWT`, ou o par `NATIVE_HML_TEST_EMAIL` + `NATIVE_HML_TEST_PASSWORD`.
- Produção: `NATIVE_PRODUCTION_TEST_JWT`, ou o par `NATIVE_PRODUCTION_TEST_EMAIL` + `NATIVE_PRODUCTION_TEST_PASSWORD`.

Criar como **Environment secrets** em `native-dev-webview`, `native-hml-webview` e `native-production-webview`, respectivamente. Nunca registrar valores em issues, logs, documentação ou conversa. JWT isolado é o caminho mais simples para repetir os smokes já verdes de Dev e HML; para produção, o JWT configurado foi identificado como expirado, então deve ser renovado antes do smoke.

### Gatilho de Live Update do shell

- [x] Confirmação do gatilho atual: `.github/workflows/publish.yml` do shell roda em push para `main` com `publish-mobile-update: true`. O workflow reutilizável de CD mapeia `main` a `MOBILE_CHANNEL=production`. Isso explica o deploy OTA em produção antes dos republish Dev/HML da rodada anterior.
- [ ] A allowlist de branch `main` no environment impede origem fora de `main`, mas não comprova a sequência de canais. Corrigir o caminho para ligar promoções de mobile ao gate Dev → HML → produção e validar o gate com runs, sem perder a atualização WebView pretendida.


## Fechamento incremental — rollout CORS e APIs .NET — 22/12/2026

### CORS e validação das 18 APIs

- [x] A correção de origens CORS já integrada em infraestrutura foi aplicada em sequência Dev → HML → produção às seis APIs por ambiente. Dev: Appointments [#51041730749](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51041730749), Authentication [#51041730655](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51041730655), Client [#51041731027](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51041731027), Finance [#51041730724](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51041730724), Proceedings [#51041730794](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51041730794), Tenancy [#51041730734](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51041730734); os seis runs passaram.
- [x] Em HML, os seis runs passaram: Appointments [#51043041945](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51043041945), Authentication [#51043041809](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51043041809), Client [#51043042068](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51043042068), Finance [#51043042013](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51043042013), Proceedings [#51043042995](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51043042995), Tenancy [#51043042619](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51043042619).
- [x] Em produção, Finance [#51044308008](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51044308008) passou como piloto; depois passaram Appointments [#51044898442](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51044898442), Authentication [#51044898170](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51044898170), Client [#51044898095](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51044898095), Proceedings [#51044898226](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51044898226) e Tenancy [#51044897973](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51044897973).
- [x] Read-back no API Gateway confirmou allowlists explícitas em todas as 18 APIs. Dev permite o CloudFront `https://dnhcnj7sdnfel.cloudfront.net`, `https://localhost` e `http://localhost:4200`; HML permite `https://d2ukbrzje889m2.cloudfront.net` e `https://localhost`; produção permite `https://d13ugmrrfi5a31.cloudfront.net` e `https://localhost`. Nenhuma API do VyraCare permanece com origem `*`.
- [x] Os seis endpoints públicos de verificação responderam HTTP 200 em cada ambiente depois dos deploys (18 respostas): Auth/Client/Tenancy Swagger; Appointments/Finance/Proceedings `/health`. Em produção, o preflight CORS de cada API também respondeu permitindo exatamente a origem CloudFront de produção.
- [x] O read-back das 18 Lambdas confirma runtime `dotnet10`. A publicação atualizou a configuração mantendo o runtime gerenciado .NET 10.
- [ ] Esse smoke prova disponibilidade e CORS; ainda não prova chamadas autenticadas, CRUD financeiro, autorização, isolamento por tenant, integrações MongoDB nem operação Android real. Esses testes permanecem no checklist acima.

### Esteira manual de produção

- [x] A PR de workflow [#47](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/47) foi integrada (commit `22ebc86b0e22ae4c2655a9c0d70dec0407000a0d`). O dispatch do workflow Dev/HML com o alvo prod foi rejeitado pelo GitHub com HTTP 422 e não iniciou deploy; não foi usado para alterar produção.
- [x] A PR [#48](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/48), commit `b26a3c3fe9e409f0871cee1288b8f19db812e117`, adicionou workflow dedicado para uma API de cada vez, sempre da branch `main`, exigindo a confirmação `DEPLOY-PROD`. Os seis deploys de produção acima foram executados nesse workflow.

## Checklist de fechamento após rollout CORS

- [x] CORS aplicado e confirmado nas 18 APIs em Dev → HML → produção.
- [x] Disponibilidade dos 18 endpoints públicos confirmada com HTTP 200.
- [x] Runtime `dotnet10` confirmado nas 18 Lambdas.
- [ ] Smokes autenticados web nas cinco áreas nos três ambientes.
- [ ] Smokes reais do Financeiro: recebimento/pagamento, falha parcial, confirmação perdida, retry idempotente, reconciliação, isolamento e recuperação no browser/Android; compatibilidade de clientes antigos e rollback.
- [ ] Smoke Android autenticado de produção; falta uma credencial de teste renovável no GitHub Environment `native-production-webview` (o JWT encontrado anteriormente expirou). Dev/HML já têm smoke Android autenticado aprovado.
- [ ] Native: política de retenção/lifecycle dos artefatos e exercício de rollback com smoke durante/depois.
- [ ] Native: promoção automática sequencial comprovada; o Live Update manual passou, mas o gatilho de main ainda pode promover produção fora da ordem.
- [ ] Piloto .NET 11 isolado em Lambda Dev, observabilidade e rollback; bloqueado até configurar state/backend, bucket de artefato, parâmetros SecureString/KMS e roles/trust IAM. As 18 APIs permanecem em .NET 10 gerenciado.
- [ ] Tenancy: convite → aceite → membership → JWT renovado → autorização/isolamento em cada ambiente.
- [ ] Governança GitHub: habilitar plano compatível para proteção de branch privada e cadastrar um revisor independente; restaurar uma aprovação obrigatória nos oito repositórios.
- [x] Apple/TestFlight permanece adiado, conforme decisão do usuário.


## Evidência de rollback do shell Native (2026-12-22)

- [x] O workflow de verificação somente leitura passou em Dev ([run #51047991999](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/51047991999)), confirmando o índice ativo e as rotas públicas.
- [x] O exercício de rollback em Dev ([run #51048301584](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/51048301584)) trocou temporariamente o índice pelo backup **04b71e3bcf0750e0847daaac496aa732a16d836a0881bd78aaa3e05e070fcffe**; as rotas **/**, **/login** e **/dashboard** responderam com o mesmo índice. O índice original foi preservado como backup.
- [x] A tentativa inicial de restaurar o índice original foi bloqueada antes da gravação porque o validador não reconhecia links modulepreload com especificadores de módulo e a entrada Angular com hash no nome. PR [#56](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/56), commit **94588990143e01f91e4d3c6bad0cf3de6ca6514f**, corrigiu o parser e adicionou teste de regressão.
- [x] PR [#57](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/57) fixou o dispatcher no SHA imutável corrigido.
- [x] O dispatcher atualizado então revelou a condição OIDC antiga: a role confiava apenas no SHA anterior **27dea56945a10bb322e870193bb2d2af755c86b0**. PR [#58](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/58), commit **e81c7a589eea9454f31e4412e81ad52d9fb67eaa**, atualizou as três trust policies na IaC e o trust ativo das roles Dev, HML e produção para o novo SHA, sem ampliar o escopo de ambiente ou permissões de recurso.
- [x] A restauração final passou em [run #51051369742](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/51051369742). Read-back do objeto S3 e da CDN confirmou o SHA original **f1f31f1718e75941490e37685dc8ec6c54d7bb150fd75a3817cf964c3a3a8686** em **/**, **/login** e **/dashboard**.
- [ ] Este exercício validou rollback do índice do shell em Dev. Ainda faltam exercícios equivalentes em HML e produção, e rollback coordenado dos cinco microfrontends com fluxo autenticado.
- [ ] O CI das PRs #56, #57 e #58 passou; os três PRs foram integrados.

## Passo a passo dos secrets para smoke Android

- [x] Verificação dos nomes no GitHub confirmou que os environments **native-dev-webview** e **native-hml-webview** já possuem os secrets de e-mail, senha e JWT. Os valores não foram lidos.
- [x] O preflight Android usa e-mail e senha para chamar o login do próprio ambiente e criar um JWT novo a cada execução. O secret de JWT é uma alternativa de fallback; não é preciso adicionar outro token estático se as credenciais de login estiverem válidas.

Se for necessário atualizar a conta de teste:

1. Abra [Settings → Environments do app mobile](https://github.com/vyracare/vyracare-app-mobile/settings/environments).
2. Abra **native-dev-webview**. Em **Environment secrets**, edite **NATIVE_DEV_TEST_EMAIL** e **NATIVE_DEV_TEST_PASSWORD** com a conta de teste de Dev. O secret de JWT pode permanecer como fallback.
3. Abra **native-hml-webview** e atualize **NATIVE_HML_TEST_EMAIL** e **NATIVE_HML_TEST_PASSWORD** com a conta de teste de HML.
4. Salve os secrets sem compartilhá-los em issue, PR ou conversa. Depois informe apenas que a conta de teste foi atualizada ou que os secrets já estavam configurados.



## Smoke Android autenticado Dev e HML (2026-12-22)

- [x] Dev: [workflow #51052306428](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51052306428) validou o artefato de shell, compilou o APK diagnóstico, autenticou a conta de teste e passou pelo smoke dos cinco microfrontends no WebView.
- [x] HML: [workflow #51052991381](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51052991381) validou o artefato de shell, compilou o APK diagnóstico, autenticou a conta de teste e passou pelo smoke dos cinco microfrontends no WebView.
- [x] Os preflights usaram os secrets existentes de e-mail e senha dos environments Dev/HML para obter JWTs novos em cada execução. Nenhum valor de secret foi lido ou alterado.
- [ ] Produção: o environment **native-production-webview** ainda só possui o nome do secret JWT, que está expirado. Faltam **NATIVE_PRODUCTION_TEST_EMAIL** e **NATIVE_PRODUCTION_TEST_PASSWORD** de uma conta de teste ativa, com membership na empresa, para o preflight gerar uma sessão nova.
- [ ] Após configurar esses dois secrets no GitHub, executar o workflow **Native Federation Android WebView diagnostic** com **target-environment=production** e confirmar o smoke no emulador Android.
- [x] Apple/TestFlight segue adiado conforme decisão do usuário.

## Reauditoria de fechamento — 22/12/2026

### Financeiro: promoção e CORS

- [x] A execução HML da API Financeira [#50920569921](https://github.com/vyracare/vyracare-api-finance/actions/runs/50920569921) concluiu build, testes e publicação HML com sucesso.
- [ ] O PR automático [#76](https://github.com/vyracare/vyracare-api-finance/pull/76) continua aberto para `main`; portanto, esta versão não foi promovida à produção. Os checks do PR passaram, mas a revisão independente e a promoção ainda faltam.
- [ ] O read-back do API Gateway mostrou que as origens CloudFront previstas estão configuradas, mas o header `x-finance-entry-client-version` ainda não consta na allowlist de CORS. Os preflights observados responderam HTTP 204 sem headers `Access-Control-Allow-*`; quando o preflight inclui esse header, o cliente V2 não consegue prosseguir no browser.
- [ ] Causa em investigação: o contrato de deploy envia `cors-extra-allow-headers`, mas a configuração live não reflete o header solicitado. Não marcar escrita V2 como disponível até corrigir no código, publicar primeiro em Dev e validar um preflight real. Depois repetir em HML e produção.
- [ ] Sem token de sessão, Dev e HML retornam 401 em `/entries` e `/entries/creation-policy`, conforme esperado para rotas protegidas. Em produção, `/entries` retorna 401, porém `/entries/creation-policy` retorna 404; o endpoint ainda não foi publicado nesse ambiente.
- [x] O MFE [run #50962006157](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50962006157) passou os testes de armazenamento, Chromium/Web Locks/IndexedDB e integração sintética com API/Mongo descartáveis.
- [ ] O teste sintético não cobre escrita financeira autenticada em AWS, recebimentos/pagamentos reais, reconciliação, falha parcial, resposta perdida ou Android.

### Native Federation e Android

- [x] A auditoria read-only Native [#51056051258](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/51056051258) passou em 15/15 combinações de microfrontend e ambiente (cinco MFEs × Dev/HML/produção), validando pointers e entradas Native atuais, cache e CORS. Isso comprova disponibilidade dos artefatos; não substitui smoke web autenticado.
- [x] Os smokes Android autenticados Dev [#51052306428](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51052306428) e HML [#51052991381](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51052991381) validaram o shell, compilaram APK diagnóstico, autenticaram e carregaram cinco MFEs.
- [x] O rollback do índice shell em Dev [#51051369742](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/51051369742) foi exercitado e o índice original foi restaurado com verificação de hash.
- [ ] Ainda faltam smoke autenticado web nos cinco MFEs, rollback equivalente do shell em HML/produção, rollback coordenado dos cinco pointers com smoke, política de retenção dos artefatos e prova da promoção sequencial de OTA.
- [ ] Android produção segue aguardando `NATIVE_PRODUCTION_TEST_EMAIL` e `NATIVE_PRODUCTION_TEST_PASSWORD` como Environment secrets em `native-production-webview`. O token antigo expirou. Não enviar secrets pelo chat.

### .NET

- [x] Read-back somente leitura: as 18 Lambdas continuam em `dotnet10`; o piloto `vyracare-dotnet11-pilot-dev` não existe, não há roles próprias do piloto, os parâmetros SSM do prefixo estão ausentes e não foi identificado bucket de artefato do piloto.
- [ ] O state bucket geral existe com versionamento, bloqueio público e SSE-S3, mas falta definir state key e mecanismo de locking específicos do piloto. Também faltam parâmetros SecureString/KMS, roles/trust OIDC, bucket versionado de artefato e workflow de release isolado.
- [ ] O CD genérico ainda bloqueia .NET 11 antes do deploy; o workflow específico valida o pacote sem publicar Lambda. Nenhum teste de endpoint, observabilidade ou rollback real foi executado.
- [x] Na data desta auditoria, .NET 11.0.1 é a versão STS ativa mais recente e .NET 10.0.16 é LTS ativo, segundo a [política oficial da Microsoft](https://dotnet.microsoft.com/en-us/platform/support/policy). AWS Lambda mantém `dotnet10` como runtime gerenciado atual e indica .NET 12 para dezembro de 2027; executar .NET 11 no Lambda exigiria runtime customizado/container, não `dotnet10` gerenciado, conforme a [lista de runtimes Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html).
- [ ] Manter as APIs em .NET 10 até implementar e validar o piloto isolado .NET 11 em Dev, com teste autenticado, observabilidade e rollback. Só então decidir e promover Dev → HML → produção.

### Governança e outros bloqueios

- [ ] Convite → aceite → membership → JWT renovado → autorização/isolamento ainda não foi comprovado nos três ambientes.
- [ ] A aprovação obrigatória independente segue pendente. O GitHub App conectado não tem permissão para ler branch protection; a organização continua com plano Free e uma pessoa, então não há revisor independente disponível para aprovar PRs criadas por `lenin123`.
- [x] Apple/TestFlight continua adiado por decisão do usuário.
### Evidência Native adicional — 22/12/2026

- [x] A rota pública `/dashboard` do shell e o bundle JavaScript responderam HTTP 200 nos hosts Dev, HML e produção; o bundle contém marcadores Native Federation. Isso demonstra bootstrap público do shell, não uma sessão autenticada.
- [x] Os manifests OTA e ZIPs foram lidos nos três ambientes com HEAD HTTP 200 após a publicação: Dev [#51035304272](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51035304272), HML [#51035563072](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51035563072) e produção [#51035815393](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51035815393).
- [x] O código de release cria artefatos com source/package SHA e caminho imutável; troca de pointer e root do shell usa ETag precondicional; o rollback valida o backup e assets antes da troca.
- [ ] As configurações S3 Lifecycle efetivas não foram confirmadas. Não configurar expiração automática até definir e registrar a janela mínima de retenção que preserve releases e backups necessários para rollback.
- [ ] A PR experimental [infra Angular #46](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/46) ainda está aberta na branch experimental de OIDC. Não é pré-requisito para os releases Native atuais e não deve ser contada como promoção pendente.
## Atualização final desta reauditoria — 22/12/2026

### Financeiro e execução Dev

- [x] PR de infraestrutura [#50](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/50) integrado em `main` (merge commit `29956dbd14aa9f22dd66362f9882ee705ec5a6a9`). Corrige os callers manuais Finance de Dev/HML e Prod para enviar `x-finance-entry-client-version`; Terraform e regressões passaram antes da integração.
- [x] API [PR #77](https://github.com/vyracare/vyracare-api-finance/pull/77) corrige os callers automáticos de Dev/HML/Prod e passou o check de regressão. Continua aberto porque o merge de `publish.yml` em `main` dispara publicação em produção; só integrar na fase Prod.
- [ ] O primeiro disparo manual da API Finance em Dev após #50 foi recusado pelo GitHub com HTTP 422: “Workflow does not have 'workflow_dispatch' trigger”. Não houve apply nem mudança AWS. Confirmar por que o Actions API não reconhece o gatilho, corrigir e só então validar preflight real em Dev. Nenhuma promoção para HML/Prod foi iniciada.

### Native OTA e cobrança do GitHub Actions

- [x] PR mobile [#41](https://github.com/vyracare/vyracare-app-mobile/pull/41) foi criado para falhar fechado em novas publicações OTA de produção via disparo manual e `repository_dispatch`, mantendo Dev/HML. Não altera bundles/pointers já publicados.
- [x] Testes locais do PR #41 passaram em 3/3 casos. Os checks GitHub não iniciaram; a anotação informa que houve falha recente de pagamento da conta ou o limite de gastos precisa ser aumentado. Sem CI remoto, o PR permanece aberto e não foi integrado.
- [ ] Conferir **Billing → Payment information** e **Budgets and alerts** da organização/conta GitHub, corrigir eventual pagamento pendente e liberar orçamento de Actions. O limite de Actions criado anteriormente não eliminou este erro. Depois, rerodar os checks do PR #41.
- [ ] A etapa 2 de promoção OTA continua pendente: o payload atual embute canal e URL do manifesto. Para preservar ordem, o futuro fluxo precisa verificar o smoke HML do mesmo source SHA e montar configuração de produção segura antes de permitir a publicação Prod.

### .NET 11

- [x] PR de testes isolados [#49](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/49) foi integrado sem escrita AWS (merge commit `ac2690984dfafd225a1cca8ae56883bb9e01f288`). Acrescenta dois testes mocked: ARN SSM fora do prefixo de piloto e bucket de artefato fora da região Dev são rejeitados.
- [ ] Integração e runtime reais continuam pendentes dos pré-requisitos já listados. As 18 Lambdas permanecem `dotnet10`.



## Revalidação do dispatch Financeiro — 22/12/2026

- [x] Reconsulta do workflow `deploy-api-dev-hml.yml`: GitHub o lista como ativo no branch padrão `main` (workflow ID `462778257`), e o YAML publicado contém `workflow_dispatch`.
- [ ] Novo dispatch somente para Financeiro Dev (`api=finance`, `target_environment=dev`, `source_ref=develop`), usando o ID numérico e a API REST, foi recusado duas vezes com HTTP 422: `Workflow does not have 'workflow_dispatch' trigger`. O run de push [#51059240738](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51059240738) terminou sem jobs. Nenhum apply ou deploy AWS ocorreu.
- [ ] Investigar a divergência entre o YAML/API de workflow e o endpoint de dispatch antes de tentar publicar a correção CORS da API Finance em Dev. Não repetir o dispatch em HML/produção enquanto Dev não passar.


## Fechamento incremental — Financeiro Dev/HML/produção e novo diagnóstico Actions — 22/12/2026

### Correção CORS Financeiro e promoção

- [x] O dispatcher Dev/HML antigo continuava listado como ativo, mas seus dispatches davam HTTP 422. O workflow foi recriado em caminho novo e integrado pela PR [infra .NET #51](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/51), commit `ff3cb738358379894c881f0cf42fe0c4d0058ed8`. Os checks de CORS, Terraform e piloto .NET 11 passaram.
- [x] Dispatch diagnóstico com pairing inválido [#51063206377](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51063206377) iniciou o novo workflow e parou na validação, sem deploy.
- [x] Financeiro Dev publicado via [run #51063328914](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51063328914) com API Gateway `mspd7uj8ne` e source `develop`.
- [x] Financeiro HML publicado via [run #51064259607](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51064259607) com API Gateway `u93rhr9p30` e source `release/v2026.12.21.30`.
- [x] PR API Finance [#76](https://github.com/vyracare/vyracare-api-finance/pull/76) foi promovida para `main`, commit `bdd3aed7694fa30db78abb4959bf7fe2f204581b`; publicação automática em produção passou no [run #51065128315](https://github.com/vyracare/vyracare-api-finance/actions/runs/51065128315).
- [x] A PR API Finance [#77](https://github.com/vyracare/vyracare-api-finance/pull/77) foi integrada com teste de regressão dos três callers CORS, commit `1e7e9b8ab9ef201bad95848a637f318206f96288`; publicação repetida de produção passou em [#51066092905](https://github.com/vyracare/vyracare-api-finance/actions/runs/51066092905).
- [x] Preflight real de Dev, origem `https://dnhcnj7sdnfel.cloudfront.net`, retornou HTTP 204 e permitiu `x-finance-entry-client-version`, `idempotency-key` e `content-type`. `/health` retornou 200; `/api/finance/entries` sem sessão retornou 401.
- [x] Preflight real de HML, origem `https://d2ukbrzje889m2.cloudfront.net`, retornou HTTP 204 com os mesmos headers. `/health` retornou 200; `/api/finance/entries` sem sessão retornou 401.
- [x] Preflight real final de produção, origem `https://d13ugmrrfi5a31.cloudfront.net`, retornou HTTP 204 com os headers V2/idempotência. `/health` retornou 200; `/api/finance/entries` e `/api/finance/entries/creation-policy` sem sessão retornaram 401.
- [ ] Os testes anteriores confirmam CORS, disponibilidade e proteção de autenticação, mas não substituem escrita financeira autenticada, retry idempotente, recuperação, autorização e isolamento por empresa. Os gates de adoção de cliente V2 continuam desligados por padrão até essa validação.

### Bloqueio atual do runner GitHub Actions

- [x] Um novo smoke Android Dev foi solicitado com o artefato versionado atual do shell, mas o job falhou antes de iniciar steps. A anotação do check em [run #51067035852](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51067035852) informa falha recente de pagamento da conta ou limite de gastos. Nenhum emulator smoke foi iniciado.
- [ ] Corrigir o bloqueio em Billing & plans / Payment information e Budgets and alerts da conta/organização GitHub; depois repetir os checks do PR mobile #41 e os smokes Android/web. Aumentar só o budget da organização não comprovou resolução do bloqueio de pagamento da conta.


## Atualização Native OTA e billing — 22/12/2026

- [x] A PR mobile [#41](https://github.com/vyracare/vyracare-app-mobile/pull/41) foi integrada em `main`, commit `37aab467c328a4fae57bae90fd00baff2fd0617f`. A seleção manual de canal agora exclui produção e o validador rejeita produção antes de baixar o artefato. Esta trava evita o fluxo inseguro enquanto a promoção HML → produção não está implementada.
- [ ] Os checks remotos Android/iOS/contract não começaram por bloqueio de cobrança; a execução após merge [#51067780391](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51067780391) tem jobs sem steps. O diagnóstico Android [#51067035852](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51067035852) também não iniciou o APK/emulador.
- [ ] A anotação de ambos os runs informa falha recente de pagamento ou limite de gastos. Resolver **Settings → Billing & licensing → Payment information** da conta pessoal `lenin123` e revisar orçamento de Actions na conta e organização. Depois reexecutar Mobile CI e Android diagnostic; não confundir o deploy API (que passou) com a disponibilidade geral dos runners mobile.
- [ ] O smoke autenticado Android de produção continua pendente de `NATIVE_PRODUCTION_TEST_EMAIL` e `NATIVE_PRODUCTION_TEST_PASSWORD` no environment `native-production-webview`.
- [ ] O gate atual protege contra publicação OTA insegura em produção, mas não comprova promoção sequencial automatizada. Continuam pendentes payload sem canal embutido, smoke HML vinculado ao mesmo SHA, rollback HML/produção, retenção S3 verificada e smoke autenticado após rollback.


## Revalidação de secrets e branch protection — 22/12/2026

- [x] A listagem de nomes do GitHub confirma `NATIVE_DEV_TEST_EMAIL`, `NATIVE_DEV_TEST_PASSWORD` e `NATIVE_DEV_TEST_JWT` no environment `native-dev-webview`; os valores não foram lidos.
- [x] A listagem de nomes confirma `NATIVE_HML_TEST_EMAIL`, `NATIVE_HML_TEST_PASSWORD` e `NATIVE_HML_TEST_JWT` em `native-hml-webview`; os valores não foram lidos.
- [x] A listagem de nomes também confirma `NATIVE_PRODUCTION_TEST_EMAIL`, `NATIVE_PRODUCTION_TEST_PASSWORD` e `NATIVE_PRODUCTION_TEST_JWT` em `native-production-webview`. Corrige a anotação anterior que indicava ausência dos secrets de e-mail/senha de produção. Isso comprova existência dos nomes, não validade das credenciais.
- [x] O workflow usa e-mail/senha para obter sessão JWT nova e validar membership. O JWT persistido é fallback quando o par e-mail/senha não está configurado.
- [x] Read-back confirmou uma aprovação obrigatória e dismiss de reviews obsoletas em sete repositórios públicos: `vyracare-app-shell`, `vyracare-app-dashboard-mfe`, `vyracare-app-user-mfe`, `vyracare-app-profile-mfe`, `vyracare-app-proceedings-mfe`, `vyracare-infra-pipes-angular` e `vyracare-infra-pipes-dot-net`. `enforce_admins=false` mantém bypass administrativo, que não conta como review aprovado.
- [ ] O repo privado `vyracare-app-finance-mfe` não permite branch protection no plano atual: GitHub API devolveu 403 exigindo upgrade do plano ou tornar o repo público. Manter privado; revisar plano ou aceitar a exceção documentada.
- [ ] A organização tem apenas `lenin123` como membro; não há revisor independente disponível e GitHub não permite autoaprovação do próprio PR. Adicionar outro revisor confiável para enforcement de review.
- [ ] Corrigir billing GitHub Actions antes do próximo smoke. Os jobs Android mais recentes foram impedidos de iniciar; as credenciais do environment ainda não foram exercitadas.
- [ ] Depois de desbloquear Actions, executar smoke Android autenticado Dev → HML → produção. Apple/TestFlight continua adiado por decisão do usuário.
- [x] Evidência e instruções detalhadas foram registradas na PR [spec-driven #306](https://github.com/vyracare/vyracare-spec-driven/pull/306).


## Reteste do bloqueio de Actions após ajuste de orçamento — 22/12/2026

- [x] Após o orçamento de Actions ser ajustado na conta, foi feita uma nova tentativa de reexecução não-publicadora da Mobile CI, run [#51067780391, tentativa 2](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51067780391/attempts/2). O GitHub aceitou a solicitação, mas os três jobs terminaram em poucos segundos sem iniciar steps.
- [x] As anotações dos jobs Android, iOS e contract repetem: “recent account payments have failed or your spending limit needs to be increased”. Não houve runner, build, smoke ou consumo normal de minutos; o diagnóstico não chegou aos secrets.
- [ ] O orçamento da conta/organização não removeu o bloqueio. Ainda é necessário revisar `https://github.com/settings/billing/payment_information` e a informação de cobrança da organização, corrigir qualquer pagamento/autorização recusada ou resolver pendência e reexecutar depois. Não compartilhar dados de pagamento.
- [ ] Só quando Mobile CI iniciar steps deve ser repetido o diagnóstico Android, na sequência Dev → HML → produção.


## Atualização de fechamento — proteção Native Federation e smoke Android — 22/12/2026

- [x] Os publicadores Native de produção dos cinco MFEs agora falham fechados enquanto não houver um fluxo de promoção HML validado: Dashboard [PR #100](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/100), User [#77](https://github.com/vyracare/vyracare-app-user-mfe/pull/77), Profile [#74](https://github.com/vyracare/vyracare-app-profile-mfe/pull/74), Proceedings [#64](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/64) e Finance [#127](https://github.com/vyracare/vyracare-app-finance-mfe/pull/127). Os cinco checks `native-production-block` passaram antes do merge; os commits de merge são, respectivamente, `cea617bf98397ddb4ac3c233e0d977f5e682fad4`, `1ddbaece93f8e742e66bf022ff8c9d2125f51ca5`, `06229924073cd0201c0262c959dc1a1304348179`, `a1d790d39429afc029b34f5f1406f1ec945e729f` e `157977e9373518cb2de8498bfc3dc1ed7dd41381`.
- [x] O PR de Dashboard [#96](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/96) foi integrado a `develop` no commit `38dbe95ed40c5f354859fef6178d2545884b1c7f); build, testes Angular, build Native, teste do bloqueio e criação do PR de release passaram. Isso valida a mudança de código, não implanta nem promove um artefato.
- [x] Não houve publicação AWS nesta rodada, alteração de ponteiro de ambiente ou envio de APK à Play Store.
- [ ] Executar o diagnóstico Android autenticado Native Federation em Dev e depois HML pelo workflow manual [android-native-hml.yml](https://github.com/vyracare/vyracare-app-mobile/blob/main/.github/workflows/android-native-hml.yml). Antes, adicionar segredos temporários nos environments do repositório `vyracare-app-mobile`: `native-dev-webview` → `NATIVE_DEV_TEST_JWT`; `native-hml-webview` → `NATIVE_HML_TEST_JWT`. O job deve referenciar o environment correspondente. Cada valor deve ser um JWT de sessão do ambiente correto, ainda válido quando o job iniciar, sem o prefixo `Bearer `; não registrar valores em artefatos, documentação ou chat.
- [ ] Acionar o workflow em `main`, selecionando `dev` primeiro e depois `hml`, com run ID, artifact ID, nome e SHA-256 do artefato Native versionado do mesmo ambiente. Os valores padrão atuais apontam para produção e não devem ser usados para esses dois testes. O alvo de produção permanece fora desta validação autenticada.
- [ ] Depois dos smokes, registrar resultados por MFE/API, status HTTP e evidência do emulador; investigar qualquer 401/403 sem ampliar permissões até confirmar tenant e perfil do usuário de teste.


## Resultado do smoke Android Native autenticado — 22/12/2026

- [x] Dev: [workflow #51076204892](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51076204892) concluiu com sucesso. O artefato Native Dev foi conferido no run de origem [#51029155558](https://github.com/vyracare/vyracare-app-shell/actions/runs/51029155558), ID `17533867944`, nome `native-dev-versioned-web-dd9ceb8913707a593b82ea1462dbaa908da71382`, SHA-256 `cfb0da67d35a90af30fce6e904512dbeb6195309e63905f1798b82fb066819c0`.
- [x] A conta de teste Dev autenticou no endpoint do próprio ambiente; o workflow omitiu o JWT do log. No Android WebView, Dashboard, Pacientes, Funcionários, Procedimentos e Financeiro passaram ao carregar o manifesto Native/CDN e a API autenticada.
- [x] HML: [workflow #51077337799](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51077337799) concluiu com sucesso. O artefato Native HML foi conferido no run de origem [#51029155479](https://github.com/vyracare/vyracare-app-shell/actions/runs/51029155479), ID `17534167055`, nome `native-hml-versioned-web-dd9ceb8913707a593b82ea1462dbaa908da71382`, SHA-256 `871ad7037377218854509657756b786db775ed58386b37898cd9b4242bd27ff4`.
- [x] A conta de teste HML autenticou no endpoint do próprio ambiente; o JWT foi omitido do log. As mesmas cinco áreas passaram no Android WebView carregando os serviços HML.
- [x] Os environments `native-dev-webview` e `native-hml-webview` já continham secrets de credenciais de teste. O preflight do workflow gera uma sessão JWT temporária no início de cada execução e mascara o valor. Não foi necessário copiar nem enviar tokens.
- [ ] Produção ficou fora do smoke e não foi executada. Esses runs não publicam na Play Store nem alteram ponteiros de OTA ou infraestrutura.
- [ ] Falta integrar estes resultados aos gates da promoção Native e validar produção apenas quando o fluxo de promoção imutável, revisão e rollback estiver comprovado.
- [x] Atualizar a action de upload de artifact que ainda emitia aviso de compatibilidade Node.js 20; a evidência desta correção e do reteste está na seção final desta atualização.


## Fechamento da rodada de Native — 22/12/2026

- [x] O shell [PR #207](https://github.com/vyracare/vyracare-app-shell/pull/207) foi integrado em `develop`, commit `a199830a02a036e962503b5ec36e9541e9013d8c`. O PR duplicado #209 foi encerrado. O pipeline [#51079077446](https://github.com/vyracare/vyracare-app-shell/actions/runs/51079077446) publicou o shell Native em Dev, atualizou CloudFront e concluiu com sucesso. A URL raiz `https://dnhcnj7sdnfel.cloudfront.net/` respondeu HTTP 200 `text/html` e serviu um script de módulo.
- [x] O pipeline tentou abrir PR para a release versionada, mas verificou que `release/v2026.12.22.34` já continha o mesmo conteúdo. Nenhuma promoção HML ou produção ocorreu nessa execução. A esteira usou AWS access keys; o caminho de OIDC foi ignorado, portanto falta migrar essa publicação para OIDC.
- [x] Smokes Android WebView autenticados Dev [#51076204892](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51076204892) e HML [#51077337799](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51077337799) passaram nos cinco MFEs, com login e chamadas autenticadas às APIs do respectivo ambiente.
- [ ] O smoke Android autenticado de produção [#51080044497](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51080044497) validou o artefato e construiu o APK, mas parou no preflight: o login da conta de teste foi recusado com HTTP 401. Nenhuma rota foi testada. Os nomes dos três secrets do environment foram verificados sem leitura dos valores. Corrigir a conta/credenciais de teste de produção e repetir antes de marcar produção como autenticada.
- [ ] Permanecem pendentes smoke web autenticado em três ambientes, promoção Native com gate HML verificável, política de lifecycle e rollback real com smoke durante reversão. Não tratar os smokes Dev/HML como prova desses itens.


## Atualização do upload de artefato e reteste Dev — 22/12/2026

- [x] A PR Mobile [#42](https://github.com/vyracare/vyracare-app-mobile/pull/42) foi integrada em `main` no merge commit `5a8fcbd9d75c0d0c7d372ce1a1d4aa75c4cab4e9`. O upload do APK de diagnóstico foi atualizado de `actions/upload-artifact@v4.6.2` para `v7.0.2`, pinado no commit verificado `cf430e030ddbb5b0abf93d22962f4752f3646cd9` que executa em Node.js 24.
- [x] Os checks remotos da PR passaram para Android, iOS e contrato; `npm run check` passou localmente com 21 testes mobile, 5 testes do diagnóstico WebView e validação da configuração.
- [x] O smoke Android autenticado Dev [#51083125544](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51083125544), executado no merge commit acima, construiu o APK, enviou e baixou o artifact com a ação atualizada, autenticou a conta de teste e passou pelas cinco áreas no WebView: Dashboard, Usuários, Perfil, Atendimentos e Financeiro. Os logs registram um `PASS` para cada área.
- [x] O diagnóstico não ativou OTA, não moveu ponteiros e não publicou na Play Store.
- [ ] O smoke Android de produção [#51080044497](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51080044497) continua bloqueado no login por HTTP 401; atualizar as credenciais de teste de produção no GitHub e repetir.
- [ ] Continuam pendentes os smokes web autenticados nos três ambientes, o gate de promoção Native Dev → HML → produção, a retenção/lifecycle e o rollback real acompanhado de smoke.


## Auditoria incremental — Financeiro, secrets mobile e piloto .NET 11 — 22/12/2026

### Financeiro: atomicidade e recuperação sintética

- [x] O workflow isolado [#51085215835](https://github.com/vyracare/vyracare-api-finance/actions/runs/51085215835) terminou `success`; o job `test-replica-set` passou nos cenários: endpoint/repositório atômico, gate de versão, transações indisponíveis sem gravação parcial, retry de commit ambíguo e perda da resposta após commit confirmado. O MongoDB foi descartável e removido no cleanup.
- [ ] Este teste não usou sessão de usuário, API AWS ou dados reais; permanecem pendentes os fluxos autenticados de recebimento/pagamento, reconciliação, isolamento de tenant, falhas e retry no cliente real em Dev e HML, mais recuperação/rollback de dados antigos e validação Android.

### Secrets e smoke do Android

- [x] A listagem de nomes no repositório `vyracare-app-mobile` confirma `NATIVE_DEV_TEST_EMAIL`, `NATIVE_DEV_TEST_PASSWORD` e `NATIVE_DEV_TEST_JWT` em `native-dev-webview`, e os equivalentes `NATIVE_HML_TEST_*` em `native-hml-webview`; nenhum valor foi lido.
- [x] Não é necessário cadastrar esses dois JWTs novamente: o workflow tenta obter um JWT de sessão novo com email/senha, e usa o JWT armazenado como fallback. O smoke Dev [#51083125544](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51083125544) exercitou com sucesso esse preflight e as cinco áreas no WebView após a atualização de `upload-artifact`.
- [ ] A validade do login de produção continua sem comprovação: a execução [#51080044497](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51080044497) falhou no preflight com HTTP 401. Dev e HML não precisam de novos secrets; corrigir e validar a conta de teste de produção permanece pendente.

### Auditoria read-only do piloto .NET 11 em AWS

- [x] Em 22/12 foi reconsultado o inventário das 18 Lambdas VyraCare; todas continuam em runtime gerenciado `dotnet10` com pacote ZIP.
- [x] Os dois roles esperados do piloto Dev (`vyracare-dotnet11-pilot-dev-exec` e `vyracare-dotnet11-pilot-dev-deploy`) não existem, e não há parâmetros SSM sob `/vyracare/dotnet11-pilot-dev/`.
- [ ] A leitura da lista ECR foi negada por IAM (`ecr:DescribeRepositories`); não se infere ausência de repositório de imagem. Nenhuma consulta ou alteração de valor secreto foi feita.
- [ ] Não existe evidência de piloto .NET 11 implantado em Lambda nem de integração real com API Gateway/alias. Falta aprovisionar os pré-requisitos aprovados do piloto e executar a validação Dev; somente depois avaliar HML e produção. Nenhum recurso AWS foi criado ou alterado nesta auditoria.


## Reteste Android HML com artifact atualizado — 22/12/2026

- [x] O smoke HML [#51086961367](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51086961367) foi executado depois da integração da PR Mobile #42, com `upload-artifact@v7.0.2`. O APK diagnóstico foi criado, enviado e baixado no mesmo run; o artifact Native HML foi validado por run `51029155479`, artifact `17534167055`, SHA-256 `871ad7037377218854509657756b786db775ed58386b37898cd9b4242bd27ff4`.
- [x] O preflight de HML gerou/validou uma sessão do próprio ambiente, sem imprimir o JWT. Dashboard, Usuários, Perfil, Atendimentos e Financeiro passaram ao carregar os manifests Native e as APIs autenticadas no Android WebView; job `emulator-hml-smoke` concluiu `success`.
- [x] Para Dev e HML, os nomes dos três secrets por environment existem e o fluxo atualizado funciona. Não é necessária ação do usuário para adicionar JWT nesses dois environments.
- [x] O fluxo Android voltou a iniciar jobs após os alertas de cobrança anteriores; o run HML executou build e emulador completos. Isso confirma a disponibilidade deste workflow, sem afirmar que toda pendência de billing de todos os produtos foi corrigida.
- [ ] O smoke de produção segue pendente por HTTP 401 na autenticação da conta de teste; não houve navegação autenticada das cinco áreas em produção.


## Rechecagem de fechamento — API Client, Native web e .NET — 22/12/2026

### API Client e ficha complementar

- [x] API Client: PR [#62](https://github.com/vyracare/vyracare-api-client/pull/62) integrada; contrato/persistência opcional de contraindicações mantém compatibilidade com documentos e clientes antigos.
- [x] API Client publicada em Dev e HML pelos runs [Dev #51099183222](https://github.com/vyracare/vyracare-api-client/actions/runs/51099183222) e [HML #51100314423](https://github.com/vyracare/vyracare-api-client/actions/runs/51100314423).
- [x] API Client promovida a produção pela PR [#64](https://github.com/vyracare/vyracare-api-client/pull/64), merge commit `1163a4e6adea118e9a2e93df9d1a92f76003e61a`; [run #51102095308](https://github.com/vyracare/vyracare-api-client/actions/runs/51102095308) concluiu Terraform Apply e atualização do alias `live`.
- [x] Read-only em produção: `/health` respondeu 200 e a rota protegida de notas do paciente, sem credenciais, respondeu 401. O teste não criou nem alterou paciente.
- [x] [Histórico superado] User MFE #78 foi integrado por bypass administrativo e a ficha está publicada nos três ambientes (ver trilha do SHA `ac274a...` abaixo); persistência create/update/read permanece pendente.
- [x] Create/update/read autenticado da ficha foi exercitado com pacientes sintéticos em Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731). O smoke verificou as 13 respostas, detalhes e CORS POST/PUT; não gravou em produção.
- [x] [Histórico superado] A UI foi integrada e o build/testes de release passaram com Node 26.15.1; a persistência autenticada continua pendente.

### Financeiro

- [x] Os testes sintéticos de atomicidade/recuperação com Mongo descartável passaram no [run #51085215835](https://github.com/vyracare/vyracare-api-finance/actions/runs/51085215835). O Finance MFE tem transporte V2/idempotência e armazenamento cifrado no código.
- [x] Preflight da API Finance nos três ambientes validou origem e headers esperados; health 200 e rota protegida sem sessão 401. Aliases atuais: Dev v40, HML v47 e Prod v18, todos ainda em `dotnet10`.
- [ ] Flags `entrySafeCreation`, `entryTenantPolicy` e `financePendingEncryptedStorage` permanecem desligadas em Dev/HML/Prod. Mantê-las desligadas até concluir operação autenticada de cliente+API e confirmar tenant.
- [ ] Faltam criar/editar/reconciliar recebimentos e pagamentos com tenant sintético em Dev e HML; retry, conflito e confirmação perdida precisam ser verificados pelo cliente contra a API, inclusive no Android.
- [x] A reauditoria localizou workflows de recuperação que gravam três parcelas em contas sintéticas mas não fazem cleanup (`invoice-dev-recovery-smoke.yml`, `android-dev-invoice-recovery.yml`, `android-hml-invoice-recovery.yml`). Eles não foram disparados para evitar deixar faturas/contas residuais. O browser integration workflow existente usa Mongo descartável, mas fixa versões antigas do API e do MFE.
- [ ] Antes do smoke de escrita, atualizar a integração local com as versões atuais do MFE/API em Mongo descartável; se for necessário escrever em AWS Dev/HML, provisionar tenant com cleanup garantido e separar a conta de teste dos dados reais.
- [ ] Falta validar recuperação de dados legados/corrompidos, compatibilidade com clientes antigos e rollback de dados do Finance.
- [ ] A promoção Finance Native em produção continua bloqueada até haver promoção verificável do mesmo artefato HML e smoke autenticado; a existência do pointer Prod antigo não prova uma promoção nova.

### Native Federation e Android

- [x] A correção de ordem do bootstrap Native foi integrada na PR Shell [#210](https://github.com/vyracare/vyracare-app-shell/pull/210), merge commit `8e230231a242e84783e08ecf72c7a89869295b04`. O [run Shell #51102158374](https://github.com/vyracare/vyracare-app-shell/actions/runs/51102158374) publicou Dev, invalidou CloudFront e compôs o artefato móvel.
- [x] O workflow móvel [#51102377940](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51102377940) concluiu composição, hash/assinatura e publicação do bundle imutável no canal Dev. Isso não publica na Play Store.
- [x] O primeiro smoke autenticado [#51102833443](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51102833443) passou o preflight JWT e recebeu 200 dos pointers/chunks Native e das APIs de dashboard/finance, mas falhou na asserção de texto. Dashboard publicado tinha `Visao geral da clinica` e Finance `Visao financeira`; o teste esperava acentos. O run não foi tratado como PASS visual.
- [x] A correção foi integrada na PR [Mobile #46](https://github.com/vyracare/vyracare-app-mobile/pull/46), merge commit `0259dcd432bbe05d0f1bf5fe2ec0c73ff2691cd0`; alinhou os títulos e adicionou diagnósticos sanitizados. Os 8 testes locais e checks remotos Android/iOS/contract passaram.
- [x] O smoke autenticado Dev [#51105546724](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51105546724) passou pelas cinco áreas: dashboard, user, profile, proceedings e finance. O preflight autenticou a sessão Dev; o script permite somente GET/OPTIONS nas rotas.
- [x] Depois do PASS Dev, a release Shell [#211](https://github.com/vyracare/vyracare-app-shell/pull/211) foi integrada à branch `release/v2026.12.22.35`, merge commit `41528f99893873fc39eccd2eaf45e0b8565909dc`. O [run #51106122818](https://github.com/vyracare/vyracare-app-shell/actions/runs/51106122818) passou CI de release e publicou HML com OIDC.
- [x] O smoke web autenticado HML [#51106852603](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51106852603) passou pelas cinco áreas, incluindo Financeiro, com sessão HML e apenas GET/OPTIONS.
- [x] A PR Shell [#212](https://github.com/vyracare/vyracare-app-shell/pull/212) foi integrada em `main` depois do PASS HML, merge commit `c9c0e77b6b6a5efb6597a6296341e56940331202`. Como a PR era do autor `lenin123` e exigia aprovação, o merge usou o bypass administrativo autorizado; nenhuma aprovação independente foi registrada.
- [x] O deploy Shell Prod do merge #212 concluiu com sucesso no [run #51107491587](https://github.com/vyracare/vyracare-app-shell/actions/runs/51107491587).
- [ ] O smoke web autenticado Prod [run #51107744050](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51107744050) chegou ao preflight de login e recebeu HTTP 401; as cinco rotas foram puladas. Corrigir a conta/credenciais de teste de produção antes de repetir.
- [x] O smoke HML confirmou que os imports compartilhados e as rotas Native carregam após o deploy HML.
- [x] Os 15 pointers Native (cinco MFEs x três ambientes) e manifests consultados responderam 200 e apontam ao ambiente correspondente. Os buckets têm versionamento S3 habilitado e 3–10 versões observadas dos pointers.
- [ ] Não há lifecycle configurado nesses buckets. Não há rollback Native automatizado que restaure pointer; o rollback genérico ainda altera origem CloudFront legada. Definir retenção, implementar rollback de pointer e testar antes de produção.
- [x] Smokes Android autenticados Dev [#51083125544](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51083125544) e HML [#51086961367](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51086961367) passaram em cinco áreas na versão anterior do fluxo.
- [ ] Android autenticado Prod [#51080044497](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51080044497) segue bloqueado no preflight por HTTP 401; corrigir a conta de teste de produção e repetir. Os secrets existem, mas a autenticação não foi aceita.
- [ ] A promoção OTA segura Dev → HML → Prod do mesmo digest ainda não está comprovada; a trava de produção deve permanecer.

### Runtime .NET

- [x] Reconsulta às versões oficiais em 22/12: Microsoft lista .NET 11 como STS e .NET 10 como LTS; AWS Lambda lista `dotnet10` como runtime .NET gerenciado e recomenda runtime customer-managed para versões sem runtime gerenciado ([Microsoft](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core), [AWS](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html)).
- [x] Auditoria do código local confirmou `net10.0` nos seis repositórios API; inventário AWS confirmou 18 Lambdas com runtime gerenciado `dotnet10` e alias `live` nos três ambientes. Portanto o runtime atual está no .NET mais recente gerenciado pelo Lambda.
- [x] Client publicada em produção; [run #51102095308](https://github.com/vyracare/vyracare-api-client/actions/runs/51102095308) terminou com alias `live` atualizado e as verificações HTTP acima.
- [ ] .NET 11 upstream é suportado, mas AWS Lambda não lista `dotnet11` gerenciado. A IaC preparada usa `provided.al2023` e runtime próprio, e os recursos/roles/SSM para o piloto ainda não existem. Esse piloto é uma migração opcional para runtime customer-managed; requer decidir quem assume bootstrap, patches, artifact bucket, chaves e parâmetros.
- [ ] Continuam necessários os testes funcionais atuais de integração, autorização, isolamento e falha das seis APIs nos três ambientes; o inventário de runtime e health check não substituem esses testes.
- [ ] Se aprovado futuramente, validar o piloto customer-managed em Dev, depois HML e só então Prod, com métricas e rollback antes de qualquer tráfego. Não apontar o pipeline genérico de API para o piloto isolado.

### Acesso, empresas e releases

- [x] Sete repositórios públicos têm branch protection com uma aprovação exigida; o repositório Finance privado continua sem proteção equivalente por limitação do plano GitHub.
- [x] [Histórico superado] User MFE #78 já foi integrada por bypass. O gate de governança continua pendente; autoaprovação de PR não é permitida.
- [ ] Completar smoke autenticado dos fluxos de empresas/convites e confirmar isolamento por tenant nos três ambientes; não marcar essa área com base em health checks.
- [ ] Revisar configuração de retenção e rollback Native antes de liberar a promoção de produção.
- [ ] Apple/TestFlight permanece adiado conforme decisão do usuário; a publicação pública Google Play também não é comprovada por estes runs de Dev.


## Rechecagem de encerramento — 22/12/2026, rodada final

- [x] Smoke web autenticado Native em Dev [#51105546724](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51105546724) e HML [#51106852603](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51106852603): PASS nas cinco áreas; os testes são somente leitura (`GET`/`OPTIONS`).
- [x] Shell publicado em produção pelo run [#51107491587](https://github.com/vyracare/vyracare-app-shell/actions/runs/51107491587).
- [x] [Histórico superado] Smoke Prod #51107744050 falhou no login; reteste autenticado das cinco áreas passou em [#51131668875](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51131668875), sem escrita de negócio.
- [x] A composição móvel disparada pela publicação Shell de produção foi recusada pela proteção fail-closed no run [#51107670405](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51107670405): produção OTA continua bloqueada até existir promoção HML→produção segura e validada do mesmo digest.
- [x] Leitura dos nomes de secrets (sem ler valores): `native-dev-webview` e `native-hml-webview` já têm `NATIVE_{DEV,HML}_TEST_EMAIL`, `PASSWORD` e `JWT`; não há necessidade de cadastrar JWT manualmente para esses ambientes, pois o workflow tenta gerar sessão fresca pelo par email/senha. `native-production-webview` também tem os três nomes, mas o login atual retornou 401.
- [x] [Histórico superado] As credenciais de produção foram atualizadas diretamente nos Environment Secrets e o smoke web passou em [#51131668875](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51131668875); nenhum segredo foi registrado no checklist.
- [x] [Histórico superado] A PR User MFE #78 foi integrada por bypass administrativo autorizado. Não houve revisão independente; isso não satisfaz o gate de governança.
- [ ] Pendências de Financeiro, lifecycle/rollback Native, fluxos de empresa/convite e testes de integração/isolamento das seis APIs permanecem como marcadas acima. Este checklist não deve ser fechado como “tudo concluído” enquanto esses itens não tiverem evidência.

### Revisão obrigatória dos deploy environments

- [x] Auditoria read-only identificou as oito regras temporárias de revisão de publicação: `vyracare-app-dashboard-mfe/nf-oidc-production-pilot`; `vyracare-app-user-mfe/nf-oidc-production-pilot`; `vyracare-app-profile-mfe/nf-oidc-production-pilot`; `vyracare-app-proceedings-mfe/nf-oidc-production-pilot`; `vyracare-app-finance-mfe/nf-oidc-production-pilot`; `vyracare-app-dashboard-mfe/production`; `vyracare-app-mobile/production`; e `vyracare-infra-pipes-angular/native-shell-production`. O environment `native-production-webview` do Mobile é de smoke read-only e não integra esse conjunto de oito gates de publicação.
- [x] A API do GitHub retorna somente `branch_policy` nesses oito environments; não há `required_reviewers` ativo. A API de rulesets da organização retorna 403 porque esse recurso requer GitHub Team; a auditoria ficou limitada às proteções de branch e environments acessíveis.
- [ ] Depois de fechar os gates funcionais e a publicação, restaurar nesses oito environments um único revisor obrigatório, `lenin123`, conforme a decisão do usuário. Não criar autoaprovação de PR nem contar bypass administrativo como review.

## Atualização da ficha de contraindicações — 22/12/2026

- [x] Os cinco grupos e 13 textos solicitados foram integrados pelo PR [#78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78), merge commit `8340536d4c6a1ca73a0327b18eebb3594749bc21`, via bypass administrativo autorizado; isso não conta como revisão independente.
- [x] Jest (10 suítes/40 testes) e build Angular passaram localmente com Node 26.15.1. O build mantém aviso de orçamento SCSS da página de pacientes.
- [x] Publicação Native Dev passou no [run #51119797204](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51119797204) e smoke autenticado das cinco áreas passou no [run #51120729854](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51120729854).
- [x] Publicação Native HML passou no [run #51121319319](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51121319319) e smoke autenticado, somente leitura, das cinco áreas passou no [run #51122109800](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51122109800).
- [x] PR [#79](https://github.com/vyracare/vyracare-app-user-mfe/pull/79), merge `1b94b5298049d690363b63d085096af2df2c5916`, retirou a publicação automática de `main` para produção e direcionou `develop` a Dev e `release/**` a HML.
- [x] O run geral [#51119797350](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51119797350) publicou o bundle Native de produção antes de Dev/HML por causa do gatilho anterior. A ordem pedida foi violada; esse run não comprova promoção de mesmo artefato validado em HML.
- [x] Por autorização do usuário, foi criada uma conta sintética isolada de smoke e vinculada a uma empresa de teste em produção pela API pública; os secrets de teste do GitHub foram atualizados sem registrar seus valores na documentação.
- [x] Smoke web autenticado Prod passou no [run #51123086872](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51123086872), validando login e navegação pelas cinco áreas em modo somente leitura.
- [ ] Produção ainda precisa de promoção Native segura comprovada a partir do artefato validado em HML. O run geral antigo disponibilizou o bundle fora da ordem solicitada, mas não comprova promoção do mesmo digest. Manter o publisher fail-closed até haver evidência de promoção e rollback.

## Reteste e estado vigente da trilha Native User (22/12/2026)

Esta seção atualiza evidências anteriores que indicavam promoção de produção pendente. Os resultados abaixo são a referência atual para o MFE Usuários e para a ficha complementar de contraindicações.

- [x] PR [#80](https://github.com/vyracare/vyracare-app-user-mfe/pull/80) adicionou uma promoção Native de produção com verificação de evidências HML, build do SHA explícito, upload imutável e atualização condicional do ponteiro. Merge `ac274a056c1c7c70cda04e63196101b055704349`; a integração usou bypass administrativo autorizado e não conta como revisão independente.
- [x] Publicação Dev no mesmo SHA: [run #51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191). Smoke web autenticado das cinco áreas passou em [run #51129414310](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51129414310).
- [x] Publicação HML no mesmo SHA: [run #51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616). O ponteiro HML aponta para `ac274a056c1c7c70cda04e63196101b055704349`. Smoke web autenticado das cinco áreas passou em [run #51130550598](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51130550598).
- [x] Promoção Native de produção com evidências dos dois runs acima: [run #51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615), incluindo verificação, build, upload imutável e promoção com sucesso. O ponteiro de produção aponta para `ac274a056c1c7c70cda04e63196101b055704349`.
- [x] Smoke web autenticado de produção passou nas cinco áreas em [run #51131668875](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51131668875). O fluxo é somente leitura para os dados de negócio.
- [x] Os dados compilados de cada ambiente possuem digests diferentes porque URLs de API são específicas por ambiente; a trilha garante o mesmo SHA de código e valida cada artefato antes da promoção.
- [x] O fluxo automatizado já conseguiu obter sessão por credenciais de teste guardadas em GitHub Environment Secrets em Dev, HML e produção. Não é preciso enviar ou copiar JWT no chat. Se uma credencial expirar no futuro: abrir `Settings → Environments → native-<ambiente>-webview → Environment secrets` no repositório `vyracare-app-mobile` e atualizar os secrets correspondentes diretamente no GitHub.
- [x] [Histórico superado] As tentativas Android HML #51132217383, #51134504122 e #51136491356 não concluíram o fluxo autenticado; a validação final passou no [#51138398692](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51138398692).
- [ ] Esta evidência fecha apenas a publicação Native e smoke web do MFE Usuários, incluindo os textos da ficha complementar. Não fecha os itens amplos de Financeiro, Native Federation de todos os remotes, piloto .NET 11, isolamento/convites, rollback/retention nem a revisão obrigatória de todos os ambientes.

### Validação Android HML e correção do harness (22/12/2026)

- [x] O run [#51132217383](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51132217383) gerou e instalou o APK no emulador e confirmou que a tela de login aparece. O teste antigo criou uma conta sintética (registro HTTP 201), mas falhou ao completar/observar o login no WebView; não valida o acesso autenticado nem o Financeiro.
- [x] PR [#47](https://github.com/vyracare/vyracare-app-mobile/pull/47), merge `e429a61df59709b834ebcc4618cfe975862b4964`, alterou o teste para usar as credenciais já armazenadas em `native-hml-webview`, deixou de criar contas por execução e incluiu diagnóstico de rede sanitizado. Os checks Mobile CI passaram em [run #51134082663](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51134082663) (Android, iOS e contrato).
- [x] [Histórico superado] O run #51134504122 foi bloqueado pelo diálogo do Pixel Launcher antes do login; o smoke final autenticado HML passou em #51138398692.
- [x] A execução [#51134504122](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51134504122) falhou antes do fluxo autenticado: o APK abriu, mas o diálogo "Pixel Launcher isn't responding" bloqueou o preflight UIAutomator. Isso não indica falha da API de autenticação e não chegou a enviar login.
- [x] PR [#48](https://github.com/vyracare/vyracare-app-mobile/pull/48), merge `8afdc51723f0891befb0b056e28b0280ecb0aa40`, aumentou o emulador para quatro cores e removeu a dependência da leitura de texto por UIAutomator; o formulário será validado via WebView DevTools. Checks Android/iOS/contrato passaram no [run #51136115078](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51136115078).
- [x] [Histórico superado] O run #51136491356 expirou no WebView antes da autenticação; o smoke final autenticado HML passou em #51138398692.
- [x] O run [#51136491356](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51136491356) confirmou que o APK inicia e que o processo Android existe, mas a primeira avaliação do runtime JavaScript do WebView expirou durante a tela de splash. Nenhuma chamada de login ou API de negócio foi observada; a validação autenticada continuou pendente.
- [x] [Histórico superado] PR Mobile #49 foi integrada; checks Android/iOS/contrato passaram em [#51138010921](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51138010921) e smoke final passou em #51138398692.
- [x] PR #49 foi integrado no merge `60bd4019897864aca2938c28e729a6766695561a`; os checks Android, iOS e contrato passaram em [run #51138010921](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51138010921).
- [x] O smoke final com os três ajustes passou em [#51138398692](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51138398692); detalhes na seção seguinte.

## Resultado final do smoke Android HML — 22/12/2026

- [x] O workflow [#51138398692](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51138398692) passou após os PRs Mobile #47, #48 e #49. O APK de diagnóstico instalou e iniciou o WebView no emulador Android API 35.
- [x] Login autenticado no WebView HML respondeu HTTP 200; leitura da lista Financeiro/Caixa respondeu HTTP 200; a tela exibiu a lista vazia esperada. Nenhum dado de negócio foi alterado no smoke final.
- [x] As credenciais foram obtidas pelo GitHub Environment `native-hml-webview`; os valores não foram expostos em logs ou documentação. Não é necessário cadastrar secrets adicionais para repetir esse smoke.
- [x] Com Dev [#51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191), HML [#51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616) e produção [#51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615) no mesmo SHA `ac274a056c1c7c70cda04e63196101b055704349`, e smoke web autenticado nos três ambientes (#51129414310, #51130550598, #51131668875), a entrega da ficha complementar e o MFE Usuários estão validados em Dev → HML → produção.

A validação Android executada foi HML. Não equivale a smoke Android autenticado em Dev e produção, nem fecha itens gerais de estabilidade/rollback da plataforma móvel.

## Checklist ativo consolidado — atualização 22/12/2026

Esta seção substitui os estados pendentes antigos acima quando há evidência posterior. As caixas abaixo são o checklist vigente para fechamento; itens de histórico ficam marcados como superados. A ordem de publicação continua Dev → homologação → produção. Não usar contas ou dados reais para testes de escrita.

### Concluído com evidência

- [x] A ficha complementar (cinco grupos, 13 perguntas e detalhes) está integrada no MFE Usuários e publicada em Dev, HML e produção no SHA `ac274a056c1c7c70cda04e63196101b055704349`: PR [#78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78), Dev [#51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191), HML [#51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616) e produção [#51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615). A persistência autenticada passou em Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731).
- [x] Rechecagem: os cinco grupos e 13 perguntas correspondem ao texto solicitado e estão documentados em `02-architecture/patient-management.md`; Dev, HML e produção usam o mesmo SHA. A persistência autenticada passou em Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731).
- [x] As PRs duplicadas e baseadas em checkout antigo [API Client #65](https://github.com/vyracare/vyracare-api-client/pull/65) e [MFE Usuários #81](https://github.com/vyracare/vyracare-app-user-mfe/pull/81) foram fechadas sem merge; a revisão vigente já contém a ficha e o contrato.
- [x] Smokes web autenticados do mesmo SHA passaram nas cinco áreas em Dev [#51129414310](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51129414310), HML [#51130550598](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51130550598) e produção [#51131668875](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51131668875). São smokes de navegação/consulta, não testes de escrita de anamnese.
- [x] Android WebView HML autenticado passou no [#51138398692](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51138398692): login 200, leitura Financeiro/Caixa 200, sem escrita de dados de negócio.
- [x] A camada de armazenamento cifrado pendente do Financeiro está integrada no MFE atual ([PR #111](https://github.com/vyracare/vyracare-app-finance-mfe/pull/111)); a política do cliente V2 e barreira compatível com cliente antigo estão no MFE/API atuais ([PR Finance MFE #112](https://github.com/vyracare/vyracare-app-finance-mfe/pull/112), [API Finance #74](https://github.com/vyracare/vyracare-api-finance/pull/74), promoção de API [#76](https://github.com/vyracare/vyracare-api-finance/pull/76)). As flags de adoção continuam desligadas até prova integrada.
- [x] O teste integrado de faturas foi atualizado para usar a API Finance `main` no SHA `1e7e9b8ab9ef201bad95848a637f318206f96288`; PR [Finance MFE #128](https://github.com/vyracare/vyracare-app-finance-mfe/pull/128), merge `fdf71752e06548582334aeff58b5f324b305827f`. Os três jobs passaram no [run #51146915272](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51146915272): Angular, IndexedDB/Web Locks e navegador + API sintética + Mongo descartável. Esse teste valida o caminho de faturas/idempotência, mas não valida ainda `/api/finance/entries`, autorização cross-tenant nem flags do fluxo novo.
- [x] CORS por origem e disponibilidade pública das 18 APIs passaram em Dev, HML e produção. A auditoria confirmou .NET 10 gerenciado nas 18 Lambdas (seis APIs × três ambientes); falta validação funcional autenticada, indicada abaixo.
- [x] Os secrets de smoke por ambiente existem e foram usados pelo workflow sem expor valores no chat/documentação. Não é necessário criar ou copiar credenciais agora.
- [x] AWS Lambda lista atualmente `dotnet10` (Amazon Linux 2023) como runtime gerenciado .NET e recomenda runtime gerenciado pelo cliente para versões sem suporte gerenciado. O inventário das 18 funções está em `dotnet10`; a documentação oficial foi revalidada em 22/12 ([runtime list](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html), [anúncio .NET 10](https://aws.amazon.com/about-aws/whats-new/2026/01/aws-lambda-dot-net-10/)).

### Pendente — Financeiro

- [x] Dev: o smoke autenticado direto contra a API AWS usou dois tenants sintéticos separados. Pix com resposta perdida e retry da mesma chave retornou o único lançamento; chave reutilizada com payload diferente retornou 409. Recebimento em dinheiro, compra de produto e pró-labore foram persistidos; entrada inválida retornou 400 sem aumentar a lista. O tenant B não listou o lançamento do tenant A e recebeu 404 ao tentar alterá-lo. Parcelamento Pix de R$ 100,01 fechou em 3.333 + 3.333 + 3.335 centavos após resposta perdida e retry. Evidência detalhada em [finance-authenticated-smoke-dev-hml-2026-12-22.md](./finance-authenticated-smoke-dev-hml-2026-12-22.md).
- [x] HML: a mesma matriz autenticada direta passou com dois tenants sintéticos separados: recibos Pix/dinheiro, compra, pró-labore, retry após resposta perdida, conflito 409, validação 400, isolamento cross-tenant e parcelamento totalizando R$ 100,01. Não houve escrita em produção. O fluxo de escrita pelo navegador/Android, o tipo Withdrawal e uma falha injetada durante transação ainda precisam ser exercitados.
- [x] A PR Financeiro [#133](https://github.com/vyracare/vyracare-app-finance-mfe/pull/133) generalizou o smoke de recuperação para Dev/HML e foi integrada em `main` no merge `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2`; a publicação do MFE concluiu em [#51204848927](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51204848927). Em Dev, [#51204868731](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51204868731) passou: uma criação e duas consultas recuperaram as três parcelas após resposta perdida e confirmaram a migração durável. Marcador sintético: `smokefin-dev-recovery-4f30828b7162`.
- [x] O smoke durável equivalente de HML passou em execução local contra a API HML publicada: 1/1, source Finance `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2`, Node `26.15.1`, marker `smokefin-hml-recovery-2302180b1d13`. A API confirmou as três parcelas após a resposta ser descartada e o browser recuperou-as da fila cifrada após migração da chave IndexedDB.
- [ ] O wrapper de CI privado para esse smoke permanece bloqueado antes de iniciar qualquer step ou alocar runner. Os dispatches [#51205223291](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51205223291) e [#51208475031](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51208475031) registram pagamento recente pendente ou limite de gasto. Nenhum OIDC foi solicitado pelos jobs bloqueados. O CI do shell [#51208286266](https://github.com/vyracare/vyracare-app-shell/actions/runs/51208286266) passou, mas o shell é público e não comprova que a cobrança de Actions para repositórios privados foi liberada. Corrigir Billing/Plans/limite aplicável e repetir o wrapper.
- [x] Na fonte Finance `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2`, Node `26.15.1`, passaram 3 suítes Jest (36 testes), 6 testes de navegador Chromium e 17 testes Node. Cobrem compatibilidade V1/cliente antigo, migração localStorage → IndexedDB cifrado, chave indisponível preservando cópia legada, corrupção/tampering, conflito, concorrência, confirmação perdida e recuperação. Comandos, arquivos e limites estão nesta evidência; rollback real para uma versão anterior do app não foi exercitado.
- [ ] Exercitar as escritas pela interface Financeiro no navegador e Android WebView em Dev/HML; incluir a categoria Withdrawal e validar a apresentação/reconciliação do saldo. Os smokes Android atuais cobrem somente leitura autenticada.
- [ ] Limpar, por procedimento autorizado e estritamente filtrado, os quatro usuários/tenants da matriz autenticada original e seus 14 documentos Finance, além dos tenants de recuperação `smokefin-dev-recovery-789107d3fce7`, `smokefin-dev-recovery-d79f6f99c9c6`, `smokefin-dev-recovery-4f30828b7162` e `smokefin-hml-recovery-2302180b1d13` (três parcelas por marker, conforme as evidências de cada smoke). IDs/credenciais dos quatro tenants originais não foram retidos; localizar e confirmar candidatos antes de remover. A rota interna de compensação de Tenancy remove convites, memberships e o tenant, mas não remove o usuário Authentication nem documentos Finance; a limpeza completa exige procedimento autorizado e estritamente filtrado em Authentication, Tenancy e Finance.
- [x] Testar legado V1/cliente antigo, migração, cópia cifrada corrompida, chave indisponível, conflito e recuperação: 3 suítes Jest/36 testes, 6 testes Chromium e 17 testes Node passaram com Node `26.15.1` na fonte Finance `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2`.
- [ ] Exercitar rollback para uma versão anterior do app com operação pendente e confirmar que a restauração preserva a fila. Não ativar flags gradualmente até esse exercício e a observação/rollback por ambiente serem comprovados.
- [ ] Só depois dos testes, ativar gradualmente `entrySafeCreation`, `entryTenantPolicy` e `financePendingEncryptedStorage` em Dev → HML → produção, com observação e rollback em cada passo.

### Pendente — Native Federation e Android

- [ ] Demonstrar promoção encadeada do mesmo source SHA por Shell e cinco MFEs: deploy/validação Dev, promoção HML, promoção Prod com evidência HML vinculada. A promoção do MFE Usuários está comprovada; o fluxo completo dos seis artefatos ainda não.
- [ ] O [PR Shell #213](https://github.com/vyracare/vyracare-app-shell/pull/213) prepara builds Dev/HML/produção por despacho manual e branch `release/v*`, compatível com a trust policy read-only do role CodeArtifact. Os checks de PR passaram (build, teste e validação estática/empacotamento), porém a PR segue aberta com revisão obrigatória porque foi criada por `lenin123`; o autor não pode aprovar a própria PR. Após revisão independente e merge, criar a branch `release/v...` a partir de `main` e gerar os artefatos com o mesmo SHA; nenhum build/promoção dos artefatos atuais foi executado ainda.
- [x] Auditar retenção das 15 buckets Native de piloto: uma consulta AWS `GetBucketLifecycleConfiguration` retornou `NoSuchLifecycleConfiguration` para os cinco buckets de Dev, cinco de HML e cinco de produção. Não há expiração automática; releases permanecem até remoção manual. Isso reduz risco de apagar histórico, mas não prova rollback.
- [ ] Testar restauração do pointer e smoke autenticado em HML e produção. O exercício existente cobre só rollback do índice do shell em Dev.
- [x] Reexecutar smoke Android autenticado com o shell Native atual em Dev [#51160981486](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51160981486), HML [#51162189772](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51162189772) e produção [#51180420169](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180420169). O smoke de produção passou pelas cinco rotas/MFEs com sessão autenticada e manifests Native versionados. A correção do resolvedor está no PR Mobile [#57](https://github.com/vyracare/vyracare-app-mobile/pull/57), merge `1c1955e924ce639377f7112dde038f0637fd5dd8`; os checks Android, iOS e contrato passaram no run [#51180060242](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180060242).
- [ ] Fechar o fluxo OTA: promoção sequencial de bundle, digest verificável entre canais, bloqueio de publicação fora de ordem, rollback e smoke pós-rollback. Manter fail-closed para produção até demonstrar o fluxo.
- [ ] Exercitar os workflows reais de upload/promoção em cada ambiente e confirmar claims OIDC, permissions IAM e isolamento de bucket/distribuição; auditoria read-only de roles, por si só, não substitui a execução do fluxo.

### Pendente — APIs .NET e piloto .NET 11

- [ ] Para as seis APIs (Authentication, Appointments, Client, Proceedings, Finance e Tenancy), executar em Dev testes autenticados de integração, autorização por papel, tenant correto/incorreto, MongoDB, falhas parciais e recuperação. Repetir os testes sem escrita de dados reais em HML e validar produção com health/rotas read-only.
- [ ] Concluir o piloto isolado das seis APIs em runtime customer-managed .NET 11 em Dev: provisionar state/backend, artefato, parâmetros/KMS e IAM mínimo; medir startup/erros, comparar contratos e demonstrar rollback para `dotnet10`. Não alterar a rota de produção durante o piloto.
- [ ] Se o piloto .NET 11 passar, promover em sequência Dev → HML → produção com tráfego controlado e rollback. Hoje .NET 10 é o runtime gerenciado disponível no Lambda; .NET 11 exige runtime mantido pela equipe.

### Pendente — Tenants, ficha e governança

- [ ] Com dados sintéticos, provar empresa → convite → aceite → membership → JWT renovado → autorização e negação cross-tenant em Dev e HML. Confirmar que usuário sem vínculo não lê registros de outra empresa.
- [x] Validar persistência create/update/read da ficha em Dev e HML com paciente sintético autenticado: [Dev #51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e [HML #51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731). Os 13 campos, detalhes e CORS POST/PUT passaram.
- [ ] Depois dos gates funcionais, restaurar uma única aprovação obrigatória de deployment de `lenin123` nos oito environments temporariamente alterados e ler a configuração de volta pela API. O GitHub não permite a um autor aprovar o próprio PR; aprovação de environment é gate de deployment, não review de PR.
- [x] Apple/TestFlight continua adiado por decisão do usuário.


## Smoke Android de produção e rechecagem da ficha — 22/12/2026

- [x] O smoke autenticado Dev com o artefato versionado do shell SHA `dd9ceb8913707a593b82ea1462dbaa908da71382` passou no [run #51160981486](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51160981486).
- [x] O smoke autenticado HML com o mesmo SHA passou no [run #51162189772](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51162189772).
- [x] PR Mobile [#54](https://github.com/vyracare/vyracare-app-mobile/pull/54), merge `75fa22c486117588c3662a43b30a0e991ba3846e`, corrigiu o empacotamento do shell de produção no APK: o prefixo `production` agora é removido corretamente antes de carregar os assets. Os checks Android, iOS e contrato passaram em [run #51172552588](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51172552588).
- [x] As credenciais de produção foram verificadas pelo preflight autenticado do [run #51172961683](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51172961683): autenticação e sessão temporária passaram. Nenhum valor de secret ou JWT foi lido ou incluído em logs/documentação.
- Histórico de diagnóstico: o smoke de produção no [run #51172961683](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51172961683) expirou na espera pelo manifest e API. A investigação posterior mostrou que o script Android usava aliases CloudFront legados; o resultado foi corrigido e validado no [run #51180420169](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180420169).
- [x] PR Mobile [#55](https://github.com/vyracare/vyracare-app-mobile/pull/55), merge `c43c5ae439bee33602a025babf709a8fecddf1a0`, moveu os checkpoints de requisição/exceção para antes da navegação; checks Android, iOS e contrato passaram em [run #51174290497](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51174290497). O smoke [#51174656629](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51174656629) ainda falhou, e motivou a captura segura do estado da página.
- [x] PR Mobile [#56](https://github.com/vyracare/vyracare-app-mobile/pull/56), merge `6b8749057cd83384af981d258c0ed32a26817004`, adicionou diagnóstico sanitizado de página, recursos e erros do console. O run [#51176657471](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51176657471) confirmou que a rota Dashboard carregava e não havia erro JavaScript; o teste ainda comparava o manifest ao domínio legado.
- [x] PR Mobile [#57](https://github.com/vyracare/vyracare-app-mobile/pull/57), merge `1c1955e924ce639377f7112dde038f0637fd5dd8`, passou os checks CI no [run #51180060242](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180060242). O script agora resolve cada entry pelo ponteiro `/pointers/production/current.json` e compara o `remoteEntry.json` versionado exato. O smoke Android de produção [#51180420169](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180420169) passou Dashboard, Usuários, Perfil, Atendimentos e Financeiro, com preflight autenticado e sem escrita de dados.
- [x] A ficha de contraindicações está integrada no MFE Usuários e publicada nos três ambientes no SHA `ac274a056c1c7c70cda04e63196101b055704349`; PR [#80](https://github.com/vyracare/vyracare-app-user-mfe/pull/80), Dev [#51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191), HML [#51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616) e produção [#51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615). A persistência autenticada create/update/read das 13 respostas passou em Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731).

## Rechecagem técnica — 22/12/2026

- [x] Auditoria pública Native executada no [run #51185778088](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/51185778088): testes de regras passaram e os cinco remotes publicaram manifests/ponteiros legíveis em Dev, HML e produção. Este run não prova promoção encadeada de mesmo source SHA nem rollback.
- [x] Leitura dos ambientes de build do Finance MFE confirmou `entrySafeCreation=false`, `entryTenantPolicy=false` e `financePendingEncryptedStorage=false` em Dev, HML e produção. A escrita segura pela UI permanece desligada; a validação API autenticada registrada acima não substitui o fluxo de navegador/Android.
- [x] Inventário AWS read-only encontrou 15 buckets com prefixo `vyracare-nf-*-pilot-*` (5 por ambiente) e nenhum lifecycle configurado. Também foram observados 13 buckets `vyracare-app-*`; a correspondência entre esses nomes, os 15 buckets de piloto e os cinco remotes precisa ser mantida explícita durante a reconciliação. Nenhuma política de expiração foi criada.
- [x] O workflow financeiro existente chama-se `.NET 10 finance pilot (no deployment)`, instala SDK `10.0.405` e executa testes sintéticos sem publicar uma Lambda. Ele não comprova o piloto .NET 11. A máquina de validação também só tem SDKs .NET 8 e 10 instalados.
- [ ] Não houve alteração de flags, lifecycle, pointer, dados de produção ou runtime Lambda nesta rechecagem.

### Evidência de CI candidata .NET 11 — 22/12/2026

- [x] Os seis workflows experimentais de CI .NET 11 concluíram com sucesso em 22/12: Authentication [#51037752065](https://github.com/vyracare/vyracare-api-authentication/actions/runs/51037752065), Appointments [#51037752988](https://github.com/vyracare/vyracare-api-appointments/actions/runs/51037752988), Client [#51037753460](https://github.com/vyracare/vyracare-api-client/actions/runs/51037753460), Proceedings [#51037752155](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/51037752155), Tenancy [#51037751910](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51037751910) e Finance [#51037752948](https://github.com/vyracare/vyracare-api-finance/actions/runs/51037752948). São validações sintéticas “no deployment”; não comprovam runtime Lambda nem as refs atuais de produção.
- [x] As branches candidatas comparadas com `main` estão defasadas: Authentication 51, Appointments 16, Client 33, Proceedings 17, Tenancy 20 e Finance 37 commits atrás. Não usar esses SHAs para deployment.
- [x] A identidade AWS local confirmou por leitura que a Lambda Finance Dev continua em `dotnet10`; a candidata `vyracare-dotnet11-pilot-dev` não existe, não há roles com `dotnet11-pilot` e o GitHub Environment `dotnet11-dev-pilot` não existe no repositório Tenancy.
- [x] O inventário SSM sem valor confirmou que parâmetros Dev existentes são SecureString; `kms:ListAliases` e `kms:DescribeKey` recebem AccessDenied. A simulação de permissões indica `ssm:GetParameter`, `ssm:PutParameter`, criação de Lambda/roles e upload no prefixo de artefato permitidos, mas não demonstra acesso a uma CMK dedicada.
- [ ] Atualizar cada candidato a partir do `main` vigente, testar .NET 11 com artefato de código atual e só então preparar o deploy isolado.
- [ ] Provisionar ou disponibilizar CMK de teste validada, os três SecureStrings dedicados e a workflow OIDC de deployment para o root isolado. Fazer smoke e rollback do alias candidato; manter as 18 funções atuais e a rota de produção em .NET 10 até aprovação dos gates.

### Critério de fechamento

- [ ] Fechar este checklist somente com evidência por item acima, links de runs/PRs, resultados Dev → HML → produção, flags anotadas e rollback disponível. Até lá, o estado geral é **em andamento**, não concluído.


## Reauditoria Native Federation — ponteiros e shell (22/12/2026)

- [x] A auditoria pública Native [#51185778088](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/51185778088) passou em 15/15 entradas (cinco MFEs × Dev/HML/produção), validando ponteiro, entrada Native, cache e CORS.
- [x] Read-back dos 15 `current.json` confirma que cada MFE aponta ao mesmo source SHA nos três ambientes:
  - Dashboard: `da0317f38f39d8f4f471597c77bf8633abc1eb97`
  - Usuários: `9fced89a87ea` (prefixo de 12 caracteres registrado na tabela de read-back)
  - Perfil: `a2b5242d8aae606444f2f4441a088f48e9fbde7c`
  - Atendimentos: `52c0acc2179069e10bd4e74565baf467f78cfa19`
  - Financeiro: `eba945250afba3f3a1f20a27ef9dad4b5dcee538`
- [x] Os builds versionados do shell passaram em Dev [#51029155558](https://github.com/vyracare/vyracare-app-shell/actions/runs/51029155558), HML [#51029155479](https://github.com/vyracare/vyracare-app-shell/actions/runs/51029155479) e produção [#51029155508](https://github.com/vyracare/vyracare-app-shell/actions/runs/51029155508). Cada workflow declara explicitamente `Deployment: not performed`; produzir artefato não atualizou o shell publicado.
- [ ] Os três artefatos do shell vieram do source `dd9ceb8913707a593b82ea1462dbaa908da71382`, branch `native-five-route-loader-20261220`. Esse commit e o merge em main de #206 (`881d4040b63d3a484c2179102bae1776823904d4`) têm árvores diferentes. Não promover esses artefatos como se fossem o main atual.
- [ ] Falta gerar e validar artefatos do shell a partir de `main`, então publicar e conferir os ponteiros do shell em Dev → HML → produção. Só depois marcar parity de source SHA do shell.
- [ ] Permanecem pendentes a promoção Native sequencial comprovada (incluindo OTA), rollback com smoke em HML/produção e política de retenção segura. A auditoria AWS read-only anterior encontrou 15 buckets Native sem lifecycle; nenhuma expiração foi configurada.

### Demais itens ativos

- [ ] Financeiro: testes de escrita autenticada UI/Android, retry/idempotência com confirmação perdida, falha parcial, reconciliação e isolamento; compatibilidade com cliente antigo, recuperação de armazenamento e rollback; limpeza de tenants/documentos sintéticos Dev/HML.
- [ ] .NET: smoke autenticado e observabilidade das seis APIs nos ambientes; piloto .NET 11 isolado continua bloqueado por state/artefato/SSM/KMS/IAM OIDC. As APIs gerenciadas permanecem .NET 10.
- [ ] Tenancy: comprovar convite → aceite → membership → JWT renovado → autorização/isolamento, e validar dados/perfis permitidos por ambiente.
- [ ] Web: smoke autenticado nas rotas das cinco MFEs nos três ambientes.
- [ ] GitHub: plano Free impede proteção obrigatória no repositório privado Finance; ainda é preciso um segundo revisor para PRs de `lenin123`. Os secrets de login Android existem nos três environments, mas a validade das credenciais de produção e o smoke Android de produção precisam de confirmação.
- [x] Ficha complementar de contraindicações está publicada nos três ambientes pelo MFE Usuários (`ac274a056c1c7c70cda04e63196101b055704349`), com cinco grupos, treze perguntas Sim/Não e campo de detalhes. Create/update/read autenticado com sintéticos passou em Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731).
- [x] Apple/TestFlight continua adiado conforme decisão do usuário.


## Atualização — smoke Android de produção e ficha de contraindicações (22/12/2026)

- [x] A ficha complementar foi integrada no MFE Usuários por [PR #78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78), commit `8340536d4c6a1ca73a0327b18eebb3594749bc21`, e o contrato estruturado foi integrado na API Client por [PR #62](https://github.com/vyracare/vyracare-api-client/pull/62).
- [x] A API Client foi publicada em Dev [#51099183222](https://github.com/vyracare/vyracare-api-client/actions/runs/51099183222), HML [#51100314423](https://github.com/vyracare/vyracare-api-client/actions/runs/51100314423) e produção [#51102095308](https://github.com/vyracare/vyracare-api-client/actions/runs/51102095308); as três execuções concluíram com sucesso.
- [x] O MFE Usuários foi publicado com o mesmo source SHA em Dev [#51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191), HML [#51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616) e produção [#51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615).
- [ ] Ainda falta uma validação autenticada de criação, edição e leitura das 13 respostas e do texto de detalhes, usando paciente sintético em Dev e HML. Não atualizar paciente real em produção para fazer esse teste.
- [x] Smoke Android autenticado de produção passou em [#51180420169](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180420169): Dashboard, Usuários/Pacientes, Perfil, Atendimentos e Financeiro renderizaram no WebView após a autenticação e carregaram as APIs autenticadas.
- [x] Os smokes Android autenticados de Dev [#51160981486](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51160981486) e HML [#51162189772](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51162189772) também passaram. Os três ambientes agora têm smoke de leitura Android; isso não substitui os fluxos de escrita ainda pendentes.
- [x] Os secrets de login de teste já existem nos três environments Android. O workflow de produção usou a conta de teste configurada e gerou sessão temporária; não foi necessário obter credenciais do banco nem alterar secrets.
- [ ] O shell Native permanece fora da paridade comprovada: os builds #51029155558/#51029155479/#51029155508 declararam que não publicaram. Além disso, vieram do commit de branch `dd9ceb8913707a593b82ea1462dbaa908da71382`, cuja árvore difere da revisão main `881d4040b63d3a484c2179102bae1776823904d4`. A etapa seguinte é criar/usar builds versionados de main e publicar em ordem Dev → HML → produção, verificando o índice de cada ambiente.


## Revalidação de bloqueios — 22/12/2026

- [x] O antigo erro de cobrança/limite de Actions não bloqueou os workflows mais recentes: o smoke Android de produção [#51180420169](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180420169) e a auditoria Native [#51185778088](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/51185778088) iniciaram e concluíram com sucesso. Isto confirma que esses workflows já executam; não comprova o status de pagamento da conta GitHub.
- [x] SHA integral do User MFE, completando o prefixo da tabela anterior: `9fced89a87eaec2b97c7ca06a51ac3ed7b11b9f8`. Os cinco remotes Native mantêm o mesmo source SHA entre Dev/HML/produção.
- [x] Create/update/read autenticado de contraindicações passou com pacientes sintéticos em Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731), sem escrita de validação em produção.


## Smoke web autenticado concluído — 22/12/2026

- [x] Dev: [#51191541284](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51191541284) autenticou com credenciais do environment Dev e passou no Chromium para Dashboard, Usuários, Perfil, Atendimentos e Financeiro. Cada rota carregou o manifesto Native e executou GET autenticado.
- [x] HML: [#51191745600](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51191745600) passou nas mesmas cinco rotas e APIs autenticadas.
- [x] Produção: [#51191928356](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51191928356) passou nas mesmas cinco rotas e APIs autenticadas.
- [x] Smokes web e Android autenticados agora passaram nos cinco MFEs nos três ambientes. Estes fluxos são de leitura e não gravaram dados.
- [ ] Permanecem testes que escrevem dados do Financeiro pela UI/WebView, compatibilidade/recuperação do armazenamento financeiro em HML, operações e isolamento ainda não cobertos, e limpeza de dados sintéticos identificados. A anamnese create/update/read passou em Dev/HML; não usar pacientes nem contas reais para fechar os demais itens.

## Atualização — OIDC do smoke financeiro e ficha de anamnese (22/12/2026)

- [x] O PR Financeiro [#131](https://github.com/vyracare/vyracare-app-finance-mfe/pull/131) foi integrado. O trust OIDC do role de leitura CodeArtifact agora permite o subject exato da branch main deste repositório; as permissões anexadas ao role não foram ampliadas e continuam sem acesso de deploy.
- [x] O workflow de recuperação Dev obteve sessão STS via OIDC em [#51194915564](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51194915564). A API confirmou a criação de três parcelas sintéticas e a resposta do browser foi descartada para simular confirmação perdida.
- [ ] A primeira verificação falhou por inconsistência do harness: a fixture já habilitava IndexedDB criptografado antes da migração, mas a asserção procurava no banco IndexedDB antigo em texto claro. Ela não comprovou a migração e não indicou falha na persistência do app. O marcador sintético registrado no log é `smokefin-dev-recovery-789107d3fce7`; esse tenant e suas três parcelas Dev ainda precisam ser removidos por fluxo autenticado de limpeza.
- [x] A correção do harness foi integrada pela [PR Financeiro #132](https://github.com/vyracare/vyracare-app-finance-mfe/pull/132), e o smoke de recuperação/migração Dev passou em [#51199201881](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51199201881). A migração sintética localStorage → IndexedDB criptografado, retenção da chave e recuperação das três parcelas foram confirmadas.
- [x] A ficha complementar com cinco grupos, 13 perguntas Sim/Não e texto de detalhamento está publicada em Dev, HML e produção pelo MFE Usuários e contrato da API Client. Os runs estão registrados na seção anterior; não houve gravação de paciente real.
- [x] Criação, edição e leitura autenticadas da ficha passaram com paciente sintético em Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731). Produção permaneceu sem escrita de validação.



## Revalidação — financeiro e anamnese (22/12/2026)

- [x] O Financeiro #132 foi integrado em `main` (merge commit `41fa22eeb36c71a5e49a505fc6f29007cd2bce57`). O harness agora começa com o armazenamento legado em localStorage, migra para IndexedDB criptografado e compara a mesma chave sem registrar valores sensíveis.
- [x] O smoke real sintético de recuperação em Dev passou em [run #51199201881](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51199201881): uma criação e duas consultas de recuperação confirmaram a resposta perdida; as três parcelas originais foram encontradas e a chave de idempotência permaneceu disponível após a migração local. O resultado valida somente o cenário exercitado em Dev.
- [ ] Os tenants e seis lançamentos sintéticos dos runs anteriores ainda precisam de limpeza segura: `smokefin-dev-recovery-789107d3fce7` e `smokefin-dev-recovery-d79f6f99c9c6` (três parcelas por marcador). Não remover manualmente nem ampliar o escopo da limpeza para outros dados. É necessário usar um endpoint/fluxo de exclusão autenticado que confira esses identificadores sintéticos.
- [x] A ficha complementar de contraindicações já foi integrada pelos PRs [Usuários #78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78) e [API Client #62](https://github.com/vyracare/vyracare-api-client/pull/62), e publicada em Dev, HML e produção. O contrato guarda as 13 respostas opcionais e o campo de detalhamento; o formulário exige resposta para cada pergunta e detalhamento quando alguma resposta é “Sim”.
- [x] As operações autenticadas create → edit → read da ficha passaram com pacientes sintéticos separados em Dev e HML nos runs [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731). Não houve escrita de validação em produção.


## Revalidação da ficha complementar e da promoção da API Client — 23/12/2026

- [x] A revisão atual do MFE Usuários `ac274a056c1c7c70cda04e63196101b055704349` contém o formulário agrupado em cinco seções, treze perguntas obrigatórias Sim/Não e o detalhe obrigatório quando alguma resposta é Sim. As fontes do formulário, modelo e teste são idênticas à branch `main` verificada após o merge de PR [#78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78).
- [x] O teste isolado do formulário passou: 1 suíte e 12 testes (`patient-intake-form.component.spec.ts`) em Node `26.15.1`; o teste foi executado sobre uma cópia detached para evitar o filtro do Jest a worktrees cujo caminho começa com ponto.
- [x] O MFE Usuários já estava publicado em Dev [#51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191), HML [#51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616) e produção [#51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615), sempre a partir do source SHA `ac274a056c1c7c70cda04e63196101b055704349`.
- [x] A revisão estruturada da API Client foi integrada em [#62](https://github.com/vyracare/vyracare-api-client/pull/62); os testes e builds .NET passaram no piloto [#51098462264](https://github.com/vyracare/vyracare-api-client/actions/runs/51098462264), e a primeira publicação em produção foi [#51102095308](https://github.com/vyracare/vyracare-api-client/actions/runs/51102095308).
- [x] O workflow da API Client só publicava `main`. PR [#66](https://github.com/vyracare/vyracare-api-client/pull/66), commit `a1e4b4e026757337b500b5dad5b0a49a74253140`, habilitou deploy por push a `develop`, `release`/`release/*` e `main`, preservando o mapeamento Dev → HML → produção da esteira .NET compartilhada.
- [x] A mudança foi promovida em ordem pelos PRs automáticos [#67](https://github.com/vyracare/vyracare-api-client/pull/67) e [#68](https://github.com/vyracare/vyracare-api-client/pull/68): API Client Dev [#51215621436](https://github.com/vyracare/vyracare-api-client/actions/runs/51215621436), source `ac66a3fde58bfb043b783734fca36fc3e6f6e08a`; HML [#51216269031](https://github.com/vyracare/vyracare-api-client/actions/runs/51216269031), source `e32e9449515d8e2657ee8747a1bd044c3c3e9cf8`; produção [#51217254920](https://github.com/vyracare/vyracare-api-client/actions/runs/51217254920), source `25f7f35b1600a697724b9b0e255dbb16e5c49ced`. As três execuções concluíram com sucesso.
- [x] O smoke autenticado de contraindicações em Dev e HML passou em POST, PUT e GET com as treze respostas e detalhes. A evidência contínua do workflow Mobile é Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731); a reexecução local da API também passou em Dev e HML usando somente tokens temporários em memória. Nenhuma escrita foi feita em produção.
- [x] Os nomes dos secrets de login continuam presentes nos environments `native-dev-webview`, `native-hml-webview` e `native-production-webview` do repositório Mobile. Nenhum valor foi lido, copiado ou salvo no documento.
- [ ] Os smokes locais adicionais criaram um tenant sintético em HML: owner `6b2b21055d771abf096c8749`, tenant `6b2b2109d759097a1719242f`, paciente `6b2b210f634a432600d5a49e`, e-mail `vyracare.qa.anamnese.hml.c19e58984c@example.invalid`. O smoke Dev também criou owner/tenant/paciente sintéticos, mas o harness não reteve os IDs; a busca/limpeza precisa ser restrita aos marcadores `VyraCare QA Anamnese Dev`/`VyraCare QA Sintetico Contraindicacoes DEV`. A API Client não expõe exclusão de paciente, portanto a remoção depende de um procedimento autenticado e estritamente filtrado. Não há dados reais ou registros de produção envolvidos.
- [x] Não há validação de escrita em produção. O rollout do formulário e da API em produção está comprovado pelos workflows de publicação; a validação clínica deve continuar usando contas e pacientes de teste.



## Revalidação de escrita da anamnese — 22/12/2026

- [x] PR Mobile [#58](https://github.com/vyracare/vyracare-app-mobile/pull/58) adicionou smoke manual limitado a Dev/HML e foi integrado em `main` (merge `97a4948dced7c5531f8906c03ae4302b3ffe65da`). O workflow usa os secrets existentes nos environments; nenhum valor de credencial/token foi consultado ou registrado.
- [x] Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731) passaram autenticação, CORS de POST/PUT e create/update/read dos 13 campos e detalhes.
- [ ] Os smokes criaram um paciente sintético em cada ambiente e os deixaram identificados como registros QA. A API Client não oferece endpoint de exclusão; limpeza segura requer definir e implementar um fluxo autenticado de remoção restrito ao marcador de teste. Nenhum registro de produção foi criado ou alterado.


## Revalidação de credenciais e execução financeira — 22/12/2026 (America/Sao_Paulo)

- [x] O formulário complementar solicitado permanece publicado em Dev → HML → produção, com as cinco seções, as 13 respostas Sim/Não e o campo de detalhamento; as operações autenticadas create/update/read em pacientes sintéticos passaram em Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731). Não houve escrita de validação em produção.
- [x] Os nomes das credenciais de teste existem nos environments `native-dev-webview`, `native-hml-webview` e `native-production-webview` do repositório Mobile. Os valores não foram lidos, rotacionados, copiados para o workspace ou documentados; as evidências Android autenticadas existentes continuam válidas para os fluxos que exercitaram.
- [x] O workflow financeiro de recuperação executou em Dev em [#51204868731](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51204868731), concluindo setup, OIDC, instalação e recuperação de parcelas sintéticas após resposta perdida. Esse run não comprova HML.
- [ ] A tentativa de recuperação financeira em HML [#51218049877](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51218049877) falhou antes de iniciar qualquer step: `runner_id=0`, `runner_name` vazio e `steps=[]`. Portanto não houve diagnóstico de autenticação, endpoint, gravação ou cliente; a tentativa não permite concluir que o ajuste do budget liberou o runner. Não atribuir causa mais específica sem uma mensagem de erro do GitHub.
- [ ] Falta obter uma execução do workflow Financeiro que aloque runner e complete o alvo HML, seguida dos testes integrados do formulário de recebimento/pagamento, retirada e recuperação de confirmação perdida. As flags `entrySafeCreation`, `entryTenantPolicy` e `financePendingEncryptedStorage` permanecem desligadas até esses gates passarem.
- [ ] Continuam pendentes a limpeza autenticada e restrita dos tenants, pacientes e lançamentos sintéticos já identificados nas seções anteriores; não apagar dados por consulta ampla nem usar produção para completar os smokes.
- [ ] A ficha de contraindicações está fechada como entrega de produto e promoção nos três ambientes; a pendência relacionada é somente limpeza dos registros sintéticos de validação. O checklist geral de fechamento segue aberto por Financeiro, Native Federation, .NET 11, tenancy, revisões GitHub e evidências de rollback.


## Diagnóstico do bloqueio do runner de Actions — 22/12/2026 (America/Sao_Paulo)

- [x] A segunda tentativa HML, [run #51219794130](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51219794130), também falhou antes dos steps, com `runner_id=0`. A anotação do check-run devolveu a mensagem do GitHub: o job não iniciou porque pagamentos recentes da conta falharam ou porque o limite de gastos precisa aumentar.
- [x] As políticas consultadas permitem Actions na organização e no repositório (`enabled=true`, `allowed_actions=all`); isso não descarta um bloqueio de faturamento. O budget de Actions foi configurado, mas não resolveu a falha observada.
- [ ] Para liberar novos runners, o responsável pelo faturamento precisa verificar a conta pagadora em [Billing & plans da conta](https://github.com/settings/billing/payment_information) e em [Billing & licensing da organização VyraCare](https://github.com/organizations/vyracare/settings/billing/payment_information): conferir forma de pagamento, pagamentos recusados e limite de gastos de GitHub Actions. Não publicar dados de cartão em issue, PR, chat ou logs. Depois de regularizar a cobrança/limite, repetir somente um workflow HML e confirmar que ele inicia steps antes de considerar o bloqueio resolvido.
- [ ] Até essa confirmação, manter o smoke integrado do Financeiro HML bloqueado e as flags `entrySafeCreation`, `entryTenantPolicy` e `financePendingEncryptedStorage` desligadas; os dois jobs que falharam não fizeram chamadas às APIs nem criaram novos registros.

## Revalidação da ficha de contraindicações e fechamento — 23/12/2026

### Ficha complementar de anamnese

- [x] O formulário implementa os cinco grupos e as 13 perguntas fornecidas pelo usuário, com respostas Sim/Não: alergias e sensibilidades (2), emoliente com trietanolamina (2), alta frequência (3), máscara de LED (3) e histórico dermatológico (3). O campo “Se respondeu SIM, informe qual condição, alergia, medicamento ou tratamento” é obrigatório quando pelo menos uma resposta é positiva.
- [x] O formulário permanece no MFE de pacientes e usa controles existentes do Design System; não foi criado componente macro reutilizável fora do Design System.
- [x] A API Client persiste as respostas como campos opcionais anuláveis para manter compatibilidade com pacientes antigos; update que omite o objeto não apaga os dados já guardados.
- [x] O MFE foi publicado em Dev [run #51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191), HML [run #51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616) e produção [run #51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615), todos na revisão `ac274a056c1c7c70cda04e63196101b055704349`.
- [x] A API Client foi promovida na sequência Dev [run #51215621436](https://github.com/vyracare/vyracare-api-client/actions/runs/51215621436), HML [run #51216269031](https://github.com/vyracare/vyracare-api-client/actions/runs/51216269031) e produção [run #51217254920](https://github.com/vyracare/vyracare-api-client/actions/runs/51217254920); os três workflows concluíram com sucesso.
- [x] Criação, edição e leitura autenticadas das 13 respostas e dos detalhes passaram com pacientes sintéticos em Dev [run #51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [run #51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731). Não houve escrita de paciente em produção.
- [ ] Pacientes/tenants sintéticos criados nos smokes Dev e HML ainda precisam de remoção segura, filtrada pelos marcadores e IDs descritos nas evidências anteriores. A API não expõe exclusão de paciente; não executar remoção manual ampla.

### Credenciais e smoke Android

- [x] Foram confirmados apenas os nomes dos secrets de email, senha e JWT nos environments `native-dev-webview`, `native-hml-webview` e `native-production-webview`. Nenhum valor foi lido, exportado ou copiado entre ambientes.
- [x] O smoke Android autenticado anterior de produção passou em [run #51180420169](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180420169), usando a conta de teste configurada naquele environment. Essa evidência confirma que as credenciais funcionaram naquela execução.
- [x] Os builds Native versionados do shell a partir do `main` passaram em Dev [run #51235159198](https://github.com/vyracare/vyracare-app-shell/actions/runs/51235159198), HML [run #51235159334](https://github.com/vyracare/vyracare-app-shell/actions/runs/51235159334) e produção [run #51235159006](https://github.com/vyracare/vyracare-app-shell/actions/runs/51235159006), todos no source `b12e7942a9e0db2cb144a6c40082589d426aa3ab`.
- [ ] O reteste Android de produção com o artefato shell atualizado foi despachado em [run #51236877115](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51236877115), mas o job terminou com `runner_id=0` e lista de steps vazia. Nenhuma credencial foi testada e nenhum APK foi construído. Tratar como bloqueio de execução do Actions, não como falha de login.

### Itens de fechamento ainda abertos

- [ ] Repetir smokes Android com o artefato atual depois que GitHub Actions voltar a alocar runners; executar Dev → HML → produção.
- [ ] Fechar Financeiro: a recuperação via workflow privado ainda não consegue alocar runner ([#51218049877](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51218049877), [#51219794130](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51219794130)); faltam operações de retirada e escrita pela UI/Android, compatibilidade com cliente antigo, falhas parciais/retentativas, reconciliação, cleanup e rollout das flags.
- [ ] Fechar Native Federation: vincular a promoção de OTA ao mesmo source/digest validado, impor Dev → HML → produção, configurar retenção com período aprovado e testar rollback em HML/produção com smoke após reversão.
- [ ] Fechar .NET 11: existe validação offline, mas não há piloto implantado. O piloto isolado precisa de state remoto/lock, artefato versionado, parâmetros SecureString/KMS, roles/trust OIDC, observabilidade e rollback em Dev antes de qualquer promoção. As APIs seguem no runtime gerenciado `dotnet10`.
- [ ] Fechar Tenancy: provar convite → aceite → membership → JWT renovado → autorização e negação cross-tenant em Dev/HML; confirmar paridade dos dados permitidos sem levar usuários de teste para produção.
- [ ] Restaurar uma aprovação obrigatória de deployment nos oito environments temporariamente alterados quando houver um revisor disponível. O ambiente GitHub não substitui a revisão independente de PR; o autor não pode autoaprovar.
- [x] Apple/TestFlight segue adiado conforme decisão anterior do usuário.

O checklist geral permanece **em andamento**. Esta revalidação fecha a publicação e os testes da ficha de contraindicações em Dev/HML/produção, mas não fecha as frentes acima.
## Revalidação Native OTA — proveniência e execução do CI — 23/12/2026

- [x] Builds versionados do shell Dev [#51235159198](https://github.com/vyracare/vyracare-app-shell/actions/runs/51235159198), HML [#51235159334](https://github.com/vyracare/vyracare-app-shell/actions/runs/51235159334) e produção [#51235159006](https://github.com/vyracare/vyracare-app-shell/actions/runs/51235159006) passaram a partir do mesmo source SHA `b12e7942a9e0db2cb144a6c40082589d426aa3ab`.
- [x] Read-back GitHub Actions verificou em Dev/HML o workflow de build correto, SHA, nome derivado, ID do artefato, digest, vínculo ao run e ausência de expiração. Dev: artifact `17620743613`, digest `sha256:143edea5fac77ce140b894de0b3e0e9b5f7c8a5c79f9da0253083352772c1446`; HML: artifact `17622520437`, digest `sha256:05777e718cd4d6b14cc4bc465774e8f4e35df175e87006fe5dcf157fcddd36ec`.
- [x] A PR [Mobile #59](https://github.com/vyracare/vyracare-app-mobile/pull/59) acrescenta verificação do run de origem, workflow Native específico do ambiente, branch/source SHA, artifact ID, nome esperado, digest e checksum do ZIP. O publisher continua fail-closed para produção.
- [x] Validação local da PR #59: 3 testes focados passaram com Node `24.15.0`; `actionlint` e `git diff --check` passaram.
- [ ] A PR #59 permanece aberta. Os checks remotos [run #51238557529](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51238557529) e [run #51238787538](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51238787538) falharam antes de qualquer step; os três jobs mostram `runner_id=0` e `steps=[]`. O CI não avaliou a mudança e não deve ser contado como falha do código. Não integrar por bypass enquanto os checks necessários não executarem.
- [ ] O smoke Android de produção contra o shell atualizado [#51236877115](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51236877115) também não alocou runner (`runner_id=0`, sem steps). O smoke de produção anterior [#51180420169](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51180420169) passou na revisão anterior, mas não usou a versão atual do shell.
- [ ] Aplicar e validar a publicação OTA real em Dev e HML com os artefatos vinculados acima, depois de liberar o Actions. A mudança de código ainda está apenas na PR #59.
- [ ] Implementar uma promoção de produção que exija evidência HML do mesmo source SHA, estabelecer retenção dos bundles/manifestos e testar rollback com smoke antes de desbloquear OTA Prod.

A falha recente de alocação é compatível com os bloqueios de billing/runner já vistos no Financeiro, mas a execução Mobile não trouxe anotação específica que permita atribuir uma causa mais precisa. O status do checklist permanece **em andamento**.

## Revalidação .NET 11 e bloqueio de billing Actions — 23/12/2026

- [x] O piloto isolado de Tenancy em AWS Dev foi criado com Terraform remoto e state/lock S3. O apply criou somente 11 recursos do piloto, sem alterar as APIs existentes.
- [x] O ZIP foi publicado no bucket versionado `vyracare-terraform-state-510253726006`, chave `dotnet11/dev/vyracare-dotnet11-pilot-dev/cb3c0c109d748849bf8a4c6bf900338dbac368c7b77926b214eccdd686378779.zip`, versão S3 `F3MHSYvJnlmkWKVSSaUJeFvs5h4zPgKS`; checksum lido de volta corresponde ao SHA-256 `cb3c0c109d748849bf8a4c6bf900338dbac368c7b77926b214eccdd686378779`.
- [x] Foram criados três parâmetros SecureString exclusivos de Dev (`/vyracare/dotnet11-pilot-dev/mongo`, `/jwt` e `/internal-api-key`) usando as credenciais já existentes em parâmetros de Dev. Os valores não foram exibidos. Nenhum parâmetro de HML ou produção foi alterado.
- [x] A Lambda isolada `vyracare-dotnet11-pilot-dev` está ativa em `provided.al2023`. A invocação HTTP API v2 `GET /health` pela versão/alias candidata respondeu 200 com `{"status":"ok","service":"vyracare-api-tenancy"}`; o bootstrap leu os parâmetros e iniciou a aplicação.
- [x] A versão 2 foi publicada e testada por `/health`, o alias foi revertido para a versão 1 e `/health` respondeu 200 novamente. Nenhum endpoint de negócio, API Gateway existente ou dado de paciente foi usado.
- [x] O PR de infraestrutura [.NET 11 #53](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53) foi marcado pronto para revisão. O workflow real [#51246572435](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51246572435) passou em todos os passos. O plano remoto com override do alias para versão `1` não indicou mudanças.
- [x] O PR de Tenancy [#55](https://github.com/vyracare/vyracare-api-tenancy/pull/55) inclui workflow de validação sem deploy para .NET `11.0.101` e PRs para `main`; os 28 testes locais do candidato passaram.
- [ ] O CI do PR #55 [run #51247409004](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51247409004) e o reteste da Mobile [run #51238787538](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51238787538) foram bloqueados antes de executar steps. A anotação do GitHub diz que pagamentos recentes falharam ou que o limite de gasto precisa ser aumentado; jobs têm `runner_id=0`. Não é falha de compilação nem de login.
- [ ] A mesma anotação de billing aparece no workflow financeiro [run #51219794130](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51219794130). Para retomar CI nesses repositórios privados, é necessário resolver a cobrança/limite em GitHub **Settings → Billing & plans** da conta que paga Actions; elevar somente o orçamento da organização não remove uma cobrança recusada na conta pagadora.
- [ ] O PR #53 ainda depende de aprovação independente e merge. Até isso ocorrer, a configuração principal do Terraform não inclui o novo override explícito de rollback.
- [ ] O PR #55 ainda depende de CI executado e aprovação independente; Tenancy continua no piloto, sem integração em `main`.
- [ ] A role OIDC do piloto existe, restrita ao repo `vyracare/vyracare-api-tenancy`, `refs/heads/develop` e environment `dotnet11-dev-pilot`; esse GitHub Environment ainda não existe. Também falta workflow de implantação que use a role, com os gates e observabilidade definidos.
- [ ] O health do piloto não comprova autenticação, autorização, isolamento de tenant, operações, telemetria completa nem recuperação de falhas. Não promover para HML/produção nem considerar a migração das seis APIs concluída.

**Status geral continua em andamento.** O piloto .NET 11 está implantado e tem health/rollback básico observado em Dev; falta destravar Actions Billing, completar CI e revisão, criar/configurar a integração OIDC de deploy e testar os fluxos autenticados antes de qualquer promoção.
## Pré-piloto: revalidação .NET 11 sobre as fontes atuais — 23/12/2026

> Este registro captura o estado antes da implantação isolada feita mais tarde no mesmo dia. As linhas que afirmam ausência de recursos AWS são históricas; a situação atual está na “Matriz de fechamento” ao final.

- [x] Em worktrees descartáveis baseados no `main` atual, com somente os arquivos de projeto/teste e `global.json` retargetados no worktree para o piloto, os testes .NET 11 passaram: Authentication 51; Appointments 7; Client 17; Proceedings 11; Finance 45 (8 testes de integração Mongo ignorados por exigirem serviço); Tenancy 28. Bases: Auth `f020c798eb614990413c730a66d0348d3a396416`, Appointments `29ac2458617474ee98f35fe34097d5684817713f`, Client `25f7f35b1600a697724b9b0e255dbb16e5c49ced`, Proceedings `70c2988fa4ff3675499ec9a61ef2272f4843fb8c`, Finance `1e7e9b8ab9ef201bad95848a637f318206f96288`, Tenancy `966eccbb293d500b811ecd0b5abd074f0dcdf1b9`. SDK `11.0.101`; pacote runtime `11.0.1`.
- [x] A API Tenancy do `main` foi publicada localmente como self-contained `linux-x64` e passou o validador de staging do root piloto: 369 arquivos, 159.862.156 bytes descompactados, zero links simbólicos e nenhum `appsettings*.json` copiado.
- [x] O ZIP candidato foi verificado por CRC e inventário, abaixo do limite descompactado de 250 MiB, com `bootstrap` executável (`0755`), 369 entradas e 67.769.419 bytes compactados. SHA-256 `cb3c0c109d748849bf8a4c6bf900338dbac368c7b77926b214eccdd686378779`. Artefato permanece local em `%TEMP%`; não foi enviado à AWS.
- [x] Inventário AWS read-only em `us-east-1`: a identidade ativa é `local_aws_user`; não há Lambda `vyracare-dotnet11-pilot*`, roles com esse prefixo nem parâmetros com prefixo `/vyracare/dotnet11-pilot-`. O bucket de state `vyracare-terraform-state-510253726006` existe, tem versionamento ligado, bloqueio de acesso público e SSE-S3 AES256. O provider GitHub OIDC da conta existe.
- [x] Existem metadados de parâmetros SecureString separados para Mongo e JWT de Dev/HML/Prod e para a chave interna de Tenancy dos três ambientes. Foram consultados apenas nomes, tipo e KMS key ID; nenhum valor foi lido. A existência desses parâmetros não prova que o role candidato consiga lê-los nem que um piloto esteja implantado.
- [ ] Ainda não existe artefato em S3, role de execução/deploy, workflow de implantação do piloto nem versão/alias Lambda candidato. Não houve `terraform apply`, upload, invocação, escrita de dados ou alteração das seis APIs em `main`.
- [ ] Para concluir o piloto Dev, validar o backend/lock Terraform, publicar o ZIP com versionamento e digest, restringir IAM/OIDC e o GitHub Environment, implantar somente a Lambda isolada, testar startup/health, autorização, isolamento, logs e rollback. Só depois avaliar HML e Prod na ordem Dev → HML → Prod.

Os testes locais são evidência de compatibilidade do código-fonte com o SDK e runtime .NET 11; não substituem execução em Lambda nem validação de operação nos ambientes. O checklist geral segue **em andamento**.

## Matriz de fechamento — estado confirmado em 23/12/2026

### Feito nesta sequência

- [x] Formulário complementar de anamnese com 13 perguntas e persistência foi promovido a Dev → HML → produção; CRUD autenticado passou com dados sintéticos em Dev/HML.
- [x] Compatibilidade local temporária .NET 11 verificada nas seis APIs, com os resultados e limitações acima.
- [x] Piloto .NET 11 isolado em Dev criado; health 200 e rollback básico do alias observados.
- [x] CI da infraestrutura rollback [#51246572435](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51246572435) passou e o PR #53 está pronto para revisão.
- [x] O bloqueio real de Actions foi identificado por anotação: falha de cobrança recente ou limite de gasto insuficiente na conta pagadora.

### Ainda pendente

- [ ] Usuário corrigir a forma de pagamento/pagamento recusado ou o limite na conta que paga GitHub Actions em **Settings → Billing & plans**; os limites de orçamento vistos na organização não eliminam a anotação de cobrança da conta.
- [ ] Depois do desbloqueio, repetir a validação remota .NET 11 de Tenancy, CI do Mobile #59 e Financeiro; exigir steps concluídos e resultados de teste reais.
- [x] O PR Tenancy #55 já foi integrado; [ ] ainda falta aprovação independente e merge do PR #53. Não fazer bypass da revisão requerida.
- [ ] Configurar o GitHub Environment `dotnet11-dev-pilot`, regras de revisão necessárias e workflow OIDC de deploy; executar CI/deploy fail-closed e validar autorização/isolamento de Tenancy no piloto.
- [ ] Fechar Financeiro: escrita/retirada pela UI e Android, cliente antigo, idempotência, falhas parciais/confirmação perdida, reconciliação, recuperação/rollback e rollout gradual das flags.
- [ ] Fechar Native Federation: CI real da PR #59, publicação imutável OTA Dev → HML → produção, mesma proveniência/digest, retenção, rollback e smoke Android autenticado com shell atual.
- [ ] Concluir a migração das seis APIs para .NET 11 somente depois do piloto e gates; rodar testes/integrations, atualizar esteiras/runtime/observabilidade/rollback e promover Dev → HML → produção.
- [ ] Validar fluxo de convite → aceite → membership → JWT renovado → autorização e negação cross-tenant em Dev/HML.
- [ ] Remover de modo seletivo os pacientes/tenants sintéticos de Dev/HML; falta endpoint seguro de exclusão, então não fazer limpeza ampla nem direta no banco sem procedimento auditável.
- [ ] Restaurar uma aprovação obrigatória nos oito GitHub Environments temporariamente alterados, após revisão independente da configuração final.
- [x] Apple/TestFlight continua adiado conforme decisão anterior.

A conclusão total permanece bloqueada principalmente pelo billing de Actions e por gates de CI/revisão ainda não executados. Não houve promoção .NET 11, Native OTA ou Financeiro para HML/produção nesta etapa.

### Ação necessária para desbloquear GitHub Actions

1. No GitHub, clique no avatar e selecione a conta que paga o uso: conta pessoal `lenin123` ou a organização `vyracare`.
2. Abra **Settings → Billing & Licensing → Payment information** e confira a forma de pagamento. Se houver pagamento recusado, atualize o cartão/PayPal e conclua a cobrança pendente; depois confira **Payment history**.
3. Confira também **Budgets and alerts → Actions** na mesma conta pagadora. O orçamento da organização não substitui uma cobrança recusada ou um bloqueio de billing da conta pessoal.
4. Se pagamento e método estiverem normais mas os jobs continuarem bloqueados, abra chamado no GitHub Support para revisão do bloqueio de billing.
5. Quando o GitHub liberar a conta, rerode os workflows dos PRs #55, #59 e Financeiro. O desbloqueio após pagamento aprovado pode levar até 24 horas.

Não compartilhar dados de cartão, tokens ou senhas no chat.
### Revisores dos oito environments — rechecagem read-only de 23/12/2026

- [x] A API confirmou que os oito environments continuam somente com a regra `branch_policy` e nenhum `required_reviewers`.
- [x] A organização `vyracare` está no plano Free. Os environments de dashboard, user, profile, proceedings e infra são de repositórios públicos; `vyracare-app-finance-mfe/production` e `vyracare-app-mobile/production` são privados.
- [ ] Para os seis environments públicos, restaurar `lenin123` como único revisor obrigatório quando os gates funcionais forem fechados.
- [ ] Para os dois environments privados, a proteção `required_reviewers` não está disponível nos planos Free/Pro/Team segundo a documentação do GitHub. Será necessário adotar um plano que habilite a regra em repo privado (Enterprise Cloud) ou decidir um gate alternativo de publicação. Não alterar a visibilidade dos repositórios para contornar isso.
### Compatibilidade do release .NET 11 — 23/12/2026

- [x] A reauditoria confirmou que `publish.yml` da API Tenancy chama o CD genérico sem informar `lambda-runtime-mode`; o default atual é `managed-dotnet10` e o workflow instala SDK `10.0.405`.
- [x] A PR Tenancy #55 alterou o projeto para `net11.0` e foi integrada em `main` no commit `ebdd0164b41520faf4cb6c6afcb942a99683b315`. A antiga validação remota do PR não iniciou por billing; o `PUBLISH` de main #51259438744 também falhou antes dos steps e não fez deploy.
- [x] Pós-merge, restore da API/testes com NuGet audit, 28 testes e publish local `linux-x64` passaram usando SDK temporário `11.0.101`; isso não substitui o CI GitHub nem prova runtime de Lambda. Detalhes em [`dotnet11-tenancy-local-validation-2026-12-23.md`](dotnet11-tenancy-local-validation-2026-12-23.md).
- [ ] Criar e validar o workflow de deploy do piloto em Dev, com GitHub Environment `dotnet11-dev-pilot` ou subject OIDC exato de branch, artefato imutável, health, logs e rollback; só depois habilitar o caminho .NET 11 para Tenancy.
- [ ] Não retargetar as outras cinco APIs nem promover Tenancy .NET 11 até o CI remoto, trust OIDC, piloto AWS, smoke autenticado e rollback serem aprovados.
### Revisão independente dos PRs atuais — 23/12/2026

- [x] A consulta do GitHub confirmou que os PRs #53, #55 e #348 foram abertos pela conta `lenin123`; o PR #53 está com `REVIEW_REQUIRED`.
- [x] A organização tem um único membro. GitHub não permite que o autor aprove o próprio PR.
- [ ] Para integrar o PR #53, adicionar/usar uma conta revisora independente com acesso de leitura ao repositório e obter a aprovação. `lenin123` pode continuar sendo o aprovador de deployments quando permitido pelo plano, mas não pode aprovar os PRs que ele próprio abriu.
### Viabilidade do environment OIDC do piloto — 23/12/2026

- [x] A API do GitHub confirmou que `vyracare-api-tenancy` é privado e que a organização está no plano Free; `dotnet11-dev-pilot` não existe.
- [x] A role AWS atual confia em `repo:vyracare/vyracare-api-tenancy:environment:dotnet11-dev-pilot`, então ela não pode ser assumida por uma esteira enquanto esse environment não puder ser criado.
- [ ] Para o piloto Dev, escolher entre habilitar um plano que permita Environments nesse repositório ou trocar a trust policy para um subject OIDC limitado à branch exata do piloto e usar uma variável/secret de repositório para o ARN da role. Não deixar trust ampla por organização/repositório.
- [ ] Para approval gates dentro de environments privados, a documentação do GitHub restringe `required_reviewers` fora de GitHub Enterprise Cloud. A organização precisa de plano compatível ou de um gate alternativo; o orçamento de Actions não altera essa capacidade.

## Revalidação de fechamento — 23/12/2026

### Concluído nesta interação

- [x] O shell PR [#220](https://github.com/vyracare/vyracare-app-shell/pull/220) corrigiu a validação dual-format (alvo `build-webpack:dev` e caminho de saída explícito), integrado apenas em `experiment/native-five-remote-ci` no commit `eccf5cd6d928ad3d4fdc85d1389a037ca394e01c`.
- [x] O run [#51259077369](https://github.com/vyracare/vyracare-app-shell/actions/runs/51259077369) passou build/proveniência dos cinco Native e dos cinco Webpack remotes, planos locais versionados de Dev e smoke Chromium nos dois formatos. `upload_artifact=false`: não houve retenção, upload, deploy ou promoção.
- [x] A documentação do dual-format foi integrada pelo spec PR [#351](https://github.com/vyracare/vyracare-spec-driven/pull/351), merge `80ede734ad99fa609132f9a15d8b58f42d59bf99`.
- [x] O PR Tenancy [#55](https://github.com/vyracare/vyracare-api-tenancy/pull/55) foi integrado em `main` no commit `ebdd0164b41520faf4cb6c6afcb942a99683b315`. Com SDK temporário 11.0.101, restore com NuGet audit, 28 testes e publish local `linux-x64` passaram; um aviso xUnit2031 continua pendente e nenhum deploy AWS ocorreu.
- [x] A ficha complementar de anamnese com 13 perguntas já está em Dev, HML e produção, com create/update/read autenticado sintético em Dev e HML; segue pendente apenas a remoção segura dos registros sintéticos identificados em evidências anteriores.
- [x] Os nomes de email, senha e JWT de teste existem nos três GitHub Environments Mobile. Valores não foram lidos; não foi necessário criar usuário nem copiar credenciais entre ambientes.

### Pendências após a revalidação

- [ ] Desbloquear billing/runner: Tenancy #51247409004 tentativa 3, validação manual Tenancy #51262910265, Mobile #51238787538 tentativa 5 e smoke autenticado Dev #51260768995 falharam antes de qualquer step com o aviso de pagamento/limite. O budget organizacional Actions mostra US$ 0/10, mas a conta pagadora e budgets aplicáveis ainda precisam ser verificados; seguir [_bmad-output/implementation-artifacts/github-actions-billing-recheck-2026-12-23.md](github-actions-billing-recheck-2026-12-23.md).
- [ ] Obter revisão independente do PR Infra [#53](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53), aplicar trust OIDC mínima e provar `AssumeRoleWithWebIdentity`; sem isso não há deploy real .NET 11.
- [ ] O `PUBLISH` atual do Tenancy usa o CD genérico com SDK 10.0.404, incompatível com `main` em SDK 11.0.101/`net11.0`. Criar esteira .NET 11 com OIDC antes de publicar; o run #51259438744 foi bloqueado antes dos steps e não deployou.
- [ ] Executar piloto .NET 11 em Lambda e validar as seis APIs, autorização, isolamento, integração real e rollback; só então promover Dev → HML → produção. PR #55 integrado e validação local não provam runtime/deploy AWS.
- [ ] Financeiro: validar cliente e API autenticados, retirada e demais operações pela UI/WebView, replay/conflito/idempotência, isolamento, falhas parciais, reconciliação, compatibilidade, recuperação/rollback e rollout das flags em Dev → HML → produção.
- [ ] Native Federation: levar o conjunto aprovado ao branch de entrega, substituir os pins históricos, criar artifact imutável/retido, validar upload/promote OIDC e cache em Dev → HML → produção, executar Android autenticado e provar rollback.
- [ ] Tenancy: validar convite → aceite → membership → JWT renovado e negação cross-tenant nos ambientes, após CI remoto.
- [ ] Remover apenas os dados sintéticos identificados de Dev/HML por procedimento auditável; não fazer exclusão ampla nem tocar em registros reais.
- [ ] Restaurar aprovação obrigatória de deployment onde o plano permite; environments privados requerem plano compatível ou gate alternativo. PR #53 precisa de revisor independente, pois `lenin123` é autor e não pode autoaprovar.
- [x] Apple/TestFlight permanece adiado.

O checklist geral continua **em andamento**. O smoke Chromium dual-format e os testes locais .NET 11 avançaram; billing e revisão independente continuam bloqueando CI autenticado e promoções.

## Smoke financeiro UI/API — 23/12/2026

- [x] Corrigido o teste vazio `experiments/finance-entry/entry-backend.test.cjs`; ele agora percorre o formulário Angular e a API Finance sintética. O achado e o resultado estão em [`finance-ui-api-integrated-browser-smoke-2026-12-23.md`](finance-ui-api-integrated-browser-smoke-2026-12-23.md).
- [x] No teste local descartável, Retirada em dinheiro, Pró-labore via Pix e Compra de produtos chegaram à API com bearer sintético, idempotency keys e header v2. Duas receberam HTTP 201; a terceira teve resposta 502 simulada pós-commit e foi recuperada pelo recibo original sem duplicar POST. A leitura confirmou os três registros e o Mongo foi removido depois.
- [x] PR [Finance MFE #134](https://github.com/vyracare/vyracare-app-finance-mfe/pull/134) foi criado com essa correção. No head atual, os workflows [#51271045008](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51271045008) e [#51271035992](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51271035992) falharam antes de qualquer step (`steps=[]`); não executaram o teste novo. Repetir depois de liberar Actions.
- [ ] Financeiro ainda precisa repetir essa validação nos checks remotos, testar desconexão real/reload, falhas parciais, retry/reconciliação, cliente antigo, isolamento por tenant, navegador/Android autenticados e rollback antes do rollout das flags Dev → HML → produção.

O estado geral não muda para concluído. Permanecem pendentes os gates remotos, publicação e rollback Native, piloto Lambda .NET 11, fluxos de convite/tenancy, limpeza auditável de registros sintéticos e restauração das revisões dos environments.

## Revalidação de PRs Native e Finance — 23/12/2026

### Native Federation

- [x] Os PRs do shell [#214](https://github.com/vyracare/vyracare-app-shell/pull/214) e [#215](https://github.com/vyracare/vyracare-app-shell/pull/215) foram integrados em `develop` pelo merge commit `85727069d3324f15146ecb52dfc624fae4dab254`. Eles habilitam builds imutáveis do shell em branches de release e `workflow_dispatch`; o escopo não inclui upload, promoção ou deploy.
- [x] A comparação de histórico mostrou que os PRs [#217](https://github.com/vyracare/vyracare-app-shell/pull/217) e [#219](https://github.com/vyracare/vyracare-app-shell/pull/219) pertenciam ao piloto experimental, não a `develop`. Foram retargetados para `experiment/native-five-remote-ci` e integrados lá; os detalhes atualizados aparecem na seção de 23/12 ao final deste checklist.
- [x] As correções do piloto foram integradas e o build versionado do conjunto atual foi validado em Chromium; o artefato foi armazenado no GitHub Actions com retenção de 30 dias.
- [ ] Para a branch experimental, o pacote do piloto ainda não foi enviado a storage/CDN. Os releases principais atuais já estão publicados; permanecem pendentes prova recente da sequência de promoção, lifecycle de releases, smokes autenticados e rollback executado pelo caminho Native aprovado.

### Financeiro

- [x] A execução local sintética do PR [Finance #134](https://github.com/vyracare/vyracare-app-finance-mfe/pull/134) passou 1/1, incluindo recuperação de confirmação perdida pelo recibo idempotente, sem segundo POST.
- [ ] Os checks remotos do PR #134 não foram executados: os runs [#51271045008](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51271045008) e [#51271035992](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51271035992) falharam antes do primeiro step por bloqueio de pagamento/limite de GitHub Actions. Não integrar o PR com base apenas no teste local.
- [ ] Para avançar, corrigir o bloqueio na conta pagadora de GitHub Actions e repetir os checks; depois validar os cenários autenticados de ambiente, Android, isolamento, compatibilidade e rollback antes de promover flags Dev → HML → produção.

### Evidência de governança

- [x] O PR desta atualização documental está limpo para merge segundo a API do GitHub. A aprovação independente e a execução remota de workflows seguem sujeitas às limitações já registradas acima.
- [ ] O checklist geral permanece em andamento; esta revalidação não declara fechamento de Native Federation ou Financeiro.

## Native Federation — PRs do piloto corrigidos e integrados — 23/12/2026

- [x] O PR [#217](https://github.com/vyracare/vyracare-app-shell/pull/217) foi retargetado de `develop` para `experiment/native-five-remote-ci` e integrado no commit `4910c04d7eab902fb4ae1d2ca321f9ec7819c80a`. A mudança configura refs existentes para os cinco MFEs e adiciona cobertura ao auditor de source refs.
- [x] O PR [#219](https://github.com/vyracare/vyracare-app-shell/pull/219) foi integrado na mesma branch experimental, no commit `221028b57f0461900965796a84771f4d521b3656`, alinhando a validação do empacotador ao mapa Dashboard `develop` e demais MFEs `main`.
- [x] Os checks de Angular build/test e testes de pacote passaram em #217 (runs [#51254284887](https://github.com/vyracare/vyracare-app-shell/actions/runs/51254284887), [#51254292522](https://github.com/vyracare/vyracare-app-shell/actions/runs/51254292522), [#51254292690](https://github.com/vyracare/vyracare-app-shell/actions/runs/51254292690)) e #219 (runs [#51255515954](https://github.com/vyracare/vyracare-app-shell/actions/runs/51255515954), [#51255523615](https://github.com/vyracare/vyracare-app-shell/actions/runs/51255523615)). Jobs de captura/build agregado ficaram skipped por serem manuais, portanto esses merges não produziram, publicaram ou promoveram artefatos.
- [x] O PR de documentação [#356](https://github.com/vyracare/vyracare-spec-driven/pull/356) foi integrado em `main` no merge `0e3fd622ab853c3fc9c35328074a90f9bde76763`, registrando o smoke integrado de Finance e a situação anterior de PRs Native.
- [ ] Isso fecha correções de código somente no piloto experimental. Os releases principais estão publicados; ainda faltam smoke web/Android autenticado, prova da promoção sequencial, lifecycle de releases e rollback Native real verificado em Dev → HML → produção.
- [ ] A publicação do PR Finance #134 continua aguardando checks remotos. Runs #51271045008 e #51271035992 foram bloqueados antes do primeiro step por billing/limite de GitHub Actions; o teste local sintético aprovado não substitui esses checks.

O checklist geral continua **em andamento**. Os PRs de correção Native foram integrados somente ao branch de piloto; nenhum novo deploy foi iniciado por esta atualização.

## Native Federation — build e artefato do piloto — 23/12/2026

- [x] O workflow manual Native [#51273749547](https://github.com/vyracare/vyracare-app-shell/actions/runs/51273749547) capturou duas vezes os source heads dos cinco MFEs, compilou os bundles Native, validou proveniência/hashes e exercitou os cinco remotes em Chromium. O workflow terminou com sucesso; upload ficou desligado nesse primeiro run.
- [x] A repetição [#51274465970](https://github.com/vyracare/vyracare-app-shell/actions/runs/51274465970) terminou com sucesso e armazenou o artefato GitHub Actions `native-five-current-sources-51274465970`, 8.378.922 bytes, com `retention-days: 30`, até 22/01/2027. O artifact contém os bundles Native e o manifest versionado do build.
- [x] Os workflows executaram a etapa de smoke Chromium Native. O plano opcional dual e o smoke dos remotes Webpack foram desligados explicitamente; a etapa de upload foi para o artifact do próprio run, não para S3/CloudFront.
- [ ] O artifact deste piloto não foi enviado aos buckets de release; ele não substitui nem altera os releases principais já publicados nos três ambientes.
- [ ] O artifact do GitHub expira após 30 dias e serve como evidência/pacote de piloto; ainda falta retenção durável e política de lifecycle/expiração dos releases no storage de cada ambiente.

O resultado confirma o pipeline de build e validação do piloto, mas não altera os ambientes publicados nem fecha a entrega Native Federation.

## Smoke web autenticado e secrets dos ambientes — 23/12/2026

- [x] A listagem protegida do GitHub Actions confirmou que os nomes `NATIVE_DEV_TEST_EMAIL`, `NATIVE_DEV_TEST_PASSWORD`, `NATIVE_DEV_TEST_JWT`, `NATIVE_HML_TEST_EMAIL`, `NATIVE_HML_TEST_PASSWORD`, `NATIVE_HML_TEST_JWT`, `NATIVE_PRODUCTION_TEST_EMAIL`, `NATIVE_PRODUCTION_TEST_PASSWORD` e `NATIVE_PRODUCTION_TEST_JWT` existem nos environments correspondentes. Os valores não foram lidos, exibidos, copiados ou alterados.
- [x] O workflow Native web smoke usa os secrets de email/senha para renovar a sessão e valida os cinco remotes via Chromium. O script de rotas limita chamadas autenticadas de negócio a GET; essa validação não grava dados financeiros ou de pacientes.
- [x] A tentativa Dev [#51275649979](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51275649979) falhou antes de iniciar qualquer step. A anotação do GitHub Check [#158390758779](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51275649979/job/158390758779) informa bloqueio de pagamentos recentes ou limite de uso. Não houve login nem chamadas à aplicação; portanto, não é evidência de credencial inválida ou falha do endpoint.
- [ ] Os smokes web HML e produção não foram iniciados porque o runner parou no mesmo bloqueio antes dos steps em Dev. Repetir a sequência Dev → HML → produção depois de corrigir billing/limite; os valores secretos continuam sem validação.
- [ ] O smoke web autenticado dos cinco MFEs e os smokes Android continuam sendo controles separados. A presença de secrets não substitui o resultado de execução e não prova que o APK instalado recebeu a versão publicada.

O checklist permanece **em andamento**. A única nova tentativa web autenticada parou no provisionamento do runner; o smoke Native de build em Chromium continua verde e isolado, sem efeitos nos ambientes.

## Native Federation — validação dual-format — 23/12/2026

- [x] O workflow [#51276303852](https://github.com/vyracare/vyracare-app-shell/actions/runs/51276303852) passou em 5m12s com `plan_dual_release=true` e `upload_artifact=false`. Capturou as refs dos cinco MFEs, compilou Native e Webpack, validou o plano de publicação versionado de Dev e exercitou ambos os conjuntos de cinco remotes em Chromium.
- [x] Esta evidência complementa o artifact Native do run #51274465970: a revisão atual valida dual-format, enquanto o artifact separado contém somente os bundles Native. Não foi feito upload ao storage/CDN nem promoção.
- [ ] Smokes autenticados web e Android em Dev/HML/produção, prova da promoção sequencial, retenção/lifecycle de releases e rollback Native com verificação continuam pendentes; a tentativa web Dev #51275649979 foi bloqueada antes do primeiro step pelo billing/limite do Actions.

O checklist segue **em andamento**. O piloto comprovou build Native e Webpack e smoke Chromium, sem alterar os ambientes.

## Auditoria somente leitura dos releases Native publicados — 23/12/2026

- [x] Usando a identidade AWS atual somente para leitura, foram obtidos os 15 objetos `pointers/{dev,hml,production}/current.json`, um para cada bucket Native de cinco MFEs em três ambientes.
- [x] Os cinco source SHAs atuais são iguais entre Dev, HML e produção: Dashboard `da0317f38f39d8f4f471597c77bf8633abc1eb97`; Usuários `ac274a056c1c7c70cda04e63196101b055704349`; Perfil `a2b5242d8aae606444f2f4441a088f48e9fbde7c`; Atendimentos `52c0acc2179069e10bd4e74565baf467f78cfa19`; Financeiro `eba945250afba3f3a1f20a27ef9dad4b5dcee538`.
- [x] Os 15 `native/remoteEntry.json` apontados responderam HTTP 200. Todos retornaram `Cache-Control: public, max-age=86400, immutable`.
- [x] Todos os 15 objetos `current.json` têm versões S3 anteriores; a versão anterior mais recente de cada um pôde ser lida por version ID e seu `nativeEntry` respondeu HTTP 200. Isso identifica candidatos acessíveis para rollback, mas não comprova uma reversão executada.
- [ ] Os 15 buckets continuam sem lifecycle (`GetBucketLifecycleConfiguration` retornou `NoSuchLifecycleConfiguration`). É necessária uma política que retenha os releases atuais e rollback candidates sem expirar a versão ainda apontada.
- [ ] Não encontrei workflow de rollback Native nos seis repositórios. O workflow `ROLLBACK MANUAL` do shell ainda chama o rollback genérico de bundles Webpack/CloudFront; não deve ser usado para os pointers Native. Criar/validar o rollback Native via OIDC e executar rollback + restauração controlados, começando em Dev.

Este read-back confirma versões Native publicadas e equalizadas, além de artefatos anteriores acessíveis. A promoção sequencial e o rollback operacional continuam sem prova; nenhum pointer foi alterado durante esta auditoria.

## Confirmação da ficha complementar e rechecagem do runner autenticado — 23/12/2026

### Ficha complementar de anamnese

- [x] As 13 perguntas e os cinco grupos da solicitação correspondem ao texto implementado no MFE Usuários: alergias/sensibilidades, emoliente com trietanolamina, alta frequência, máscara de LED e histórico dermatológico. O campo de detalhes é exibido e obrigatório quando alguma resposta é Sim.
- [x] O MFE foi publicado nos três ambientes a partir do SHA `ac274a056c1c7c70cda04e63196101b055704349`: Dev [#51128649191](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51128649191), HML [#51129676616](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51129676616) e produção [#51130789615](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51130789615), todos concluídos com sucesso.
- [x] O contrato API e a persistência Mongo estão incluídos na promoção do API Client: PR [#64](https://github.com/vyracare/vyracare-api-client/pull/64), build/publicação `PUBLISH` main [#51217254920](https://github.com/vyracare/vyracare-api-client/actions/runs/51217254920), com conclusão de sucesso. A leitura AWS `list-functions` observou as funções `vyracare-api-client-dev`, `vyracare-api-client-hml` e `vyracare-api-client` atualizadas em 23/12/2026 01:12, 01:17 e 01:21 UTC, respectivamente.
- [x] Create/update/read autenticado com paciente sintético já passou em Dev [#51201283342](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201283342) e HML [#51201399731](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51201399731). Não foram feitos writes de validação em produção.

### Secrets e smoke autenticado

- [x] Os nomes de secrets de e-mail, senha e JWT estão cadastrados nos environments Mobile `native-dev-webview`, `native-hml-webview` e `native-production-webview`. Os valores não foram lidos, enviados, criados nem alterados. Portanto, não há passo de configuração de secrets pendente.
- [x] A reexecução Dev [#51280878873](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51280878873) falhou antes de alocar runner ou executar steps. A anotação continua sendo: pagamentos recentes recusados ou limite de gasto; nenhum login foi tentado e a validade dos tokens não foi avaliada.
- [ ] HML e produção ainda não foram executados nessa sequência. O smoke Android WebView autenticado também não foi executado; não há ADB instalado no caminho padrão do computador. Esses itens dependem de runner Actions funcional para seguir Dev → HML → produção.
- [ ] Regularizar o billing da conta pagadora, conferir Payment information e Payment history tanto na conta pessoal que paga quanto na organização `vyracare`. O budget Actions de US$ 10 foi configurado, mas o aviso de pagamento ainda bloqueia jobs. Se não houver pendência visível após verificar os dois escopos, abrir chamado no GitHub Support para revisar o bloqueio da conta.

Referências oficiais: [desbloquear conta por problema de billing](https://docs.github.com/en/billing/how-tos/troubleshooting/locked-account) e [billing de GitHub Actions](https://docs.github.com/en/billing/concepts/product-billing/github-actions).

O checklist geral permanece **em andamento**. A ficha já está implantada; o bloqueio de billing ainda impede os smokes web/Android autenticados mais recentes.

## Native Dev — transição estreita dos pins OIDC — 23/12/2026

- [x] O PR Infra Angular [#46](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/46) foi integrado no branch experimental `experiment/native-dev-release-role-contract-20261216`, merge `f30f4adf287a355b4b2f690bf26853ad94573f75`.
- [x] No branch experimental, o trust do piloto aceita somente os pins anterior observado e atual `5e19c0bd18aa11962b035a6d1c3fedd9dd89d8b0`; o trust de `main` é uma declaração separada que continua limitada ao pin atual. `StringEquals`, audience, subject, environment, branch e papéis distintos de upload/promoção são preservados.
- [x] Os testes locais dos contratos de plano/trust passaram: `plan-dev-release-roles.test.cjs`, `plan-dev-remaining-release-roles.test.cjs` e `release-iam-design.test.cjs` — 18/18 em Node 25.2.1.
- [ ] Nenhum apply Terraform/IAM nem `AssumeRoleWithWebIdentity` real ocorreu com este merge. A alteração está apenas no branch experimental; ainda é preciso validar o workflow OIDC de Dev após liberar Actions, comparar claims reais e só então aplicar pela esteira autorizada.
- [ ] Esta transição de trust não cria rollback Native nem lifecycle de S3; esses itens continuam pendentes na seção de auditoria dos 15 buckets.

O resultado fecha uma correção de contrato IAM no código do piloto, não uma mudança efetiva de permissões AWS nem uma promoção de artefatos.


## Native OTA — validação local de proveniência — 23/12/2026

- [x] Na PR Mobile [#59](https://github.com/vyracare/vyracare-app-mobile/pull/59), o teste local `test/ota-publication-policy.test.mjs` passou 3/3 em Node 25.2.1. Ele cobre publicação Dev/HML, bloqueio para produção e binding entre artifact versionado e ambiente selecionado.
- [x] A PR modifica somente o workflow de publicação web update e a política/testes da OTA. O teste local não publica nem altera o app distribuído.
- [ ] Os checks remotos Mobile CI Android, iOS e contract do run [#51238787538](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51238787538) terminaram antes de iniciar runner (`runner_name` vazio e `steps=[]`). Eles não executaram os testes da PR e não comprovam aprovação remota.
- [ ] A PR #59 permanece aberta e instável até a CI remota executar. Não fazer merge nem publicar OTA baseado somente no teste local; após resolver billing, repetir os checks e validar Dev → HML antes de qualquer distribuição.

A falha remota está separada da aprovação local: o comportamento da política passou localmente, mas ainda falta evidência de CI hospedada.

## Native Dev — preservação do publisher main — 23/12/2026

- [x] A reauditoria encontrou que os cinco workflows Native Dev em `main` chamam os reusable workflows de upload/promoção no SHA `5e19c0bd18aa11962b035a6d1c3fedd9dd89d8b0`. Quatro roles também tinham uma declaração distinta para `refs/heads/main` no pin atual.
- [x] O plano Terraform original da transição #46 teria substituído as duas declarações por uma regra experimental, removendo o trust de `main`. Nenhuma alteração foi aplicada à AWS.
- [x] A correção [Infra Angular #59](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/59) foi integrada ao branch experimental em `51eb8698756bb0ae9aa8144e02bb2a763dca8047`. A função geradora e o contrato Terraform mantêm a allowlist de pins anterior/atual apenas na branch experimental e preservam `main` em uma declaração separada no pin atual.
- [x] Testes locais: 18/18 passaram. O plano lido do backend remoto `native-federation/dev/remaining-release-roles/terraform.tfstate` mostrou 0 criações, 8 atualizações no lugar e 0 exclusões; cada uma das oito roles conserva explicitamente o statement de `main`.
- [x] A suíte local estendida passou 44/44 nos seis arquivos de planejamento, trust, preflight, upload e promoção. `promote.test.cjs` simulou criação, promoção e retorno ao release anterior com ETag condicional, rejeição de ETag desatualizado, rejeição de conteúdo inválido e revisão distinta do ponteiro.
- [ ] Nenhum `terraform apply` ou `AssumeRoleWithWebIdentity` real foi executado. Depois de liberar Actions, validar o workflow experimental real e claims OIDC, então aplicar pela esteira autorizada e conferir as oito roles novamente.
- [ ] O rollback comprovado é somente uma simulação local do helper. Ainda não existe workflow de rollback Native validado nos ambientes nem teste real de disponibilidade do release anterior via CDN; lifecycle/retention S3 também permanece pendente.

Evidências e limites desta correção estão em [native-oidc-main-preservation-2026-12-23.md](native-oidc-main-preservation-2026-12-23.md).

## Reauditoria do armazenamento financeiro de recebimentos — 23/12/2026

- [x] Builds locais do MFE passaram em desenvolvimento e produção com Node 26.15.1; Jest passou 16 suites/94 testes com `testMatch` explícito. A API Finance compilou em Release com SDK local 10.0.301, abaixo do SDK 10.0.405 usado pelo workflow.
- [x] O browser sintético confirmou rollback do lote rejeitado, bloqueio do cliente antigo por HTTP 426, repetição idempotente e reconciliação do commit com três parcelas e um recibo em Mongo descartável.
- [x] A reauditoria local da migração passou 1/1 com builds histórico, pré-migração e durável, API local e Mongo descartável em replica set. A falha anterior era uma leitura imediata no harness após a limpeza assíncrona; o CDP observou uma remoção e nenhuma gravação concorrente. O teste agora espera a chave legada desaparecer e confirma zero operações no IndexedDB.
- [x] O browser integrado Finance/API também passou 1/1 com lançamentos sintéticos de compra de produtos, retirada e pró-labore; a confirmação perdida foi reconciliada sem criar um lançamento duplicado (três registros no Mongo descartável).
- [ ] Após o push `5da1ebd`, os novos runs do PR #134 — Angular [#51313591704](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51313591704) e experimento integrado [#51313601367](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51313601367) — também terminaram com `steps=[]`. A anotação diz que pagamentos recentes falharam ou o limite precisa aumentar; repetir os checks depois de corrigir billing.
- [ ] Não habilitar flags financeiras nem promover o armazenamento. Continuam pendentes validação de clientes antigos, corrupção e recuperação, falhas parciais/confirmação perdida ponta a ponta, origens/CORS por ambiente, permissões/isolamento no browser e Android, e ativação Dev → HML → produção.
- [x] A ficha complementar de contraindicações continua concluída: MFE Usuários #78 e API Client #62 integrados; publicação Dev/HML/produção e create/update/read autenticado sintético em Dev/HML estão registrados na seção de 22/12 deste checklist. Esta reauditoria não altera esse resultado.

O checklist geral segue **em andamento**. A limpeza legada passou localmente; ainda faltam checks hospedados, compatibilidade/corrupção, permissões, Android, rollback e promoção sequencial. Evidência detalhada em [finance-invoice-storage-browser-reaudit-2026-12-23.md](finance-invoice-storage-browser-reaudit-2026-12-23.md).

## Reauditoria das frentes Native Federation e .NET 11 — 23/12/2026

### Native Federation

- [x] Os smokes autenticados web dos cinco remotes passaram em Dev [#51191541284](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51191541284), HML [#51191745600](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51191745600) e produção [#51191928356](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51191928356) em 22/12. O emulator Android HML [#51138398692](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51138398692) também passou.
- [x] O PR Shell #46 foi integrado no branch experimental, mas não altera o trust ativo de `main`. O PR Shell #211 foi integrado e aciona o pipeline Webpack HML, separado dos pointers Native.
- [x] Os PRs de rollback User #82, Profile #75, Proceedings #65 e Dashboard #102 têm validação offline aprovada; permanecem abertos aguardando revisão independente. Nenhum rollback foi executado.
- [ ] As reexecuções web atuais [#51275649979](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51275649979), [#51280878873](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51280878873) e [#51293513406](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51293513406) foram bloqueadas antes de iniciar por billing. HML e produção atuais não executaram.
- [ ] O publisher HML recompila `main` e não exige smoke Dev nem promove o mesmo artefato/digest; falta impor sequência Dev → HML. Os publishers Native de produção seguem fail-closed; falta definir o gate de produção para exigir HML aprovado.
- [ ] Os 15 buckets Native não têm lifecycle configurado. Falta retenção e expiração segura, workflow de rollback Native e execução controlada Dev → HML → produção.
- [ ] Mobile #59 (proveniência/OTA) está aberto e mergeable; CI não iniciou por billing. Finance rollback #135 também não obteve validação remota.

### .NET 11

- [x] A Lambda isolada `vyracare-dotnet11-pilot-dev` existe ativa em `provided.al2023`, versão 1/alias `dotnet11-pilot`; métricas observadas registram 3 invocações, 0 erros e 0 throttles. A função não foi invocada nesta auditoria.
- [x] O PR Infra .NET #53 tem `validate-dotnet11-release-path` aprovado, mas aguarda revisão independente.
- [ ] As 18 Lambdas dos seis APIs continuam `dotnet10`. Tenancy `main` agora declara `net11.0`, mas suas Lambdas continuam `dotnet10`; não publicar Tenancy até alinhar e validar source/runtime.
- [ ] O artefato piloto não foi vinculado a commit e SHA-256; não há prova HTTP autenticada, isolamento de tenant, observabilidade útil ou rollback real.
- [ ] Falta repetir o piloto em HML e produção com artefato imutável e gates por ambiente. A política oficial classifica .NET 11 como STS e .NET 10 como LTS; AWS Lambda lista `dotnet10`, mas não `dotnet11`, então .NET 11 usa runtime customizado. Detalhes em [dotnet11-pilot-reaudit-2026-12-23.md](dotnet11-pilot-reaudit-2026-12-23.md).

O checklist geral continua **em andamento**. O bloqueio de billing impede CI e smokes atuais; os gates de promoção Native e a prova end-to-end do piloto .NET 11 também permanecem pendentes.

### Angular e Native Federation — versões em `main`

- [x] Shell e cinco MFEs usam Angular Core `22.3.4` e CLI `22.3.2` no manifest e lockfile; o Design System usa Core/Compiler `22.3.4` e CLI `22.3.2`.
- [ ] Os seis MFEs ainda fixam Native Federation `22.3.2`, um patch abaixo do `22.3.3` estável no registro npm. Atualizar e validar os lockfiles.
- [ ] `templates-angular` tem atualização Angular no PR [#26](https://github.com/vyracare/templates-angular/pull/26): Core/Compiler `22.3.4` e CLI/Build/SSR `22.3.2`; os dois checks passaram e o PR aguarda revisão independente. Ele ainda usa Webpack e não implementa Native Federation.
- [ ] Integrar o PR #26 depois da revisão e migrar o template, seus workflows de geração e os projetos gerados para Native Federation.
- [ ] A migração Native permanece em transição dual: Webpack e Native são publicados; a promoção HML não consome o mesmo artefato validado em Dev, e produção Native segue fail-closed. A auditoria de versões está em [angular-native-version-audit-2026-12-23.md](angular-native-version-audit-2026-12-23.md).

### Financeiro — CI e integração browser/API — 23/12/2026

- [x] O teste integrado Finance browser/API passou localmente com MongoDB descartável: retirada, pró-labore e compra de produto; confirmação perdida reconciliada sem duplicidade. O teste de armazenamento de recebimentos também passou localmente, incluindo cliente antigo (HTTP 426), recuperação de parcelas e limpeza assíncrona da chave legada.
- [ ] PR [#134](https://github.com/vyracare/vyracare-app-finance-mfe/pull/134), commit `5da1ebd`, segue sem CI executada. Os runs [#51313591704](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51313591704) e [#51313601367](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51313601367) falharam antes dos steps; a anotação do GitHub diz que pagamentos recentes falharam ou que o limite de gastos precisa aumentar. O budget da organização em US$ 10 não removeu esse bloqueio da conta pagadora `lenin123`.
- [ ] Corrigir o billing da conta pagadora e repetir os checks antes de integrar ou promover o PR #134. A aprovação local não substitui CI hospedada.

O checklist não considera a migração Angular/Native fechada até as atualizações de patch/template, a retirada planejada do output Webpack, os checks hospedados e a promoção sequencial estarem validados.

## Reauditoria dos secrets de smoke Android — 23/12/2026

- [x] A API do GitHub confirmou os nomes `NATIVE_DEV_TEST_EMAIL`, `NATIVE_DEV_TEST_PASSWORD` e `NATIVE_DEV_TEST_JWT` no environment `native-dev-webview`.
- [x] A API do GitHub confirmou os nomes `NATIVE_HML_TEST_EMAIL`, `NATIVE_HML_TEST_PASSWORD` e `NATIVE_HML_TEST_JWT` no environment `native-hml-webview`.
- [x] A API do GitHub confirmou os nomes `NATIVE_PRODUCTION_TEST_EMAIL`, `NATIVE_PRODUCTION_TEST_PASSWORD` e `NATIVE_PRODUCTION_TEST_JWT` no environment `native-production-webview`.
- [x] Foram consultados somente os nomes; valores, senhas, JWTs e dados de banco não foram lidos nem copiados entre ambientes. Como os três conjuntos de nomes existem, nenhum usuário de teste novo foi criado nesta reauditoria.
- [ ] A presença dos secrets não prova validade dos valores. Os smokes Dev/HML e os smokes web anteriores passaram, mas o valor atual de produção não foi validado. Reexecutar o smoke Android Dev → HML → produção depois que o GitHub Actions da conta pagadora voltar a iniciar jobs; manter as credenciais isoladas por environment.

O bloqueio dos jobs permanece billing da conta pagadora: o limite Actions da organização foi ajustado, porém os runs recentes ainda recebem a anotação de pagamento recusado ou limite insuficiente.

## Reexecução após ajuste do budget Actions — 23/12/2026 11:28 UTC

- [x] O run sintético do Financeiro [#51313601367](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51313601367) foi reexecutado após o budget da organização ser ajustado. Os três jobs voltaram a falhar antes de qualquer step (`steps=[]`), em cerca de oito segundos.
- [x] As anotações dos jobs continuam informando pagamento recusado recentemente ou limite de gastos insuficiente. Isso confirma que o ajuste no budget da organização, sozinho, não liberou o runner e que o resultado não avaliou os testes do código.
- [ ] Verificar e resolver Payment information/Payment history na conta pagadora e na organização; repetir os checks somente após a execução de jobs deixar de ser bloqueada.

## Armazenamento financeiro — testes locais de corrupção e recuperação — 23/12/2026

- [x] Em Node `25.2.1`, `node --test experiments/invoice-operation/operation-key.test.mjs experiments/invoice-operation/storage-migration.test.mjs experiments/invoice-operation/migrating-storage.test.mjs` passou 17/17.
- [x] A suíte cobre rejeição de armazenamento indisponível/corrompido, retenção da fonte em conflito ou falha de cópia, limpeza interrompida com recuperação durável, confirmação perdida sem duplicar operação e preservação do registro corrompido para investigação.
- [ ] Esta evidência é local e sintética. Não comprova rollback real de versão, falha parcial injetada em AWS ou fluxo autenticado escrito no Android; esses gates continuam pendentes.
## Estado consolidado mais recente — 23/12/2026

### Concluído

- [x] A ficha complementar de contraindicações está no MFE User e no contrato/API Client: cinco grupos, 13 perguntas numeradas, Sim/Não e detalhe obrigatório para resposta positiva. A publicação do MFE concluiu em Dev #51128649191, HML #51129676616 e produção #51130789615; a API Client concluiu os releases de Dev #51215621436, HML #51216269031 e produção #51217254920. Detalhes em [revalidação da anamnese](revalidacao-anamnese-smoke-dotnet-2026-12-23.md).
- [x] Os checks correntes da PR Finance MFE #136 concluíram com sucesso: `browser-store`, `angular-and-synthetic-integration` e `operation-store`. Isso valida esses checks de CI; não promove a PR, pois sua base `main` aciona produção e ainda falta demonstrar a sequência de ambiente para esse incremento.
- [x] O check `validate-dotnet11-release-path` da PR Infra .NET #53 concluiu com sucesso.
- [x] As oito regras de `main` auditadas mantêm uma aprovação obrigatória cada.

### Pendências

- [ ] Integrar e promover a atualização Native 22.3.3. Shell #224, Dashboard #106, User #83, Profile #76, Proceedings #66 e Infra .NET #53 estão mergeable, mas aguardam revisão independente (`REVIEW_REQUIRED`). Os PRs de rollback Native User #82, Profile #75, Proceedings #65 e Dashboard #102 também seguem abertos; rollback real e publicação coordenada ainda não foram demonstrados.
- [ ] Concluir a entrega Native com o mesmo artefato imutável de Dev para HML e produção, retenção/cache, rollback operacional e validação OTA em aparelho físico. Os smokes web e emulador existentes não demonstram OTA num aparelho instalado.
- [ ] Concluir o Financeiro ponta a ponta em Dev → HML → produção: a CI de #136 passou, mas integração no shell, CORS/origens, permissões/isolamento, falhas parciais e rollback real por ambiente ainda precisam de evidência.
- [ ] Concluir o piloto .NET 11: a validação Tenancy #51262910265 passou sem deploy; o publish automático #51259438744 parou antes de qualquer step. As 18 Lambdas de negócio continuam em `dotnet10`, a Lambda isolada do piloto usa `provided.al2023`, e `main` de Tenancy declara `net11.0` enquanto `develop` continua `net10.0`. Falta revisão independente do PR #53, assunção OIDC real, artefato rastreável, smoke autenticado/isolamento, observabilidade e rollback em Dev antes de HML/produção.
- [ ] Resolver a leitura negada de CloudTrail se ela continuar necessária para provar origem e histórico do artefato; outras leituras AWS read-only foram liberadas, mas não substituem essa trilha.
- [ ] Apple/TestFlight permanece adiado.

Os workflows atuais de PR #53 e #136 iniciaram e concluíram checks; a antiga falha de billing continua registrada como evento histórico, mas não foi observada nesses checks recentes. Isso não comprova que todos os workflows e environments estejam livres do bloqueio.
## Preflight OIDC .NET 11 — menor privilégio — 23/12/2026

- [x] Trust atual está limitada ao repositório `vyracare-api-tenancy`, environment `dotnet11-dev-pilot` e branch `develop`.
- [x] A role existente é de deploy e pode alterar Lambda e IAM dentro do escopo do piloto; não a expor num smoke de consulta.
- [ ] Criar via Terraform role separada, somente leitura, e workflow `workflow_dispatch` em `develop`; obter revisão independente antes do teste OIDC real.

## Atualização de fechamento — 23/12/2026

### Concluído nesta rodada

- [x] O workflow de preflight OIDC .NET 11, somente leitura e manual, foi integrado em Tenancy develop pelo PR [#56](https://github.com/vyracare/vyracare-api-tenancy/pull/56), merge commit 0fc126e7760fe453e6db65b6c1d2be6e5f68fb3a. A validação do workflow passou em [run #51364359842](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51364359842). Ele é restrito a develop, environment dotnet11-dev-pilot, e consulta apenas configuração da Lambda e alias.
- [x] O PR Infra .NET [#53](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53) agora inclui a role preflight separada e de leitura mínima, além da role de deploy existente. O check Terraform completo passou no último commit 63bd407787d746d9aa3d56f31c010df37b4b6e20, [run #51365448601](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51365448601).
- [x] A ficha complementar de contraindicações permanece publicada em Dev → HML → produção na MFE User e na API Client; smokes autenticados web e Android desses ambientes passaram (evidência e links em [revalidação da anamnese](revalidacao-anamnese-smoke-dotnet-2026-12-23.md)).
- [x] Os nomes dos secrets de autenticação de teste existem nos environments Android Dev, HML e produção. Os smokes mais recentes passaram; não é necessário cadastrar ou copiar credenciais agora. Os valores não foram lidos.

### Ainda bloqueado / pendente

- [ ] O PR Infra .NET #53 continua aberto e bloqueado por REVIEW_REQUIRED. O check verde não substitui uma aprovação independente. Após a revisão, integrar e aplicar a infraestrutura pela esteira autorizada para criar a role read-only.
- [ ] Só depois da role existir, executar o workflow OIDC de Tenancy em develop, confirmar a identidade assumida, runtime provided.al2023, alias e versão, e verificar que nenhuma função ou alias foi alterado.
- [ ] Concluir o piloto .NET 11 autenticado, rastrear artefato e SHA-256, observabilidade, isolamento entre tenants e rollback real em Dev antes de promover para HML e produção. As 18 Lambdas de negócio continuam em dotnet10; não publicar Tenancy usando a diferença atual entre branches.
- [ ] Financeiro: embora os três checks da PR MFE #136 estejam verdes, a PR mira main e não foi integrada. Ainda faltam revisar o caminho de promoção, validar compatibilidade/corrupção/recuperação, falha parcial e confirmação perdida ponta a ponta, CORS/origens, permissões/isolamento e rollback real em Dev → HML → produção.
- [ ] Native Federation: integrar as atualizações pendentes com revisão independente, comprovar promoção do mesmo artefato imutável Dev → HML → produção, retenção/cache, rollback operacional e validação OTA em aparelho físico.
- [ ] Restaurar revisão independente para as PRs que protegem main; o autor lenin123 não pode aprovar a própria PR. Não contornar a regra de proteção.
- [ ] Tenancy: comprovar empresa → convite → aceite → membership ativa → JWT renovado → autorização e negação cross-tenant em Dev e HML; validar apenas leitura em produção sem transportar contas de teste.
- [ ] Limpar seletivamente os tenants, usuários, pacientes e lançamentos sintéticos de Dev/HML descritos nas evidências anteriores. Falta um procedimento autenticado/auditável que cubra Authentication, Tenancy, Client e Finance; não fazer exclusão ampla nem apagar dados diretamente.
- [ ] Manter desligadas entrySafeCreation, entryTenantPolicy e financePendingEncryptedStorage até concluir os testes autenticados de UI/Android, isolamento, falha parcial, recuperação e rollback por ambiente.
- [ ] Apple/TestFlight permanece adiado.

Esta seção é o estado mais recente do checklist em 23/12/2026. Os registros anteriores permanecem como histórico e devem ser interpretados à luz deste estado.

## Revalidação das revisões independentes — 23/12/2026

- [x] A API GitHub confirmou uma aprovação obrigatória em cada uma das oito proteções de main: Dashboard, Shell, Proceedings, Profile, User, Infra Angular, Infra .NET e templates-angular.
- [x] A organização tem somente o membro lenin123. Nos repositórios Infra .NET e Shell, a lista de colaboradores com acesso de escrita também contém somente lenin123.
- [ ] O PR Infra .NET #53 e as PRs de release Native para main são de autoria lenin123 e não podem receber aprovação válida do próprio autor. Para destravar, é necessário adicionar um segundo usuário confiável com permissão Write nos repositórios correspondentes e solicitar a revisão; não precisa conceder Admin.

## PR de release antiga do Dashboard — resolvida como obsoleta — 23/12/2026

- [x] A PR Dashboard #101 (develop → release/v2026.12.22.21), que estava em conflito, foi fechada sem apagar branch ou commits. A release mais nova v2026.12.23.22 está à frente da base antiga e já contém os commits da develop, além da promoção HML Native registrada na PR #106.
- [ ] A PR Dashboard #106 para main continua aguardando revisão independente; a publicação de produção não foi iniciada por esta ação.

## Gate de promoção do Finance MFE 22.3.3 — 23/12/2026

- [x] A PR Finance MFE #136 altera Native Federation para 22.3.3 e tem CI verde, mas seu body confirma que nenhum ambiente foi publicado. O repositório não possui branch develop.
- [x] Em main, publish-native-dev.yml e publish-native-hml.yml têm condição de execução exclusiva para refs/heads/main; os dois workflows não podem validar a branch candidata antes da integração.
- [x] Integrar a PR #136 em main dispara o workflow PUBLISH de produção. O run [#51336242127](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51336242127) executou o deploy e os passos Swap CloudFront e Invalidate CloudFront cache com sucesso.
- [ ] Não integrar #136 como atalho para testar Dev. Projetar e validar uma rota de release que publique a candidata em Dev e HML com artefato/digest rastreável e trust OIDC limitada antes de permitir promoção para produção; em seguida revalidar a PR e a sequência de ambientes.

## Auditoria de colaboradores das PRs pendentes — 23/12/2026

- [x] A listagem de colaboradores com permissão de escrita foi conferida para Shell, Dashboard, User, Profile, Proceedings, Finance e Infra .NET. Em todos, o único colaborador listado é lenin123.
- [ ] Não há revisor independente já habilitado nesses repositórios. A integração das PRs protegidas de produção depende de o proprietário indicar uma segunda conta GitHub confiável e conceder-lhe Write somente nos repositórios necessários.

## Complemento de fechamento — Financeiro em HML e preflight do piloto

- [x] Finance MFE #136 foi integrado em baa31d9f492599f41d998f8b2a654985f885691d. O GitHub publicou o mesmo commit no [Native Dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51369293945) e pelo [publisher legado de produção](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51369293988) antes da publicação Native em HML. A sequência Dev → HML → produção ainda precisa ser imposta pela esteira.
- [x] A [publicação Native HML](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51379594341) concluiu build, upload e promoção. Os ponteiros Dev e HML servem o mesmo commit. Os digests são distintos: Dev f1ea0733a7613abb95a7a3da6f2df7e8d31f57af7321ecf0d2db8d87d92ea32d e HML 031b86c5a94b96667a94f931328a90927737aa1b0f7ff8d26de25a0699040d8c. O [smoke web autenticado HML](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51380353587) passou para os cinco módulos, com manifesto Native e API autenticada para o Financeiro. O smoke verifica o carregamento e a leitura.
- [x] Os logs históricos de reconciliação em emulador Android confirmam três parcelas recuperadas após reiniciar o processo, sem repetir o POST. Evidências do candidato anterior em [Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50122027975) e [HML](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50129368263). Falta validar a reconciliação na versão atual e a atualização OTA em aparelho físico. O [Mobile #59](https://github.com/vyracare/vyracare-app-mobile/pull/59) já foi integrado, com checks Android, iOS e contrato aprovados. O [publisher OTA](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51337159324) escreveu o manifesto do canal HML.
- [x] O [Infra .NET #53](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53) agora exige o subject imutável de Tenancy para dotnet11-dev-pilot e a audiência do STS. O environment do GitHub aceita somente develop e o job confirma o ref. O [check Terraform](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51380167227) passou. Consultas de metadados verificaram a configuração de subject e a regra de branch antes da mudança no código. [Documentação GitHub sobre OIDC em AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws).
- [x] O [Tenancy #58](https://github.com/vyracare/vyracare-api-tenancy/pull/58) registrou o preflight manual na branch padrão. O job mantém a execução AWS restrita a develop. A [validação de CI](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51380324941) passou, o workflow está ativo e o GitHub não mostrou publicação associada ao merge ea39f2d4e5b8069a5c46d67657f9a7b92d97833e. O filtro do publisher ignora alterações isoladas nos dois arquivos de workflow do PR. [Documentação de dispatch manual](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow).
- [ ] O Infra .NET #53 continua aguardando revisão independente. A role de preflight ainda retorna NoSuchEntity. Após revisar e aplicar, executar o preflight em develop e validar o piloto real antes de qualquer promoção de runtime.
- [ ] Restam a promoção imutável e rollback por ambiente, os testes atuais de escrita/isolamento/reconciliação do Financeiro e os fluxos de convite e autorização em Tenancy. As PRs protegidas do Shell, Dashboard, User, Profile e Proceedings continuam aguardando revisão independente.

## Rollback Native Dev, Android HML e aplicação IAM do piloto

- [x] O [Finance MFE #135](https://github.com/vyracare/vyracare-app-finance-mfe/pull/135) foi integrado com um filtro para que o conjunto de arquivos do rollback de Dev não inicie o publisher legado de produção. O merge c845760e7b0d3afc8ed28e635102df0a1792b593 registrou as execuções manuais de Dev, sem publicação de produção.
- [x] O [rollback do Financeiro em Dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51390108313) selecionou o artefato anterior eba945250afba3f3a1f20a27ef9dad4b5dcee538. O manifesto do ponteiro retornou HTTP 200, revisão cf1859fc-3569-4cae-bd7f-73ea4ffbfb77. A [restauração](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51390333359) voltou para o artefato baa31d9f492599f41d998f8b2a654985f885691d, revisão bc68fc6b-017c-485b-afca-ff7a0f175386. O manifesto respondeu HTTP 200 e o [smoke autenticado em Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51390723172) passou.
- [x] O [diagnóstico Android HML](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51389203441) gerou o APK e abriu os cinco módulos com autenticação no emulador. O log confirma que o Financeiro renderizou depois de carregar o manifesto de HML e a API autenticada. A reconciliação com escrita e reinício na versão atual permanece pendente.
- [x] O [Infra .NET #53](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/53) foi integrado em 84b6e688573908c5de14e78fefabc472dc144412. O plano e o apply no piloto Dev concluíram duas criações e uma atualização de IAM: role de preflight, policy de leitura e relação de confiança OIDC da role de deploy. O piloto foi consultado após o apply e permanece Active em provided.al2023, versão 1 no alias dotnet11-pilot.
- [x] O [preflight real em develop](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51390412640) assumiu a role de leitura via OIDC e consultou a configuração do piloto.
- [ ] A mesma execução recebeu AccessDenied em GetAlias. O IAM avalia essa operação contra o ARN da função sem o sufixo do alias. O [Infra .NET #54](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/54) corrige a policy no único recurso piloto. O [check Terraform](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51390880126) passou e o plano com o estado real mostrou uma única alteração na policy da role de leitura. Após a revisão e o merge, aplicar somente o ajuste de policy em Dev e repetir o preflight. [Referência de autorização da AWS](https://docs.aws.amazon.com/service-authorization/latest/reference/list_lambda.html).
- [ ] Restam o piloto funcional .NET 11, a promoção imutável por ambiente, o rollback Native em HML e produção, a reconciliação Android atual e o fluxo de empresas, convites e isolamento. As PRs protegidas de Shell, Dashboard, User, Profile e Proceedings ainda aguardam revisão. Apple/TestFlight continua adiado.

## Preflight .NET 11 concluído e validação do caminho gerenciado do Tenancy

- [x] O [Infra .NET #54](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/54) foi integrado em da79349028e870ab4f5d64e613262f3d7189c1a0. O [check de main](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51395298050) passou. O plano salvo foi conferido com os arquivos do merge e o apply concluiu 0 criações, 1 alteração e 0 exclusões. A mudança foi apenas na policy de leitura do piloto.
- [x] O [preflight OIDC real em develop](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51395720971) assumiu a role e consultou a Lambda isolada. Resultado: provided.al2023, Active, alias dotnet11-pilot na versão 1. A versão 1 retornou HTTP 200 em GET /health e HTTP 401 sem sessão nas duas rotas de criar e aceitar convite. Os testes não comprovam o aceite autenticado ou isolamento entre empresas.
- [x] As 12 chamadas OPTIONS do Financeiro retornaram 204, com origem e cabeçalhos esperados para invoices e entries. Foram verificadas as origens web dos shells e https://localhost para Android em Dev, HML e produção. Os cabeçalhos incluíram authorization, content-type, idempotency-key e o cabeçalho de versão da rota. Uma origem fora da lista não recebeu Access-Control-Allow-Origin em nenhum dos três ambientes. Nenhuma operação financeira foi gravada.
- [x] A [release anterior do Tenancy para HML](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51365910530) parou antes do Terraform. A branch continha net11.0 e a função gerenciada exige net10.0. O [PR gerenciado #59](https://github.com/vyracare/vyracare-api-tenancy/pull/59) está em rascunho e alinha o projeto, o SDK e a validação ao net10.0 de develop. A [CI](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51396126020) executou 28 testes e gerou pacote Linux dependente de framework net10.0.
- [x] Promoção gerenciada do Tenancy: a [publicação Dev](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51396397343) registrou o alias live na versão 16. A [release HML](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51397116970) registrou live na versão 21. Ambos os gateways responderam 200 em /health e 401 para criação e aceite de convite sem sessão. O conteúdo de aplicação usado em Dev e HML é o mesmo. As diferenças entre refs estão nos workflows.
- [x] Na revisão b11fd181f6abf385ffabc12a3681ae05cb47fc21, passaram 24 testes da suíte e 4 testes de recuperação com um replica set MongoDB descartável. A confirmação perdida e a recuperação após esgotamento de tentativas foram testadas com dados sintéticos. O contêiner foi desligado após os testes.
- [x] O [PR #60](https://github.com/vyracare/vyracare-api-tenancy/pull/60) foi integrado após validar HML. As árvores de código de HML e main são idênticas no merge a8131bd63666e0cdb12d72ed15b69fdc3ce77612. Fechados o PR #57 da release anterior e o PR #59 que duplicava o candidato.
- [x] A [publicação gerenciada de produção](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51398241267) concluiu. O alias live aponta para a versão 10 e a Lambda está Active em dotnet10. O gateway público retornou HTTP 200 em /health e HTTP 401 nas duas rotas de convite sem sessão. O piloto separado permaneceu em provided.al2023 na versão 1. Esta validação fecha a recomposição do deploy gerenciado nos três ambientes, sem promover a migração do runtime de negócio para .NET 11.
- [x] O [Finance MFE #137](https://github.com/vyracare/vyracare-app-finance-mfe/pull/137) adicionou rollback Native HML com confirmação específica e validação da origem do artefato. Os dois checks offline passaram e o merge não disparou o publisher de produção. O [ensaio em HML](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51399136660) promoveu o artefato anterior eba945250afba3f3a1f20a27ef9dad4b5dcee538, revisão 559258db-993a-4bdb-a1b6-47df4aebff8f. A [restauração](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51399331659) voltou para o artefato original baa31d9f492599f41d998f8b2a654985f885691d, revisão f587df74-3234-47ef-ad50-81be6d370c91. Os dois manifestos responderam HTTP 200 e o [smoke autenticado](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51399520695) passou após a restauração.
- [x] O digest CodeSha256 da Lambda qualificada do piloto confirmou o ZIP SHA-256 cb3c0c109d748849bf8a4c6bf900338dbac368c7b77926b214eccdd686378779 registrado no piloto. As 18 Lambdas de negócio das seis APIs estão em dotnet10.
- [ ] Faltam autenticação completa com contas sintéticas de empresas distintas, validação real do runtime .NET 11 nas seis APIs, promoção Native do mesmo artefato entre ambientes, ensaios de rollback para os demais módulos e em produção, retenção dos artefatos e reconciliação Android com a versão atual. Os PRs Native de Shell, Dashboard, User, Profile e Proceedings continuam aguardando revisão.

## Checklist de fechamento após as integrações de 24/12/2026

Este checklist substitui a leitura de pendências antigas de revisão para os PRs listados abaixo.

### Native Federation e Android

- [x] Integrados Shell [#224](https://github.com/vyracare/vyracare-app-shell/pull/224), Dashboard [#106](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/106), Usuários [#83](https://github.com/vyracare/vyracare-app-user-mfe/pull/83), Perfil [#76](https://github.com/vyracare/vyracare-app-profile-mfe/pull/76) e Procedimentos [#66](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/66). Também entraram os workflows de rollback Dev de Dashboard, Usuários, Perfil e Procedimentos e o Angular Template [#26](https://github.com/vyracare/templates-angular/pull/26) e [#27](https://github.com/vyracare/templates-angular/pull/27).
- [x] Os quatro ponteiros Native Dev responderam HTTP 200 servindo as revisões dos merges. Os cinco módulos, incluindo Financeiro, abriram com manifesto Native e API autenticada no [smoke Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51661379357).
- [x] Os publishers web legados do Shell, Dashboard, Perfil e Procedimentos executaram automaticamente após os merges. No Shell, o [deploy web](https://github.com/vyracare/vyracare-app-shell/actions/runs/51660373095) concluiu, e a árvore do merge em main é idêntica à da release HML. O [OTA automático de produção](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51660519095) parou na conferência de origem. O evento legado apontava para `mobile-shell-dist` e não informava ID e digest do artefato Native. Nenhum manifesto OTA de produção foi alterado por esse run.
- [x] O [Mobile #60](https://github.com/vyracare/vyracare-app-mobile/pull/60) corrige a seleção do ZIP no diagnóstico Android para aceitar a branch versionada oficial além das branches Native já permitidas. Bash validou referências aceitas e recusadas. Os três checks de CI passaram antes do merge. A primeira tentativa [#51661456710](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51661456710) havia parado nesse filtro antes de gerar o APK.
- [x] O rollback de Dev foi executado para [Dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/51661842419), [Usuários](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51661842267), [Perfil](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/51661842305) e [Procedimentos](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/51661842494). Na versão anterior, os quatro manifestos responderam 200 e os cinco módulos passaram no [smoke autenticado](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51662090140). Os quatro runs de restauração concluíram e os ponteiros voltaram a servir HTTP 200 para as revisões atuais.
- [x] O novo Native foi publicado em HML para [Usuários](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/51661553429), [Perfil](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/51661553276) e [Procedimentos](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/51661553317). O [smoke HML](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51662368101) passou com a revisão anterior do Dashboard ainda ativa.
- [ ] A publicação Native HML do Dashboard [#51661553309](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/51661553309) falhou em STS. As policies das duas roles autorizam main com o SHA `e048a1393bd01df0a518bbf9099f8fd8abeba3de`, já usado na execução HML anterior. O [Dashboard #107](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/107) repõe os dois pins sem alterar IAM ou aplicação. Após revisão e merge, executar o publisher, conferir o ponteiro e repetir a validação autenticada. O [Template Angular #28](https://github.com/vyracare/templates-angular/pull/28) também está aberto para revisão da promoção do template a main.
- [ ] Concluir prova da promoção Native com a sequência imposta por workflow, digest validado e consumo do mesmo artefato entre ambientes. Os publishers atuais montam pacotes por ambiente. Consolidar retenção e lifecycle do S3, ensaiar rollback em HML para os demais módulos e em produção, e validar OIDC/IAM para os publishers de produção.
- [ ] Repetir a validação da WebView em HML depois da publicação do Dashboard e em produção depois de promover o conjunto Native. Validar OTA de HML em aparelho físico. Corrigir o despacho automático do OTA e habilitar produção somente com evidência de HML e rollback. Apple/TestFlight permanece adiado.

### Financeiro

- [x] O [Finance MFE #138](https://github.com/vyracare/vyracare-app-finance-mfe/pull/138) aumentou de 7 para 30 dias a retenção do `angular-dist` no GitHub Actions para [Dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51605952415) e [HML](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51606965637). Os dois ponteiros serviram o manifesto HTTP 200 do merge `42f12fe1516b2d3abbe8fb813cd1c59ccde484e6`. Os digests são próprios de cada ambiente. Foi confirmado [acesso autenticado em HML após a publicação](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51607637015). A retenção medida corresponde ao artefato GitHub, sem alteração no lifecycle do bucket.
- [x] CORS verificado para web e Android nos três ambientes e rollback Native do Financeiro exercitado em Dev e HML nas evidências anteriores.
- [x] A suíte local da API cobriu 53 testes em .NET 11, incluindo concorrência, idempotência entre empresas, rollback da gravação parcial e duas confirmações de commit perdidas. Em replica set descartável, os proxies comprovaram que MongoDB havia confirmado a transação antes de suprimir a resposta. Repetir a operação preservou um recibo e, respectivamente, três parcelas ou um lançamento.
- [ ] Validar escrita, cliente antigo, permissões, troca de empresa, falhas parciais, dados corrompidos, migração de pendências para armazenamento seguro e recuperação no navegador e no Android da revisão atual. Ativar gradualmente em Dev → HML → produção após essa evidência.
- [ ] O [teste atual de reconciliação no Android HML](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51606198480) está preparado na branch `experiment/android-hml-invoice-recovery`. Parou na falta de `INVOICE_HML_ANDROID_ACCOUNT` antes de gerar APK ou gravar dados. Usar somente empresa sintética descartável e conta proprietária. A execução de escrita exige restringir `RequireInvoiceClientV2ForTenants` e `PauseInvoiceCreationForTenants` à empresa sintética e restaurar a configuração após o ensaio. A conta dedicada de Dev também precisa do seu secret.

### .NET 11

- [x] Retarget temporário das seis APIs de main em cópias isoladas, com SDK `11.0.101`, atualização dos pacotes .NET 11 aplicáveis e geração de pacotes Linux com `runtimeOptions.tfm=net11.0`. As contagens de testes executados por API foram Appointments 7, Authentication 51, Client 17, Finance 53, Proceedings 11 e Tenancy 28, somando 167. A execução transacional adicional do Financeiro usou MongoDB descartável. Os projetos main continuam no runtime gerenciado .NET 10.
- [x] A [integração sintética Auth/Tenancy](https://github.com/vyracare/vyracare-api-authentication/actions/runs/51606079474) passou cadastro, login, aceite de convite, repetição e isolamento. O checkout de Tenancy usou a revisão `b1fc23961214cf32ddfaaf65e592db8a1b906c6a` do ZIP que já está no piloto Dev. A execução de integração usou banco descartável e não precisou acessar os dados do ambiente.
- [ ] Validar o fluxo autenticado da Lambda piloto conectada a serviços de teste, estender os pilotos governados para as APIs restantes, testar autorização, isolamento, falhas, observabilidade e rollback, e efetuar a promoção com verificação em Dev → HML → produção. O preflight OIDC, health e recusa sem sessão já passaram no piloto real de Tenancy. A prova histórica de Procedimentos em Lambda temporária não equivale a piloto da versão atual.

### Verificação pós-restauração e atualização Android

- [x] Após restaurar as revisões atuais em Dev, o [smoke web autenticado](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51662469398) e o [emulador Android](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51662469608) abriram os cinco módulos com manifesto Native e API autenticada.
- [x] O [OTA Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51663187040) publicou `manual-51663187040-1`. A leitura do CDN confirmou o manifesto Dev e a verificação independente do checksum SHA-256 e da assinatura do ZIP com a chave pública embutida. A mesma verificação passou para o OTA HML vigente `7f1ad742ddf5-51336601300`. Os manifestos declaram compatibilidade com builds Android 1 a 4.
- [x] O [smoke web autenticado de produção](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51662650854) passou nos cinco módulos. Esse resultado cobre o que os ponteiros Native de produção já serviam. As revisões atuais dos MFEs em Dev e HML ainda precisam ser promovidas para esses ponteiros.
- [x] O [Finance MFE #134](https://github.com/vyracare/vyracare-app-finance-mfe/pull/134) já está integrado. O [check hospedado](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51334124919) executou 94 testes Angular em 16 suítes e passou nos testes integrados sintéticos do navegador com a API. Essa execução supera o bloqueio histórico de billing para os checks desse PR. A prova de escrita/reconciliação em ambiente e o rollout do armazenamento continuam pendentes.

- [x] O [emulador Android de HML](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51663186562) passou nos cinco módulos com a revisão anterior do Dashboard. O [emulador de produção](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51663958658) também passou na leitura autenticada dos cinco módulos servidos pelos ponteiros atuais. Essa execução de produção usou APK de diagnóstico e manteve os canais públicos e ponteiros sem alterações.
- [x] O piloto AWS de Tenancy respondeu HTTP 200 ao health e 401 sem sessão nas duas rotas de convite em cada uma das versões publicadas, `1` e `2`. As versões têm o mesmo SHA-256 de código e o alias continuou na `1`. Os logs têm retenção de 14 dias. A consulta por alarmes com o prefixo do piloto não retornou entradas. O ensaio anterior de alternância e rollback do alias já está documentado no repositório de infraestrutura. Esse resultado não comprova rollback entre dois pacotes diferentes.

### Recuperação financeira, cache Native e observabilidade do piloto Dev

- [x] O Finance MFE em `42f12fe1516b2d3abbe8fb813cd1c59ccde484e6` executou a recuperação no navegador com builds descartáveis e as APIs publicadas, primeiro em [Dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51667289164) e depois em [homologação](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51667591052). Em cada execução, a API confirmou três parcelas antes de a resposta ser descartada pelo navegador. A migração preservou a chave de idempotência. Duas consultas de reconciliação recuperaram as mesmas três parcelas e o total de POSTs foi um.
- [x] O Chromium local, com Node `26.15.1` e Playwright Core `1.65.1`, passou nos oito testes de armazenamento do mesmo SHA. Os cenários confirmaram compatibilidade com o cliente anterior, reinício e interrupção do navegador, concorrência entre abas, integridade do registro criptografado e preservação da cópia legada quando a cópia durável está corrompida.
- [ ] Os testes hospedados criaram uma empresa, uma conta e três parcelas sintéticas por ambiente. Identificadores para limpeza controlada: `smokefin-dev-recovery-a9ce412a27a0` e `smokefin-hml-recovery-bf2b864cb6e1`. O ensaio não altera as flags publicadas. Ainda faltam o teste de escrita e reconciliação no Android atual, a matriz completa de permissões e isolamento, a confirmação em aparelho físico e a ativação em Dev → homologação → produção.
- [x] Os 15 manifestos Native dos cinco MFEs em Dev, homologação e produção responderam com Angular Core compartilhado `22.3.4` e versão requerida `22.3.4`. Os ponteiros retornaram `Cache-Control: no-cache`. Os caminhos versionados retornaram `Cache-Control: public, max-age=86400, immutable`. O Dashboard de homologação ainda servia `da0317f38f39` e o de Dev servia `580511d02d17`. Esse inventário comprova o comportamento de cache dos arquivos atuais. A promoção do mesmo artefato e a política de retenção continuam pendentes.
- [ ] O [Dashboard #107](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/107) e o [Template Angular #28](https://github.com/vyracare/templates-angular/pull/28) continuam aguardando revisão independente. O Dashboard libera a próxima etapa de homologação do aplicativo.
- [x] O [Infra .NET #55](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/55) adiciona ao piloto Dev isolado alarmes CloudWatch de erros, throttling e duração máxima. O limite de duração é 80% do timeout por dois minutos consecutivos. Os alarmes têm ações desabilitadas e a role de deploy tem somente leitura nos três ARNs exatos. O plano com estado real mostrou três criações e uma atualização na policy de leitura, com alias na versão 1. A validação local executou 6 cenários Terraform e 13 testes de infraestrutura e rollback. Os [checks do piloto](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51667927711) e do [caminho de release](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51667927580) passaram. [Métricas da Lambda na AWS](https://docs.aws.amazon.com/lambda/latest/dg/monitoring-metrics-types.html).
- [ ] Aguardar revisão do [Infra .NET #55](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/55), repetir o plano da revisão integrada e aplicar em Dev. Validar alarmes com telemetria do piloto antes de repetir nos demais candidatos. Permanecem pendentes os pilotos atuais das outras APIs, a validação autenticada do piloto real e a promoção sequencial.

### 27/12/2026 — Diagnóstico de recebimentos no Android e rollback Native a partir do S3

- [x] Contas sintéticas com empresa própria foram registradas em Dev e HML, autenticadas como proprietárias e cadastradas nos secrets de Android do repositório Mobile. Os marcadores de limpeza são `smokefin-dev-android-v2-bd38c4c172a4ded2` e `smokefin-hml-fechamento-6eca6e5db24dab46`. A API confirmou que V2 obrigatório e pausa global estavam desativados para ambas as contas.
- [x] O [Finance MFE #139](https://github.com/vyracare/vyracare-app-finance-mfe/pull/139) criou bundles descartáveis com V2 e IndexedDB criptografado. Os [Mobile #61](https://github.com/vyracare/vyracare-app-mobile/pull/61) e [#62](https://github.com/vyracare/vyracare-app-mobile/pull/62) adicionaram o APK de diagnóstico e a validação da origem do bundle. Os primeiros runs autenticaram a conta sintética e pararam ao abrir o formulário. Foram integrados o [Finance MFE #140](https://github.com/vyracare/vyracare-app-finance-mfe/pull/140) e o [Mobile #63](https://github.com/vyracare/vyracare-app-mobile/pull/63) para usar a rota hash do índice local. Os checks passaram e a mudança ficou nos workflows e scripts de diagnóstico.
- [x] No [Infra Angular #60](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/60), foi preparado um caminho de rollback Dev que reconstrói o pacote pelos objetos versionados. O preflight validou 321 objetos, incluindo os cinco documentos de proveniência, e as regras CloudFront. A execução de leitura não escreveu ponteiros. A escrita usa o ETag exato do ponteiro e a confirmação de Dev, por meio do comparador condicional já usado nas promoções.
- [ ] Integrar o Infra Angular #60 após revisão independente, ensaiar rollback e restauração em Dev com a origem S3/CDN e repetir em homologação e produção após disponibilizar o mesmo caminho nesses ambientes. Os ZIPs históricos do GitHub Actions dos cinco alvos expiram em 29/12/2026. Os artefatos do S3/CDN foram validados separadamente. A política de retenção do storage e a promoção do mesmo artefato continuam pendentes.
- [ ] O [Dashboard #107](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/107), o [Template Angular #28](https://github.com/vyracare/templates-angular/pull/28) e o [Infra .NET #55](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/55) continuam aguardando revisão independente. As próximas ações são publicar o Dashboard em homologação, concluir a promoção do template e aplicar em Dev o plano revisto de alarmes do piloto .NET 11.

- [x] Os emuladores [Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52116907525) e [HML](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52117532170) passaram em sequência. Cada execução autenticou a conta sintética, criou três parcelas na API real e descartou a resposta. Após reiniciar o Android, o teste recuperou a mesma chave do IndexedDB criptografado e conciliou os três IDs originais. Houve exatamente um POST por execução. Os lotes sintéticos para limpeza terminam em `52116907525-1` e `52117532170-1`.
- [ ] A validação Android usou APK de diagnóstico com flags do próprio bundle. Ainda faltam matriz de permissões e isolamento no fluxo atualizado, validação do OTA em aparelho físico, limpeza das escritas sintéticas e rollout coordenado Dev → HML → produção.
- [x] O [preflight OIDC do Tenancy](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/52117191037) assumiu a role de leitura e confirmou runtime `provided.al2023`, estado Active e alias de piloto na versão 1.

### 27/12/2026 — Permissões do Financeiro e medições do piloto .NET 11

- [x] O [Mobile #64](https://github.com/vyracare/vyracare-app-mobile/pull/64) foi integrado após os checks de contrato, Android e iOS. O smoke manual só executa em Dev e homologação e valida a identidade da conta sintética antes de cadastrar funcionários temporários.
- [x] A matriz real de autorização passou em [Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52119395442) e depois em [homologação](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52119553794). A listagem das três parcelas existentes retornou 200 para proprietário, leitor financeiro e operador financeiro. A sessão anônima recebeu 401 e o membro comum recebeu 403. Leitor e membro receberam 403 na política de criação e no POST. O operador obteve a política com 200 e chegou à validação do POST vazio, que retornou 400. Cada segunda empresa recebeu lista vazia ao procurar as parcelas da primeira. Os seis funcionários temporários foram excluídos pelo endpoint de Auth. Não foram gravados novos lançamentos ou parcelas neste ensaio.
- [ ] As empresas sintéticas criadas para testar isolamento permanecem identificadas para limpeza: `smokefin-dev-rbac-isolation-a521d529d2c9` e `smokefin-hml-rbac-isolation-e88985010c32`. As parcelas sintéticas anteriores continuam listadas na seção de diagnóstico. A matriz atual cobre a API. A navegação com perfis restritos no navegador e no Android e a verificação do OTA em aparelho físico continuam pendentes, assim como o rollout das flags.
- [x] A [auditoria Native](https://github.com/vyracare/vyracare-infra-pipes-angular/actions/runs/52119361967) confirmou HTTP 200, cache e CORS para os 15 pares de ponteiros e manifestos em Dev, homologação e produção. A revisão publicada do Dashboard de homologação e os artefatos de produção continuam sujeitos às promoções pendentes. Os publishers de produção do Dashboard, Perfil, Procedimentos e Financeiro permanecem bloqueados no código. O de Usuários exige evidência da versão exata em homologação.
- [x] Nas 18 consultas aos gateways, cada ambiente retornou 200 em `/health` de Appointments, Client, Finance, Proceedings e Tenancy e 401 em `/api/auth/employees/manage` sem sessão. A validação confirma disponibilidade das rotas e a recusa anônima em Auth.
- [x] O alias do piloto Dev de Tenancy foi medido diretamente com nove invocações HTTP simuladas de `GET /health`. As nove retornaram 200 na versão 1. Nos três relatórios com cold start, a inicialização levou 3457,67, 3493,44 e 3491,62 ms. Nas seis chamadas sem inicialização no relatório, a duração foi de 2,30 a 9,85 ms. O pico observado de memória foi 156 MB, com 1024 MB configurados. A amostra caracteriza a rota de health do piloto, sem medir banco, autenticação completa, carga de negócio ou API Gateway.
- [ ] Continuam aguardando revisão o [Dashboard #107](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/107), o [Infra Angular #60](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/60), o [Infra .NET #55](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/55) e o [Template Angular #28](https://github.com/vyracare/templates-angular/pull/28). A aplicação dos alarmes, o fluxo autenticado do piloto e os demais pilotos reais de .NET 11 permanecem em aberto.

### 27/12/2026 — Permissões no navegador e pacotes autossuficientes .NET 11

- [x] O [Mobile #65](https://github.com/vyracare/vyracare-app-mobile/pull/65) integrou o smoke do Financeiro no Chromium. Os testes [Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52126654703) e [HML](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52126888155) passaram com os módulos Native publicados e sessões reais de contas sintéticas. O membro comum ficou sem entrada Financeiro no menu e foi redirecionado ao Dashboard. O leitor viu as três parcelas e foi redirecionado à visão geral ao abrir diretamente o formulário. Proprietário e operador abriram o formulário. Os seis funcionários temporários foram removidos. A navegação do Chromium fez somente leituras, reutilizou as parcelas anteriores e não criou empresas.
- [ ] Ainda faltam validar os mesmos perfis na WebView Android, testar o OTA em aparelho físico, limpar empresas e parcelas sintéticas e ativar as flags do Financeiro em Dev → HML → produção.
- [x] Foram gerados seis ZIPs Linux x64 autossuficientes, com runtime .NET `11.0.1`, bootstrap executável e ICU 67. O build usou as cópias de main retargetadas do ensaio anterior, o SDK `11.0.101` e cache NuGet local. O empacotador validou os arquivos ELF e a ausência de appsettings nos ZIPs. Cada pacote iniciou no Lambda Runtime Interface Emulator em rede isolada com MongoDB descartável, respondeu 200 ao health e 401 à rota protegida anônima. Os ZIPs e seus digests registram a validação local anterior ao deploy AWS.
- [x] No emulador, o Financeiro permitiu leitura para proprietário e leitor financeiro e recusou membro comum e criação pelo leitor. O Tenancy recusou convite solicitado para outra empresa e convite solicitado por membro comum, ambos com HTTP 403. As sessões foram assinadas com chave descartável para a rede isolada. O primeiro ensaio do Financeiro retornou HTTP 403 porque o token sintético não continha a claim obrigatória `membership_id`. A reexecução corrigiu a fixture e confirmou os casos positivos e negativos.
- [ ] A autorização autenticada e o isolamento com os candidatos na AWS, o ensaio com versões distintas e a promoção Dev → HML → produção seguem pendentes. O [Infra .NET #55](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/55) ainda precisa de revisão para aplicar os alarmes do piloto Dev.
- [ ] O [Dashboard #107](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/107), o [Infra Angular #60](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/60) e o [Template Angular #28](https://github.com/vyracare/templates-angular/pull/28) aguardam revisão independente. Após os merges, publicar o Dashboard em HML, ensaiar o rollback pelo S3 em Dev e integrar o template em main.

| API | Commit base retargetado para .NET 11 | SHA-256 do ZIP local |
| --- | --- | --- |
| Agendamentos | `29ac2458617474ee98f35fe34097d5684817713f` | `7bae9e2ca3a422c3b86d014791888835ded764569167edd5d0f2d9393a33d047` |
| Autenticação | `f020c798eb614990413c730a66d0348d3a396416` | `8cb95c9a49d337442f1cdd86203fb857e992ddc7e60f15a8074f3a0e60182ffb` |
| Clientes | `25f7f35b1600a697724b9b0e255dbb16e5c49ced` | `4f9652c734dec9207a9e5679e47fb23b5262a1374eecb52e9b6833811a6b1a6a` |
| Financeiro | `1e7e9b8ab9ef201bad95848a637f318206f96288` | `c56298d90ca317bfd4412c1e9f77c480f31a2a3f7cdcf90449817610c6950d9d` |
| Procedimentos | `70c2988fa4ff3675499ec9a61ef2272f4843fb8c` | `3a9d68e19047810de5d71a154821c6c6ef1c200c548f213fb9128d178f8ad63c` |
| Tenancy | `a8131bd63666e0cdb12d72ed15b69fdc3ce77612` | `411ec7e466fa36116f97394d57b16969bd9ea2e6c0af23861c4ff072abd2b786` |

### 28/12/2026 — Permissões na WebView Android e rollback do piloto .NET 11

- [x] O [Mobile #66](https://github.com/vyracare/vyracare-app-mobile/pull/66) integrou a opção de validar permissões do Financeiro na WebView Android em Dev e homologação. Os checks de contrato, Android e iOS passaram. A validação usa o APK de diagnóstico, um artefato versionado do shell Native e os módulos do ambiente.
- [x] A matriz passou em [Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52128552513) e depois em [homologação](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52214141958). Proprietário e operador abriram o formulário, o leitor viu as três parcelas e foi redirecionado ao tentar abrir o formulário, e o membro ficou sem acesso ao menu e à rota do Financeiro. Os seis funcionários temporários foram removidos. As parcelas sintéticas anteriores foram reutilizadas e a WebView fez apenas leituras.
- [ ] Ainda faltam a verificação do OTA em Android físico, a limpeza das empresas e parcelas sintéticas e a ativação gradual das flags do Financeiro em Dev → HML → produção.
- [x] Os seis ZIPs .NET 11 Linux x64 ficaram entre 71.197.490 e 76.592.532 bytes compactados e entre 159.806.360 e 172.987.032 bytes descompactados. O candidato Tenancy de 71.217.188 bytes foi entregue por objeto privado e versionado no S3, com SHA-256 `411ec7e466fa36116f97394d57b16969bd9ea2e6c0af23861c4ff072abd2b786` e versão do objeto `x7xX1Y2N38W2hRKDsHugbGVJwosNdi0C`. O plano Terraform alterou somente o código da função isolada `vyracare-dotnet11-pilot-dev` e publicou a versão 3 em `provided.al2023`. O alias permanente ficou na versão 1. [Limites de implantação da AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html).
- [x] A versão 1 e a candidata 3 responderam HTTP 200 em `GET /health` e HTTP 401 nos dois fluxos de convite sem sessão, por invocação AWS direta. O ensaio com alias temporário respondeu 200 em toda a sequência 1 → 3 → 1. A remoção do alias temporário e a preservação da revisão original do alias permanente foram verificadas na AWS. A operação ficou restrita ao piloto Dev.
- [ ] Os checks passaram nos quatro PRs que continuam com revisão independente pendente. Depois de integrar o [Dashboard #107](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/107), publicar o Dashboard Native em homologação e repetir o smoke autenticado. Depois do [Infra Angular #60](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/60), ensaiar rollback e restauração pelo S3 em Dev. Também aguardam revisão o [Infra .NET #55](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/55) para alarmes do piloto e o [Template Angular #28](https://github.com/vyracare/templates-angular/pull/28) para integrar o template em main.
- [ ] Para fechar Native, faltam a promoção verificada dos artefatos de homologação para produção, as permissões dos publishers, a política de retenção e os ensaios restantes de rollback em homologação e produção. Para fechar .NET 11, faltam sessão real com contas sintéticas e teste de isolamento no piloto Tenancy, os outros cinco pilotos na AWS, os alarmes e a promoção verificada em Dev → HML → produção.

### 28/12/2026 — Rollback Native em Dev, Dashboard em HML e execução das seis APIs na Lambda

- [x] Os [cinco alvos históricos de Dev](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/60) foram preservados em `%LOCALAPPDATA%\Vyracare\native-dev-rollback-20261228`. Os cinco ZIPs originais conferem com o SHA-256 do GitHub Actions. As cópias dos cinco diretórios efetivamente publicados também foram reconstruídas a partir do CloudFront e verificadas byte a byte. São 321 arquivos, incluindo os documentos de proveniência. A cópia local mantém as versões recuperáveis após a expiração dos ZIPs no Actions.
- [x] O [Infra Angular #60](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/60) foi integrado no commit `d7efa0d48a0489e7b32d59428e0be8fdbf74b5e9`. A revisão integrada executou cinco testes locais. O comando de rollback a partir do S3 validou as duas revisões de cada microfrontend, promoveu o alvo anterior com o ETag vigente e restaurou a revisão inicial. Os manifestos das cinco trocas e restaurações responderam HTTP 200 no CloudFront. O [smoke autenticado em Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52217809614) passou após a restauração.
- [x] O [Dashboard #107](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/107) foi integrado. O [publisher HML](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/52217567545) concluiu build, upload OIDC e promoção da revisão `d6010e33-9781-4afa-89ce-d606fa21cab0` para o commit `f239d742a042aa871fcd26e96c03205dfa999e4e`. Após a promoção, os cinco microfrontends passaram no [Chromium autenticado](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52217973649) e na [WebView Android autenticada](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52217975300). O [Template Angular #28](https://github.com/vyracare/templates-angular/pull/28) também foi integrado.
- [ ] Native Federation ainda requer os ensaios restantes de rollback em HML e produção, retenção automatizada, permissões dos publishers de produção e promoção verificada dos mesmos artefatos. O teste OTA em aparelho Android físico segue pendente. O ADB local não detectou um aparelho conectado.
- [x] Agendamentos, Autenticação, Clientes, Financeiro e Procedimentos rodaram na AWS Lambda em funções descartáveis `provided.al2023` com os ZIPs autossuficientes já registrados acima. O código foi conferido pelo checksum do objeto versionado e da função publicada. Cada função retornou HTTP 200 para health e HTTP 401 para a rota protegida sem sessão. As funções, roles e grupos de logs temporários foram removidos e a ausência foi verificada. As versões privadas dos cinco ZIPs foram preservadas no S3.
- [x] O primeiro ensaio de Clientes sem Mongo acessível encerrou no inicializador de índices. A reexecução usou o mesmo ZIP e um banco lógico descartável na infraestrutura de Dev. A Lambda iniciou, os dois índices esperados foram conferidos em coleções vazias e o banco temporário foi removido. O resultado de runtime de Tenancy já estava confirmado na candidata 3, completando a execução das seis APIs na AWS em Dev.
- [x] O teste autenticado do piloto permanente de Tenancy retornou HTTP 401 antes da validação da própria empresa. O ZIP não inclui appsettings, e a configuração da Lambda não passava emissor e audiência. Uma Lambda temporária com o mesmo ZIP da candidata 3 recebeu os valores públicos de Dev e a referência ao SecureString para a chave. O health retornou 200 e o proprietário chegou à validação do convite na própria empresa com 400. As duas tentativas entre empresas sintéticas retornaram 403. Os dados sintéticos, banco isolado, função, role e grupo de logs temporários foram removidos.
- [ ] O [Infra .NET #56](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/56) adiciona o emissor e a audiência como opção do Terraform. Os seis cenários locais e o [check da esteira](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/52218856267) passaram. O plano AWS altera somente as duas variáveis da função piloto e mantém o alias permanente na versão 1. Após integrar, gerar um novo plano aprovado, publicar a candidata configurada e repetir o smoke autenticado por versão. O [Infra .NET #55](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/55) continua aguardando revisão para aplicar os alarmes.
- [ ] A migração .NET 11 permanece em Dev. Faltam validar os fluxos autenticados e as integrações das demais APIs, consolidar a esteira e a observabilidade, e promover em Dev → HML → produção. Os ensaios desta seção foram invocações diretas de funções isoladas.
- [ ] Financeiro mantém a evidência de permissões no Chromium e Android em Dev e HML. Ainda faltam a validação OTA física, o rollout de flags em Dev → HML → produção e a limpeza dos dados sintéticos preservados para a validação de reconciliação.

### 28/12/2026 — Rollback Native em homologação e produção e piloto do Financeiro em Dev

- [x] Em homologação, os cinco microfrontends carregaram as revisões históricas do S3 e passaram no smoke autenticado. Os cinco ponteiros voltaram às revisões iniciais e a validação autenticada passou novamente. A primeira execução chegou a trocar os ponteiros, encontrou um timeout na verificação e restaurou todos. A repetição confirmou o resultado completo. [Versões históricas](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52274472176) · [Após a restauração](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52274773375)
- [x] Em produção, a revisão anterior de Usuários `1b94b5298049d690363b63d085096af2df2c5916` foi identificada no histórico do próprio ponteiro. A lista de dependências compartilhadas concorda com a revisão ativa. O smoke autenticado passou antes da troca, com a revisão histórica e depois de restaurar `ac274a056c1c7c70cda04e63196101b055704349`. [Antes](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52274773395) · [Rollback](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52275095567) · [Após restaurar](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52275321438)
- [x] O [Infra Angular #61](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/61) disponibiliza a reconstrução dos artefatos retidos em Dev, HML e produção, com ETag exato e confirmação vinculada ao ambiente. A escrita em produção também compara o contrato estrito de Angular Core com o manifesto ativo. Passaram 15 testes locais. O PR aguarda revisão independente.
- [ ] Falta preparar alvos de rollback compatíveis e validar os demais microfrontends em produção. O alvo histórico de Perfil exige estritamente Angular Core `22.3.0`, enquanto a versão ativa usa `22.3.4`. Os alvos históricos de Dashboard, Procedimentos e Financeiro também foram construídos com `22.3.0`.
- [x] O inventário confirmou versionamento ativo e ausência de lifecycle nos 15 buckets Native. A comparação de HML e produção para o mesmo commit em cada um dos cinco microfrontends mostrou JavaScript com bytes diferentes e hosts de API do ambiente incorporados nos bundles.
- [ ] A promoção byte a byte depende de mover a configuração das APIs para runtime. A política automatizada de retenção precisa preservar o ponteiro ativo e uma revisão compatível antes de expirar outros artefatos. O inventário e os ensaios atuais preservaram as versões publicadas. [Filtros de lifecycle no S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/intro-lifecycle-filters.html)
- [x] O [Finance MFE #141](https://github.com/vyracare/vyracare-app-finance-mfe/pull/141) disponibilizou armazenamento criptografado e consulta da política de lançamentos no build Dev. A publicação Native concluiu e o smoke Chromium validou os perfis na versão publicada. O gatilho legado de produção ignora mudanças exclusivas do arquivo de ambiente Dev. [Publicação Dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/52275721089) · [Chromium Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52276256555)
- [x] Na API Financeiro de Dev, a candidata 41 usou o mesmo pacote da versão 40 e exigiu V2 em recebimentos e lançamentos somente para a empresa sintética selecionada. A segunda empresa manteve a política anterior. O teste em cada rota confirmou HTTP 426 para o cliente legado e HTTP 400 para V2 sem chave. Os resultados foram conferidos por versão e pelo gateway. O alias voltou à versão 40, a configuração original foi verificada e a candidata e as duas empresas temporárias foram removidas.
- [ ] O [Finance MFE #142](https://github.com/vyracare/vyracare-app-finance-mfe/pull/142) prepara a mesma capacidade em homologação. Após o [diagnóstico Android Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52276262805) e os checks, confirmar a publicação e repetir o ensaio por empresa em HML. A validação OTA em aparelho físico, a ativação em produção e a limpeza das parcelas antigas permanecem no checklist.
- [ ] Os [alarmes do piloto .NET 11](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/55) e a [configuração JWT](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/56) aguardam revisão independente. O relatório anterior registra o ensaio com duas sessões na Lambda temporária. Falta aplicar a configuração e repetir o fluxo no piloto permanente.

### 28/12/2026 — Financeiro em homologação, reconciliação em .NET 11 e OTA

- [x] As duas primeiras execuções do diagnóstico Financeiro Android viram HTTP 200 na API e não registraram o manifesto Native da navegação. O [Mobile #67](https://github.com/vyracare/vyracare-app-mobile/pull/67) passou a iniciar pelo login renderizado e confirma a revisão exata pelo manifesto capturado ou pelos recursos dessa mesma revisão no documento ativo. A [validação geral Native](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52278243310) e a [matriz dos quatro perfis em Dev](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52278674088) passaram. A matriz removeu os três funcionários temporários.
- [x] O [Finance MFE #142](https://github.com/vyracare/vyracare-app-finance-mfe/pull/142) foi integrado. O mesmo commit passou primeiro no [publisher de Dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/52279115694) e depois foi [publicado em HML](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/52279893229). O ponteiro Native HML serviu a revisão `c65a6a4b-c6f1-494d-8df2-5588f4c16716`. A matriz dos quatro perfis passou no [Chromium](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52280490382) e no [emulador Android](https://github.com/vyracare/vyracare-app-mobile/actions/runs/52280495199).
- [x] Na API Financeiro de HML, a candidata 48 usou o mesmo pacote da versão 47 e exigiu V2 em recebimentos e lançamentos apenas para a empresa sintética selecionada. O controle de segunda empresa manteve a política inicial. A candidata e o gateway retornaram HTTP 426 ao cliente legado e HTTP 400 à requisição V2 sem chave de idempotência. O alias e a configuração voltaram à versão 47. A candidata e os registros temporários foram removidos. O ensaio de Dev seguiu o mesmo procedimento com retorno à versão 40.
- [x] Uma Lambda descartável com o ZIP Financeiro .NET 11 já registrado validou sessões reais de Dev usando MongoDB isolado. O teste ignorou os dados da primeira resposta de criação, consultou o recibo, repetiu o POST com a mesma chave e confirmou os mesmos três IDs. A outra empresa recebeu HTTP 404 ao buscar a operação. O MongoDB confirmou três parcelas e um recibo. A primeira conferência de persistência usava a capitalização errada do campo de descrição. A conferência foi corrigida, o banco isolado foi removido e o ensaio completo passou na reexecução. As funções, roles, logs e identidades temporárias foram removidos.
- [x] A auditoria estática confirmou as dez roles Native de upload e promoção em produção. O upload grava apenas em `releases/production/*` do próprio MFE e a promoção grava apenas no ponteiro de produção correspondente. As roles vinculam a organização, o repositório, o environment e o SHA do workflow reutilizável para as refs autorizadas. A execução do publisher de Usuários já tem evidência anterior em produção. Os demais publishers ainda dependem da promoção verificada do artefato.
- [x] O [canal OTA HML](https://d2jn6zv1s8t2bh.cloudfront.net/channels/hml.json) serviu o bundle `7f1ad742ddf5-51336601300`. O SHA-256 e a assinatura do ZIP foram verificados com a chave pública do app. O manifesto declara compatibilidade com builds Android de 1 a 4.
- [ ] O OTA ainda precisa ser exercitado em um Android físico. O ADB local não detectou aparelho conectado. O último [workflow Play Internal](https://github.com/vyracare/vyracare-app-mobile/actions/runs/47017616072) verificou o AAB e pulou a publicação. Faltam `GOOGLE_PLAY_WIF_PROVIDER` e `GOOGLE_PLAY_SERVICE_ACCOUNT` na configuração de HML para acionar o publisher autenticado. [Google Play Developer API](https://developers.google.com/android-publisher/getting_started) · [Workload Identity Federation](https://docs.cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines)
- [ ] Native Federation precisa concluir a configuração de runtime para que URLs e flags de cada ambiente sejam carregadas fora do bundle. Isso permitirá publicar os mesmos bytes, verificar o digest em Dev → HML → produção e usar a revisão ativa compatível como alvo inicial de rollback. Ainda faltam a política automatizada de retenção, os rollbacks restantes de produção e a revisão do [Infra Angular #61](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/61).
- [ ] A ativação permanente do Financeiro depende do caminho de publicação de produção e da validação OTA física. As empresas e parcelas sintéticas de ensaios anteriores permanecem disponíveis para as verificações de reconciliação.
- [ ] A migração .NET 11 aguarda a revisão dos [alarmes #55](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/55) e do [JWT #56](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/56). Depois da integração, aplicar no piloto permanente mantendo o alias pinado, repetir a validação por versão, completar as integrações autenticadas das demais APIs e promover em sequência.
