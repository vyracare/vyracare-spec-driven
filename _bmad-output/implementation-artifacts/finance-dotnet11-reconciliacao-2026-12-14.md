# Reconciliação do piloto .NET 11 financeiro — 14/12/2026

O PR experimental [financeiro #9](https://github.com/vyracare/vyracare-api-finance/pull/9) foi atualizado com a base develop no commit f1260a6. O conflito envolvia as versões dos pacotes JwtBearer e Bcl.Cryptography: o piloto mantém 11.0.1, enquanto a base de .NET 10 mantém suas próprias versões. A atualização incorpora o código financeiro recente, inclusive o piloto transacional e sua proteção, sem habilitar os recursos nem implantar qualquer ambiente.

A validação completa depende da execução da esteira isolada do piloto e da análise de seus resultados. A estação local não possui o SDK 11.0.101 exigido pelo projeto. Mesmo com CI verde, continuam pendentes a validação transacional ponta a ponta, o piloto real em Lambda, a revisão de segurança e a promoção dev → homologação → produção.

A [esteira 49281549414](https://github.com/vyracare/vyracare-api-finance/actions/runs/49281549414) concluiu com sucesso: auditoria de dependências, testes, verificações HTTP de permissões e isolamento, pacote sintético e transação em MongoDB descartável. Esses resultados não substituem a validação no Lambda e nos ambientes reais.
