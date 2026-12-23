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
- The existing encrypted pending-operation storage compatibility, corrupted payload/key recovery, old-client behavior, and gradual feature-flag rollout remain unverified.
- Four synthetic tenant accounts (two per environment) and 14 synthetic financial documents (four entries and three invoices for owner A per environment; owner B had no documents) remain in Dev/HML. Their generated user IDs and credentials were ephemeral and were not retained. A later Dev recovery smoke also created user/tenant marker `smokefin-dev-recovery-4f30828b7162` with three invoices. The protected Tenancy compensation route deletes invitations, memberships and the tenant record only; it does not delete the Authentication user or Finance documents. Full cleanup therefore requires an authorized, narrowly scoped maintenance process across Authentication, Tenancy and Finance; do not call tenant compensation as if it removed the finance records.

## Reproducibility

This was executed as a short-lived local Node process from PowerShell on 2026-12-22. No reusable workflow or script was added by this evidence-only smoke. The public authenticated registration endpoint provisioned each synthetic company and returned the session used for that environment.
