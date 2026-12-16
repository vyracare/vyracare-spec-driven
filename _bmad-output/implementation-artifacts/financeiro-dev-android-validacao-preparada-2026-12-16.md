# Finance Dev and Android validation preparation — 2026-12-16

## Verified state

- This workstation has no adb or emulator command available, and the usual Android SDK paths are absent. The retained APK cannot be installed or opened here.
- The HML APK was verified at the local runtime artifact path supplied by the project owner: version 1.0.3, 5,360,089 bytes, SHA-256 9b7d8a7112a2db79878f4183b53090e94b6374f3f411238d7d7620fc7f25c6d9.
- Separately, the GitHub Actions artifact 15678215626 from [run 47017281042](https://github.com/vyracare/vyracare-app-mobile/actions/runs/47017281042), branch fix/validacao-play-sem-publicacao, SHA 2c04965a77ca8c800ae730f479081cb6dff21167, was downloaded read-only and contains app-debug.apk (6,448,423 bytes). This is a debug build and is not evidence of the HML package.
- The manual [Build Android Internal Release workflow](https://github.com/vyracare/vyracare-app-mobile/actions/workflows/android-internal-build.yml) supports dev, hml, and production channels. No build, upload, publication, or promotion was triggered during this validation.
- Source contracts were inspected locally. Dev authentication is POST /api/auth/login. Dev Finance exposes GET /api/finance/entries, GET /api/finance/invoices, and GET /api/finance/dashboard/summary. Finance.Read checks tenant_role, access_level, or job_role; the API also requires tenant_id, membership_id, and tenant_role.

## Prepared tool

Added 05-operations/scripts/smoke-financeiro-dev-readonly.ps1. The script:

- hardcodes Dev URLs and accepts no environment override;
- prompts for one to three authorized Dev test identities, with passwords entered as SecureString;
- keeps tokens, claims, and API response bodies in memory and does not print or persist them;
- performs login and GET requests only; it does not initialize data or create, edit, or delete records;
- verifies expected read-policy statuses and JSON response shapes;
- when given two identities from different tenants and both read responses contain records, compares record IDs in memory without printing them;
- reports cross-tenant comparison as inconclusive when identities are not from distinct tenants or responses contain no records.

Run from the spec-driven repository in Windows PowerShell 5.1 or PowerShell 7+:

    & .\05-operations\scripts\smoke-financeiro-dev-readonly.ps1

Use only authorized test identities for Dev. Do not enable transcript or session recording while running it.

## Remaining limits

- The script was prepared but not executed because no authorized test credentials were provided interactively. No authenticated AWS request was made in this session.
- Comparing response IDs is limited evidence for the returned data only. It does not replace marker-record isolation testing or a tenant-scope database audit.
- PowerShell requests do not test browser CORS, the actual Web or Android origin, live updates, Android WebView rendering, partial failures, lost confirmations, or write workflows.
- No CORS/IAM permission changes, deployment, or promotion were performed.
- To complete device validation, install the verified HML APK on an authorized Android device/emulator, then verify login, Finance remote loading, and authenticated API requests from the real app origin.
