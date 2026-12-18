# Ensaio operacional de rollback de convites em Dev

O alias `live` de `vyracare-api-tenancy-dev` estava na versão `9`, proveniente do [deploy do commit a9772ee](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50133463742). O destino de rollback foi a versão `8`, que já contém a implementação transacional de convites. A versão foi confirmada na saída da [esteira do commit 56126cb](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50130997759). O PR que separa os dois commits alterou apenas testes de esgotamento das tentativas do driver. [PR #40](https://github.com/vyracare/vyracare-api-tenancy/pull/40).

Na empresa sintética de Dev, o convidado `smokeinv-dev-rollback-5db238a6e867` aceitou um convite de função `Member` por meio do API Gateway. A operação retornou HTTP 200. O alias voltou temporariamente para `8` e o mesmo convite devolveu HTTP 200, o mesmo tenant e a mesma associação. O alias retornou a `9` e o terceiro aceite devolveu o mesmo resultado. A conferência posterior observou Dev em `9`, HML em `12` e produção em `5`.

## Procedimento verificado

1. Conferir o alias `live`, o `RevisionId`, a função de Dev e a versão transacional anterior. Validar o aceite sintético antes da alteração.
2. Usar o `RevisionId` atual para mudar temporariamente o alias e confirmar a versão ativa pelo controle do Lambda. Repetir o mesmo aceite no API Gateway autenticado e conferir tenant, função e ID da associação.
3. Restaurar a versão inicial em um bloco de finalização, pela revisão devolvida pelo rollback. Se outra operação mudar o alias, conferir o estado em vez de sobrescrevê-lo.
4. Repetir o aceite depois da restauração e registrar os resultados. O teste não exige restaurar dados do banco nem apagar a associação já gravada.

A ação exercitou o caminho operacional de rollback em Dev com as duas versões transacionais de .NET 10. O piloto .NET 11 permanece pendente. [Condição de atualização do alias AWS](https://docs.aws.amazon.com/lambda/latest/api/API_UpdateAlias.html).

