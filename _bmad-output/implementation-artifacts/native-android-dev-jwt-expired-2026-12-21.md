# Diagnóstico do JWT de smoke Android Dev

Data: 21/12/2026 (BRT)

## Evidência

- Mobile PR #20 foi integrado no commit cece14ed459145bf9306d8d5a8ac3b6b1f1246b5. O preflight verifica formato JWT, expiração, nbf, vínculo ativo de tenant e consulta somente GET /api/auth/me no endpoint do ambiente selecionado. Não registra o token nem o corpo da resposta.
- Os 12 testes do Mobile passaram em Node 24.15.0. A CI do PR passou nos jobs mobile / contract, mobile / android e mobile / ios.
- O run [#50738860874](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50738860874) compilou o APK diagnóstico usando o artefato Native Dev do run #50722514477. O preflight parou antes de iniciar o emulador com a mensagem de sessão expirada ou a menos de 30 segundos do vencimento. Não houve chamada autenticada à API, navegação Android ou alteração de dados.
- O nome do secret NATIVE_DEV_TEST_JWT consta no environment native-dev-webview; o valor não foi lido. O nome NATIVE_HML_TEST_JWT também consta em native-hml-webview, mas sua validade não foi verificada.
- O teste identifica uma sessão Dev expirada. Para continuar, é necessário obter uma sessão nova em Dev com empresa/perfil ativos e atualizar NATIVE_DEV_TEST_JWT em GitHub Actions Environments. O valor não deve ser enviado por chat, issue, PR ou log. Depois, repetir o diagnóstico Dev; só então iniciar HML.

## Verificações independentes

- Os cinco pointers e os cinco manifests remotos Native responderam HTTP 200 em cada ambiente (Dev, HML e produção), totalizando 15/15 pares. Isso não valida autenticação, renderização Android, política de cache ou rollback.
- Os seis repositórios de API foram comparados em main e develop. Os SHAs e frameworks estão em [dotnet11-current-runtime-status-2026-12-21.md](dotnet11-current-runtime-status-2026-12-21.md).