# Promoção Angular 22 / Node 26 em produção — 20/12/2026

## Releases integradas

Após Dev e HML, foram integradas e publicadas em produção as seis PRs de release:

| Aplicação | PR | Commit de merge | Workflow PUBLISH |
| --- | --- | --- | --- |
| Dashboard | [#71](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/71) | adb91f7 | [#50613314926](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50613314926) |
| Usuários | [#62](https://github.com/vyracare/vyracare-app-user-mfe/pull/62) | d1943c4 | [#50613453199](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50613453199) |
| Procedimentos | [#50](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/50) | c7807d5 | [#50613595156](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50613595156) |
| Perfil | [#55](https://github.com/vyracare/vyracare-app-profile-mfe/pull/55) | 5c649a1 | [#50613763175](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50613763175) |
| Financeiro | [#98](https://github.com/vyracare/vyracare-app-finance-mfe/pull/98) | 22a6e1c | [#50613917603](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50613917603) |
| Shell | [#161](https://github.com/vyracare/vyracare-app-shell/pull/161) | 60fb80f | [#50614112870](https://github.com/vyracare/vyracare-app-shell/actions/runs/50614112870) |

Todos os workflows PUBLISH terminaram com sucesso. Em Procedimentos, a criação automática do PR recebeu HTTP 502; o job foi reexecutado com sucesso antes da integração.

## Verificação HTTP após a promoção

| Aplicação | CloudFront produção | Raiz | remoteEntry.js |
| --- | --- | --- | --- |
| Dashboard | https://d3dtvolcohpeqn.cloudfront.net | 200 | 200 |
| Usuários | https://d2r6ze9ogurvf9.cloudfront.net | 200 | 200 |
| Procedimentos | https://d358sdfw6lk7th.cloudfront.net | 200 | 200 |
| Perfil | https://d3ko4u9he32ku6.cloudfront.net | 200 | 200 |
| Financeiro | https://d13ueuillnqp0s.cloudfront.net | 200 | 200 |
| Shell | https://d13ugmrrfi5a31.cloudfront.net | 200 | n/a |

No Shell, /login também respondeu 200. O Shell da release HML mantém referências a domínios HML distintos dos endereços de produção acima. Isso confirma que os deploys recentes não reutilizaram os domínios HML.

A validação é de publicação e disponibilidade de artefatos; não equivale a um smoke autenticado completo em produção nem prova isolamento entre empresas. O smoke Android autenticado atual confirmado foi em HML e está registrado em financeiro-hml-android-smoke-2026-12-20.md.

## Limite independente

As releases Angular/Node foram publicadas, mas não equalizam o Design System: o Shell trava 2.2.0 e os cinco MFEs travam 2.0.1; o pacote HML é 2.2.0-hml.8.1. A promoção do Native Federation para o shell integrado e fluxos autenticados de produção também continua pendente. Ver angular22-hml-design-system-consumers-2026-12-20.md e native-smoke-design-system-dev-2026-12-20.md.