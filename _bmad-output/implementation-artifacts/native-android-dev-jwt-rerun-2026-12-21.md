# Native Android Dev smoke rerun — 2026-12-21

## Resultado

O workflow [Native Federation Android WebView diagnostic, run #50738860874](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50738860874) foi reexecutado em 21/12/2026. O APK diagnóstico compilou. O job `emulator-dev-smoke` parou no preflight e informou que o JWT estava expirado ou expiraria em menos de 30 segundos. O job `emulator-hml-smoke` foi ignorado porque depende do sucesso de Dev.

O resultado não valida login, APIs autenticadas, persistência financeira nem o app instalado. Nenhum dado de usuário ou ambiente foi gravado. Os valores de `NATIVE_DEV_TEST_JWT` e `NATIVE_HML_TEST_JWT` não foram lidos nem registrados.

## Próxima tentativa

1. Entrar no ambiente Dev e obter uma sessão de teste recém-autenticada com tenant/membership ativo.
2. No GitHub, abrir `vyracare-app-mobile` → **Settings** → **Environments** → `native-dev-webview`; atualizar `NATIVE_DEV_TEST_JWT` com o `jwtToken` recém-gerado. Não compartilhar o valor no chat.
3. Entrar no ambiente HML com a conta de teste correspondente e repetir a atualização de `NATIVE_HML_TEST_JWT` em `native-hml-webview`.
4. Reexecutar **Re-run all jobs** no run acima imediatamente após atualizar os dois secrets. O preflight exige mais de 30 segundos de validade no início do job.
5. Se o preflight passar mas a API responder 401, tratar isso como problema de sessão/issuer/audience/tenant e diagnosticar separadamente; não marcar o smoke autenticado como aprovado.

## Evidência relacionada

- Run: [#50738860874](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50738860874)
- Checklist principal: [checklist-fechamento-migracao.md](checklist-fechamento-migracao.md)
- PRs de promoção ainda abertos: [Shell #190](https://github.com/vyracare/vyracare-app-shell/pull/190), [Dashboard #73](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/73), [Proceedings #52](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/52), [Profile #57](https://github.com/vyracare/vyracare-app-profile-mfe/pull/57), [User #64](https://github.com/vyracare/vyracare-app-user-mfe/pull/64).
