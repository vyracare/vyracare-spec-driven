# Financeiro publicado em homologação — 16/12/2026

O smoke em Chromium abriu o shell de HML com viewport móvel. O cadastro de uma empresa de teste pelo serviço de autenticação de HML retornou HTTP 201. O login pelo formulário publicado retornou HTTP 200 e a conta recebeu vínculo Owner.

A navegação direta para `/financeiro/movimentacoes` carregou o `remoteEntry.js` do Financeiro de HML com HTTP 200 e MIME JavaScript. O GET de lançamentos no API Gateway de HML retornou HTTP 200 com uma lista vazia, e o navegador exibiu o estado sem lançamentos. O smoke não usou respostas simuladas.

O usuário e a empresa são sintéticos e ficaram identificados em HML pelo marcador `smokefin-hml-20261216-bdf06e5ec7`. Nenhum lançamento foi criado. A validação cobriu o release atualmente publicado, com conta proprietária. Permanecem pendentes a validação com perfis restritos, a WebView Android, recuperação financeira e o teste de qualquer release novo antes da promoção.
