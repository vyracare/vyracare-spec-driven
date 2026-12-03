---
title: Resolver release versionada do dashboard no shell
type: feature
created: 2026-12-03
status: in-review
route: dispatch
---

## Objetivo

Validar experimentalmente que o shell nativo possa selecionar a release do dashboard por referência, com origem e ambiente restritos, preservando o login em caso de erro.

## Resultado e pendências

- [x] Ler referência sem cache, sem credenciais, sem redirecionamento e com tempo limite.
- [x] Restringir origem e formato do caminho por ambiente; permitir HTTP apenas em localhost explicitamente habilitado.
- [x] Validar localmente dois artefatos e a reversão no navegador, além de referência inválida e testes unitários.
- [ ] Revisar segurança e controle de publicação do ponteiro, CSP, retenção, testes autenticados e WebView.
- [ ] Configurar e validar integração real e promoção sequencial dev → hml → prod após os gates.

O ponteiro e a origem permanecem vazios nos builds dos ambientes. A sessão mantém a versão carregada até reiniciar; não há troca dinâmica do código em uma aba já inicializada. O protótipo não foi implantado.
