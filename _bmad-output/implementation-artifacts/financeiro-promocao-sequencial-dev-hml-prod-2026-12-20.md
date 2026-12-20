---
title: Promoção sequencial do Finance MFE em Dev, HML e Prod
type: release-evidence
status: pipelines-verified
date: 2026-12-20
---

# Promoção do Finance MFE

Esta evidência registra a integração e publicação sequencial do Finance MFE. Os merges foram realizados com autorização prévia e checks verdes, na sequência develop → release → main. Esta evidência não comprova revisão formal de aprovador; as regras de aprovação obrigatória continuam pendentes. As publicações seguiram Dev → HML → Prod.

## Promoções concluídas

1. **Dev:** [PR #104](https://github.com/vyracare/vyracare-app-finance-mfe/pull/104) foi integrada em develop no merge commit 083c70ba6d5878f5f256f15b5bd51f298be12b6f. A [run #50661823396](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50661823396) terminou com sucesso e publicou o build em Dev.
2. **HML:** [PR #105](https://github.com/vyracare/vyracare-app-finance-mfe/pull/105) promoveu develop para release/v2026.12.20.46, com merge commit 6034e4b9b06869498b8260c7b7716bcd01854695. A [run #50662096938](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50662096938) terminou com sucesso e publicou o build em HML.
3. **Prod:** [PR #106](https://github.com/vyracare/vyracare-app-finance-mfe/pull/106) promoveu a release para main, com merge commit 6fa1dc6a3a5556d7465bc2916c0931221eed394f. A [run #50662631065](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50662631065) terminou com sucesso e publicou o build em produção.

## Verificação dos remotos

Em 2026-12-20, uma solicitação HEAD pública para cada artefato remoteEntry.js retornou HTTP 200. Não foi medida a quantidade de bytes do corpo.

- Dev: [remoteEntry.js](https://d3o6c5c7jpe5f0.cloudfront.net/remoteEntry.js)
- HML: [remoteEntry.js](https://dfbztyfkhd77y.cloudfront.net/remoteEntry.js)
- Prod: [remoteEntry.js](https://d13ueuillnqp0s.cloudfront.net/remoteEntry.js)

A suíte de integração sintética do lote de três parcelas também passou na [run #50661235081](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50661235081). Ela verificou a falha transacional sem gravações parciais, repetição idempotente, três faturas, um recibo e recuperação local após resposta perdida.

## Limites desta evidência

Os PRs #104, #105 e #106 alteraram/transportaram o teste e o workflow de validação; não alteraram feature gates nem ativaram a nova criação segura em nenhum ambiente. O HTTP 200 confirma que os arquivos remotos estão acessíveis; não valida autenticação, operações reais de cadastro, isolamento por empresa nem APIs autenticadas.

Não foi comprovada revisão formal de aprovador nas PRs; as regras de aprovação obrigatória continuam pendentes. Ainda não foram executados smoke tests autenticados em Dev, HML ou Prod, nem a validação do aplicativo Android/WebView. Esses itens permanecem pendentes no checklist central.
