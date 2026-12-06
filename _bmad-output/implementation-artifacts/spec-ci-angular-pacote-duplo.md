# Pacote dual de federação no CI Angular

**Estado:** CI integrado e validado após merge. Sem deploy. **Data:** 06/12/2026.

## Objetivo

Permitir que o CI compartilhado gere, quando explicitamente solicitado, um artefato com os formatos Webpack e Native Federation do mesmo commit e configuração de ambiente. Sem a opção, preservar o build e o artefato existentes. A publicação, cache, CD e rollback permanecem fora deste incremento.

## Implementação e evidências

A branch `feat/dual-federation-ci` da infraestrutura, commit `e7e4816`, isola o suporte opcional já experimentado, a conferência de checkout limpo, empacotamento com hashes e validação dos endpoints reconhecidos. Os 21 testes locais dos scripts passaram em Node 24.15.0. O verificador de URLs aceita os formatos previstos de API Gateway na região configurada no código; ele não é uma auditoria geral de todas as URLs possíveis.

No financeiro, o commit experimental `8ad7ea1` solicitou o pacote dual ao workflow isolado. Passaram os CIs para [dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47652309065), [hml](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47652309071) e [produção](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47652309079). O [CI Webpack padrão](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47652325303) também passou. Após download, foram conferidos commit, ambiente, 62 hashes declarados e os endpoints reconhecidos de cada pacote dual; o artefato Webpack continha `remoteEntry.js` e `index.html`.

O [PR 6](https://github.com/vyracare/vyracare-infra-pipes-angular/pull/6) foi integrado à `main` no commit `f402733992ae72a4312d89c50d8d404aec9e65c2`. Os commits de teste `b72b580` e `8a1ab1f` iniciaram novas execuções usando `@main` para conferir, respectivamente, o pacote dual e o fluxo Webpack padrão. Nenhum desses fluxos faz deploy ou abre PR automaticamente.

Após o merge, passaram os CIs duais em [dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47652650774), [hml](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47652650779) e [produção](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47652650760), além do [CI Webpack padrão](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47652668785). O log do build dual dev identificou o commit integrado da infraestrutura. Os avisos de actions com runtime Node 20 permanecem pendentes.

## Critérios pendentes

- [x] Confirmar os CIs com pacote dual para dev, hml e produção e conferir os artefatos gerados.
- [x] Confirmar o CI padrão em um consumidor Webpack existente antes do merge.
- [x] Confirmar os CIs posteriores ao merge da revisão integrada.
- [ ] Definir e testar separadamente armazenamento versionado, OIDC, cache, CD e rollback antes de publicar os módulos nativos.
