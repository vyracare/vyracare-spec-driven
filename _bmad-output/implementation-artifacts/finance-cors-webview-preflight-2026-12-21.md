# Preflight CORS financeiro web e Android

Data: 21/12/2026 (BRT). As chamadas foram apenas GET `/health` e OPTIONS `/api/finance/invoices`; nenhuma chamada autenticada ou gravação foi feita.

## Resultados

| Ambiente | API financeiro | Origem web | Origem Android WebView | `/health` | OPTIONS (web e Android) |
| --- | --- | --- | --- | ---: | ---: |
| Dev | `https://mspd7uj8ne.execute-api.us-east-1.amazonaws.com` | `https://dnhcnj7sdnfel.cloudfront.net` | `https://localhost` | 200 | 204 / 204 |
| HML | `https://u93rhr9p30.execute-api.us-east-1.amazonaws.com` | `https://d2ukbrzje889m2.cloudfront.net` | `https://localhost` | 200 | 204 / 204 |
| Produção | `https://e60pd8ki1b.execute-api.us-east-1.amazonaws.com` | `https://d13ugmrrfi5a31.cloudfront.net` | `https://localhost` | 200 | 204 / 204 |

O cabeçalho `Access-Control-Allow-Origin` correspondeu exatamente à origem enviada em cada preflight. `Access-Control-Allow-Headers` inclui `authorization`, `content-type`, `idempotency-key` e `x-invoice-client-version`; `Access-Control-Allow-Methods` inclui `POST`.

A origem Android `https://localhost` foi confirmada no `capacitor.config.json` (sem `server.url`) e no script autenticado `android-native-dev.cjs` do repositório `vyracare-app-mobile`.

## Limites

Esse teste comprova as respostas CORS atuais dos gateways publicados, mas não executa requisição autenticada, formulário financeiro no navegador, WebView Android, nem alteração de dados. Não valida rollback nem comportamento offline.
