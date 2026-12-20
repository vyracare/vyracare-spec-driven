# Atualização Angular 22 e Node.js 26 — 20/12/2026

## Escopo

Em branches isoladas baseadas nas branches-alvo vigentes, atualizamos o toolchain dos seis frontends Angular e do Design System. Os manifests e lockfiles apontam para Angular core/compiler 22.3.4, CLI/build tooling 22.3.2 e Node.js 26.15.1 LTS. Os cinco microfrontends mantêm o adapter Native Federation em 22.3.2. Workflows de Node dos sete repositórios também foram atualizados para Node 26.15.1.

Referências: [Angular releases](https://github.com/angular/angular/releases), [Angular version compatibility](https://angular.dev/reference/versions), [Node.js 26.15.1](https://nodejs.org/en/blog/release/v26.15.1) e [Native Federation Angular adapter](https://github.com/native-federation/angular-adapter).

## Verificações executadas localmente

O Node.js 26.15.1 foi instalado em diretório temporário e conferido contra o SHA-256 publicado pelo projeto. Nos sete worktrees, `npm ci` terminou com sucesso. Os testes somaram 107 suites e 498 casos aprovados:

| Repositório | Suites / testes | Build |
| --- | ---: | --- |
| Shell | 20 / 146 | Build padrão passou; usa builder Webpack/custom-webpack |
| Dashboard | 9 / 37 | Native Federation `dev`, `hml` e `production` passou |
| User | 10 / 38 | Native Federation `dev`, `hml` e `production` passou |
| Proceedings | 5 / 19 | Native Federation `dev`, `hml` e `production` passou |
| Profile | 6 / 30 | Native Federation `dev`, `hml` e `production` passou |
| Finance | 13 / 66 | Native Federation `dev`, `hml` e `production` passou |
| Design System | 44 / 162 | Build da biblioteca passou; alerta de builder legado existente |

O build Native dos cinco remotes é um target opcional. O builder padrão dos remotes continua sendo o target Webpack. No shell, `app.routes.ts` continua usando `@angular-architects/module-federation` e os remotes atuais apontam para `remoteEntry.js`; o helper que resolve um artefato Native não é usado pelo fluxo padrão. Portanto, esta atualização de dependências não conclui o cutover para Native Federation.

## Pull requests enviados

| Repositório | PR | Base | Estado observado |
| --- | --- | --- | --- |
| [Shell](https://github.com/vyracare/vyracare-app-shell/pull/159) | #159 | develop | Integrado; esteira Dev passou |
| [Dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/69) | #69 | develop | Integrado; build Native e esteira Dev passaram |
| [User](https://github.com/vyracare/vyracare-app-user-mfe/pull/60) | #60 | develop | Integrado; build Native e esteira Dev passaram |
| [Proceedings](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/48) | #48 | develop | Integrado; build Native e esteira Dev passaram |
| [Profile](https://github.com/vyracare/vyracare-app-profile-mfe/pull/53) | #53 | develop | Integrado; build Native e esteira Dev passaram |
| [Finance](https://github.com/vyracare/vyracare-app-finance-mfe/pull/96) | #96 | develop | Integrado; Dev passou; HML foi publicado pela release #97 |
| [Design System](https://github.com/vyracare/vyracare-design-system/pull/5) | #5 | main | Aberto; ci-lib passou, publicação ignorada no PR |

O Finance MFE não possuía branch remota develop. Ela foi recriada a partir do `main` atual para restaurar a esteira por ambientes. O PR #96 foi redirecionado para develop e integrado; a PR #97 promoveu a revisão para HML e a PR #98 para main está aberta. O PR #5 do Design System continua aberto em main. O workflow do Design System publica CodeArtifact, Storybook e Playground diretamente em main; não existe canal Dev/HML configurado para esse pacote.

## Itens que continuam pendentes

- Integrar em produção as PRs Shell #161, Dashboard #71, Usuários #62, Procedimentos #50, Perfil #55 e Finance #98 somente depois de validar a composição autenticada em HML.
- Criar uma publicação controlada Dev/HML para o Design System antes de integrar o PR #5 e confirmar como os MFEs consomem cada versão publicada.
- Publicar e consumir a versão atualizada do Design System por uma esteira autorizada, se os manifests dos aplicativos dependerem dessa publicação.
- Fazer a migração efetiva do shell e dos cinco remotes para Native Federation no builder padrão, provar manifests/pointers, cache, segurança, rollback e upload/promoção real.
- Verificar os artefatos efetivamente servidos em cada ambiente e promover para produção após a validação funcional autenticada de HML.
- O servicing .NET 10 está publicado nos três ambientes. O piloto .NET 11, permissões AWS e smoke autenticado de negócio permanecem pendentes em seus itens próprios.

## Atualização após integração em Dev — 20/12/2026

Os cinco PRs de aplicação foram integrados em develop. Os workflows de Dev passaram: [Shell 50589316793](https://github.com/vyracare/vyracare-app-shell/actions/runs/50589316793), [Dashboard 50589316046](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50589316046), [User 50589316660](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50589316660), [Proceedings 50589316628](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50589316628) e [Profile 50589316437](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50589316437). As entradas CloudFront Dev de Shell, Dashboard, User, Proceedings e Profile responderam HTTP 200.

A esteira criou PRs de promoção que já foram integrados em HML: Shell #160, Dashboard #70, User #61, Proceedings #49 e Profile #54. Finance #96 foi integrado a develop, publicou em Dev e sua release #97 passou em HML. As execuções de promoção são: [Shell 50593020070](https://github.com/vyracare/vyracare-app-shell/actions/runs/50593020070), [Dashboard 50593339484](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50593339484), [User 50593638516](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50593638516), [Proceedings 50594048126](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50594048126) e [Profile 50594448087](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50594448087). Os deploys HML passaram; no run de Proceedings, somente a etapa automática de criar PR para main falhou com HTTP 502, e a PR #50 foi aberta manualmente. As PRs de produção abertas são Shell #161, Dashboard #71, User #62, Proceedings #50, Profile #55 e Finance #98. As entradas HTML HML retornaram HTTP 200, assim como `remoteEntry.js` dos quatro remotes. Nenhuma PR para main foi integrada. O corte do Shell para Native Federation continua pendente; os builds Native que passaram no CI são opcionais.

## Promoção HML — 20/12/2026

Detalhes, URLs, resultado HTTP e limites do smoke estão em [angular22-hml-promocao-2026-12-20.md](angular22-hml-promocao-2026-12-20.md).
