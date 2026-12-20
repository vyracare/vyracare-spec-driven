# Smoke autenticado de Financeiro em HML via Android — 20/12/2026

## Evidência

A execução [#50597652249](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50597652249) terminou com sucesso em 20/12/2026. Ela construiu um APK de diagnóstico usando o bundle do Shell HML da release release/v2026.12.20.25, instalou-o no emulador Android API 35 e executou o fluxo autenticado:

- Cadastro de uma organização e usuário sintéticos em HML: HTTP 201.
- Login pelo Android WebView: HTTP 200.
- Abertura do menu Financeiro e leitura de /api/finance/entries: HTTP 200.
- A tela exibiu a lista vazia esperada.

Identificador sintético emitido pelo teste: smokefin-android-hml-50597652249-9f16fd1d. O endereço de e-mail derivado pelo script usa @example.invalid; a senha é aleatória e não foi registrada neste documento. O tenant e o usuário foram criados pelo fluxo de registro durante o teste e não houve etapa de exclusão.

## Limites

O ensaio confirma o acesso autenticado de leitura ao Financeiro em HML após as releases atuais, inclusive no Android WebView. Não valida criação de recebimentos, atomicidade, falha parcial, confirmação perdida, perfis distintos ou isolamento entre empresas. invoiceSafeCreation permanece desligado; não foi ativado por este ensaio.

O registro sintético permanece como dado de teste em HML e precisa entrar na reconciliação/limpeza controlada antes do fechamento final.