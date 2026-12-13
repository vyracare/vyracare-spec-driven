# Ensaio de aba antiga durante recuperação financeira — 13/12/2026

O [PR #43 do MFE financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/43) amplia o ensaio do formulário com navegador, API e MongoDB descartáveis. Com a barreira habilitada somente na API sintética, uma segunda aba simula o pedido de um cliente antigo sem cabeçalho de versão; a API retorna 426 antes e depois de uma tentativa do formulário atual. O formulário envia versão 2 e chave de idempotência; após perda simulada da resposta e consulta de recuperação, o teste verifica que existe apenas um recebimento.

O ensaio passou localmente com navegador Chrome, Node 24.15.0 e API/MongoDB sintéticos. A [esteira 49117572326](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/49117572326) executa o cenário isolado com a API fixada na revisão `4ef4ba8`.

A segunda aba usa uma chamada HTTP representativa do cliente antigo; não executa uma versão antiga completa do aplicativo. O ensaio não cobre toda a migração de localStorage para IndexedDB, erros persistentes, WebView Android ou operações reais. A barreira e a opção do formulário continuam desativadas nos ambientes; a ativação requer estratégia de transição, validação ponta a ponta e rollback.
