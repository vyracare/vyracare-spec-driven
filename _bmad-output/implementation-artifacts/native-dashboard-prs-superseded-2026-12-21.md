# Revisão dos PRs Native antigos do Dashboard — 21/12/2026

Os PRs automáticos #79 e #81 para `develop` tinham os mesmos dez arquivos e ambos estavam em conflito. A comparação GitHub mostrou o head do #81 dois commits à frente do #79, sem commits exclusivos do #79. Por isso o #79 foi fechado como superado pelo #81.

Também comparei o conteúdo do #81 com o `develop` atual (`8c156422d77f9db83ebf00aff1b8854f767b592a`):

| Item | `develop` atual | PR #81 |
| --- | --- | --- |
| Angular Core | `22.3.4` | `^22.3.0` |
| Angular CLI | `22.3.2` | `22.3.0` |
| Native Federation | `22.3.2` | `^22.3.0` |
| Design System | `^2.2.1` | `^2.0.1` |
| Targets de build | `build`, `build-native`, `native-esbuild` | `build`, `esbuild`, `build-webpack` |
| Entry Native | `src/main.native.ts` | substitui o `src/main.ts` usado pelo Webpack |

O `develop` atual já tem `federation.config.mjs`, `src/main.native.ts`, `build-native` e `native-esbuild`. Os checks de build, teste e criação de PR dos dois branches antigos estavam verdes, mas isso não remove o conflito nem valida os regressos de versão/configuração. O PR #79 foi fechado como superado e o #81 foi fechado porque integrá-lo rebaixaria dependências e substituiria os targets atuais.

Nenhum dos PRs foi integrado e nenhum ambiente foi alterado. O próximo candidato Native deve partir do `develop` atual, manter Angular 22.3.4, CLI 22.3.2, Native Federation 22.3.2 e Design System 2.2.1, e passar os smokes autenticados antes de qualquer promoção.
