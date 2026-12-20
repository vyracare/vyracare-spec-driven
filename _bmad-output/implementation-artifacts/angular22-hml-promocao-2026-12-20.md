# Promoção Angular 22 para homologação — 20/12/2026

## Financeiro

- A branch `develop` havia sido removida. Ela foi recriada a partir do commit `bc3973ce7c3196203f3fb49d3a2f76a76dd34816` de `main`, restaurando o caminho de publicação por estágio.
- A PR [#96](https://github.com/vyracare/vyracare-app-finance-mfe/pull/96) foi redirecionada para `develop` e integrada. A execução [50592281868](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50592281868) passou e publicou em Dev.
- A PR automática [#97](https://github.com/vyracare/vyracare-app-finance-mfe/pull/97) foi integrada à release `release/v2026.12.20.44`. A execução [50592519640](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50592519640) passou build, testes e deploy de HML. O shell de HML e `/financeiro` responderam HTTP 200.
- A PR [#98](https://github.com/vyracare/vyracare-app-finance-mfe/pull/98) para `main` está aberta e não foi integrada.

## Shell e microfrontends

| Aplicação | PR para release HML | Execução HML | PR para produção |
| --- | --- | --- | --- |
| Shell | [#160](https://github.com/vyracare/vyracare-app-shell/pull/160) | [50593020070](https://github.com/vyracare/vyracare-app-shell/actions/runs/50593020070) | [#161](https://github.com/vyracare/vyracare-app-shell/pull/161) |
| Dashboard | [#70](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/70) | [50593339484](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50593339484) | [#71](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/71) |
| Usuários | [#61](https://github.com/vyracare/vyracare-app-user-mfe/pull/61) | [50593638516](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50593638516) | [#62](https://github.com/vyracare/vyracare-app-user-mfe/pull/62) |
| Procedimentos | [#49](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/49) | [50594048126](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50594048126) | [#50](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/50) |
| Perfil | [#54](https://github.com/vyracare/vyracare-app-profile-mfe/pull/54) | [50594448087](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50594448087) | [#55](https://github.com/vyracare/vyracare-app-profile-mfe/pull/55) |

Os cinco deploys de HML passaram pelo build e pelos testes configurados em CI. As páginas públicas retornaram 200: Shell `https://d2ukbrzje889m2.cloudfront.net/`, Dashboard `https://d2injcyipyvtvj.cloudfront.net/`, Usuários `https://d1qmra1m75dpb9.cloudfront.net/`, Procedimentos `https://d2k3jf7r93hruy.cloudfront.net/` e Perfil `https://dof426tafo2g9.cloudfront.net/`. Os `remoteEntry.js` de Dashboard, Usuários, Procedimentos e Perfil retornaram 200; o Shell é host e não serve esse arquivo.

Na PR de Procedimentos, build, testes e publicação em HML passaram. A execução completa terminou com falha porque a etapa automática de abertura da PR de produção recebeu HTTP 502 do GitHub. Foi aberta manualmente a PR #50 com a mesma branch de release; ela permanece sem merge.

## Limites da validação

Os códigos 200 verificam entrega estática, não carregamento autenticado nem operação com tenant. Não foram feitos smoke tests autenticados da composição completa em HML nesta etapa. Nenhuma PR para `main` foi integrada.

O CI de release registra `Build dual Federation package (experimental, no deploy)` e publica também o build Angular existente. Este lote não torna Native Federation o build padrão.

O PR [#5 do Design System](https://github.com/vyracare/vyracare-design-system/pull/5) continua aberto para `main`. O workflow do repositório é acionado em `main` e publica CodeArtifact, Storybook e Playground; não há canal Dev/HML configurado para esse pacote. Por isso ele não foi integrado durante a promoção de HML.
