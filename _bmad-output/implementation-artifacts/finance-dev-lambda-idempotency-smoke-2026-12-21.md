# Smoke sintético de idempotência financeira em Dev

Data: 21/12/2026 (BRT). O script do probe foi executado a partir de `origin/main` no commit `583f8af515a769514a1f485f54307057059270c5`. Ele copiou o código observado em `vyracare-api-finance-dev:live`; a versão 34 (`dotnet10`) foi confirmada depois do teste, com CodeSha256 `yJSRZWR+NwTdppVfiMhtHfvHDupOrdubH3zxfswvWBQ=`. Não foi estabelecida correspondência entre esse hash e um commit do repositório.

## Resultado

Executado `experiments/dev-transaction-probe/lambda-probe.cjs --dev-only --execute` contra uma cópia temporária da Lambda `vyracare-api-finance-dev:live`, usando tenant, chave de operação e dados gerados para o teste.

- Três POSTs concorrentes com a mesma chave criaram três faturas e devolveram o mesmo conjunto de IDs.
- A consulta de recuperação pela chave devolveu o mesmo conjunto de IDs.
- A consulta por outro tenant sintético devolveu 404.
- `cleanup-verified`: os documentos sintéticos, a Lambda temporária e o grupo de logs foram removidos.

O comando terminou com código zero. O programa sanitiza a saída e não escreve JWT, conexão Mongo nem payload financeiro nos logs.

## Limites

O probe invoca uma cópia temporária do código da Lambda diretamente. Não exercita o alias publicado, API Gateway/CORS, cliente web, Android, identidade real ou confirmação perdida durante commit. Não testa rollback de release, HML ou produção. Portanto, comprova idempotência, recuperação e isolamento no caminho da Lambda em Dev, mas não fecha a validação operacional completa.

Não foram alterados documentos existentes, aliases, HML ou produção.
