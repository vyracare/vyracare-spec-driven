# Finance API authenticated smoke — Dev and HML (2026-12-22)

## Scope

A direct HTTPS smoke was run against the deployed Finance API in Dev and HML. Each environment used two newly registered synthetic owner accounts, each in its own synthetic company. The smoke used the returned short-lived registration tokens in memory. It did not write to production and did not use the existing application smoke accounts.

## Results in both Dev and HML

- Created a confirmed client receipt by Pix for R$ 12.34. A local proxy intentionally dropped the HTTP response after the Finance API completed the request. Retrying the same request with the same `Idempotency-Key` returned HTTP 201 and the entry; the tenant query still contained exactly one matching receipt.
- Reusing the receipt key with a different amount returned HTTP 409.
- Created a confirmed cash receipt (R$ 5.67), a product purchase (R$ 3.21) and pro-labore (R$ 4.32). The authenticated owner query returned exactly the four matching entries.
- An invalid entry type returned HTTP 400; it did not add an entry to the owner query.
- The second synthetic owner received an empty matching entry list (HTTP 200); trying to update the first tenant's entry returned HTTP 404.
- Created a three-installment Pix invoice for R$ 100.01. The proxy dropped the response and a retry with the same key returned HTTP 201. The owner list contained exactly three installments totaling 10,001 cents: 3,333 + 3,333 + 3,335. Reusing the key with a different amount returned HTTP 409. The second tenant saw no invoices.

The check output contained only environment names, HTTP statuses, and aggregate assertions. Emails, passwords, tokens, tenant IDs, and transaction IDs were not printed or persisted.

## Limitations and cleanup

- This was a direct authenticated API smoke, not a write through the browser UI or Android WebView. The Android smokes validate authenticated Finance reads only.
- The smoke covered Pix and cash receipts, product purchase, pro-labore, and installment reconciliation. It did not create a `Withdrawal` entry.
- Invalid input and dropped-response retry were exercised. A deliberate mid-transaction Mongo failure was not injected into the AWS environment; the transaction-failure proof remains limited to the disposable Mongo test.
- Local unit/browser coverage for V1/old-client compatibility, migration, missing-key handling, tampering/corrupted durable data, and pending-operation recovery passed against the current Finance source. A real rollback to a previous app build with a pending operation and gradual feature-flag rollout remain unverified.
- Eight synthetic tenant accounts and 26 synthetic financial documents are identified in Dev/HML: four accounts and 14 documents from the original API smoke, plus four recovery accounts with three invoices each. Recovery markers are `smokefin-dev-recovery-789107d3fce7`, `smokefin-dev-recovery-d79f6f99c9c6`, `smokefin-dev-recovery-4f30828b7162`, and `smokefin-hml-recovery-2302180b1d13`. Generated user IDs and credentials were ephemeral and were not retained. The protected Tenancy compensation route deletes invitations, memberships and the tenant record only; it does not delete the Authentication user or Finance documents. Full cleanup therefore requires an authorized, narrowly scoped maintenance process across Authentication, Tenancy and Finance; do not call tenant compensation as if it removed the finance records.

## Durable browser recovery smoke — HML

- Executed locally on 2026-12-22 against the deployed HML Finance API using the Finance source at `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2` and Node `26.15.1`.
- Command: set `$env:INVOICE_RECOVERY_TARGET='hml'` and `$env:INVOICE_DURABLE_TEST='1'` in PowerShell, then run `node experiments/invoice-operation/run-form-browser.cjs` (no credentials were written to this document).
- Result: 1/1 passed. The API committed three installments before the browser response was intentionally discarded. The browser then reopened the encrypted IndexedDB state, migrated the key, performed two operation lookups and recovered the same three persisted installments.
- Synthetic marker: `smokefin-hml-recovery-2302180b1d13`. No production data was written.
- The equivalent GitHub Actions job did not start because GitHub reported a private-runner account payment/spending-limit block ([run #51205223291](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51205223291), [run #51208475031](https://github.com/vyracare/vyracare-app-finance-mfe/actions/runs/51208475031)). This local run validates client/API behavior but does not clear the Actions billing blocker.

## Local storage migration validation — current Finance main

- Source: `85f59c16d28cda9c83fb70f10fd3afa0ffaed3b2`; Node `26.15.1`; Chrome headless. These tests used synthetic in-memory/browser storage and did not write to AWS or production.
- Jest: `invoice-indexeddb-storage.spec.ts`, `invoice-migrating-storage.spec.ts`, and `invoice-storage-migration.spec.ts` — 3 suites, 36 tests passed (`--runInBand --coverage=false`; this targeted run does not claim the repository-wide coverage threshold).
- Chromium: `storage-migration-browser.test.cjs`, `indexeddb-adapter.test.cjs`, `migrating-storage-browser.test.cjs`, and `indexeddb-browser.test.cjs` — 6 tests passed. Coverage includes real IndexedDB v1 migration and old-client reads, encrypted-key persistence, ciphertext tampering/scope swaps, preserving legacy records on corruption, durable restart, and concurrent tabs.
- Node: `storage-migration.test.mjs`, `migrating-storage.test.mjs`, and `operation-key.test.mjs` — 17 tests passed. Coverage includes conflicting/malformed records, failed durable writes/cleanup, lost-response reconciliation, and isolation.
- Scope boundary: these tests confirm the migration/recovery behaviors listed above. They do not exercise rollback to a previous deployed app build, production feature-flag activation, or the private GitHub Actions wrapper.

## Reproducibility

This was executed as a short-lived local Node process from PowerShell on 2026-12-22. No reusable workflow or script was added by this evidence-only smoke. The public authenticated registration endpoint provisioned each synthetic company and returned the session used for that environment.
