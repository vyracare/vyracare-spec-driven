---
title: Configuração dos secrets do smoke Android Native Federation
type: operations-guide
status: awaiting-user-github-configuration
date: 2026-12-21
---

## Objetivo

Permitir que o workflow `Native Federation Android WebView diagnostic` autentique uma conta não produtiva e valide sua sessão contra a API do mesmo ambiente. Os valores são cadastrados no GitHub e não devem ser enviados em chat, issue ou log.

## Configuração recomendada

O script aceita e-mail/senha e faz login na API durante cada execução, obtendo um JWT recente. Isso evita depender de um JWT salvo que pode expirar. As contas devem existir no ambiente correspondente, ter empresa/membership ativa e perfil `Administrador`.

1. Abra [Settings → Environments do repositório mobile](https://github.com/vyracare/vyracare-app-mobile/settings/environments).
2. Em `native-dev-webview`, escolha **Edit**. Se não existir, crie o environment com esse nome exato.
3. Em **Environment secrets**, escolha **Add environment secret** e cadastre `NATIVE_DEV_TEST_EMAIL` com o e-mail da conta de smoke Dev.
4. Repita **Add environment secret** e cadastre `NATIVE_DEV_TEST_PASSWORD` com a senha dessa conta. Salve cada secret.
5. Volte à lista de environments, abra `native-hml-webview` e cadastre `NATIVE_HML_TEST_EMAIL` e `NATIVE_HML_TEST_PASSWORD` com a conta de smoke HML.
6. Não cadastre esses valores como repository variables. Use **Environment secrets**, e mantenha contas e credenciais diferentes entre Dev e HML.
7. Avise apenas que a configuração foi concluída. Não cole os valores no chat.

## Alternativa por JWT

Se optar por JWT, siga estes passos nos mesmos Environments:

1. Abra `native-dev-webview` e escolha **Add environment secret**.
2. Use o nome `NATIVE_DEV_TEST_JWT` e cole somente o JWT compacto (três partes separadas por ponto), sem o prefixo `Bearer` e sem aspas. Salve.
3. Em `native-hml-webview`, crie `NATIVE_HML_TEST_JWT` com o token de uma conta HML. Não reutilize o JWT de Dev.
4. Substitua o secret quando o token expirar ou deixe de passar no preflight. O JWT precisa ter mais de 30 segundos até expirar e claims de membership ativa; a API do mesmo ambiente precisa aceitar `GET /api/auth/employees/manage?limit=1`.

Se e-mail e senha estiverem configurados juntos, o script faz login e usa o token recém-emitido em vez do JWT salvo. Não use JWT de produção para smoke de Dev/HML.

## Execução e validação

O workflow é `Native Federation Android WebView diagnostic`, no repositório `vyracare-app-mobile`, branch `main`. A execução deve começar em Dev e só avançar a HML após Dev passar. O workflow compõe um APK diagnóstico a partir do artefato Native identificado e executa o emulator smoke; não ativa OTA nem promove produção. Antes de disparar, confirmar os identificadores atuais do run/artifact Native de cada ambiente. A configuração dos secrets sozinha não prova o smoke.

Resultado esperado no workflow: preflight autentica a conta, recebe HTTP 200 em `/api/auth/employees/manage?limit=1`, e o emulador valida a abertura dos cinco microfrontends no WebView. Nenhum JWT deve aparecer em logs ou artifacts.
