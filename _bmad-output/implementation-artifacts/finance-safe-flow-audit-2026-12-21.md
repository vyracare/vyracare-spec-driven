# Auditoria do fluxo seguro de faturas e do Finance MFE — 21/12/2026

## O que já está no código integrado

- O MFE `main` no SHA `6fa1dc6a3a5556d7465bc2916c0931221eed394f` contém `InvoiceSafeFlowService`, integração com o formulário de fatura, `InvoiceIndexedDbStorage`, `InvoiceMigratingStorage` e o coordenador de reconciliação. O armazenamento local guarda chave de operação e fingerprint do payload; não grava o payload financeiro.
- A API `develop` no SHA `9b1c469` aceita `Idempotency-Key` na criação de faturas, grava recibo e parcelas em transação Mongo, permite consultar a operação e retorna conflito se uma chave for reutilizada com outro payload.
- O PR MFE [#104](https://github.com/vyracare/vyracare-app-finance-mfe/pull/104) passou browser, browser-store, operation-store, teste integrado Mongo, build e Jest. O PR API [#65](https://github.com/vyracare/vyracare-api-finance/pull/65) passou testes, `transaction-proof` e pacote sintético. O PR API [#66](https://github.com/vyracare/vyracare-api-finance/pull/66) alinhou o pacote do Lambda com o runtime gerenciado `dotnet10` e passou build/testes.

## O que ainda não está comprovado ou implementado

- `invoiceSafeCreation` está `false` nos quatro ambientes TypeScript. `invoiceTenantPolicy` está `true` em Dev/HML e `false` em produção; por isso o MFE consulta a política do servidor em Dev/HML. Não foi possível confirmar a resposta efetiva para o tenant porque o token do smoke Dev recebe HTTP 401.
- O estado pendente em IndexedDB não contém os dados da fatura. Isso reduz os dados persistidos e permite reconciliar uma confirmação perdida quando o servidor tem recibo. Não é uma fila que cria faturas sem rede: sem payload e sem recibo, a operação continua pendente e requer reconciliação/reentrada do mesmo pedido.
- `POST /api/finance/entries` e `FinanceService.createEntry` continuam sem `Idempotency-Key` ou recibo de operação; `FinanceService.createEntry` persiste um lançamento direto. Repetir a chamada após confirmação perdida pode criar duplicata. A proteção ainda não cobre recebimentos Pix/dinheiro, compras, retiradas e pró-labore registrados como lançamentos.
- O MFE financeiro não tem branch remota `develop`. O workflow [50695556286](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50695556286) falhou no job `open-pr-develop` com `fatal: bad revision 'develop'`. O PR [#106](https://github.com/vyracare/vyracare-app-finance-mfe/pull/106) publicou HML anteriormente, mas isso não corrige a promoção atual ausente.
- O `main` do MFE também não contém `package-lock.json`; uma tentativa local de `npm ci` falhou porque não há lockfile. O CI histórico de build/teste passou, mas a instalação limpa e repetível do `main` ainda precisa ser restaurada.
- Nenhum teste autenticado Android, recuperação em rede real ou rollout/rollback de V2 em Dev/HML/produção foi provado nesta auditoria.

## .NET em AWS Lambda

A política Microsoft consultada em 21/12/2026 lista .NET 11.0.1 como STS ativo e .NET 10.0.16 como LTS ativo, ambos com suporte até 14/11/2028. A AWS documenta `dotnet10` como runtime gerenciado Lambda e sua política lista suporte a LTS para .NET; para executar .NET 11 no Lambda, o piloto do VyraCare precisa usar runtime próprio (`provided.al2023`) ou imagem de contêiner, não declarar um runtime gerenciado `dotnet11` inexistente.

Fontes: [política oficial Microsoft .NET](https://dotnet.microsoft.com/en-us/platform/support/policy), [runtimes AWS Lambda](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html), [anúncio AWS do runtime gerenciado .NET 10](https://aws.amazon.com/blogs/compute/net-10-runtime-now-available-in-aws-lambda/).