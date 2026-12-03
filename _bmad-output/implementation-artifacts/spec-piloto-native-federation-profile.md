---
title: Piloto Native Federation no MFE de perfil
status: in-progress
created: 2026-12-03
---

## Objetivo

Avaliar em branch isolada a conversão do MFE de perfil para Native Federation, preservando uma opção Webpack para comparação e sem publicar ambientes. Baseline `origin/develop` do repositório de perfil: `f9d0aa21ffa9090d8a8e711b87e557f395ce07e7`.

## Critérios

- [ ] Preparar build nativo compatível com a linha Angular do shell e preservar o contrato `./App` e `./Routes`.
- [ ] Executar testes existentes e builds nativo e Webpack com configurações de ambiente verificadas.
- [ ] Validar carregamento pelo shell experimental, dependências compartilhadas, falhas controladas e fluxos com sessão sintética sem dados reais.
- [ ] Registrar limitações, diferenças de entrega, riscos, commits e evidências antes de propor promoção.

Autenticação real, permissões, tenant, CSP, CDN, rollback e Android exigem validação integrada posterior. Não mesclar ou implantar o protótipo antes dos gates e da sequência dev → hml → produção.
