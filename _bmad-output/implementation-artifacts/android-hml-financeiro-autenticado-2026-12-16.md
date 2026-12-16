# Financeiro autenticado na WebView Android HML em 16/12/2026

O [run 49859521807](https://github.com/vyracare/vyracare-app-mobile/actions/runs/49859521807) instalou no emulador Android API 35 o APK de diagnóstico `1.0.3-hml-ci-smoke`, build `10304`. O APK usa o artefato do shell HML do run `49525988351`, commit `b5477356e2266ec1622bbbc0efaef8a28cb714d8`. O teste permanece no branch experimental do [PR mobile #3](https://github.com/vyracare/vyracare-app-mobile/pull/3).

O teste usou o formulário de login e o menu do aplicativo. O protocolo de depuração foi restrito ao emulador para observar a origem da WebView e os códigos HTTP. A origem observada foi `https://localhost`. O registro da empresa sintética retornou 201. A autenticação retornou 200 e abriu o dashboard. O menu Financeiro → Caixa carregou a listagem real de lançamentos de HML com HTTP 200 e exibiu a lista vazia.

A empresa e o usuário Owner criados no ensaio estão identificados pelo marcador `smokefin-android-hml-49859521807-8e9573bb`. Nenhum lançamento foi criado. O ambiente não tem uma rotina de limpeza completa verificada para esse registro e seu vínculo de tenancy.

A conferência do APK de distribuição 1.0.3 build 4 também mostrou o esquema Android `https` na configuração Capacitor. O login nesse APK, o fluxo OTA, os perfis restritos e a recuperação de operações seguem pendentes. A execução de diagnóstico não publicou uma versão Android.

Um preflight separado da API Financeiro de HML com origem `https://localhost` retornou 204 e `Access-Control-Allow-Origin: *`. O teste autenticado confirma o funcionamento na configuração atual. A lista explícita de origens está em [PR Financeiro #46, escopo Dev](https://github.com/vyracare/vyracare-api-finance/pull/46).
