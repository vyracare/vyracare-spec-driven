---
title: Verificar claims OIDC do CI experimental
type: infrastructure
created: 2026-12-03
status: in-review
route: dispatch
---

## Objetivo

Conferir as claims efetivamente emitidas para o workflow reutilizável do piloto sem expor o token ou criar permissões AWS.

## Evidências e pendências

- [x] Testar localmente a validação das claims esperadas e recusa de valores divergentes.
- [x] Solicitar token OIDC no CI experimental e comparar as claims sem registrar o token.
- [ ] Verificar claims com GitHub Environment e configurar políticas reais após revisão.
- [x] Validar assinatura e suposição de papel AWS temporário sem permissões em ensaio isolado.
- [ ] Validar IAM Access Analyzer e políticas combinadas dos ambientes reais.

Consulte [estratégia e limitações](../../03-delivery/native-federation-estrategia-entrega.md). A verificação não altera ambientes nem assume papel AWS.

O job do piloto validou também o subject do GitHub Environment isolado nf-oidc-pilot, restrito à branch experimental e sem segredos. Ainda falta validar os ambientes reais e assumir papel AWS em ensaio autorizado.

A assinatura e a suposição de papel temporário foram verificadas no CI; o papel e a variável temporária foram removidos após o ensaio. Os ambientes reais seguem pendentes.
