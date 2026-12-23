# Auditoria paralela de fechamento — 23/12/2026

## Escopo

Esta auditoria reúne evidências locais e remotas das frentes Financeiro, Native Federation, .NET 11 e ficha complementar de contraindicações. Testes locais com dependências descartáveis não são tratados como publicação ou validação de produção. Nenhum dado real foi alterado nesta rodada.

## Financeiro

- O PR [#134](https://github.com/vyracare/vyracare-app-finance-mfe/pull/134), commit `e1cdf27266c02fa31214dc25b0b70ab268e080a6`, acrescenta verificações de CORS permitido/negado e isolamento por empresa na listagem e no recibo.
- Em ambiente local descartável passaram **17/17 testes** de operação/armazenamento e **1/1 teste integrado de navegador, API e MongoDB**. O teste cobre retirada, pró-labore, compra de produto, confirmação perdida reconciliada sem duplicação, CORS e isolamento de duas empresas sintéticas.
- O ensaio de fatura já existente cobriu anteriormente falha parcial em três parcelas, rollback sem recibo, repetição idempotente e recuperação. Não foi repetido nesta rodada.
- Os checks remotos [#51324453062](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51324453062) e [#51324461001](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51324461001) foram bloqueados antes dos steps pelo limite de faturamento/pagamento do GitHub. O PR segue aberto, sem merge ou promoção.

## Native Federation

Em seis worktrees isolados (shell e cinco MFEs), `npm ci` terminou com sucesso e os builds Native de desenvolvimento passaram. Os lockfiles atualizam `@angular-architects/native-federation` de `22.3.2` para `22.3.3` e `@softarc/native-federation` de `4.13.0` para `4.14.0`. Os seis projetos não têm arquivos `*.spec.ts`; portanto, os comandos de teste encerram com código 1 por ausência de suíte, não por teste falhando.

Foram abertas PRs de integração: [Shell #222](https://github.com/vyracare/vyracare-app-shell/pull/222) (`cb35c4f`), [Dashboard #103](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/103) (`d655f95`), [User #83](https://github.com/vyracare/vyracare-app-user-mfe/pull/83) (`1f70778`), [Profile #76](https://github.com/vyracare/vyracare-app-profile-mfe/pull/76) (`c6a5182`), [Proceedings #66](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/66) (`a94c1f2`) e [Finance #136](https://github.com/vyracare/vyracare-app-finance-mfe/pull/136) (`8294939`). Os checks do Shell (run `51325209239`) e Dashboard (run `51325218345`) passaram. User, Profile e Proceedings apontam para `main`; seus workflows `PR TO MAIN` só são disparados para push em `release/**`, por isso não há check nesse evento; as três PRs seguem `REVIEW_REQUIRED`. O check Finance (run `51325246618`) terminou com falha antes de executar qualquer step (`steps=[]`), com anotação de pagamento recusado/limite do GitHub Actions, consistente com o bloqueio reportado também na PR Finance #134. Nenhuma dessas PRs foi aprovada, integrada ou promovida.

Como a proteção das branches `develop` de Shell e Dashboard não exige revisão, as PRs #222 e #103 foram integradas após os checks verdes e builds locais aprovados. A publicação Dev do Shell passou no [run #51325956042](https://github.com/vyracare/vyracare-app-shell/actions/runs/51325956042), merge commit `1f0d40189f17aeb5102b9e9458d372c20c7d8247`. A publicação Dev do Dashboard passou no [run #51326054839](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/51326054839), merge commit `698012fd0b32d7fdc9107cf801408055939b0881`. As esteiras abriram as PRs automáticas para HML: Shell [#223](https://github.com/vyracare/vyracare-app-shell/pull/223) e Dashboard [#104](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/104). A #104 tinha conflito com pins antigos do workflow HML; foi fechada e substituída pela [PR Dashboard #105](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/105), cuja branch de promoção preserva as referências atuais de `develop`. Shell #223 e Dashboard #105 estão abertas; não foram promovidas a HML porque o smoke autenticado pós-Dev não conseguiu iniciar.

O motivo foi confirmado nas anotações dos jobs, não inferido apenas pelo estado do run: o [run web mobile #51326143328](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51326143328) e o [smoke Native autenticado #51293513406](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51293513406) terminaram com `steps=[]` e a mensagem “The job was not started because recent account payments have failed or your spending limit needs to be increased.” Como os jobs não chegaram a iniciar, não verificaram os valores dos secrets. Os nomes dos secrets por ambiente estão presentes; nenhum valor foi lido nem alterado.

## .NET 11

- O SDK `11.0.101` foi instalado em escopo de usuário para o piloto local; não houve mudança do SDK da máquina nem deploy AWS.
- A API Tenancy e sua suíte foram compiladas em `net11.0` numa worktree isolada e passaram **28/28 testes** com MongoDB descartável em replica set local, incluindo transação, concorrência e falhas de commit. O digest Mongo usado foi `sha256:41e819…`; o container foi removido ao final.
- Isso não conclui o piloto de seis APIs nem valida o runtime Lambda. O template genérico continua `net10.0`; sua cópia sintética passou 7 testes, com uma integração Mongo ignorada por ausência de URI. A auditoria NuGet apontou a dependência transitiva `Microsoft.Bcl.Cryptography 10.0.2` como alta (GHSA-jhxf-6qff-p2jg), pendente de atualização e nova auditoria.
- As cinco APIs restantes e as funções Lambda ainda precisam de uma estratégia de runtime .NET 11 validada, com CI, observabilidade e rollback, antes de qualquer promoção.

## Ficha complementar — contraindicações

As 13 perguntas e o campo de detalhe condicional já estão integrados pela [PR MFE #78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78) e pela [PR API Client #62](https://github.com/vyracare/vyracare-api-client/pull/62). A documentação funcional completa e os runs de publicação permanecem em [ficha-complementar-contraindicacoes-2026-12-22.md](ficha-complementar-contraindicacoes-2026-12-22.md). A rechecagem mais recente confirmou smoke Web e Android autenticado em Dev, HML e produção (links na seção de rechecagem abaixo); resta validar a aplicação do OTA em aparelho físico.

## Bloqueios e próximos critérios de fechamento

- Revalidar billing da conta pagadora nos workflows que ainda foram recusados antes do runner; o CI Financeiro #51349899719 passou, então não há evidência de bloqueio universal de Actions nesta rechecagem.
- Integrar as PRs Native e Financeiro após a revisão independente exigida; recuperar checks remotos, promover seus artefatos em Dev → HML → produção e verificar a mesma origem/digest.
- Os smokes autenticados Web e Android emulador passaram nos três ambientes; testar OTA em aparelho físico se o critério for validar atualização instalada.
- Resolver a vulnerabilidade NuGet do template e completar piloto .NET 11 das seis APIs no runtime de destino, com autorização, isolamento, integrações, observabilidade e rollback.
- Manter uma revisão obrigatória efetiva nas proteções GitHub. A API da branch `main` confirmou uma aprovação obrigatória em User, Profile e Proceedings; as respectivas PRs foram abertas por `lenin123`, que não pode aprovar a própria PR. A API de proteção Finance retornou 403 informando que o recurso requer GitHub Pro, e a API de rulesets da organização retornou 403 informando que exige GitHub Team. Não alterei proteções de branch nem configuração de revisores.

## Decisão

Esta auditoria fecha apenas as verificações locais enumeradas. Financeiro, Native Federation e migração .NET 11 permanecem **em andamento** até que os bloqueios de CI, revisão, publicação e validação por ambiente sejam resolvidos.

## Rechecagem após liberar Actions — 23/12/2026

- O Financeiro #136 recebeu o commit `0d008de45b215943e710c95343766e2f94d39645`, que limita os testes de browser, Mongo e processos filhos. A execução anterior [#51325246618](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51325246618) chegou ao teste browser/API/Mongo e foi cancelada aos 35 minutos; não foi bloqueio de billing.
- A nova execução [#51349899719](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51349899719) passou em `operation-store`, `browser-store` e `angular-and-synthetic-integration`. Os cenários são sintéticos; não validam conta real nem habilitam flags.
- O deploy Financeiro [#51336242127](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51336242127) executou o workflow `PUBLISH` em `main` e trocou o CloudFront para o artefato do commit `5c299e7`. Merge em `main` publica Prod; manter #136 sem merge até validar a promoção em Dev e HML.
- As PRs Shell #224 e Dashboard #106 passaram builds Native versionados para Dev/HML/Prod e jobs de publicação HML (`#51336601300` e `#51336679744`). Ambas seguem abertas com `REVIEW_REQUIRED`.
- `dotnet11-dev-pilot` agora existe em `vyracare-api-tenancy` com allowlist `develop`. A branch `develop` não contém workflow de deploy do piloto; a validação manual Tenancy [#51262910265](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/51262910265) passou restore/teste/artefato, sem deploy. As seis Lambdas de negócio consultadas seguem em `dotnet10`.
- Na rechecagem IAM, `ssm:DescribeParameters` e `access-analyzer:ListAnalyzers` passaram; os nomes dos três parâmetros SecureString do piloto foram confirmados sem ler valores. `cloudtrail:DescribeTrails` continua negado.
- A role de deploy no AWS exige subject OIDC do environment `dotnet11-dev-pilot` e branch `develop`. A PR infra #53 foi corrigida para manter esse escopo, e o CI [#51357296635](https://github.com/vyracare/vyracare-infra-pipes-dot-net/actions/runs/51357296635) passou. A PR continua aberta, aguardando revisão.
- As quatro flags financeiras consultadas não estavam presentes no mapa `Environment.Variables` das Lambdas Dev/HML/Prod. Isso não prova o estado efetivo se a aplicação obtém flags de outra origem; confirmar o provider de configuração antes do rollout.
- Smokes autenticados Web passaram em Dev [#51293513406](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51293513406), HML [#51339844237](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51339844237) e Prod [#51331847971](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51331847971). Smokes Android emulador passaram em Dev [#51332253394](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51332253394), HML [#51339844055](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51339844055) e Prod [#51334518250](https://github.com/vyracare/vyracare-app-mobile/actions/runs/51334518250). Os nomes dos secrets Dev/HML existem; os valores não foram lidos.

**Estado:** CI sintético Financeiro passou; smokes autenticados Web e Android emulator passaram nos três ambientes; documentação do environment .NET foi corrigida. Ainda bloqueiam o fechamento: revisão independente dos PRs, release Financeiro ordenado, validação financeira real e flags, Native candidato completo em HML/Prod com rollback, OTA em aparelho físico, e piloto .NET 11/OIDC com promoção das seis APIs.
