# Diagnóstico autenticado Native no Android — Dev — 21/12/2026

O shell Native foi reconstruído do `develop` após a integração do loader dinâmico no PR do shell #189. O build Dev #50722514477 gerou o artefato imutável `native-dev-versioned-web-1cb6dadc2d852f847b8d997e4b7c3a6e6292ef30`, ID `17405097568`, SHA-256 `541fe2bc97163788223d36ae42cec2d0c1b1a7ca5b27cd061e0ba81654592a51`. Não foi publicado em CloudFront nem promovido.

Na execução Android #50723889609, o APK de diagnóstico compilou e instalou no emulador API 35; o segredo `NATIVE_DEV_TEST_JWT` passou somente a validação de formato JWT. O smoke abriu `/dashboard`, pediu o pointer e o `remoteEntry.json` do Dashboard, mas não concluiu a condição de resposta HTTP 200 para manifesto e API. O log seguro registrou HTTP 401 em `/api/appointments/notifications/unread`, `/api/auth/me` e `/api/finance/notifications/unread`.

O resultado prova que o token armazenado no GitHub tem formato JWT, mas não é aceito pelas APIs atuais. A causa específica (expiração, emissor/audiência incorretos ou outra rejeição) não foi inferida. Não foram registrados nem exibidos o token ou seus claims. O carregamento dinâmico do loader já não gerou a exceção de módulo do artefato anterior.

O [PR mobile #19](https://github.com/vyracare/vyracare-app-mobile/pull/19), integrado no commit `783bf8bc5c090d3f0cf70b666be51b5d808c98eb`, acrescentou detalhes sanitizados de requisições, respostas, falhas de rede e exceções ao timeout. Os checks de contrato, Android e iOS passaram. Nenhuma publicação foi feita.

## Ações pendentes

1. Gerar uma sessão de teste atual para Dev e substituir `NATIVE_DEV_TEST_JWT` no environment `native-dev-webview` do repositório `vyracare-app-mobile`. Não compartilhar o valor em chat ou logs.
2. Reexecutar o smoke Dev e confirmar manifesto, API autenticada e renderização dos cinco microfrontends.
3. Fazer o mesmo para `NATIVE_HML_TEST_JWT` e homologação; depois avaliar a promoção Native para produção e validar smoke e rollback.
