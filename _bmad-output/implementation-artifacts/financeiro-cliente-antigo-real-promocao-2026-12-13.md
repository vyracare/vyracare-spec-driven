# Promoção do ensaio com formulário histórico — 13/12/2026

O [PR #46](https://github.com/vyracare/vyracare-app-finance-mfe/pull/46) foi integrado após o sucesso das esteiras de navegador e API sintéticos e da suíte principal. A revisão compreende somente o ensaio e sua configuração de execução.

As publicações foram concluídas em [desenvolvimento 49201091287](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49201091287), [homologação 49201370301](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49201370301) e [produção 49201829816](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49201829816), nessa ordem. O `remoteEntry.js` de cada ambiente respondeu HTTP 200 com conteúdo JavaScript após a respectiva publicação.

O ensaio usa código histórico recompilado com dependências atuais de teste; não garante a identidade com o bundle antigo distribuído. Não foi realizada validação autenticada real nessa promoção, e a barreira e o fluxo financeiro seguro permanecem desativados.
