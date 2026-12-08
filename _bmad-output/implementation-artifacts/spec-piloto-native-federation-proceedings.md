# Piloto Native Federation — procedimentos

**Estado:** experimental, sem implantação. **Data:** 06/12/2026.

## Objetivo

Preparar o MFE de procedimentos para Native Federation, preservando um build Webpack para comparação e reversão. O trabalho usa uma cópia isolada da `main` no commit `65ad207` e não altera os ambientes.

## Evidências

- A branch experimental `experiment/native-federation-proceedings`, commit `aa445fa`, expõe `./App` e `./Routes` no manifesto nativo e preserva o target `build-webpack`.
- Com Node 24.15.0 passaram os 19 testes unitários existentes, os builds nativos `development`, `dev`, `hml` e `production`, e o build Webpack `development`. O builder Webpack registrou avisos de descontinuação e arquivos TypeScript não usados.
- Os builds foram locais. A compilação das configurações não prova que cada pacote contém exclusivamente os endpoints corretos. Os testes unitários não comprovam integração ou persistência.
- O commit `f1cd543` executou CI do pacote dual sem deploy para [dev](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/47648097136), [homologação](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/47648097078) e [produção](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/47648097186). Os três passaram em build, verificação automatizada dos endpoints e testes. Após download, conferimos commit, ambiente e 64 hashes declarados em cada artefato e repetimos a verificação dos endpoints. A verificação se limita aos padrões reconhecidos pelo script e os artefatos ainda não foram integrados ao shell. A CI utilizou credenciais AWS para CodeArtifact, não OIDC de implantação. Foram emitidos avisos sobre actions com runtime Node 20.

## Critérios pendentes

- [x] Inspecionar a procedência e os hashes declarados dos artefatos baixados de CI de ambos os formatos e repetir a verificação das URLs por ambiente.
- [ ] Ampliar a integração experimental para testar autenticação, permissões e isolamento reais; rotas, formulário e falha controlada já têm smoke local com dados sintéticos.
- [ ] Validar segurança, CORS/CSP, cache, rollback, dispositivo Android e fluxos autenticados antes da promoção.
- [ ] Promover somente após os gates, em dev, homologação e produção, e registrar versões e evidências.

A esteira de publicação atual ainda não entrega o pacote dual. Não mesclar nem publicar esta branch antes da revisão integrada.

## Integração local com shell — 06/12/2026

O shell experimental `b62ab63` consulta um ponteiro local independente somente ao abrir procedimentos e mantém as URLs nativas de dev, hml e produção vazias. O build development e o build production passaram, assim como 152 testes existentes do shell. Em Chromium mobile, o artefato nativo dev do CI abriu listagem e formulário, enviou cadastro sintético interceptado, retornou à lista e apresentou erro controlado quando o remoto ficou indisponível, preservando o login. O dashboard não consultou o remoto antes da navegação. O commit `10ac63d` repetiu o fluxo com os artefatos de hml e produção, conferindo o host esperado do POST simulado. Os servidores foram encerrados.

Todos os POSTs foram interceptados, as demais chamadas externas bloqueadas ou simuladas e o JWT foi sintético. Os ensaios não comprovam autenticação, autorização, isolamento, persistência ou funcionamento dos ambientes reais; também não validam CDN, CSP ou Android instalado. A integração é experimental e não foi publicada.

O smoke local `629b632` carregou dashboard, perfil e procedimentos nativos na mesma sessão, sem consultar procedimentos antes da navegação correspondente; também concluiu o cadastro simulado e a falha isolada. Usou os artefatos dev de perfil e procedimentos, com chamadas externas simuladas ou bloqueadas. Não comprova compatibilidade em uma sessão real ou em outros navegadores.

## Integração do build nativo opcional — 08/12/2026

O [PR 44](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/44), commit `b5d76e1`, acrescentou um target nativo opcional e validação de instalação limpa e build, mantendo Webpack como build e deploy padrão. Os builds nativo e Webpack dev e 19 testes passaram localmente em Linux; o [CI nativo 48130680690](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/48130680690) e o [CI padrão 48130681078](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/48130681078) passaram. O build Webpack apresentou avisos de descontinuação e arquivos TypeScript não utilizados.

O incremento foi integrado e publicado em ordem: [dev 48131281263](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/48131281263), [homologação 48131701919](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/48131701919) e [produção 48132451845](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/48132451845). Os remotos `remoteEntry.js` Webpack responderam HTTP 200 após as respectivas publicações. Isso não comprova fluxos autenticados, permissões, persistência ou funcionamento no aplicativo instalado. Os artefatos nativos não foram publicados nem ativados; a migração Native Federation continua pendente.
