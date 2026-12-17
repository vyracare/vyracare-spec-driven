# CORS do Financeiro e permissões em HML — 16/12/2026

A configuração mantém os cabeçalhos `authorization`, `content-type`, `idempotency-key` e `x-invoice-client-version`. A origem Android `https://localhost` foi medida na WebView em homologação. Cada API permite o shell web do mesmo ambiente e a origem Android.

| Ambiente | Shell web permitido | API Gateway |
| --- | --- | --- |
| Dev | `https://dnhcnj7sdnfel.cloudfront.net` | `mspd7uj8ne` |
| HML | `https://d2ukbrzje889m2.cloudfront.net` | `u93rhr9p30` |
| Prod | `https://d13ugmrrfi5a31.cloudfront.net` | `e60pd8ki1b` |

## Dev

O [PR #46](https://github.com/vyracare/vyracare-api-finance/pull/46) foi publicado pelo [run 49861409993](https://github.com/vyracare/vyracare-api-finance/actions/runs/49861409993). O health check retornou 200. As origens permitidas receberam 204 no preflight com o cabeçalho de permissão e os cabeçalhos esperados. Para a origem de HML, o API Gateway retornou 204 sem o cabeçalho de permissão.

O Chromium autenticou um Owner sintético no shell de Dev e carregou a lista financeira pela API real. A resposta foi 200, devolveu a origem exata do shell e mostrou a lista vazia. A conta e a empresa estão marcadas como `smokefin-cors-dev-696842482f61`. Nenhum lançamento foi criado. O [PR #48](https://github.com/vyracare/vyracare-api-finance/pull/48) integrou as listas de HML e Prod em develop, e o [run 49862539187](https://github.com/vyracare/vyracare-api-finance/actions/runs/49862539187) confirmou nova publicação em Dev.

## HML e Prod

O [release #49](https://github.com/vyracare/vyracare-api-finance/pull/49) foi publicado em HML pelo [run 49863204666](https://github.com/vyracare/vyracare-api-finance/actions/runs/49863204666). O gateway retornou 200 no health check e 204 nos preflights esperados. As duas origens autorizadas receberam o cabeçalho de permissão. A origem do shell de Prod recebeu 204 sem esse cabeçalho. O Chromium autenticou o Owner sintético `smokefin-cors-hml-586287aefa47` no shell publicado e listou lançamentos com HTTP 200. A resposta autorizou a origem de HML e a interface exibiu a lista vazia.

Após a validação de HML, o [PR #50](https://github.com/vyracare/vyracare-api-finance/pull/50) foi publicado em Prod pelo [run 49864022660](https://github.com/vyracare/vyracare-api-finance/actions/runs/49864022660). O gateway retornou 200 no health check, 401 na listagem sem token e 204 nos preflights. O shell de Prod e `https://localhost` receberam os cabeçalhos esperados. A origem de Dev recebeu 204 sem permissão. O shell de produção também redirecionou o acesso anônimo ao Financeiro para o login. O teste autenticado de produção permanece pendente.

Após as publicações, os aliases `live` do Financeiro apontavam para Dev 17, HML 25 e Prod 9, todos com runtime `dotnet10`. A inspeção dos manifests dos três ZIPs ativos confirmou `Microsoft.Bcl.Cryptography` 10.0.16 em cada versão.

Com a lista CORS ativa em HML, a [tentativa 2 do teste Android](https://github.com/vyracare/vyracare-app-mobile/actions/runs/49859521807/attempts/2) confirmou novamente a origem `https://localhost`, o login HTTP 200 e a listagem HTTP 200 pela WebView. Foi usado o APK de diagnóstico e o tenant sintético `smokefin-android-hml-49859521807-3461fdb7`. Nenhum lançamento foi criado.

## Perfis no Financeiro de HML

As contas sintéticas foram criadas no tenant `smokefin-perfis-hml-9a85692553e1`. O Financeiro com nível Leitura autenticou e consultou lançamentos com 200, e recebeu 403 ao tentar alterar o status de um lançamento inexistente. O Operacional clínico autenticou e recebeu 403 ao consultar lançamentos. O Owner recebeu 404 ao alterar o status do mesmo identificador inexistente. Nenhum lançamento foi criado. A quinta chamada concorrente, de listagem como Owner, não retornou um status registrado nessa execução. A consulta como Owner foi comprovada separadamente no [Android](android-hml-financeiro-autenticado-2026-12-16.md).

A remoção integral de usuário, vínculo e empresa de teste permanece sem procedimento comprovado em HML.

## Revalidação em 17/12/2026

O preflight de `GET /api/finance/entries` com o cabeçalho `Authorization` retornou HTTP 204 em dev, homologação e produção. Cada API retornou a origem web do próprio ambiente e `https://localhost` nos respectivos pedidos. A origem de teste fora da lista também recebeu 204, com o cabeçalho `Access-Control-Allow-Origin` ausente. Na consulta sem token, as três APIs retornaram 401. A matriz usa os endereços documentados de [Financeiro e shell](../../05-operations/environment-access-matrix.md). A autenticação e o carregamento da listagem no APK de distribuição são conferidos separadamente no [ensaio Android](android-apk-distribuicao-hml-2026-12-16.md).

## Perfis restritos no APK de distribuição em 17/12/2026

A [execução 50045615278](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50045615278) instalou o APK assinado 1.0.3, build 4, e confirmou que o bundle OTA `b5477356e226-49525988351` continuou selecionado após reiniciar. O fluxo administrativo autenticado da API de HML criou os dois funcionários na empresa sintética `smokefin-release-apk-50045615278-7303ca48`, identificados pelos sufixos `-leitura` e `-clinico`.

| Perfil | API de lançamentos | WebView Android |
| --- | --- | --- |
| Financeiro Leitura | HTTP 200 | Abriu Caixa e exibiu a lista vazia. O controle Novo lançamento estava ausente. |
| Operacional Clínico | HTTP 403 | Autenticou e abriu a navegação, com a opção Financeiro ausente. |

O teste saiu da conta de leitura pelo menu de perfil antes de autenticar como Operacional Clínico. A empresa, o Owner e os dois funcionários sintéticos permanecem em HML. Nenhum lançamento foi gravado. A recuperação de recebimentos e a compatibilidade com versões antigas permanecem no checklist. O [PR mobile #5](https://github.com/vyracare/vyracare-app-mobile/pull/5) foi integrado à branch experimental em `d187e094`.

## Isolamento entre empresas na WebView em 17/12/2026

A [execução 50047271086](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50047271086) usou o APK assinado 1.0.3, build 4, com o bundle OTA de HML `b5477356e226-49525988351`. Duas contas de teste foram cadastradas como Owner em empresas distintas. O teste autenticou cada proprietário e registrou um lançamento planejado de R$ 1,00 na respectiva empresa. As duas consultas à API retornaram somente o identificador esperado para o próprio tenant.

No mesmo emulador, o teste entrou como primeiro Owner, abriu Caixa e encontrou seu lançamento. Em seguida, saiu pelo menu de perfil, entrou como segundo Owner e encontrou somente o lançamento da segunda empresa. A WebView e a API confirmaram o isolamento no cenário exercitado. As duas empresas, os usuários Owner e os lançamentos planejados permanecem em HML com os marcadores `smokefin-release-apk-50047271086-d1389900` e `smokefin-release-apk-50047271086-b107e9de`. O [PR #6](https://github.com/vyracare/vyracare-app-mobile/pull/6) foi integrado à branch de diagnóstico em `cc6c49d3`.
