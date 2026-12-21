# Revalidação CORS do Financeiro — 2026-12-21

Data da consulta: 21/12/2026 06:44 UTC. Foram feitas apenas chamadas públicas GET `/health` e OPTIONS `/api/finance/invoices`. Nenhuma chamada autenticada ou gravação foi feita.

| Ambiente | `/health` | Origem web OPTIONS | Android `https://localhost` OPTIONS |
| --- | ---: | ---: | ---: |
| Dev | 200 | 204; allow-origin exato | 204; allow-origin exato |
| HML | 200 | 204; allow-origin exato | 204; allow-origin exato |
| Produção | 200 | 204; allow-origin exato | 204; allow-origin exato |

Os preflights usaram metodo POST e solicitaram `authorization`, `content-type`, `idempotency-key` e `x-invoice-client-version`. O status 204 e o cabecalho de origem foram verificados nos seis casos. Esta evidencia nao valida o formulario, autorizacao, persistencia, recuperacao offline, rollback ou integracao Android autenticada.

| Ambiente | API financeira | Origem web |
| --- | --- | --- |
| Dev | `https://mspd7uj8ne.execute-api.us-east-1.amazonaws.com` | `https://dnhcnj7sdnfel.cloudfront.net` |
| HML | `https://u93rhr9p30.execute-api.us-east-1.amazonaws.com` | `https://d2ukbrzje889m2.cloudfront.net` |
| Produção | `https://e60pd8ki1b.execute-api.us-east-1.amazonaws.com` | `https://d13ugmrrfi5a31.cloudfront.net` |
