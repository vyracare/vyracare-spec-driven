# Angular template 22.3.4 - evidence - 2026-12-21

## Scope

The `templates-angular` repository's `develop` branch still declared Angular 22.3.0, while the application repositories and Design System were already aligned to Angular core/compiler 22.3.4 and CLI/build tooling 22.3.2. This change updates the reusable template only. It does not migrate its Webpack Module Federation setup to Native Federation and does not deploy an application.

## Changes

- Angular common, compiler, core, forms, platform-browser, platform-server and router: 22.3.4.
- Angular CLI, build, DevKit, build-angular and schematics: 22.3.2; compiler-cli: 22.3.4; SSR: 22.3.2.
- Lockfile regenerated using Node 24.15.0 on Linux, matching the template's CI runtime.
- Added compatible dependency overrides: `http-proxy-middleware` 4.2.2 and `terser` 5.51.3 under build-angular; `glob` 14.0.9 and `minimatch` 11.0.20 for the development toolchain.

## Validation

- [x] Clean install: `npm ci --ignore-scripts --legacy-peer-deps --no-audit --no-fund` completed on Node 24.15.0/Linux.
- [x] Built a generated copy of the template after replacing the generic project name; Angular build completed and produced `remoteEntry.js`.
- [x] Jest: 1 suite and 2 tests passed.
- [x] `npm audit`: 0 vulnerabilities.
- [x] `git diff --check` passed.
- [x] Pull request CI passed on [run #50720702815](https://github.com/vyracare/templates-angular/actions/runs/50720702815): CodeArtifact configuration, clean install, generated build, Jest and automatic PR creation all succeeded. The first manual [PR #25](https://github.com/vyracare/templates-angular/pull/25) was closed as superseded.
- [ ] Independent review and merge: pending on [PR #26](https://github.com/vyracare/templates-angular/pull/26), branch `feature/angular-template-22.3.4-20261221`, commit `baddf11`. GitHub reports `REVIEW_REQUIRED`.
- [ ] Merge and subsequent environment promotion: pending. The reusable template has no direct application deployment.

## Known follow-up

The generated build reports that `@angular-devkit/build-angular:browser` is deprecated as part of Angular's Webpack support deprecation. Replacing the template's legacy Module Federation builder with Native Federation remains a separate migration item and is not claimed as complete here.
