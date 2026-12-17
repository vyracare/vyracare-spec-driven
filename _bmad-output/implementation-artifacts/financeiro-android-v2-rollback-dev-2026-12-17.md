# Recuperação financeira na WebView Android em dev

A reconciliação foi confirmada na execução posterior em dev. [Evidência](financeiro-recuperacao-android-dev-confirmada-2026-12-17.md).

O [PR #87 do Financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/87) corrigiu o formulário de recebimentos quando a política deixa de exigir V2. O formulário consulta a pendência local mesmo com a política desativada. Enquanto existir pendência, oferece a consulta do recibo e bloqueia um novo cadastro pelo fluxo legado. A suíte passou com 64 testes e o commit `0ecb2e6d633246c1b130f45f79d6e84074cb4ecb` foi [publicado em dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50114481769).

## Validação com uma empresa sintética

O emulador Android API 35 usou um APK de diagnóstico com o shell dev `892b21fbbb4d-49525415293`. O login anônimo abriu no APK. A automação obteve a sessão do Owner sintético pelo endpoint real de autenticação a partir da origem `https://localhost`. O formulário financeiro carregou o MFE publicado em dev.

Na [primeira execução](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50058202267), a API confirmou três parcelas antes de a WebView perder a resposta. A automação falhou na reconexão ao processo Android. [Outra execução](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50113412492) parou durante a autenticação sem gravar recebimentos. A [terceira execução](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50114897955) confirmou outras três parcelas e a inscrição foi retirada pela [tentativa 5 da esteira da API](https://github.com/vyracare/vyracare-api-finance/actions/runs/50053622253/attempts/5). A automação parou durante a espera no Android e a recuperação do recibo ficou sem comprovação nesse ensaio.

A [quarta execução](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50116320943) abriu o login e parou na avaliação da autenticação pela WebView, antes de gravar. A reconciliação do recibo após reiniciar a WebView com a política retirada continua pendente. O [PR experimental #7](https://github.com/vyracare/vyracare-app-mobile/pull/7) preserva a automação e as evidências de falha.

Os dois ensaios que chegaram à API deixaram seis recebimentos sintéticos em dev, distribuídos entre os marcadores `smokefin-dev-android-v2-6d667ae75e724bb9` e `smokefin-dev-android-v2-6d667ae75e724bb9-50114897955-1`. As variáveis temporárias e o segredo do teste foram retirados. A verificação do alias após a tentativa 7 encontrou a variável ainda ativa. A variável foi removida e a [tentativa 8 da esteira da API](https://github.com/vyracare/vyracare-api-finance/actions/runs/50053622253/attempts/8) publicou a versão `26` no alias `live`. A API respondeu `requiresClientV2: false` e confirmou que as seis parcelas permaneceram acessíveis. O arquivo local de credenciais do ensaio foi removido após a conferência.

## APK Android anterior

O pacote histórico `1.0.1` build `2`, do canal dev, tem SHA-256 `0913e3b27f3a1100a9142a86d0f54e0b7366332be511c033368bc59b49a5e495`. O manifesto dev declarou compatibilidade com builds Android de 1 a 4. O [teste](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50116182736) verificou o hash do pacote, instalou o build 2 em um emulador limpo, abriu o login e verificou que a atualização `892b21fbbb4d-49525415293` do canal dev continuava selecionada após reiniciar o app. A execução verificou o login anônimo e a compatibilidade de atualização da versão antiga. O fluxo autenticado de recebimentos no APK histórico continua pendente. [PR #8 do app](https://github.com/vyracare/vyracare-app-mobile/pull/8).

## Limites para promoção

Os ensaios escreveram somente em uma empresa sintética de dev. A recuperação local protege a origem e o navegador ou app onde a pendência foi registrada. A retirada da barreira V2 precisa de um procedimento operacional para versões antigas e outros dispositivos, que podem não conhecer uma operação em aberto. O rollout continua condicionado ao checklist de dev → homologação → produção.
