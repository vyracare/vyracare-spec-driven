# Recuperação financeira Android e fila de PRs — 20/12/2026

## Android

- O PR [mobile #3](https://github.com/vyracare/vyracare-app-mobile/pull/3) foi integrado em 20/12/2026 no commit `2553b75daf4c3109bb0dd846a49085e0cfa06e75`. Os checks `mobile / contract`, `mobile / android` e `mobile / ios` passaram na execução [#50132428889](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50132428889). O PR adiciona esteiras diagnósticas; não publica no Google Play.
- A recuperação de recebimento na WebView Android em Dev passou na execução [#50122027975](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50122027975), incluindo a etapa “Exercise Dev invoice recovery in the Android emulator”.
- A recuperação de recebimento na WebView Android em HML passou na execução [#50129368263](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50129368263), incluindo “Exercise HML invoice recovery in the Android emulator”.
- A instalação do APK legado e leitura financeira após OTA de Dev passou nos perfis Pixel 2 e Pixel 3, ambos Android 15, na execução [#50500501241](https://github.com/vyracare/vyracare-app-mobile/actions/runs/50500501241).

Isso valida caminhos automatizados específicos em emulador. Ainda não comprova perda real de conectividade, transferência de pendência entre dispositivos físicos, compatibilidade completa de escrita de todas as versões antigas ou recuperação em produção.

## Fila de PRs de release

Consulta à fila aberta em 20/12 encontrou 34 PRs abertos no MFE financeiro e 11 na API financeira, vários gerados por automações para branches de release anteriores. Os dois candidatos mais recentes para `main` observados foram:

- [MFE financeiro #95](https://github.com/vyracare/vyracare-app-finance-mfe/pull/95): branch `release/v2026.12.17.42`, todos os checks passaram, inclusive deploy de HML. O diff muda `invoiceTenantPolicy` de `false` para `true` em `environments.hml.ts`.
- [API financeira #60](https://github.com/vyracare/vyracare-api-finance/pull/60): branch `release/v2026.12.17.23`, testes, build e deploy de HML passaram. O diff adiciona ao workflow dois parâmetros de tenant para HML.

Os PRs permanecem abertos. A fila não foi mesclada em lote: revisar a configuração de política e testar o efeito funcional em HML antes de promover; depois reconciliar os PRs mais antigos para não publicar uma branch obsoleta.

## Pendências confirmadas

1. Testar falhas de conexão e recuperação entre versões e dispositivos físicos; validar em produção só com plano de teste autorizado e sem alterar dados reais.
2. Fazer validação funcional em HML da política `invoiceTenantPolicy` antes de integrar o MFE #95.
3. Reconciliar os 34 PRs do MFE e 11 da API financeira, preservando a ordem dev → HML → produção.
