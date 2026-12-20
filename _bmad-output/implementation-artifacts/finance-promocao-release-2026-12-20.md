# Promoção do Financeiro em 20/12/2026

## Resultado

Os candidatos mais recentes de Financeiro foram promovidos na ordem de release: a integração `develop` → release do MFE, depois release → `main` do MFE e da API. O frontend de homologação, o frontend de produção e a API de produção publicaram com sucesso. Esta entrega não ativa a criação segura de recebimentos.

## Revisões e esteiras

- MFE PR [#93](https://github.com/vyracare/vyracare-app-finance-mfe/pull/93), `develop` → `release/v2026.12.17.42`, integrado às 03:39 UTC no commit `8ab84a081fae96525d7d634076a0ae13c620231d`.
- MFE PR [#95](https://github.com/vyracare/vyracare-app-finance-mfe/pull/95), release → `main`, integrado às 03:45 UTC no commit `bc3973ce7c3196203f3fb49d3a2f76a76dd34816`. O diff altera somente `environments.hml.ts`: `invoiceTenantPolicy` passa de `false` para `true`; `invoiceSafeCreation` continua `false`.
- API PR [#60](https://github.com/vyracare/vyracare-api-finance/pull/60), release → `main`, integrado às 03:45 UTC no commit `90bb7a30d6a0f61e06a4194c7499508e401c6fee`. O diff adiciona ao workflow de promoção as variáveis de política e pausa por empresa para HML.
- A esteira MFE [#50576710161](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50576710161) passou em build, testes, publicação HML e abertura da promoção para `main`. A publicação HML usou o head `8ab84a0`.
- A publicação do MFE em produção [#50577276838](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50577276838) passou no commit `bc3973c`.
- A esteira da API no PR #60 passou build, testes e deploy HML no run [#50128786941](https://github.com/vyracare/vyracare-api-finance/actions/runs/50128786941). A publicação de produção [#50577261531](https://github.com/vyracare/vyracare-api-finance/actions/runs/50577261531) concluiu com sucesso no commit `90bb7a3`.

## Verificações HTTP e CORS nos três ambientes

As chamadas read-only de 20/12 retornaram Swagger HTTP 200, `GET /api/finance/entries` sem token HTTP 401 e preflight HTTP 204 em todos os ambientes.

| Ambiente | API Gateway | Origem web validada |
| --- | --- | --- |
| Dev | `https://mspd7uj8ne.execute-api.us-east-1.amazonaws.com` | `https://dnhcnj7sdnfel.cloudfront.net` |
| HML | `https://u93rhr9p30.execute-api.us-east-1.amazonaws.com` | `https://d2ukbrzje889m2.cloudfront.net` |
| Produção | `https://e60pd8ki1b.execute-api.us-east-1.amazonaws.com` | `https://d13ugmrrfi5a31.cloudfront.net` |

Em cada API, o preflight para a origem web correspondente e para `https://localhost` retornou `Access-Control-Allow-Origin` exatamente igual à origem solicitada. O preflight para `https://example.invalid` retornou HTTP 204 sem `Access-Control-Allow-Origin` nos três ambientes. Isso confirma os headers CORS, não autenticação de usuário ou os fluxos financeiros ponta a ponta.
- A função `vyracare-api-finance` executa em `dotnet10`; o alias `live` aponta para a versão Lambda 11. Os aliases observados no mesmo momento foram Dev 31 e HML 34.

## Pendências que permanecem

- A configuração HML agora consulta a política por empresa, mas ainda falta validar o fluxo com uma identidade autenticada e uma empresa autorizada após essa publicação.
- `invoiceSafeCreation` segue desativada em HML e a criação segura não foi ativada em Dev, HML ou produção. Não fazer o corte enquanto faltarem os testes integrados de cliente e API, compatibilidade, falhas parciais e rollback listados no checklist principal.
- Não foi executado smoke autenticado novo em produção; os checks acima são de disponibilidade, autenticação anônima e CORS, não validam uma sessão de usuário.
- Na consulta inicial, o MFE financeiro tinha 0 PRs abertos e a API tinha 10 PRs automáticos antigos. Os 10 foram encerrados depois de comparar cada branch com a release posterior já integrada em `main`; nenhuma branch foi apagada. [Reconciliação global](reconciliacao-prs-release-2026-12-20.md).
- A promoção confirma .NET 10. O piloto .NET 11 nas seis APIs Lambda continua pendente.

