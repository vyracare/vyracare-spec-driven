# Piloto Native Federation — procedimentos

**Estado:** experimental, sem implantação. **Data:** 06/12/2026.

## Objetivo

Preparar o MFE de procedimentos para Native Federation, preservando um build Webpack para comparação e reversão. O trabalho usa uma cópia isolada da `main` no commit `65ad207` e não altera os ambientes.

## Evidências

- A branch experimental `experiment/native-federation-proceedings`, commit `aa445fa`, expõe `./App` e `./Routes` no manifesto nativo e preserva o target `build-webpack`.
- Com Node 24.15.0 passaram os 19 testes unitários existentes, os builds nativos `development`, `dev`, `hml` e `production`, e o build Webpack `development`. O builder Webpack registrou avisos de descontinuação e arquivos TypeScript não usados.
- Os builds foram locais. A compilação das configurações não prova que cada pacote contém exclusivamente os endpoints corretos. Os testes unitários não comprovam integração ou persistência.

## Critérios pendentes

- [ ] Conferir URLs por ambiente e procedência dos artefatos dos dois formatos, e automatizar os builds e testes no CI sem deploy.
- [ ] Integrar o remoto ao shell experimental e testar rotas, navegação, formulários, falhas, autenticação e isolamento com dados sintéticos.
- [ ] Validar segurança, CORS/CSP, cache, rollback, dispositivo Android e fluxos autenticados antes da promoção.
- [ ] Promover somente após os gates, em dev, homologação e produção, e registrar versões e evidências.

A esteira de publicação atual ainda não entrega o pacote dual. Não mesclar nem publicar esta branch antes da revisão integrada.
