# Status das PRs de promoção Native

Data: 21/12/2026 (BRT).

## Estado observado

| Repositório | PR | Destino | Estado da PR | Checks consultados |
| --- | ---: | --- | --- | --- |
| Shell | [#190](https://github.com/vyracare/vyracare-app-shell/pull/190) | release/v2026.12.21.30 | aberta | todos passaram |
| Dashboard | [#73](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/73) | release/v2026.12.20.18 | aberta | todos passaram |
| Proceedings | [#52](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/52) | release/v2026.12.20.14 | aberta | todos passaram |
| Profile | [#57](https://github.com/vyracare/vyracare-app-profile-mfe/pull/57) | release/v2026.12.20.13 | aberta | todos passaram |
| User | [#64](https://github.com/vyracare/vyracare-app-user-mfe/pull/64) | release/v2026.12.20.17 | aberta | todos passaram |

Os checks dos cinco PRs mostram os jobs de criação do branch de release, abertura da PR e publicação Dev como aprovados. As cinco PRs continuam abertas e sem merge. O status verde confirma esses jobs isolados; não substitui validação funcional autenticada em Dev.

## Gate antes de promover

O diagnóstico Android Native mais recente terminou no preflight, pois `NATIVE_DEV_TEST_JWT` estava expirado ou a menos de 30 segundos do vencimento. O emulador não iniciou. Atualizar o secret com uma sessão Dev nova e repetir o smoke autenticado. Só depois do resultado aprovado decidir merge e promoção para HML; produção permanece depois da validação HML, com smoke e rollback.

Não alteramos PRs, branches de release nem ambientes nesta auditoria.
