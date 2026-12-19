# Recuperação financeira na WebView Android de HML

Data do ensaio: 17/12/2026. Evidência revisada em 19/12/2026.

## Execução

A [execução 50129368263](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50129368263) passou no workflow `Experimental HML Android invoice recovery`, branch `experiment/android-hml-invoice-recovery`, commit `40f04e6afc2d9edf018c1676e91a40f634a86787`.

O workflow montou um APK diagnóstico HML com o artefato do shell `release/v2026.12.15.24` (SHA `b5477356e2266ec1622bbbc0efaef8a28cb714d8`), e executou o fluxo em um emulador Pixel 2, Android API 35. Não é o APK assinado distribuído pela Play Store.

## Resultado observado

- A tela de login HML abriu na WebView e a API de autenticação emitiu uma sessão para a identidade sintética do piloto.
- O cliente enviou um recebimento V2 com chave de idempotência. A API HML confirmou três parcelas; o teste interrompeu a resposta à WebView depois da confirmação.
- O teste aguardou a retirada da exigência V2 e a pausa de novas criações em HML. O formulário continuou bloqueando uma gravação legada enquanto a operação original estava pendente.
- Após reiniciar o processo Android, a pendência permaneceu. A consulta da chave original retornou as mesmas três parcelas e o teste confirmou que nenhum segundo POST foi enviado.

O log registra o marcador sintético `smokefin-hml-fechamento-eb94bbebe2354ed9-50129368263-1`. A empresa e o recebimento com três parcelas permanecem como dados sintéticos em HML; a execução não os excluiu.

## Limites

Este ensaio comprova recuperação após perda da resposta e reinício do processo em um emulador HML. Ele não comprova o comportamento do APK legado distribuído pela Play, reconciliação entre dispositivos diferentes, mudanças de conectividade, aparelho físico ou fluxo equivalente em produção. A matriz Android continua aberta.
