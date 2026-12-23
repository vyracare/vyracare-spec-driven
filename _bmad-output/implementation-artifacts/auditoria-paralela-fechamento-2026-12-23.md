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

As 13 perguntas e o campo de detalhe condicional já estão integrados pela [PR MFE #78](https://github.com/vyracare/vyracare-app-user-mfe/pull/78) e pela [PR API Client #62](https://github.com/vyracare/vyracare-api-client/pull/62). A documentação existente registra publicação e smoke web autenticado em Dev → HML → produção com o mesmo SHA, além do smoke autenticado Android em HML. Android Dev e Android produção continuam pendentes. A documentação funcional completa e os runs por ambiente permanecem em [ficha-complementar-contraindicacoes-2026-12-22.md](ficha-complementar-contraindicacoes-2026-12-22.md).

## Bloqueios e próximos critérios de fechamento

- Restabelecer billing/Actions para que os workflows executem seus steps e validem os PRs.
- Integrar as PRs Native e Financeiro após a revisão independente exigida; recuperar checks remotos, promover seus artefatos em Dev → HML → produção e verificar a mesma origem/digest.
- Concluir smokes autenticados Android em Dev e produção, confirmando os secrets sem imprimir seus valores.
- Resolver a vulnerabilidade NuGet do template e completar piloto .NET 11 das seis APIs no runtime de destino, com autorização, isolamento, integrações, observabilidade e rollback.
- Manter uma revisão obrigatória efetiva nas proteções GitHub. A API da branch `main` confirmou uma aprovação obrigatória em User, Profile e Proceedings; as respectivas PRs foram abertas por `lenin123`, que não pode aprovar a própria PR. A API de proteção Finance retornou 403 informando que o recurso requer GitHub Pro, e a API de rulesets da organização retornou 403 informando que exige GitHub Team. Não alterei proteções de branch nem configuração de revisores.

## Decisão

Esta auditoria fecha apenas as verificações locais enumeradas. Financeiro, Native Federation e migração .NET 11 permanecem **em andamento** até que os bloqueios de CI, revisão, publicação e validação por ambiente sejam resolvidos.
