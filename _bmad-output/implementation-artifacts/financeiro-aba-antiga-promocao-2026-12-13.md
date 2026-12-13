# Promoção do ensaio de transição financeira — 13/12/2026

O [PR #43 do MFE financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/43) foi integrado após o sucesso da [esteira de navegador e API 49117572326](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49117572326) e da suíte principal. A alteração contém apenas o ensaio e sua configuração de CI.

As publicações foram concluídas em [desenvolvimento 49117832798](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49117832798), [homologação 49118030082](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49118030082) e [produção 49118414557](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49118414557), nessa ordem. Após as publicações, os respectivos arquivos remotos responderam HTTP 200 com conteúdo JavaScript.

O teste simula a chamada de uma aba antiga; não executa um aplicativo antigo completo nem WebView Android. Não houve ativação da barreira ou do fluxo atômico. Um teste autenticado real dos ambientes também não foi realizado nesta promoção.
