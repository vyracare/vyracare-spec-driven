---
title: Publicar releases imutáveis no piloto
type: infrastructure
created: 2026-12-03
status: in-review
route: dispatch
---

## Objetivo

Preparar publicação versionada que permita retomada após falha sem sobrescrever arquivos de uma release existente.

## Evidências e pendências

- [x] Validar pacote e publicar condicionalmente em bucket restrito ao piloto.
- [x] Comparar conteúdo e cabeçalhos de objetos existentes; testar retomada parcial simulada.
- [x] Testar repetição de upload no S3 com dados sintéticos e remover o bucket temporário.
- [x] Integrar com verificação de CDN e troca condicional do ponteiro em ensaio conjunto.
- [ ] Definir identidade, assinatura, retenção, IAM e implantação segura nos ambientes reais.

Detalhes em [estratégia de entrega](../../03-delivery/native-federation-estrategia-entrega.md). Não há alteração em dev, hml ou prod.

O ensaio integrado usou dois pacotes reais, CloudFront e S3 temporários e shell com sessão/APIs simuladas; teste de ETag antigo e reversão passaram. Veja os limites na estratégia de entrega.
