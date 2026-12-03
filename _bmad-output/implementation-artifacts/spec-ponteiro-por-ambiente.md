---
title: Isolar o ponteiro federado por ambiente
type: infrastructure
created: 2026-12-03
status: in-review
route: dispatch
---

## Objetivo

Alinhar o piloto ao caminho de ponteiro por ambiente e impedir que o shell aceite uma referência configurada para outro ambiente.

## Evidências e pendências

- [x] Atualizar piloto de dev para `pointers/dev/current.json` e restringir o caminho no shell.
- [x] Testar resolvedor, navegação e política S3 com dados simulados ou recursos temporários.
- [ ] Validar novamente integração real CDN + shell com o novo caminho e implementar hml/prod.
- [ ] Validar IAM/OIDC, retenção e fluxos autenticados antes da promoção sequencial.

Consulte a [estratégia de entrega](../../03-delivery/native-federation-estrategia-entrega.md). Não houve alteração nos ambientes existentes.
