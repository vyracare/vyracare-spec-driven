# Versão no transporte financeiro experimental — 11/12/2026

O [PR #40 do MFE financeiro](https://github.com/vyracare/vyracare-app-finance-mfe/pull/40) acrescenta `X-Invoice-Client-Version: 2` ao POST do transporte atômico experimental, preservando a chave de idempotência. Um teste do adaptador verifica os dois cabeçalhos; os oito testes da suíte focada passaram localmente. A [execução 48855094459](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/48855094459) valida a revisão no CI.

Os gateways já aceitam o cabeçalho nos três ambientes, conforme `financeiro-cors-publicacao-2026-12-11.md`. A mudança não ativa a opção do formulário nem a barreira de clientes antigos. Persistem os testes integrados de migração de operações pendentes, coexistência entre clientes, falhas, segurança e WebView antes da ativação e promoção integral.
