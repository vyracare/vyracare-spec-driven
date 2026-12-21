# Auditoria Angular e Native Federation — 21/12/2026

## Versões declaradas na `main`

A leitura dos `package.json` dos seis repositórios encontrou o mesmo baseline: `@angular/core`, `common`, `compiler`, `compiler-cli`, `forms`, `platform-browser` e `router` em `22.3.4`; `@angular/cli`, `@angular/build`, `@angular-devkit/build-angular` e `@angular/ssr` em `22.3.2`. A consulta ao npm público em 21/12/2026 confirmou esses patches como as versões estáveis mais recentes. Os cinco MFEs também declaram `@angular-architects/native-federation` em `22.3.2`.

Fontes consultadas: [Angular Core](https://www.npmjs.com/package/@angular/core), [Angular CLI](https://www.npmjs.com/package/@angular/cli), [Angular Build](https://www.npmjs.com/package/@angular/build), [Angular DevKit Build Angular](https://www.npmjs.com/package/@angular-devkit/build-angular), [Angular SSR](https://www.npmjs.com/package/@angular/ssr) e [Native Federation](https://www.npmjs.com/package/@angular-architects/native-federation).

| Repositório | SHA `main` auditado | Core | CLI / Build / SSR | Builder de build padrão | Alvo Native |
|---|---|---:|---:|---|---|
| [`vyracare-app-shell`](https://github.com/vyracare/vyracare-app-shell/commit/60fb80f65d4c3c78d96d213d3914f08a679c57f6) | `60fb80f65d4c` | 22.3.4 | 22.3.2 | `@angular-builders/custom-webpack:browser` | não existe |
| [`vyracare-app-dashboard-mfe`](https://github.com/vyracare/vyracare-app-dashboard-mfe/commit/adb91f7209d5500b3700b77ddc28a1b039be6d40) | `adb91f7209d5` | 22.3.4 | 22.3.2 | `@angular-builders/custom-webpack:browser` | `build-native` opcional |
| [`vyracare-app-user-mfe`](https://github.com/vyracare/vyracare-app-user-mfe/commit/d1943c4abee3a8100e3fa2c716803ffa79e6a97f) | `d1943c4abee3` | 22.3.4 | 22.3.2 | `@angular-builders/custom-webpack:browser` | `build-native` opcional |
| [`vyracare-app-profile-mfe`](https://github.com/vyracare/vyracare-app-profile-mfe/commit/5c649a1ab03e656edc0535eaa6c76371af045a61) | `5c649a1ab03e` | 22.3.4 | 22.3.2 | `@angular-builders/custom-webpack:browser` | `build-native` opcional |
| [`vyracare-app-proceedings-mfe`](https://github.com/vyracare/vyracare-app-proceedings-mfe/commit/c7807d51e0c185b91318b59de3f66dff6e3926ed) | `c7807d51e0c1` | 22.3.4 | 22.3.2 | `@angular-builders/custom-webpack:browser` | `build-native` opcional |
| [`vyracare-app-finance-mfe`](https://github.com/vyracare/vyracare-app-finance-mfe/commit/87bacf390786a7fe4216bc59a7ca43a6cb84a495) | `87bacf390786` | 22.3.4 | 22.3.2 | `@angular-builders/custom-webpack:browser` | `build-native` opcional |

## Limites e pendências

- Os seis `package.json` declaram versões atuais; o inventário não comprova as versões resolvidas nos `package-lock.json` nem a aprovação dos builds e suítes completos nos seis repositórios.
- A migração Native Federation não está concluída nas branches `main`. O Shell não tem alvo Native; os cinco MFEs mantêm Webpack como build padrão. Os alvos Native opcionais e artefatos do experimento não comprovam a troca do caminho de build e publicação.
- Continuam pendentes a proveniência dos artefatos atuais, execução do workflow em branch revisada, OIDC real, smoke autenticado, validação HML/produção e rollback operacional.
