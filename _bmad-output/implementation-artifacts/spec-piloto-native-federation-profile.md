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
## Pacote duplo de dev no CI — 04/12/2026

A infraestrutura experimental `6ecfb1f` ampliou o verificador para ambientes com uma propriedade `apiUrl` e passou em cinco testes, inclusive rejeição de endpoint extra. O perfil `9aa19e8` alinhou o target `build-webpack` e adicionou CI experimental. A [execução 47397214250](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/47397214250) passou na preparação do pacote duplo, verificação das URLs da configuração dev e testes unitários. O artefato baixado contém `remoteEntry.js` e `native/remoteEntry.json`; não foi publicado em ambientes. O workflow usou credenciais AWS configuradas para acesso ao CodeArtifact, não validou OIDC para implantação.

Persistem CI dual e validação das URLs de hml e produção, CI de testes de navegador, entrega segura, CSP/CORS, cache, rollback, autenticação e permissões reais e aplicativo instalado. Não mesclar nem implantar antes dos gates.