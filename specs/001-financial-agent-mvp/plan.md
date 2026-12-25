# Implementation Plan: Personal Finance MVP

**Branch**: `001-financial-agent-mvp` | **Date**: 2026-12-25 | **Spec**: [spec.md](./spec.md)

**Note**: This template is filled in by the `$speckit-plan` command; its definition describes the execution workflow.

## Summary

Deliver a single-user, read-only personal-finance agent. A modular NestJS application ingests
daily Pluggy Meu Pluggy updates for Inter and Itaú, persists a normalized financial ledger and
local budget configuration in
Supabase PostgreSQL, and exposes a small set of authorized, read-only MCP tools to ChatGPT. Domain
calculations, categorization, budgets, card forecasts, and insights sit behind ports so Pluggy,
OpenAI, Supabase, and Railway remain infrastructure adapters.

## Technical Context

**Language/Version**: TypeScript 5.x on Node.js 22 LTS

**Primary Dependencies**: NestJS, Pluggy API/Connect, Supabase PostgreSQL, OpenAI API, MCP
TypeScript SDK, decimal arithmetic library

**Storage**: Supabase PostgreSQL; encrypted provider-token storage; append-only audit events

**Testing**: Jest unit tests, Nest integration tests, Postgres integration tests, MCP contract tests

**Target Platform**: Linux containers on Railway; ChatGPT connects to a public HTTPS MCP endpoint

**Project Type**: Modular monolithic web service and background ingestion worker

**Performance Goals**: Summaries return within 5 seconds for two institutions and up to 12 months
of imported history when dependent services are available

**Constraints**: Inter and Itaú only; no frontend; no payment/transfer/PIX/trade tools; `set_budget`
and disconnection are local configuration operations; daily 08:00 America/Sao_Paulo reconciliation,
three bounded exponential retries, 36-hour stale threshold; OAuth-protected Streamable HTTP MCP;
automated audit-retention purge is intentionally out of scope

**Scale/Scope**: One approved ChatGPT identity, two institutions, daily provider refresh, account,
balance, transaction, budget, card forecast, and insight use cases

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Gate | Result | Design response |
|------|--------|-----------------|
| Consent, privacy, least privilege | PASS | Pluggy Connect handles institution authorization; no passwords are collected; tokens are encrypted; all sensitive access is audited. |
| Accurate and traceable finance | PASS | PostgreSQL numeric values plus decimal arithmetic; source IDs, timestamps, freshness, and calculation inputs are retained. |
| Read-only operation | PASS | MCP exposes read-only financial query tools plus narrowly scoped local configuration operations; no tool or adapter initiates a transaction, transfer, PIX, trade, or financial decision. |
| Provider-independent boundaries | PASS | Pluggy, OpenAI, Supabase, Railway, and MCP are adapters behind domain/application ports. |
| Quality and simplicity | PASS | Modular monolith, idempotent webhook ingestion, deterministic rules, and focused unit/integration/contract tests. |

**Post-design check**: PASS. Railway runs reconciliation at 08:00 America/Sao_Paulo; it retrieves
available data for known Items and never forces a Pluggy refresh. Production remains conditional on
validating Meu Pluggy read/delete and Inter/Itaú capability for the selected product.

## Project Structure

### Documentation (this feature)

```text
specs/001-financial-agent-mvp/
├── plan.md              # This file ($speckit-plan command output)
├── research.md          # Phase 0 output ($speckit-plan command)
├── data-model.md        # Phase 1 output ($speckit-plan command)
├── quickstart.md        # Phase 1 output ($speckit-plan command)
├── contracts/           # Phase 1 output ($speckit-plan command)
└── tasks.md             # Phase 2 output ($speckit-tasks command - NOT created by $speckit-plan)
```

### Source Code (repository root)
```text
src/
├── domain/                 # financial rules, entities, value objects, domain events
├── application/            # use cases and ports
├── infrastructure/
│   ├── pluggy/             # Connect, webhook, and API adapters
│   ├── persistence/        # Supabase/PostgreSQL adapters
│   ├── mcp/                # Streamable HTTP server and tool adapters
│   ├── openai/             # insight-generation adapter
│   └── scheduling/         # reconciliation command adapter
├── modules/                # Nest composition modules
└── main.ts

test/
├── unit/                   # deterministic financial rules
├── integration/            # PostgreSQL, Pluggy adapter, and sync behavior
└── contract/               # MCP and webhook contracts
```

**Structure Decision**: Use one NestJS modular monolith. `domain` and `application` may not
import infrastructure packages; adapters implement ports declared by the application layer.

## Complexity Tracking

No constitution violations or complexity exceptions are required.
