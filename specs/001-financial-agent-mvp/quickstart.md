# Validation Quickstart

This is the acceptance-validation guide for the implemented MVP; it does not introduce application
code.

## Prerequisites

- A Supabase project with the planned database schema, RLS policies, and server-only credentials.
- A Pluggy sandbox or approved test connection for Inter and Itaú, with validated account,
  transaction, and credit-card capability as applicable.
- A configured Pluggy webhook signing secret and public HTTPS callback.
- A Railway service and daily reconciliation Cron job.
- An OAuth issuer and the one approved ChatGPT identity authorized for `finance.read`.

## Validation scenarios

1. Connect each supported institution through the provider consent flow. Confirm the service stores
   no bank password and records consent and audit events.
2. Send or receive a valid item update. Confirm accounts, balances, and available transactions
   appear once; replay the same event and confirm database totals and budget calculations do not
   change.
3. Make one source unavailable. Confirm the other source remains available and MCP results disclose
   partial coverage, `syncStatus`, and the last successful synchronization time.
4. Load categorized transactions for a calendar month and a budget. Request a financial summary and
   budget status; compare deterministic totals to a known fixture.
5. Load an open card statement. Confirm forecast output has its statement period and that manual
   limit availability is labeled as manual when no provider limit exists.
6. Call every MCP tool as the approved identity and verify each returns only read-only data. Repeat
   as another identity and verify `FORBIDDEN`; attempt a payment or PIX action and verify it is not
   exposed or is rejected.
7. Verify logs and audit records contain no bank passwords, provider tokens, full financial payloads,
   SQL errors, or access tokens.

## Expected evidence

- Passing unit tests for money, categorization, budget, savings, recurring-expense, and card rules.
- Passing integration tests for RLS, idempotent ingestion, provider failure handling, and encrypted
  token access.
- Passing contract tests against [MCP tools](./contracts/mcp-tools.md) and
  [Pluggy webhooks](./contracts/pluggy-webhooks.md).
- A daily reconciliation record showing the provider-fed data freshness without duplicate effects.
