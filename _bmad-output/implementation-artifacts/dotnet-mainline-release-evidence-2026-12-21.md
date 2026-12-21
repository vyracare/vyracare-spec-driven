# Runtime .NET e publicações das APIs — revalidação de 21/12/2026

## Linha efetiva

Consulta de main e develop das seis APIs confirmou net10.0 e SDK 10.0.405 nas duas branches. Finance não possui branch develop neste inventário. As branches candidatas codex/dotnet11-dev-pilot-20261220 são separadas e não representam as branches efetivas.

A auditoria AWS registrada em [infra-generic/DOTNET11.md](https://github.com/vyracare/vyracare-infra-pipes-dot-net/blob/main/infra-generic/DOTNET11.md) encontrou 18 Lambdas das seis APIs em dotnet10. A função candidata vyracare-dotnet11-pilot-dev não existe. O root Terraform isolado foi mergeado, mas mantém enable_pilot=false; não houve apply nem piloto implantado.

## Publicações main mais recentes

Em 21/12 foram confirmadas as seguintes execuções de PUBLISH na branch main. Em todas, Restore, Build, Publish (linux-x64) e atualização do alias Lambda passaram:

| API | Run | SHA de main |
| --- | --- | --- |
| Appointments | [#50711923840](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50711923840) | 29ac2458617474ee98f35fe34097d5684817713f |
| Authentication | [#50711916895](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50711916895) | f020c798eb614990413c730a66d0348d3a396416 |
| Client | [#50711945720](https://github.com/vyracare/vyracare-api-client/actions/runs/50711945720) | c6c16d6ccf0e0c8e7a2fc494dcc04b6d7e186be3 |
| Finance | [#50735534142](https://github.com/vyracare/vyracare-api-finance/actions/runs/50735534142) | 583f8af515a769514a1f485f54307057059270c5 |
| Proceedings | [#50711952885](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50711952885) | 70c2988fa4ff3675499ec9a61ef2272f4843fb8c |
| Tenancy | [#50711938238](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50711938238) | 966eccbb293d500b811ecd0b5abd074f0dcdf1b9 |

Esses runs publicaram a linha gerenciada .NET 10. O passo de smoke de candidato .NET 11 aparece como skipped em cinco APIs; no workflow Authentication ele não está presente. Isso não é piloto .NET 11.

## Infraestrutura isolada .NET 11

- O PR infra [#19](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19) foi mergeado em 20/12. Os PRs #37 e #39 também estão integrados; o PR [#40](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/40) bloqueia o modo .NET 11 custom no CD genérico antes de credenciais/Terraform.
- O root infra-dotnet11-pilot é isolado e desativado. Os checks verdes são Terraform e empacotamento sintéticos; nenhum recurso AWS foi criado ou invocado.
- Faltam bucket privado versionado e artefato imutável; parâmetros SecureString dedicados e KMS; role OIDC e environment compatíveis; backend remoto com locking e workflow de deploy dedicado; endpoint/invocação de teste; observabilidade e rollback em AWS.
- A role AWS atual não consegue consultar metadados SSM (ssm:DescribeParameters negado), e a candidata Lambda retorna ResourceNotFound. Não existe prova de fluxo HTTP/API Gateway, autorização ou tenant no runtime próprio.
- O CD genérico continua managed-dotnet10 e recusa .NET 11 isolado. Não se deve remover essa trava para encaixar o piloto no caminho gerenciado.

## Resultado

- **Concluído:** revalidar a linha de código e o deploy .NET 10 das seis APIs.
- **Pendente:** piloto isolado real .NET 11, suas dependências e segurança, integração com testes reais e promoção gradual Dev → HML → produção.
- **Pendente:** aplicar as versões .NET 11 ao código efetivo das seis APIs somente após o piloto e gates de rollback. O merge de infra #19 não conclui a migração de runtime.
