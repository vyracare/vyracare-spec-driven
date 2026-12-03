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
