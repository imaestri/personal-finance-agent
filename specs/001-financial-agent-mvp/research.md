# Research: Personal Finance MVP

## Pluggy connection and synchronization

**Decision**: Use Pluggy Connect/Meu Pluggy for consent and credentials, validate Inter and Itaú
capabilities live before exposing a connection, and ingest provider updates from webhooks. Treat
Pluggy's daily Meu Pluggy refresh as the source synchronization; run a Railway daily reconciliation
job only to detect stale or missed items.

**Rationale**: Pluggy recommends its consent flow and keeps bank credentials encrypted and outside
the application. It advises webhook-driven data sync and prohibits application-owned batch update
processes. Connector coverage is not a guarantee for a particular connection, so required scopes
(accounts and transactions; credit cards for forecasts) must be checked per item.

**Alternatives considered**: Collecting bank credentials is rejected by the constitution. Polling
or forcing item updates is rejected because Meu Pluggy owns the daily refresh and Pluggy discourages
batch synchronization.

Sources: [Item connections](https://docs.pluggy.ai/en/docs/connections/item),
[data sync](https://docs.pluggy.ai/en/docs/integration-checklist/data-sync),
[connector coverage](https://docs.pluggy.ai/en/docs/connections/connectors-coverage),
[resources and consent](https://docs.pluggy.ai/en/docs/connections/resources), and
[webhooks](https://docs.pluggy.ai/en/reference/webhooks).

## Idempotent financial ingestion

**Decision**: Verify webhook signatures, acknowledge valid webhook delivery quickly, then enqueue
ingestion. Deduplicate deliveries and upsert financial records on provider-scoped immutable IDs;
retain status changes and soft-delete provider-deleted records.

**Rationale**: Pluggy can replay, update, delete, or deliver late transactions, including pending
and installment data. Immutable provider IDs and database uniqueness protect calculations from
duplicate webhooks and reconciliation runs.

**Alternatives considered**: Date-and-amount matching alone is rejected because identical valid
transactions can share those values. An append-only duplicate ledger is rejected because it would
inflate balances and monthly calculations.

Sources: [Transactions](https://docs.pluggy.ai/en/docs/products/transactions) and
[webhooks](https://docs.pluggy.ai/en/reference/webhooks).

## Disconnection and reconciliation

**Decision**: Delete a known Pluggy Item to revoke consent; accept provider `204` and `404` as
idempotent terminal outcomes, then delete the local token reference and financial copies. At 08:00
America/Sao_Paulo, retrieve available data for known connections, ingest idempotently, retry
transient failures at most three times with exponential backoff, and disclose stale data after 36
hours. Do not force a provider refresh.

**External validation required**: Before production, verify that the selected Meu Pluggy product
permits current-data retrieval for known proxy Items, Inter/Itaú scopes, Item deletion, and
auto-sync. The design does not rely on listing Items.

Sources: [Delete an Item](https://docs.pluggy.ai/docs/consent-management-delete-an-item),
[data protection](https://docs.pluggy.ai/en/docs/security/data-protection), and
[Item lifecycle](https://docs.pluggy.ai/en/docs/connections/item-lifecycle).

## MCP security and tool boundary

**Decision**: Publish one HTTPS Streamable HTTP endpoint at `/mcp`, protected as an OAuth 2.1
resource server with a `finance.read` scope and an additional allowlist for the approved ChatGPT
identity. Validate bearer tokens, origin, host, tool arguments, and authorization on every request.
Expose only narrow read-only tools with structured responses, freshness metadata, and safe errors.

**Rationale**: ChatGPT permissions and model instructions do not replace server-side enforcement.
OAuth and a deny-by-default identity allowlist provide an enforceable one-user boundary; constrained
tools avoid arbitrary queries and financial action surfaces.

**Alternatives considered**: Unauthenticated MCP and static shared secrets are rejected because
they do not establish a durable identity boundary. General database-query tools are rejected because
they risk overexposure and cannot be reliably constrained to read-only financial questions.

Sources: [MCP Streamable HTTP](https://modelcontextprotocol.io/specification/2026-07-28/basic/transports),
[MCP authorization](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization),
[OpenAI MCP](https://developers.openai.com/api/docs/mcp), and
[building an MCP server](https://developers.openai.com/plugins/build/mcp-server).

## Storage, scheduling, and deployment

**Decision**: Store data in Supabase PostgreSQL with RLS enabled and deny-by-default policies even
for a single user. Keep application and cron credentials server-side only. Use a short-lived Railway
Cron job for daily reconciliation; it records a run ledger and exits after checking freshness.

**Rationale**: RLS provides defense in depth for user-scoped records. Railway Cron is appropriate
for finite daily reconciliation, while Pluggy webhooks perform timely ingestion after provider
updates. A run ledger and idempotency keys handle retries and non-exact execution timing.

**Alternatives considered**: A permanent scheduler in every NestJS replica is rejected because it
can duplicate executions. A public Supabase data API is unnecessary because the MVP has no frontend.

Sources: [Supabase RLS](https://supabase.com/docs/guides/database/postgres/row-level-security),
[Supabase secure data](https://supabase.com/docs/guides/database/secure-data),
[Railway Cron](https://docs.railway.com/cron-jobs), and
[Nest task scheduling](https://docs.nestjs.com/techniques/task-scheduling).

## Financial calculations and AI insights

**Decision**: Calculate amounts, budgets, card forecasts, and savings in deterministic domain code
using decimal-safe values. The OpenAI adapter receives only minimized, authorized aggregates and
must return insights tied to structured calculation results rather than create financial facts.

**Rationale**: The constitution requires traceable calculations and honest uncertainty. Keeping AI
outside the calculation path prevents model variability from changing financial totals.

**Alternatives considered**: Letting the model calculate totals from raw transactions is rejected
because results would be non-deterministic and harder to audit.
