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

Após integrar os seis PRs de SDK em `develop`, estes workflows começaram a publicar para Dev. No registro inicial, Auth run [50588348846](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50588348846), Appointments [50588354210](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50588354210), Client [50588360222](https://github.com/vyracare/vyracare-api-client/actions/runs/50588360222), Finance [50588365755](https://github.com/vyracare/vyracare-api-finance/actions/runs/50588365755), Proceedings [50588370721](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50588370721) e Tenancy [50588376242](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50588376242) estavam no job `publish-dev / deploy-terraform`; as etapas de setup, restore, build, publish e guarda de compatibilidade tinham passado. Naquele primeiro levantamento, o resultado de Apply, aliases e smoke HTTP ainda estava pendente; a conclusão posterior está registrada na seção Resultado de Dev, HML e produção abaixo.

Naquele primeiro levantamento, ainda não havia promoção para homologação ou produção. A promoção posterior pela sequência dev → hml → produção está registrada na seção Resultado de Dev, HML e produção abaixo; o smoke autenticado de negócio continua pendente.

## Resultado de Dev, HML e produção — 20/12/2026

Os seis PRs de servicing .NET foram integrados em develop: Auth [#122](https://github.com/vyracare/vyracare-api-authentication/pull/122), Appointments [#20](https://github.com/vyracare/vyracare-api-appointments/pull/20), Client [#54](https://github.com/vyracare/vyracare-api-client/pull/54), Finance [#61](https://github.com/vyracare/vyracare-api-finance/pull/61), Proceedings [#59](https://github.com/vyracare/vyracare-api-proceedings/pull/59) e Tenancy [#47](https://github.com/vyracare/vyracare-api-tenancy/pull/47). Os testes e builds locais estão listados acima.

A promoção seguiu Dev → HML → produção. Os workflows de Dev passaram: [Auth 50588348846](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50588348846), [Appointments 50588354210](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50588354210), [Client 50588360222](https://github.com/vyracare/vyracare-api-client/actions/runs/50588360222), [Finance 50588365755](https://github.com/vyracare/vyracare-api-finance/actions/runs/50588365755), [Proceedings 50588370721](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50588370721) e [Tenancy 50588376242](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50588376242).

As promoções para HML foram integradas por [Auth #123](https://github.com/vyracare/vyracare-api-authentication/pull/123), [Appointments #21](https://github.com/vyracare/vyracare-api-appointments/pull/21), [Client #55](https://github.com/vyracare/vyracare-api-client/pull/55), [Finance #62](https://github.com/vyracare/vyracare-api-finance/pull/62), [Proceedings #60](https://github.com/vyracare/vyracare-api-proceedings/pull/60) e [Tenancy #48](https://github.com/vyracare/vyracare-api-tenancy/pull/48). Os seis workflows [Auth 50589247977](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50589247977), [Appointments 50589248361](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50589248361), [Client 50589248009](https://github.com/vyracare/vyracare-api-client/actions/runs/50589248009), [Finance 50589248249](https://github.com/vyracare/vyracare-api-finance/actions/runs/50589248249), [Proceedings 50589248364](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50589248364) e [Tenancy 50589076447](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50589076447) passaram CI, build e deploy HML.

Depois da HML pública, os seis PRs para produção foram integrados: [Auth #124](https://github.com/vyracare/vyracare-api-authentication/pull/124), [Appointments #22](https://github.com/vyracare/vyracare-api-appointments/pull/22), [Client #56](https://github.com/vyracare/vyracare-api-client/pull/56), [Finance #63](https://github.com/vyracare/vyracare-api-finance/pull/63), [Proceedings #61](https://github.com/vyracare/vyracare-api-proceedings/pull/61) e [Tenancy #49](https://github.com/vyracare/vyracare-api-tenancy/pull/49). Os workflows de produção passaram: [Auth 50589879460](https://github.com/vyracare/vyracare-api-authentication/actions/runs/50589879460), [Appointments 50589880548](https://github.com/vyracare/vyracare-api-appointments/actions/runs/50589880548), [Client 50589879595](https://github.com/vyracare/vyracare-api-client/actions/runs/50589879595), [Finance 50589878995](https://github.com/vyracare/vyracare-api-finance/actions/runs/50589878995), [Proceedings 50589879546](https://github.com/vyracare/vyracare-api-proceedings/actions/runs/50589879546) e [Tenancy 50589879157](https://github.com/vyracare/vyracare-api-tenancy/actions/runs/50589879157).

### Aliases e verificações HTTP

A consulta das 18 funções e aliases live confirmou runtime dotnet10. As versões ativas após a promoção:

| API | Dev | HML | Produção |
| --- | ---: | ---: | ---: |
| Auth | 30 | 21 | 22 |
| Appointments | 6 | 10 | 5 |
| Client | 29 | 13 | 14 |
| Finance | 32 | 36 | 12 |
| Proceedings | 26 | 17 | 13 |
| Tenancy | 11 | 16 | 7 |

Em 20/12, os seis endpoints /health e os seis Swagger de HML e produção responderam HTTP 200. O mesmo ocorreu com os seis /health de Dev. Sem credenciais, GET /api/auth/employees/manage?limit=1, GET /api/finance/notifications/unread e GET /api/appointments/notifications/unread devolveram 401 em HML e produção. Esta checagem prova liveness e bloqueio anônimo, mas não substitui o teste autenticado de cadastro, edição, tenant, financeiro, integração e rollback.

## Limites ainda abertos

O servicing .NET 10 está publicado nos três ambientes; isso não fecha o piloto .NET 11. O runtime próprio .NET 11 no Lambda continua bloqueado pela revisão automática anterior, e as validações com RIE/Mongo local são sintéticas. Também permanecem pendentes a observabilidade/alarmes dedicados, teste de rollback de publicação em Lambda, smoke autenticado de negócio em cada ambiente e identidade de revisão independente no GitHub.
### CORS transversal das APIs

Em 20/12, foram executados preflights OPTIONS para cada uma das seis APIs em Dev, HML e produção, usando a origem CloudFront do Shell daquele ambiente e https://localhost para o cliente Android. Os 36 pedidos responderam HTTP 204 e devolveram Access-Control-Allow-Origin igual à origem solicitante. Este teste de preflight não autentica uma sessão nem prova o fluxo financeiro completo da WebView.