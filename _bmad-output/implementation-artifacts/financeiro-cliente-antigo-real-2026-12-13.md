# Ensaio com formulário financeiro histórico — 13/12/2026

O [PR #46 do MFE financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/46) amplia o teste de transição usando o código histórico fixado em `9bb4210bd3532fe99344cde0356d25c110357343`. O ensaio compila esse formulário e o atual em diretórios temporários, com API sintética e MongoDB descartável. Uma aba carrega o formulário antigo e permanece aberta quando o servidor passa a servir os arquivos atuais; outra aba carrega o formulário atual. Com a barreira habilitada apenas na API sintética, as tentativas da aba antiga recebem 426, e o formulário atual recupera o único recebimento após perda simulada da resposta.

O cenário passou localmente com Chrome e Node 24.15.0. A [esteira 49200822466](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49200822466) executa o experimento reproduzível com a revisão histórica fixada e a API na revisão `4ef4ba8`.

O teste recompila a revisão histórica com dependências do ensaio; não é uma cópia comprovada do bundle anteriormente distribuído. Ele não cobre todas as versões antigas, migração de pendências entre armazenamentos, WebView Android ou criação de recebimentos reais. A opção do formulário e a barreira continuam desativadas nos ambientes; permanecem necessários testes de recuperação, transição e rollback antes da ativação.
