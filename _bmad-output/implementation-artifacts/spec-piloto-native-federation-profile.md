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

## Evidências do piloto local

- Perfil `d6d6f74`: builds nativos development, dev, hml e production e build Webpack development passaram; os três builds otimizados contêm a URL esperada para seu ambiente. Não foi verificada a ausência de todas as URLs de outros ambientes. Os builds otimizados emitiram aviso de CSS 4,77 kB acima do orçamento de 4 kB; o builder Webpack está descontinuado.
- Perfil: 30 testes unitários passaram. Shell experimental `1ec5d3a` passou em 151 testes e registrou o remoto nativo separadamente para isolar falhas; dev/hml/prod mantêm a URL nativa vazia. O build local do shell passou.
- Chromium mobile com sessão sintética e APIs interceptadas: listagem e cadastro do perfil nativo, envio e retorno à listagem; perfil indisponível não impediu dashboard e login, e dashboard indisponível apresentou erro controlado. Os testes `0185dd3` bloqueiam chamadas externas não simuladas. Outro smoke carregou dashboard, perfil e os demais remotos Webpack, com APIs simuladas.

Esses resultados não comprovam autenticação, persistência, permissões ou tenant reais, CSP/CORS, CI, publicação dual, cache, rollback, nem dispositivo Android. O registro independente do perfil ocorre na inicialização e ainda requer revisão de segurança, política de URL versionada, testes de falhas e possibilidade de nova tentativa sem recarregar. Nenhum ambiente foi alterado.