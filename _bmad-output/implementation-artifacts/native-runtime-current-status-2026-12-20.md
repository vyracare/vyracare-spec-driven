# Estado do runtime Native Federation — 20/12/2026

## Escopo verificado

Foi comparado o shell publicado mais recente em `main` com o piloto `experiment/native-five-remote-ci`, além dos workflows de build Native. A verificação foi somente de leitura; não houve publicação ou alteração de infraestrutura nesta etapa.

## Runtime vigente do shell

- O PR [#161](https://github.com/vyracare/vyracare-app-shell/pull/161) integrou a release Angular 22 mais recente em `main`, commit `60fb80f`.
- `src/app/app.routes.ts` nessa revisão importa `loadRemoteModule` de `@angular-architects/module-federation` para carregar os remotos.
- O `package.json` dessa revisão declara `@angular-architects/module-federation@22.0.0`; não declara `@angular-architects/native-federation`.
- Conclusão: o shell atualmente publicado usa o loader Webpack. Os MFEs seguem entregando `remoteEntry.js` nesse runtime.

## Limites do piloto Native

- A branch [`experiment/native-five-remote-ci`](https://github.com/vyracare/vyracare-app-shell/tree/experiment/native-five-remote-ci), commit `546e52a`, contém os testes Native e as alterações de integração do shell.
- `experiments/native-federation/README.md` classifica essa branch como protótipo e instrui que não seja publicada.
- Os ambientes HML e produção da branch têm ponteiros Native vazios e continuam configurados para carregar os remotos Webpack.
- `native-current-five-bundle-build.yml` declara “manual, no deployment”. `native-dev-shell-build.yml` gera e arquiva builds; não os publica no S3/CloudFront.
- A execução [#50609280832](https://github.com/vyracare/vyracare-app-shell/actions/runs/50609280832) aprovou a construção dos cinco pacotes e os smokes isolados. Ela não mudou um ambiente.
- A comparação com `develop` em 20/12 encontrou 67 commits exclusivos do piloto e dois commits recentes de `develop` ausentes. A diferença toca 60 arquivos e inclui harnesses e workflows experimentais; fazer merge da branch inteira transferiria mais do que o runtime.

## Próxima etapa exigida

1. Portar somente a integração necessária para uma branch baseada no `develop` atual, mantendo os builds Webpack de fallback e atualizando Angular/Node para as revisões vigentes.
2. Adicionar publicação imutável, verificação de proveniência, promoção condicional e rollback dentro das permissões reais do ambiente.
3. Testar os cinco remotos no shell integrado, com identidade autenticada e APIs de Dev; confirmar primeiro a distribuição Dev e sua reversão.
4. Promover a mesma sequência validada para HML e depois produção; validar login, rotas protegidas, permissões, isolamento de tenant e APK/WebView em cada etapa.

Essas etapas ainda não foram realizadas. O checklist principal mantém Native Federation pendente e deve continuar mostrando Webpack como runtime até haver uma promoção comprovada.
