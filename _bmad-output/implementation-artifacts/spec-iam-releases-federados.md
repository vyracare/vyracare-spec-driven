---
title: Modelar acesso IAM para releases federados
type: infrastructure
created: 2026-12-03
status: in-review
route: dispatch
---

## Objetivo

Restringir o desenho de acesso a releases e ponteiros por responsabilidade, ambiente e identidade do workflow, sem modificar políticas existentes.

## Evidências e pendências

- [x] Modelar permissões separadas de upload e promoção e confiança OIDC restrita.
- [x] Simular dez operações com o IAM Policy Simulator sem criar recursos.
- [ ] Validar as políticas no IAM Access Analyzer: a identidade disponível recebeu AccessDenied para `access-analyzer:ValidatePolicy`.
- [ ] Confirmar claims OIDC reais, nomes de ambiente/branch e políticas combinadas; definir auditoria, retenção e manutenção.
- [ ] Integrar os caminhos propostos ao shell e publicador e testar antes de qualquer promoção.

Detalhes em [estratégia de entrega](../../03-delivery/native-federation-estrategia-entrega.md). Não foram criados papéis ou alteradas permissões na AWS.
