# Teste HTTP da barreira de cliente financeiro — 13/12/2026

O [PR #36 da API financeira](https://github.com/vyracare/vyracare-api-finance/pull/36) adiciona um teste integrado para a opção `Finance:RequireInvoiceClientV2` com API e MongoDB descartáveis. Com a opção habilitada apenas no ensaio, pedidos sem versão, com versão antiga ou sem chave de idempotência são recusados e não criam recebimentos. Um pedido de versão 2 é aceito e sua repetição retorna os mesmos identificadores, mantendo três parcelas.

O ensaio passou localmente em contêineres sintéticos. A [esteira experimental 49116036133](https://github.com/vyracare/vyracare-api-finance/actions/runs/49116036133) executa a verificação contra o código do PR, em infraestrutura descartável. A barreira permanece desativada nos ambientes reais; a versão enviada pelo cliente é um mecanismo de compatibilidade, não de autenticação.

O resultado não comprova a transição com abas antigas ativas, operações pendentes no navegador, WebView Android ou segurança de uma ativação em produção. Essas verificações, a estratégia de recuperação e o rollback permanecem obrigatórios antes de habilitar o fluxo.
