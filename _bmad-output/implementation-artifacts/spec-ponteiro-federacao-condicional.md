---
title: Proteger publicação do ponteiro federado
type: infrastructure
created: 2026-12-03
status: in-review
route: dispatch
---

## Objetivo

Evitar sobrescrita concorrente do ponteiro e impedir que um release inconsistente seja selecionado durante o piloto.

## Evidências e pendências

- [x] Validar o pacote e todos os arquivos distribuídos antes de uma atualização experimental.
- [x] Usar escrita condicional com ETag e revisão distinta em cada atualização.
- [x] Testar conflitos e reversão no S3 temporário e excluir o bucket após o ensaio.
- [ ] Impor controles IAM/S3, imutabilidade e auditoria fora do protótipo.
- [ ] Validar o fluxo completo com CDN, consumidores reais e rollback antes de promover dev, hml e prod.

O piloto permanece restrito a bucket temporário e não altera a entrega existente. Consulte a [estratégia de entrega](../../03-delivery/native-federation-estrategia-entrega.md).

Uma política restritiva também foi exercitada com S3 real em um bucket descartável: recusou operações incondicionais, sobrescrita e exclusão. Isso não substitui o desenho de IAM, retenção e exceções de manutenção para os ambientes reais.
