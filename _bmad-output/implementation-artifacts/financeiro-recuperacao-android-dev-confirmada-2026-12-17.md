# Recibo recuperado no Android após a retirada da política V2 em dev

O [teste Android](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50122027975) usou um emulador API 35 e um APK de diagnóstico com o shell de dev. A API de autenticação de dev emitiu a sessão para uma conta Owner sintética. A automação instalou a mesma sessão na WebView do emulador antes e depois de reiniciar o processo, para testar a persistência da pendência separadamente da tela de login.

1. O formulário publicado enviou um POST V2 e a API respondeu 201 com três parcelas. O teste registrou os identificadores e interrompeu a entrega da resposta à WebView. O formulário exibiu a operação pendente.
2. O processo Android foi encerrado e reiniciado. A inscrição foi removida enquanto o recebimento ainda estava pendente. O [deploy da API](https://github.com/vyracare/vyracare-api-finance/actions/runs/50053622253/attempts/10) publicou a versão `28` no alias `live` e a política da empresa passou a `requiresClientV2: false`.
3. O formulário do processo reiniciado ainda encontrou a pendência e bloqueou o cadastro legado. O operador de teste acionou **Consultar recebimento**. A WebView recebeu HTTP 200 na rota da operação original e voltou à lista de recebimentos.
4. Uma consulta de conferência à mesma rota comparou os três identificadores com os do POST original. A automação confirmou que a WebView não enviou outro POST. Uma segunda conferência autenticada encontrou exatamente três parcelas para o marcador `smokefin-dev-android-v2-91bd146219944a68-50122027975-1`.

Foram removidos o segredo temporário e a variável de modo de teste do repositório mobile. A automação foi integrada à branch experimental pelo [PR #7 do app](https://github.com/vyracare/vyracare-app-mobile/pull/7), merge `ddfa1d99e8f2d6fa8b818399a887b7d3290087d8`. O ensaio cobriu a recuperação no mesmo perfil do Android em dev. A matriz de clientes antigos, outros dispositivos e homologação continua no checklist.
