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
| [Finance](https://github.com/vyracare/vyracare-app-finance-mfe/pull/96) | #96 | main | Aberto; browser-store e operation-store passaram |
| [Design System](https://github.com/vyracare/vyracare-design-system/pull/5) | #5 | main | Aberto; ci-lib passou, publicação ignorada no PR |

O Finance MFE não possui branch remota develop; por isso o PR #96 foi aberto contra main. A PR anterior para a referência local obsoleta foi substituída. Os cinco PRs de aplicação para develop foram integrados e publicados em Dev; Finance #96 e Design System #5 continuam abertos em main. O Design System publica a partir de main, então os dois PRs não foram promovidos para evitar publicação direta em produção.

## Itens que continuam pendentes

- Integrar os PRs restantes Finance #96 e Design System #5 por um caminho que preserve a promoção dev → HML → produção; depois validar o pacote publicado e os aplicativos consumidores.
- Publicar e consumir a versão atualizada do Design System por uma esteira autorizada, se os manifests dos aplicativos dependerem dessa publicação.
- Fazer a migração efetiva do shell e dos cinco remotes para Native Federation no builder padrão, provar manifests/pointers, cache, segurança, rollback e upload/promoção real.
- Promover as revisões em dev → homologação → produção e verificar os artefatos efetivamente servidos em cada ambiente.
- O servicing .NET 10 está publicado nos três ambientes. O piloto .NET 11, permissões AWS e smoke autenticado de negócio permanecem pendentes em seus itens próprios.

## Atualização após integração em Dev — 20/12/2026

Os cinco PRs de aplicação foram integrados em develop. Os workflows de Dev passaram: [Shell 50589316793](https://github.com/vyracare/vyracare-app-shell/actions/runs/50589316793), [Dashboard 50589316046](https://github.com/vyracare/vyracare-app-dashboard-mfe/actions/runs/50589316046), [User 50589316660](https://github.com/vyracare/vyracare-app-user-mfe/actions/runs/50589316660), [Proceedings 50589316628](https://github.com/vyracare/vyracare-app-proceedings-mfe/actions/runs/50589316628) e [Profile 50589316437](https://github.com/vyracare/vyracare-app-profile-mfe/actions/runs/50589316437). As entradas CloudFront Dev de Shell, Dashboard, User, Proceedings e Profile responderam HTTP 200.

A esteira criou PRs de promoção que ainda estão abertos: Shell #160, Dashboard #70, User #61, Proceedings #49 e Profile #54. A promoção para HML e produção não foi feita. Finance #96 e Design System #5 permanecem abertos em main. O corte do Shell continua apontando para Module Federation/Webpack no fluxo padrão; os builds Native que passaram no CI continuam opcionais. Portanto, esta rodada atualizou e publicou Angular/Node parcialmente em Dev, mas não concluiu a migração para Native Federation nem equalizou todos os ambientes.
