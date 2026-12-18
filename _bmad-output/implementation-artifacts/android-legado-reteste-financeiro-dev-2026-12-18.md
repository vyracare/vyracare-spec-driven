# Reteste do Financeiro no APK Android 1.0.1 em Dev

O emulador instalou novamente o APK original `1.0.1` build `2`, verificou o SHA-256 `0913e3b27f3a1100a9142a86d0f54e0b7366332be511c033368bc59b49a5e495` e abriu o login de Dev. O app manteve o bundle OTA `892b21fbbb4d-49525415293` após reiniciar. [Execução](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50292245555), [automação](https://github.com/vyracare/vyracare-app-mobile/commit/2f51a36dfb7758c1d1b0a2792d5adcf9e041a116).

O ensaio tentou autenticação pela interface com uma conta sintética. A automação excedeu o prazo esperando o menu autenticado. Portanto, a ida ao Financeiro e a leitura de um recebimento conhecido continuam sem comprovação nesse APK. Nenhum recebimento foi gravado. O segredo do teste foi retirado do environment após a execução.

O [ensaio anterior](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50290723326) abriu o login e confirmou a atualização na primeira tentativa, que terminou por erro de formato da entrada de teste. A segunda terminou por timeout na abertura inicial. A sequência mais recente incorporou nova tentativa de abrir a WebView no caso de inicialização lenta.

## Autenticação e diagnóstico da rota

A automação de login passou a conferir o e-mail digitado, dispensar o teclado somente quando aberto e aguardar a habilitação do botão Entrar. Dois novos ensaios instalaram o APK original, ativaram o OTA de Dev e confirmaram a navegação autenticada. No segundo, ao entrar em Recebimentos pelo menu, a WebView exibiu o erro de carregamento do módulo antes de renderizar a lista. [Primeiro reteste](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50344870209), [diagnóstico da tela](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50346270490).

Em Chromium, o ZIP do mesmo OTA conferiu com a assinatura RSA e o checksum do manifesto. Servido em `https://localhost` para a conta sintética, abriu o recebimento conhecido pelo link direto e pelo caminho Dashboard → Menu → Financeiro → Recebimentos. A entrada Webpack e a API Financeiro responderam HTTP 200. A evidência comprova o bundle e o endpoint no Chromium. A causa da falha no APK continua em investigação. Os segredos temporários dos dois ensaios concluídos foram removidos e a ausência foi conferida.

## Leitura confirmada no APK original

A execução seguinte instalou o APK `1.0.1` build `2`, preservou o OTA `892b21fbbb4d-49525415293` depois de reiniciar e autenticou a conta sintética em Dev. A WebView abriu Financeiro → Recebimentos e exibiu o registro já existente na API. A execução verificou a leitura. A etapa de gravação offline e reconciliação no APK antigo segue na matriz do checklist. O teste também manteve diagnósticos de falha com saída de categorias, sem imprimir dados da WebView. O segredo temporário foi removido após confirmar o resultado. [CI aprovado](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50348376104), [commit](https://github.com/vyracare/vyracare-app-mobile/commit/868e2adf7351a972108ee35c95348b03fa212e08).
