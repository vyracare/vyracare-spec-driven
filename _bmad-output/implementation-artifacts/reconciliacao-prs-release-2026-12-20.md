# Reconciliação dos PRs de release em 20/12/2026

## Resultado

A consulta global encontrou 50 PRs abertos. Foram encerrados os 48 PRs automáticos que apontavam para branches de release anteriores às versões mais novas já integradas em `main` em seus respectivos repositórios. Todos foram encerrados com comentário de motivo; nenhuma branch foi apagada e nenhum PR foi mesclado nesta limpeza.

| Repositório | PRs encerrados | Release posterior já integrada em `main` |
| --- | --- | --- |
| `vyracare-api-finance` | #5, #11, #16, #19, #21, #26, #34, #47, #52, #54 | [#60](https://github.com/vyracare/vyracare-api-finance/pull/60) `release/v2026.12.17.23` |
| `vyracare-api-authentication` | #77, #82, #84, #86 | [#121](https://github.com/vyracare/vyracare-api-authentication/pull/121) `release/v2026.12.20.20` |
| `vyracare-api-tenancy` | #2, #7, #16, #42 | [#46](https://github.com/vyracare/vyracare-api-tenancy/pull/46) `release/v2026.12.20.11` |
| `vyracare-app-user-mfe` | #45, #46, #48, #50, #52 | [#59](https://github.com/vyracare/vyracare-app-user-mfe/pull/59) `release/v2026.12.08.15` |
| `vyracare-app-dashboard-mfe` | #48, #50, #52, #61 | [#68](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/68) `release/v2026.12.17.16` |
| `vyracare-app-proceedings-mfe` | #34, #36, #38, #40 | [#46](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/46) `release/v2026.12.08.11` |
| `vyracare-app-profile-mfe` | #41, #43, #45 | [#52](https://github.com/vyracare/vyracare-app-profile-mfe/pull/52) `release/v2026.12.08.11` |
| `vyracare-app-shell` | #104, #106, #108, #110, #123, #125 | [#145](https://github.com/vyracare/vyracare-app-shell/pull/145) `release/v2026.12.15.24` |
| `vyracare-api-client` | #39 | [#52](https://github.com/vyracare/vyracare-api-client/pull/52) `release/v2026.12.14.10` |
| `vyracare-api-appointments` | #5 | [#18](https://github.com/vyracare/vyracare-api-appointments/pull/18) `release/v2026.12.14.6` |
| `vyracare-api-proceedings` | #22, #23, #41, #44, #46, #48 | [#51](https://github.com/vyracare/vyracare-api-proceedings/pull/51) `release/v2026.12.11.14` |
| **Total** | **48** | — |

## PRs mantidos abertos

- [`vyracare-infra-pipes-dot-net#19`](https://github.com/vyracare/vyracare-infra-pipes-dot-net/pull/19): rascunho do guard de runtime .NET 11. Continua aberto enquanto o piloto e a revisão do runtime real não forem concluídos.
- [`vyracare-spec-driven#77`](https://github.com/vyracare/vyracare-spec-driven/pull/77): PR experimental da App revisora. Continua aberto porque a revisão independente continua bloqueada pela falta de uma segunda identidade elegível.

## Verificação posterior

Uma nova consulta aos repositórios da organização confirmou exatamente esses dois PRs abertos. A limpeza não tocou em versões publicadas, branches ou código. A ordem continua sendo promover apenas releases atuais e não mesclar branches antigas em lote.

