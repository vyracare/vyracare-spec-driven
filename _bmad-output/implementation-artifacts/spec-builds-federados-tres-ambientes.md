---
title: Validar builds federados dos três ambientes
type: infrastructure
created: 2026-12-03
status: in-review
route: dispatch
---

## Objetivo

Verificar em CI, sem publicar, os pacotes duplos de dev, homologação e produção e conferir a separação dos endpoints compilados.

## Evidências e pendências

- [x] Criar verificação automatizada dos endpoints em ambos os formatos.
- [x] Gerar os três pacotes em branches experimentais e conferir hashes e proveniência.
- [ ] Validar publicação, autenticação, permissões, CDN e rollback em cada ambiente, nessa ordem.

Veja detalhes e links das execuções na [estratégia de entrega](../../03-delivery/native-federation-estrategia-entrega.md). Nenhum ambiente foi alterado.
