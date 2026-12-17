# Recuperação de recebimento com a API de dev — 17/12/2026

O Chromium executou duas compilações temporárias do formulário de recebimentos com criação segura habilitada: a primeira armazenava pendências no localStorage e a segunda migrava para IndexedDB. O teste autenticou um Owner sintético em dev e usou a API Financeiro implantada no ambiente. A compilação e os dados do teste ficaram isolados do aplicativo publicado. [Execução aprovada](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50049839704).

1. O navegador enviou um único POST V2. A API respondeu 201 e devolveu três identificadores diferentes. O teste descartou a resposta antes de entregá-la ao formulário.
2. O Chromium recarregou o formulário na compilação com IndexedDB. A pendência migrou com a chave original. Uma primeira consulta recebeu um 404 simulado e a pendência permaneceu disponível.
3. A segunda consulta recebeu HTTP 200 da API real e devolveu os mesmos três identificadores. O formulário removeu as cópias da pendência do IndexedDB e do localStorage. A listagem na API confirmou os três registros. Foram observados um POST e duas consultas.

O teste não simulou falha de commit na API. Executou no Chromium com viewport móvel e não na WebView Android. A validação do formulário publicado, da barreira V2 com versões antigas, do rollback e da promoção permanece no checklist. As flags dos três ambientes não foram alteradas pelo ensaio.

O marcador `smokefin-dev-recovery-184d0eae799c` identifica a empresa, o Owner e os três recebimentos de teste em dev. A [primeira tentativa](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50049484047) criou a empresa e o Owner `smokefin-dev-recovery-b36be81e250b` e parou no seletor do formulário antes de enviar o POST. Os testes foram integrados em develop pelo [PR #81](https://github.com/vyracare/vyracare-app-finance-mfe/pull/81), merge `b5dd3b2`.

## Publicação de dev e configuração ativa

A [esteira pós-merge](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50050808752) publicou a revisão em dev e abriu o [release #82](https://github.com/vyracare/vyracare-app-finance-mfe/pull/82). A entrada Webpack respondeu HTTP 200 com `Content-Type: text/javascript`. A recuperação foi exercitada na compilação temporária. O código das três configurações do frontend ainda apresenta `invoiceSafeCreation: false` e o armazenamento durável continua desativado no provider. A variável Lambda `Finance__RequireInvoiceClientV2` está ausente nas versões `live` 17 em dev, 25 em HML e 9 em produção. O release #82 foi mantido aberto nesta etapa.
