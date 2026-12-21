# Smoke HML sem JWT e OTA Android Dev — 21/12/2026

## Smoke Android autenticado em HML

- Execução [#50922166090](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50922166090) concluída com sucesso no emulador Android API 35.
- O fluxo criou uma conta e uma empresa sintéticas (POST /api/auth/register HTTP 201), autenticou (POST /api/auth/login HTTP 200) e leu o Financeiro (GET /api/finance/entries HTTP 200). A lista financeira da empresa sintética apareceu vazia, como esperado.
- O workflow Experimental HML Android emulator smoke não lê NATIVE_HML_TEST_JWT nem NATIVE_DEV_TEST_JWT. Ele registra e autentica a própria conta sintética. Para obter o artefato privado do shell, lê o secret existente PAT_TOKEN; não é necessário criar ou substituir outro secret.
- Para repetir: em vyracare-app-mobile → Actions → Experimental HML Android emulator smoke → Run workflow, use a branch main e informe source_run_id=50920543275. O workflow verifica que o run é PR TO MAIN, branch release/*, conclusão success e deploy HML aprovado antes de baixar mobile-shell-dist.
- Os dados sintéticos dos smokes e do teste de idempotência API HML precisam de limpeza/retention confirmada. Não incluir tokens ou senhas em documentação ou chat.

## OTA Dev no APK legado

- Execução [#50924847291](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50924847291) passou no emulador Android API 35 (Pixel 2).
- O workflow baixou o APK original 1.0.1 build 2 do asset privado e verificou SHA-256 0913e3b27f3a1100a9142a86d0f54e0b7366332be511c033368bc59b49a5e495.
- O APK instalou e abriu a tela de login Dev. O pacote OTA b91e1741352e-50913675404 foi baixado e continuou selecionado após reiniciar o app.
- Essa evidência é de emulador. A instalação/OTA no aparelho físico continua pendente. A execução foi disparada na branch experimental experiment/android-dev-legacy-apk-smoke; a mudança de workflow_dispatch ainda não foi promovida à main.

## Distinção de workflows e secrets

O workflow de diagnóstico Native Federation Android WebView diagnostic é outro fluxo e pode usar NATIVE_DEV_TEST_JWT ou NATIVE_HML_TEST_JWT (ou credenciais sintéticas próprias) conforme seus inputs. Esses secrets não são necessários para o smoke HML acima. Não compartilhe os valores.

## Checklist atualizado

- [x] Smoke autenticado de leitura Financeiro em HML via emulador, com registro 201, login 200 e leitura 200.
- [x] Instalação do APK legado original e retenção do OTA Dev após reinício em emulador.
- [ ] Executar e registrar OTA no aparelho Android físico.
- [ ] Confirmar a limpeza/retenção dos registros sintéticos HML.
- [ ] Concluir os gates de armazenamento financeiro seguro, Native Federation atual e .NET 11 real descritos no checklist principal.
