# Pluggy Webhook Contract

The webhook adapter accepts only verified Pluggy events over HTTPS. It verifies the configured
signature, records the delivery idempotently, returns a success response promptly, and processes
the event asynchronously. Invalid signatures receive no financial processing and are audited with a
safe error code.

| Event family | Required behavior |
|--------------|-------------------|
| `item/updated` | Fetch the current eligible account, balance, transaction, and card data; upsert by provider IDs; record an ingestion run. |
| `transactions/updated` | Fetch and upsert affected transactions; recompute dependent deterministic views. |
| `transactions/deleted` | Tombstone the matched transaction and recompute dependent deterministic views. |
| `item/error` | Mark the connection degraded, preserve previously imported data, and disclose stale status. |
| `item/waiting_user_input/action` | Mark the connection as requiring user action; no automated consent or financial decision is made. |
| `item/deleted` | Revoke the connection and prevent future ingestion. |

Duplicate delivery IDs and repeated payloads produce no duplicate records or calculation effects.
Every handler authorizes the linked single-user connection before reading or writing records.
