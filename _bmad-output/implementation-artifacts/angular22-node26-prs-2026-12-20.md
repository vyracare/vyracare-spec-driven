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
| [Shell](https://github.com/vyracare/vyracare-app-shell/pull/159) | #159 | `develop` | Aberto, sem conflito reportado; sem check associado na consulta |
| [Dashboard](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/69) | #69 | `develop` | Check `native-build` aprovado |
| [User](https://github.com/vyracare/vyracare-app-user-mfe/pull/60) | #60 | `develop` | Check `native-build` aprovado |
| [Proceedings](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/48) | #48 | `develop` | Check `native-build` aprovado |
| [Profile](https://github.com/vyracare/vyracare-app-profile-mfe/pull/53) | #53 | `develop` | Check `native-build` aprovado |
| [Finance](https://github.com/vyracare/vyracare-app-finance-mfe/pull/96) | #96 | `main` | Aberto; checks `operation-store` e `browser-store` na fila |
| [Design System](https://github.com/vyracare/vyracare-design-system/pull/5) | #5 | `main` | `ci-lib` aprovado; publicação ignorada no contexto de PR |

O Finance MFE não possui branch remota `develop`; por isso o PR #96 foi aberto contra `main`. A PR anterior para a referência local obsoleta foi substituída. Nenhuma destas PRs foi integrada ou promovida por esta evidência. Os checks remotos e o estado de aprovação devem ser conferidos novamente antes da integração.

## Itens que continuam pendentes

- Integrar as PRs após checks, revisão e ordem adequada de dependências, começando pelo Design System e seguindo o fluxo de cada repositório.
- Publicar e consumir a versão atualizada do Design System por uma esteira autorizada, se os manifests dos aplicativos dependerem dessa publicação.
- Fazer a migração efetiva do shell e dos cinco remotes para Native Federation no builder padrão, provar manifests/pointers, cache, segurança, rollback e upload/promoção real.
- Promover as revisões em dev → homologação → produção e verificar os artefatos efetivamente servidos em cada ambiente.
- A atualização Angular/Node não altera os runtimes .NET. As seis APIs continuam no runtime .NET 10; piloto .NET 11, permissões AWS e promoção permanecem pendentes em seus itens próprios.
