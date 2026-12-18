# Reteste do Financeiro no APK Android 1.0.1 em Dev

O emulador instalou novamente o APK original `1.0.1` build `2`, verificou o SHA-256 `0913e3b27f3a1100a9142a86d0f54e0b7366332be511c033368bc59b49a5e495` e abriu o login de Dev. O app manteve o bundle OTA `892b21fbbb4d-49525415293` após reiniciar. [Execução](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50292245555), [automação](https://github.com/vyracare/vyracare-app-mobile/commit/2f51a36dfb7758c1d1b0a2792d5adcf9e041a116).

O ensaio tentou autenticação pela interface com uma conta sintética. A automação excedeu o prazo esperando o menu autenticado. Portanto, a ida ao Financeiro e a leitura de um recebimento conhecido continuam sem comprovação nesse APK. Nenhum recebimento foi gravado. O segredo do teste foi retirado do environment após a execução.

O [ensaio anterior](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50290723326) abriu o login e confirmou a atualização na primeira tentativa, que terminou por erro de formato da entrada de teste. A segunda terminou por timeout na abertura inicial. A sequência mais recente incorporou nova tentativa de abrir a WebView no caso de inicialização lenta.

