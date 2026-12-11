---
title: Validar integridade e entrega do pacote Native Federation
type: infrastructure
created: 2026-12-03
status: in-review
route: dispatch
---

## Intenção

Validar a integridade do pacote e identificar as condições de cache e reversão antes de habilitar a publicação dos dois formatos do dashboard.

## Evidências

- [x] Conferir proveniência, hashes, arquivos extras, referências nativas e MIME por meio de testes automatizados em branch experimental.
- [x] Preparar plano de cabeçalhos conservador sem executar upload ou alterar recursos.
- [x] Inspecionar de forma somente leitura as distribuições do dashboard nos três ambientes e testar a resposta de recurso ausente em dev.
- [x] Concluir e registrar execução do CI experimental com o novo verificador.
- [ ] Demonstrar acesso às versões antigas por URLs imutáveis, cabeçalhos reais e rollback.
- [ ] Validar fluxos reais e promover gradualmente dev, hml e prod após atender aos gates.

Detalhes e limitações em [estratégia de entrega](../../03-delivery/native-federation-estrategia-entrega.md). O plano de cabeçalhos não faz alterações nos ambientes.

A [execução experimental do CI](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/47127357436) foi concluída com sucesso, incluindo validação do pacote, testes das ferramentas e testes do dashboard.

## Incremento de integração do dashboard — 08/12/2026

O [PR 57](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/57), commit `7d3ecec`, adiciona um target Native Federation opcional com saída própria, mantendo o build e o deploy Webpack existentes. A instalação limpa e o build nativo dev passaram no [CI 48122719794](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/48122719794); o [CI padrão 48122720013](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/48122720013) também passou. Em Linux local, os builds nativo e Webpack dev e os 37 testes do dashboard passaram. Foram observados avisos de orçamento CSS e de arquivos TypeScript não utilizados; o runner também alertou sobre actions que usam Node 20.

O PR aguarda revisão independente. A conta autora não pode aprovar o próprio PR, e o GitHub informou que auto-merge não está habilitado no repositório. Nenhum merge ou deploy ocorreu nesta etapa. O incremento não configura o shell, não publica artefatos nativos e não valida sessão autenticada; a entrega progressiva dev → homologação → produção continua pendente.

## Atualização de estado — 11/12/2026

O PR 57 foi integrado em `2860601c` em 09/12/2026; a indicação anterior de revisão pendente é histórica. O target opcional de build não comprova publicação ou ativação do formato nativo. Permanecem pendentes URLs imutáveis e cabeçalhos reais, rollback e testes autenticados antes da promoção coordenada dev → hml → produção.
