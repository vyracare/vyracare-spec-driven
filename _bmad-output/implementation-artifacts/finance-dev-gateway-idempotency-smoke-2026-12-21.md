# Smoke sintético de API Gateway financeiro em Dev

Data: 21/12/2026 (BRT). O script do probe foi executado a partir de `origin/main` no commit `583f8af515a769514a1f485f54307057059270c5`. Ele copiou o código observado em `vyracare-api-finance-dev:live`; a versão 34 (`dotnet10`) foi confirmada depois do teste, com CodeSha256 `yJSRZWR+NwTdppVfiMhtHfvHDupOrdubH3zxfswvWBQ=`. Não foi estabelecida correspondência entre esse hash e um commit do repositório.

## Resultado

Executado `experiments/dev-transaction-probe/gateway-probe.cjs --dev-only --execute`. O probe criou um Lambda temporário com cópia hash-verificada do código `vyracare-api-finance-dev:live` e um HTTP API Gateway temporário. O endpoint de teste não era o gateway publicado do VyraCare.

- O preflight OPTIONS retornou 204 e permitiu somente a origem sintética `http://127.0.0.1:4173`, incluindo `idempotency-key`.
- Três POSTs concorrentes com a mesma chave criaram três faturas sintéticas e devolveram o mesmo conjunto de IDs, com status 201.
- A consulta de recuperação devolveu as mesmas faturas.
- A consulta de outro tenant sintético retornou 404.
- `cleanup-verified`: os documentos, o gateway temporário, a Lambda temporária e o grupo de logs foram removidos.

O processo terminou com código zero. A saída não contém token, credencial Mongo ou payload das faturas.

## Limites

O gateway foi provisionado apenas para este probe e usa uma origem de teste. O resultado não valida CORS do gateway publicado nem permissões/claims de usuários reais. Não exercita o MFE, Android, falha parcial de confirmação, rollback de release ou HML/produção. Não foram alterados documentos existentes, aliases, HML ou produção.
