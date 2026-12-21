# Native Federation: Design System build dependency provenance

**Date:** 2026-12-21  
**Status:** Implemented on shell head `97b891f41481c7636da3d9d49ecf05d855be3df7`; [shell PR #191](https://github.com/vyracare/vyracare-app-shell/pull/191) is open against `experiment/native-five-remote-ci`. Hosted run [#50759361017](https://github.com/vyracare/vyracare-app-shell/actions/runs/50759361017) passed `package-tests`; the source-capture and bundle-build jobs were skipped because they require manual dispatch. No environment promotion or AWS mutation was performed.

## Change

The manual workflow `native-current-five-bundle-build.yml` previously looked up the `@vyracare/design-system@dev` version, installed the mutable `@dev` tag into the shell and each of the five MFE checkouts, then checked that each installed `package.json` version matched the lookup. Its per-remote `artifact-provenance.json` did not record which Design System package was used.

The isolated change now captures both the resolved dev version and npm `dist.integrity`, requires a dev version and supported SRI digest, and installs the exact resolved version for all six builds. The Native packager records that dependency version and integrity in each remote's provenance and rejects malformed dependency metadata. Historical bundles without this optional field remain accepted by the existing single-remote adapter.

This makes the dependency identity visible alongside the five source SHAs and bundle file hashes. It does not make a workflow run reproducible by itself: the workflow still resolves the `dev` tag when dispatched, and the integrity/version must be retained with the resulting artifact to reproduce that exact build.

## Local verification

Ran from the isolated shell worktree:

```text
node --test experiments/native-federation/package-current-native-bundles.test.cjs experiments/native-federation/prepare-single-remote-release.test.cjs
```

Result: 13 tests passed, 0 failed. Coverage includes exact dependency provenance output and validation, five remote package hashes, flat `remoteEntry.json` mapping, and the existing ZIP custody/selection adapter cases.

`git diff --check` passed. Shell PR #191's hosted offline `package-tests` check passed. The manual GitHub workflow was not dispatched, so CodeArtifact metadata shape and the remote build have not yet been revalidated against a live runner. No S3, CloudFront, IAM, or other AWS write was attempted.

## Current release PR observation

At inspection time, the five MFE release PRs were clean/mergeable; their `publish-dev / deploy`, release-branch, and follow-up PR checks were green. Thus the existing release workflows have already completed their DEV publish step for these PR heads. This work did not initiate those deploys or promote to HML/production:

- Dashboard [#73](https://github.com/vyracare/vyracare-app-dashboard-mfe/pull/73)
- Proceedings [#52](https://github.com/vyracare/vyracare-app-proceedings-mfe/pull/52)
- Profile [#57](https://github.com/vyracare/vyracare-app-profile-mfe/pull/57)
- User [#64](https://github.com/vyracare/vyracare-app-user-mfe/pull/64)
- Shell [#190](https://github.com/vyracare/vyracare-app-shell/pull/190)

These are independent release PRs; this evidence does not merge or promote them and does not claim that the Native current-head bundle workflow passed.

## Next gate

Review the shell code and documentation PRs, then separately dispatch the manual five-bundle workflow with artifact upload disabled. Confirm that all five emitted provenance files name the same Design System version and integrity as the install step before treating that run as artifact-build evidence. This remains a build/provenance gate only; it does not authorize publishing or promotion.
