# Publicação do CORS financeiro — 11/12/2026

O [PR #31](https://github.com/vyracare/vyracare-api-finance/pull/31) atualizou a esteira de produção. Após a primeira publicação de desenvolvimento, o preflight ainda não retornava o novo cabeçalho: a implantação desse ambiente utiliza outra esteira. O [PR #33](https://github.com/vyracare/vyracare-api-finance/pull/33) ajustou também as esteiras de desenvolvimento e homologação. Nenhuma barreira de clientes foi ativada.

A publicação foi realizada na ordem prevista:

- Desenvolvimento: commit `ab918e9`, [execução 48852756157](https://github.com/vyracare/vyracare-api-finance/actions/runs/48852756157). O preflight da origem web respondeu 204 com `idempotency-key` e `x-invoice-client-version`.
- Homologação: commit `180a912`, [execução 48853249823](https://github.com/vyracare/vyracare-api-finance/actions/runs/48853249823). O mesmo preflight retornou 204 com ambos os cabeçalhos.
- Produção: commit `c27d0d3`, [execução 48853994035](https://github.com/vyracare/vyracare-api-finance/actions/runs/48853994035). O mesmo preflight retornou 204 com ambos os cabeçalhos.

As três respostas anunciaram `access-control-allow-origin: *`, conforme configuração atual. O teste é apenas de CORS e não comprova autenticação, operações financeiras ou integridade do fluxo parcelado. Permanecem pendentes a integração do cliente ao fluxo idempotente, a estratégia para clientes antigos, testes de recuperação e WebView e a revisão para ativação segura.
