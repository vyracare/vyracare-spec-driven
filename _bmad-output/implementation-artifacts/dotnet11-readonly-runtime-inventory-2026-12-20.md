# Inventário read-only dos runtimes Lambda .NET — 20/12/2026

## Resultado observado

Uma consulta somente de leitura com `aws lambda list-functions` identificou 18 funções das seis APIs, distribuídas entre Dev, homologação e produção. O campo `Runtime` das 18 configurações retornou `dotnet10`.

| API | Ambientes observados | Runtime informado |
| --- | --- | --- |
| Authentication | Dev, HML e Prod | `dotnet10` |
| Appointments | Dev, HML e Prod | `dotnet10` |
| Client | Dev, HML e Prod | `dotnet10` |
| Finance | Dev, HML e Prod | `dotnet10` |
| Proceedings | Dev, HML e Prod | `dotnet10` |
| Tenancy | Dev, HML e Prod | `dotnet10` |

O inventário não registra account IDs, credenciais, tokens, nomes completos de função ou parâmetros. É uma observação do campo Runtime das funções retornadas naquele momento; não substitui a inspeção posterior de aliases e versões publicadas.

## Relação com o PR de infraestrutura #37

O [PR #37](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/37) adicionou um caminho candidato opt-in para um futuro piloto .NET 11 em Dev, mantendo `managed-dotnet10` como padrão. Ele não alterou o runtime das funções nem executou uma implantação. O merge SHA foi `703ced3d1b7c1473d1ac15a748d89e90afa3a8a4`; os checks `validate-dotnet11-release-path` e `guard` passaram antes da integração.

Até esta consulta, o piloto .NET 11 não foi executado na AWS: não houve upload de pacote, criação/atualização de alias candidato, invocação Lambda, smoke em Dev ou rollback real. Portanto, as 18 funções continuavam reportando `dotnet10`.

## Limite deste registro

Este é um inventário pontual e somente leitura. Não confirma uma alteração futura, não testa o comportamento das APIs e não autoriza promover runtime. O próximo piloto precisa de uma API Dev escolhida, caller explicitamente configurado, role OIDC e policy revisadas e validação real de runtime, saúde e recuperação antes de qualquer promoção.
