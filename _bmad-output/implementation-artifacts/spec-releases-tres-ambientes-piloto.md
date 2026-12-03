---
title: Validar isolamento de releases nos três ambientes
type: infrastructure
created: 2026-12-03
status: in-review
route: dispatch
---

## Objetivo

Ampliar os testes do piloto para caminhos de dev, homologação e produção, sem alterar os ambientes existentes.

## Evidências e pendências

- [x] Restringir os adaptadores e caminhos do piloto ao ambiente escolhido.
- [x] Testar políticas de hml e production em buckets descartáveis e remover os recursos.
- [x] Testar resolvedor do shell para os três caminhos com respostas simuladas.
- [ ] Validar CDN, IAM/OIDC, WebView e fluxos autenticados em cada ambiente antes de promover.

Veja [estratégia e limitações](../../03-delivery/native-federation-estrategia-entrega.md).
