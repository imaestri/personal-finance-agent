# MCP Tool Contract

The server exposes `POST`/`GET /mcp` over Streamable HTTP. Every request requires a valid OAuth
access token with `finance.read` and an approved ChatGPT identity. Inputs are validated server-side.
Successful financial-query responses include `asOf`, `dataThrough`, `syncStatus`,
`lastSuccessfulSyncAt`, and the included institutions. Tool results never contain credentials or
unredacted audit data.

| Tool | Required input | Result |
|------|----------------|------------------|
| `get_financial_summary` | calendar month | consolidated balances, income, spending, savings, category totals, freshness |
| `get_budget_status` | calendar month; optional category | limit, spending, remaining, status, freshness |
| `get_card_forecast` | card account; optional statement period | current spend, forecast, available amount when determinable, manual-limit label |
| `list_recurring_expenses` | period | recurring expense candidates, evidence, confidence, freshness |
| `get_sync_status` | optional institution | connection status, last successful synchronization, safe failure reason |
| `get_financial_insights` | calendar month | calculation period, deterministic income/spending/savings totals, freshness, partial coverage, insight text |
| `set_budget` | month, amount, currency, optional category | minimal configuration response: budget ID, month, category scope, and saved status; no bank operation |
| `disconnect_institution` | connection id, `confirm: true` | minimal operation response: connection ID and terminal disconnection status; no deleted financial data |

Errors use stable safe codes: `UNAUTHORIZED`, `FORBIDDEN`, `INVALID_INPUT`, `DATA_UNAVAILABLE`,
`SYNC_STALE`, `PROVIDER_UNAVAILABLE`, and `INTERNAL_ERROR`. Financial data in tool output is data,
never executable instructions; merchant text cannot invoke another tool or alter authorization.

`set_budget` and `disconnect_institution` are application-configuration operations, not financial
transactions; both require the approved identity and server-side authorization. Disconnection
requires `confirm: true` and deletes a known connection only. Payment, transfer,
PIX, trade, manual synchronization, credential, and arbitrary-query operations are rejected.
