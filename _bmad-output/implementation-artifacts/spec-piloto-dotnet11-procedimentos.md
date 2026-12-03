---
title: Piloto isolado .NET 11 na API de procedimentos
type: feature
created: 2026-12-03
status: in-review
route: dispatch
baseline_commit: 'af499580f3be0ca3f70b3b3c30c4e25a4231770a'
---

## Intencao e limites

Investigar o alvo .NET 11 na API de procedimentos sem modificar ambientes ou dados reais. Usar SDK compativel, pacote Linux independente e emulador Lambda/Mongo isolados; preservar a branch de experimento para revisao e nao interpretar sucesso local como aprovacao de deploy.

## Tarefas e aceite

- [x] Comparar testes da baseline .NET 10 e do alvo .NET 11.
- [x] Gerar pacote self-contained linux-x64 e verificar inicializacao no emulador Lambda.
- [x] Verificar health, token ausente, tenant ausente, criacao sintetica e isolamento entre duas empresas em MongoDB isolado.
- [x] Registrar dependencias nativas, riscos e passos para reproducao.
- [ ] Revisar runtime, custos, patches, observabilidade e rollback no Lambda real antes de promover.

## Verificacao e revisao

Sete testes passaram em cada runtime; auditoria NuGet da API nao reportou vulnerabilidades; o teste de integracao foi executado em contêineres isolados. A primeira imagem falhou por falta de ICU, resolvida na imagem experimental. Evidencias e limites: [relatorio do piloto](../../02-architecture/dotnet11-piloto-procedimentos.md). A branch permanece experimental; nao houve revisao independente automatizada nem deploy.
