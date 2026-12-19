# Validação da alteração rápida de status de funcionários

Data da conferência: 19/12/2026.

## Publicação e escopo

A rota `PATCH /api/auth/employees/{id}/status` está configurada nos três API Gateways e direcionada ao alias `live` da respectiva API de autenticação:

| Ambiente | API Gateway | Alias `live` | Versão Lambda | Runtime |
| --- | --- | --- | ---: | --- |
| Dev | `axswteu0u1` | `vyracare-api-authentication-dev:live` | 27 | `dotnet10` |
| HML | `jkvfvgsw4l` | `vyracare-api-authentication-hml:live` | 19 | `dotnet10` |
| Produção | `bj6riwfeni` | `vyracare-api-authentication:live` | 20 | `dotnet10` |

O PR [Auth #116](https://github.com/vyracare/vyracare-api-authentication/pull/116) foi integrado a `develop`; seus jobs de teste, build e abertura de PR concluíram com sucesso. O PR [release #118](https://github.com/vyracare/vyracare-api-authentication/pull/118) foi integrado a `main`, e seu job de publicação em HML concluiu com sucesso. A execução de produção [#50354788184](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50354788184) concluiu com sucesso. O PR de infraestrutura [#35](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/35) foi integrado e seu guard passou.

## Verificações funcionais registradas

- Em Dev e HML, o controle de status no portal alternou um funcionário sintético duas vezes e restaurou o estado inicial.
- Em produção, a operação idempotente `active=true` foi aplicada a um usuário sintético Owner e retornou HTTP 200.
- Sem identidade autenticada, a rota respondeu HTTP 401. A tentativa de desativar a própria conta Owner respondeu HTTP 400.
- O handler exige a política `TenantAdministration`, lê o tenant do JWT e atualiza somente quando ID, empresa e cargo esperado coincidem. O teste de regressão do PR #116 cobre tentativa entre empresas, preservação de senha, proteção do Owner e falha de gravação.

## Limites e próximo item

Esta validação comprova a alteração rápida de status. Ela não comprova nem implementa exclusão definitiva de funcionários. A exclusão continua separada e pendente de análise de autorização, escopo multi-tenant, registros relacionados e recuperação segura; nenhuma operação de exclusão foi executada.

Os aliases observados continuam usando `dotnet10`; esta publicação não representa migração de runtime para .NET 11.
