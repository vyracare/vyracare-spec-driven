# Preflights CORS financeiros por origem — 20/12/2026

## Escopo e método

Foram enviados somente pedidos HTTP `OPTIONS`, sem token, corpo ou dados de negócio, às APIs financeiras dos três ambientes. Cada preflight solicitou o método e os cabeçalhos usados pelos fluxos de criação e leitura:

| Rota | Método solicitado | Cabeçalhos solicitados |
| --- | --- | --- |
| `/invoices` | `POST` | `authorization, content-type, idempotency-key, x-invoice-client-version` |
| `/entries` | `POST` | `authorization, content-type` |
| `/notifications/unread` | `GET` | `authorization` |

Foram consultadas quatro origens: o shell de Dev (`https://dnhcnj7sdnfel.cloudfront.net`), o shell de HML (`https://d2ukbrzje889m2.cloudfront.net`), o shell de produção (`https://d13ugmrrfi5a31.cloudfront.net`) e `https://localhost`. Esta última é a origem esperada para o Capacitor Android com `androidScheme: https` e sem `hostname` customizado em `vyracare-app-mobile/capacitor.config.json`; a configuração foi inspecionada, mas o preflight não foi executado em um dispositivo Android real.

As URLs consultadas vêm de `vyracare-app-shell/src/environments/environments.{dev,hml,prod}.ts`:

| Ambiente | API financeira |
| --- | --- |
| Dev | `https://mspd7uj8ne.execute-api.us-east-1.amazonaws.com/api/finance` |
| HML | `https://u93rhr9p30.execute-api.us-east-1.amazonaws.com/api/finance` |
| Prod | `https://e60pd8ki1b.execute-api.us-east-1.amazonaws.com/api/finance` |

## Resultado

Os 36 pedidos (`3 ambientes × 4 origens × 3 rotas`) retornaram `HTTP 204 No Content`. Para a origem web correspondente ao ambiente e para `https://localhost`, todos anunciaram:

- `Access-Control-Allow-Origin`: o valor exato da origem solicitada;
- `Access-Control-Allow-Headers`: `authorization,content-type,idempotency-key,x-amz-date,x-amz-security-token,x-amz-user-agent,x-api-key,x-invoice-client-version`;
- `Access-Control-Allow-Methods`: `DELETE,GET,OPTIONS,PATCH,POST,PUT`.

As origens web dos outros ambientes também receberam status `204`, mas sem `Access-Control-Allow-Origin`, `Access-Control-Allow-Headers` ou `Access-Control-Allow-Methods`. Assim, o navegador não autoriza essas chamadas cross-environment.

Não foi retornado `Access-Control-Allow-Credentials`. O cenário validou o uso do cabeçalho `Authorization` no preflight; não usa cookies.

## Limites e itens pendentes

- A resposta observada comprova o preflight no API Gateway, não autenticação, autorização, execução autenticada na Lambda, CRUD, idempotência em runtime, isolamento multi-tenant, integridade financeira ou recuperação de operações.
- A origem Android `https://localhost` foi derivada da configuração do Capacitor; não houve teste no WebView/dispositivo instalado.
- No shell Angular inspecionado, `financeRemoteEntry` está configurado em Dev, mas é a string vazia em `environments.hml.ts` e `environments.prod.ts`. Portanto, os preflights das APIs não demonstram que o shell de HML/produção esteja carregando o MFE financeiro. Resolver e verificar essa configuração antes de considerar o módulo disponível nesses ambientes.
- Esta verificação não altera feature gates nem configurações de ambiente.
