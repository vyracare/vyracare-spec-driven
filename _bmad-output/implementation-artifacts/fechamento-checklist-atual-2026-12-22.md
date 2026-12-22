# Fechamento VyraCare — checklist atualizado (22/12/2026)

Este documento substitui o checklist de 21/12 quando houver conflito. A sequência de promoção permanece Dev → HML → produção. HTTP 200, build e integração sintética não comprovam, isoladamente, uma operação autenticada real.

## Evidências acrescentadas em 22/12/2026
- [x] No Dashboard, o environment GitHub `dev` passou a permitir `develop` e `main`; a allowlist anterior continha apenas `develop`. Na leitura imediatamente antes da mudança, esse environment não tinha secrets nem variables.
- [x] A sonda OIDC do Dashboard [run #50989499346](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50989499346), disparada em `develop`, verificou com sucesso assinatura e claims exatas do token do environment Dev. Esse verificador não chama STS nem faz publicação. [ ] A sonda em `main` [run #50988587349](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50988587349) passou pela proteção do environment, mas falhou fechando porque o script exige `GITHUB_REF=refs/heads/develop`; nenhum STS foi chamado. Ainda falta um teste de STS com uma role cujo trust corresponda ao contexto `main` pretendido.

- [x] A PR de infraestrutura Angular [#52](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/52) foi integrada em 22/12, commit `5c27c5caf16b74908241c544f4332e5f4241fbe7`. Os três checks passaram; as esteiras Angular agora usam Node `26.15.1`, alinhado ao `engines.node` declarado pelos seis fronts.
- [x] Em uma cópia limpa do Dashboard `main`, com Node `26.15.1` e `npm ci`, os 9 suites / 37 testes passaram. Essa evidência é específica do Dashboard; ainda não comprova os outros cinco fronts.
- [x] Triagem e correção do audit do Dashboard concluídas sem downgrade do Angular: PR [#87](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/87), integrada em `develop`, release e `main`. Em instalação limpa com Node 26.15.1, `npm ci`, `npm test` (9 suítes/37 testes) e `npm run build:native` passaram; `npm audit` e `npm audit --omit=dev` retornaram zero vulnerabilidades. Dev [#50974169031](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50974169031), HML [#50974488783](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50974488783) e produção [#50975002787](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50975002787) publicaram com sucesso.
- [ ] Testes executados anteriormente em checkouts locais desatualizados não são evidência da branch remota atual e não devem ser usados para marcar os outros fronts/APIs como verificados.
- [x] A auditoria AWS read-only confirmou que `logs:DescribeLogGroups` está disponível; 18 grupos das APIs têm retenção de 14 dias. O grupo de log da sonda de Financeiro não tem retenção configurada.
- [x] Em 22/12, a identidade local recebeu acesso de leitura restrito à auditoria AWS. DescribeParameters, LookupEvents e ListAnalyzers em us-east-1 foram executados com exit code 0; foi lida apenas a lista de nomes de parâmetros, sem consultar valores. A política está no grupo dedicado VyraCareCloseoutAuditReadOnly, somente para local_aws_user.
- [ ] No environment `native-production-webview` só foi encontrado `NATIVE_PRODUCTION_TEST_JWT`, expirado. Ainda faltam `NATIVE_PRODUCTION_TEST_EMAIL` e `NATIVE_PRODUCTION_TEST_PASSWORD` para um smoke Android autenticado com credenciais e token frescos. Os valores dos secrets não foram lidos.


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
- [ ] Executar com sessão real testes de recebimentos, pagamentos, falha parcial, resposta perdida, retry idempotente, reconciliação e isolamento por empresa em Dev; repetir em HML.
- [ ] Validar migração de dados no cliente antigo, armazenamento corrompido, recuperação e rollback com uma versão anterior. Manter flags de ativação desligadas até a evidência passar.
- [ ] Validar as operações autenticadas do Financeiro em Android WebView. Preflight/CORS não equivale a uma operação real.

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
- [x] Auditoria AWS read-only de 22/12 cobriu os 30 roles Native de upload/promote (5 MFEs × 3 ambientes × 2 funções). Os 10 roles Dev agora mantêm o trust experimental anterior e incluem uma statement separada para `main`, com `aud=sts.amazonaws.com`, subject exato, GitHub Environment e reusable workflow SHA completo. Os 20 roles HML/produção continuam restritos às branches experimentais. O Financeiro usa o subject observado `repo:vyracare@232079025/vyracare-app-finance-mfe@1455344612:environment:<environment>`.
- [x] Escopo efetivo dos 30 roles: cada role atua em um único bucket Native e uma única distribuição CloudFront. Upload grava somente em `releases/{ambiente}/*`, exige `s3:if-none-match=*` e não tem `DeleteObject`/`DeleteObjectVersion`; promote grava apenas `pointers/{ambiente}/current.json` e também não tem ações de delete. Leitura/validação dos objetos e consulta da distribuição ficam limitadas aos recursos daquele remote.
- [x] As 15 allowlists de deployment environments do GitHub foram consultadas via API. Os cinco environments Dev `nf-oidc-pilot` agora permitem `main` e suas branches experimentais anteriores. HML mantém Dashboard `experiment/native-federation-hml-dashboard-publish` e os outros quatro `experiment/native-federation-hml`; produção mantém os cinco em `experiment/native-production-immutable-delivery`.
- [x] Os workflows Native de Dev foram integrados em `main` para os cinco MFEs e assumiram as roles restritas por OIDC. Os builds duplos, uploads imutáveis e promoções condicionais passaram; os pointers Dev agora correspondem aos commits atuais de `main`. O fluxo está validado apenas em Dev; HML e produção continuam pendentes.
- [x] Amostra dos roles de publicação/promote do Dashboard em Dev/HML/produção: roles de upload leem/escrevem apenas releases/{ambiente}/*; roles de promote leem/escrevem apenas o objeto pointer do ambiente; não foi concedido DeleteObject nesses roles amostrados. O trust OIDC está limitado à branch de experimento exata, ao GitHub Environment e ao SHA/ref do reusable workflow configurado. As branch policies dos três environments também só permitem as branches de experimento.
- [x] A auditoria de IAM e branch allowlists cobre os 30 roles e os 15 GitHub Environments dos cinco MFEs; as permissões são restritas e não concedem delete. Os 10 roles Dev autorizam também `main`; 20 roles HML/produção ainda aceitam apenas branches experimentais. A leitura de SSM, CloudTrail e Access Analyzer funciona.
- [x] Leitura read-only dos 15 pointers S3 em 22/12 extraiu o source commit da URL de cada nativeEntry. Nenhum ambiente está no source commit atual de main dos cinco MFEs:

| MFE | main atual | Dev | HML | Produção |
|---|---|---|---|---|
| Dashboard | 4a35f28e22c2 | 8c156422d77f | 0be1cff5b934 | 0be1cff5b934 |
| Usuários | 175d49e48f13 | abb0fce53902 | 99112c90a2d2 | 99112c90a2d2 |
| Perfil | ee81603d6560 | e789e3286b3a | e789e3286b3a | 29bcd7dd3d6c |
| Atendimentos | 5f4f82dc512e | 33cc00684ea4 | a1b904ad3310 | 6868867832d5 |
| Financeiro | b0d62c54df13 | 6fa1dc6a3a55 | f4e40cf06125 | f4e40cf06125 |
- [x] Os workflows PUBLISH de main passaram com os commits atuais: Dashboard [#50975002787](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50975002787), Usuários [#50961191299](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50961191299), Perfil [#50961201224](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50961201224), Atendimentos [#50961213297](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50961213297) e Financeiro [#50965167687](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50965167687). Isso não atualiza os pointers Native; o publish do Dashboard foi confirmado no CloudFront legado, separado da origem Native.
- [x] Os commits atuais dos cinco MFEs foram publicados pelo fluxo Native autorizado em Dev. O smoke Android autenticado carregou as cinco rotas; os passos restantes são promover os mesmos commits para HML e produção, repetir web/Android e demonstrar rollback.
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
- [x] Auditoria read-only dos 30 roles e das 15 branch allowlists concluída; trusts e permissões são estreitos e não concedem delete. A integração de `main` foi validada em Dev. A migração de HML/produção para `main` continua pendente.

### Governança do GitHub

- [ ] A organização `vyracare` está no plano GitHub Free, com 17 repositórios públicos, 4 privados e somente um membro (`lenin123`). O plano Free de organização permite branch protection em repositórios públicos, mas não nos privados; para os privados será preciso GitHub Team ou Enterprise Cloud. Não tornar os repositórios públicos para contornar isso. [Documentação do GitHub](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches).
- [ ] Depois da mudança de plano, configurar uma aprovação obrigatória e verificar as regras via API e uma PR de teste. `lenin123` pode aprovar PRs de outros autores, mas GitHub não permite que aprove uma PR criada pela própria conta; é necessário adicionar ao menos um segundo revisor independente para esse caso.

Apple/TestFlight continua adiado.

## Evidência de Native Federation Dev — 22/12/2026

- [x] PRs #91, #92 e #93 do Dashboard foram integradas para descobrir o output real do Angular, empacotar Webpack e Native Federation juntos e gerar hashes/proveniência. Commits main: `68b274d`, `9d2fbe7` e `2edcaf9`.
- [x] A execução [50995215298](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50995215298) concluiu build Webpack, build Native Federation, validação do pacote, upload OIDC imutável e promoção condicional do ponteiro em Dev.
- [x] O ponteiro Dev contém a revisão `2edcaf9ed996fef13533e1b4dbd1dfd2e77e9010`; a entrada Native é `https://d2pa8v44197z59.cloudfront.net/releases/dev/2edcaf9ed996fef13533e1b4dbd1dfd2e77e9010/80a569b68436d13792eab44329547f4f38b5cab9b8b663bc3ef7b6fa814f5b3a/native/remoteEntry.json`.
- [x] Leituras HTTPS da entrada `native/remoteEntry.json` e do `native/importmap.json` retornaram 200; o manifesto é v4 e declara dois módulos expostos. As entradas Webpack `remoteEntry.js` e `index.html` do mesmo pacote retornaram 200 com MIME JavaScript e HTML.
- [ ] Ainda falta repetir a promoção e validação web/Android em HML e produção e demonstrar rollback. A URL Native dinâmica do shell já está configurada; o smoke autenticado de Dev passou nas cinco rotas.
- [x] Secrets de teste Android Dev e HML existem nos Environments `native-dev-webview` e `native-hml-webview`, incluindo e-mail, senha e JWT. Em `native-production-webview`, existe somente `NATIVE_PRODUCTION_TEST_JWT`; faltam `NATIVE_PRODUCTION_TEST_EMAIL` e `NATIVE_PRODUCTION_TEST_PASSWORD` para o smoke renovar a sessão.
## Evidência complementar de Native Federation Dev — 22/12/2026

- [x] Os workflows Native Dev foram integrados em quatro MFEs: Usuários PR [#72](https://github.com/vyracare/vyracare-app-user-mfe/pull/72), Perfil [#69](https://github.com/vyracare/vyracare-app-profile-mfe/pull/69), Atendimentos [#59](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/59) e Financeiro [#122](https://github.com/vyracare/vyracare-app-finance-mfe/pull/122). Com o Dashboard, todos os cinco remotes possuem build duplo, proveniência, upload imutável e promoção condicional em Dev.
- [x] Os runs passaram: Usuários [#50998457887](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50998457887), Perfil [#50998573134](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50998573134), Atendimentos [#50998807646](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50998807646) e Financeiro [#50998877026](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50998877026). Cada build, upload e promote terminou em sucesso.
- [x] Os pointers Dev dos cinco MFEs correspondem aos commits atuais de `main`; `/native/remoteEntry.json` e `/native/importmap.json` retornaram HTTP 200 para todos.
- [x] O smoke Android autenticado de Dev [#50999496397](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50999496397) passou: o WebView carregou Dashboard, Usuários, Perfil, Atendimentos e Financeiro, validando a entrada Native e a API autenticada de cada rota. O APK diagnóstico usou o artefato versionado do shell Dev `50911496119` e artifact `17485548528`.
- [ ] HML e produção ainda precisam dos workflows de promoção para `main`, atualização de trusts/allowlists, validação web e smoke Android. Produção também precisa de credenciais de smoke renováveis no environment `native-production-webview`; não copiar tokens de Dev/HML.