# Piloto Native Federation — financeiro

**Estado:** experimental, sem implantação. **Data:** 06/12/2026.

## Objetivo

Preparar o MFE financeiro para Native Federation, mantendo o build Webpack e as guardas existentes para comparação e reversão. O piloto parte da `main` no commit `aa7932a` e não altera os ambientes.

## Evidências iniciais

- O commit `bc382d1` prepara o build nativo e mantém `./App` e `./Routes`; em Node 24.15.0 passaram os 23 testes existentes, o build nativo development e o build Webpack development. O build Webpack emitiu avisos de descontinuação e arquivos não usados.
- O shell experimental `eb590d5` carrega financeiro nativo sob demanda por ponteiro local. As configurações nativas dos ambientes permanecem vazias. Passaram builds development e production do shell e seus 152 testes existentes. No Chromium mobile, JWTs sintéticos exercitaram a visualização do proprietário, a ausência do botão de criação e o bloqueio da rota de criação para leitura, e o redirecionamento de membro sem permissão. Nenhuma escrita real foi enviada; chamadas externas foram simuladas ou bloqueadas.
- A primeira CI na branch `experiment/native-federation-finance` não conseguiu assumir a role OIDC de acesso ao CodeArtifact porque sua confiança só permite branches de desenvolvimento autorizadas. O piloto continuou na branch `feat/native-federation-finance-pilot`, commit `7a6351c`, sem alterar a política AWS e com a criação automática de PR desabilitada especificamente para essa branch.
- O CI dual sem deploy passou para [dev](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47650444588), [hml](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47650444556) e [produção](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47650444584). Após download, foram conferidos commit, ambiente, 62 hashes declarados em cada pacote e os endpoints reconhecidos pelo verificador. O teste do shell com claims sintéticas foi repetido com o artefato dev de CI. A role OIDC foi usada para acesso ao CodeArtifact, não para validar deploy.
- A [esteira convencional](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/47650444545) falhou ao baixar `angular-dist`: o resolvedor antigo leu `build.options.outputPath` como `undefined` com o novo builder. A esteira compartilhada precisa ser adaptada e validada antes de integrar a migração. Os avisos de actions com runtime Node 20 também continuam pendentes.

## Critérios pendentes

- [x] Conferir CI dual, procedência, hashes declarados e endpoints reconhecidos dos pacotes das três configurações.
- [ ] Adaptar e validar a esteira convencional para o novo builder e o pacote dual.
- [ ] Testar autenticação e autorização das APIs, isolamento multi-tenant e fluxos financeiros com dados sintéticos, incluindo valores, concorrência e permissões.
- [ ] Validar CDN, CSP, cache, rollback, Android e a entrega integrada antes de promover em dev, hml e produção.

As guardas de interface testadas não substituem autorização no servidor. Não mesclar nem publicar esta branch antes da revisão integrada.
