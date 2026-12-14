# Promoção da retenção da evidência financeira — 14/12/2026

O [PR #52](https://github.com/vyracare/vyracare-app-finance-mfe/pull/52) foi integrado após o sucesso da [esteira de navegador 49277277554](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49277277554) e da suíte principal. A esteira baixou a cópia preservada como asset da pré-release privada, validou o SHA-256 e executou o cenário sintético. A alteração afeta apenas a configuração do teste.

As publicações automáticas concluíram em [desenvolvimento 49277688232](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49277688232), [homologação 49278045206](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49278045206) e [produção 49278693424](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49278693424), nessa ordem. O arquivo remoto de cada ambiente respondeu HTTP 200 com conteúdo JavaScript.

A consulta Android Debug Bridge ao final da promoção não encontrou dispositivo. Não houve teste Android WebView nem validação autenticada real nesta etapa. A barreira e o fluxo financeiro atômico continuam desativados.
