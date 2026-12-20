# Finance MFE OIDC branch validation — 2026-12-20

## Completed in this pass

- PR [#100](https://github.com/vyracare/vyracare-app-finance-mfe/pull/100) merged to `develop` as `503a52f26b5711e060dd17f355f6d4bea310154c`. It aligns `@vyracare/design-system` to `2.2.1` and updates the no-deploy Native build validation workflow to run on the explicit `feature/native-federation-finance-ds-2.2.1-20261220` branch.
- Native build run [#50641373224](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50641373224) passed: OIDC role assumption, CodeArtifact login, `npm ci --legacy-peer-deps`, and `npm run build:native:dev`.
- PR TO DEVELOP run [#50641373430](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/50641373430) passed Angular build, unit tests, and the PR-opening check.
- The old PR [#99](https://github.com/vyracare/vyracare-app-finance-mfe/pull/99) was closed as superseded. Its `codex/*` branch did not match the finance CodeArtifact role trust; the replacement uses the already permitted `feature/*` subject. The role only reads the Design System package. No artifact publication or AWS deployment occurred.

## Remaining work and limits of this evidence

- This closes the finance MFE Design System alignment and Native build CI item only. It does not integrate Native Federation into the shell, publish current remotes, validate authenticated runtime behavior, or promote dev → HML → production.
- Shell PRs [#176](https://github.com/vyracare/vyracare-app-shell/pull/176) and [#177](https://github.com/vyracare/vyracare-app-shell/pull/177) remain open. The shell validation needs its own configured role ARN and an IAM trust subject for its exact workflow/branch; the attempted OIDC run failed before build.
- Durable finance recovery still lacks the full client/API authenticated scenario matrix, older-client/device recovery, ambiguous confirmation checks against real Dev/HML, and gradual production activation.
- All 18 Lambda functions for the six APIs remain on `dotnet10`. The .NET 11 own-runtime pilot, operational telemetry, rollback, and environment promotion remain pending.
- A second eligible human reviewer is still needed before restoring one required approval on the eight temporary GitHub rules. The sole organization member cannot approve their own PR.

## Validation scope

The work above is limited to repository CI and package read access. It made no changes to AWS IAM, CloudFront pointers, deployed APIs, application data, or environment promotion state.