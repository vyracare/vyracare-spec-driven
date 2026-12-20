# SDK .NET 10.0.405 e patch 10.0.16 — 20/12/2026

## Decisão de runtime

Em 20/12/2026, a Microsoft lista .NET 11.0.1/SDK 11.0.101 como a versão STS mais recente e .NET 10.0.16/SDK 10.0.405 como LTS ativo. A AWS Lambda documenta `dotnet10` como runtime gerenciado e informa que disponibiliza runtimes gerenciados quando a versão alcança o estágio LTS. Assim, a atualização compatível com o runtime gerenciado atual é SDK 10.0.405, ASP.NET Core 10.0.16 e target `net10.0`. Migrar para .NET 11 exigiria um runtime customizado; isso continua sendo um piloto separado, sujeito à validação de pacote, IAM, monitoramento e rollback.

Fontes oficiais: [.NET 10 downloads](https://dotnet.microsoft.com/en-us/download/dotnet/10.0), [.NET support policy](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core), [.NET 11 downloads](https://dotnet.microsoft.com/en-us/download/dotnet/11.0) e [AWS Lambda runtimes](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtimes.html).

## Alterações e teste local

Atualizados `global.json` em seis APIs de 10.0.404 para 10.0.405, referências de `Microsoft.AspNetCore.Authentication.JwtBearer` de 10.0.15 para 10.0.16 e pins de SDK 10.0.404 nos workflows de validação financeira e de procedimentos. O target de todas as APIs permanece `net10.0`.

O SDK win-x64 oficial foi instalado num diretório temporário e o SHA-512 foi comparado ao metadado oficial. Os testes compilaram e passaram com SDK 10.0.405:

| API | Aprovados | Ignorados | PR integrado em `develop` |
| --- | ---: | ---: | --- |
| Auth | 51 | 0 | [#122](https://github.com/vyracare/vyracare-api-authentication/pull/122) |
| Appointments | 7 | 0 | [#20](https://github.com/vyracare/vyracare-api-appointments/pull/20) |
| Client | 16 | 0 | [#54](https://github.com/vyracare/vyracare-api-client/pull/54) |
| Finance | 31 | 5 | [#61](https://github.com/vyracare/vyracare-api-finance/pull/61) |
| Proceedings | 11 | 0 | [#59](https://github.com/vyracare/vyracare-api-proceedings/pull/59) |
| Tenancy | 28 | 0 | [#47](https://github.com/vyracare/vyracare-api-tenancy/pull/47) |

Os cinco testes Finance ignorados são os cenários de integração transacional que dependem de MongoDB. Testes locais não substituem smoke autenticado no ambiente.

## Publicação em desenvolvimento

Após integrar os seis PRs de SDK em `develop`, estes workflows começaram a publicar para Dev. No registro inicial, Auth run [50588348846](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50588348846), Appointments [50588354210](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50588354210), Client [50588360222](https://github.com/vyracare/vyracare-api-client/actions/runs/50588360222), Finance [50588365755](https://github.com/vyracare/vyracare-api-finance/actions/runs/50588365755), Proceedings [50588370721](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50588370721) e Tenancy [50588376242](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50588376242) estavam no job `publish-dev / deploy-terraform`; as etapas de setup, restore, build, publish e guarda de compatibilidade tinham passado. O resultado de Apply, aliases e smoke HTTP ainda precisa ser registrado após conclusão.

Não foi iniciada promoção para homologação ou produção. Primeiro aguardar todos os deploys de Dev, conferir os seis runtimes/aliases e executar smoke funcional/autenticado. Depois seguir somente pela sequência dev → hml → produção.
