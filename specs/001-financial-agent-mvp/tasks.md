# Tasks: Personal Finance MVP

**Input**: [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), and [contracts](./contracts/)

## Phase 1: Setup

- [X] T001 Initialize strict NestJS TypeScript project in `package.json`
- [X] T002 [P] Configure strict compilation and linting in `tsconfig.json`
- [X] T003 [P] Configure unit, integration, contract, and performance test projects in `jest.config.ts`
- [X] T004 [P] Configure Railway service and 08:00 America/Sao_Paulo reconciliation Cron in `railway.toml`

## Phase 2: Foundational

- [X] T005 Create application composition and validated environment configuration in `src/modules/app.module.ts`
- [X] T006 [P] Create decimal money, freshness, and date-range value objects in `src/domain/shared/value-objects.ts`
- [X] T007 Create migrations for `FinancialInstitution.provider`, `FinancialInstitution.connectorId`, `FinancialInstitution.capabilitySnapshot`, `InstitutionConnection.ownerId`, `InstitutionConnection.providerItemId`, `InstitutionConnection.tokenKeyRef`, `InstitutionConnection.consentStatus`, `InstitutionConnection.syncStatus`, `InstitutionConnection.lastSuccessfulSyncAt`, `InstitutionConnection.disconnectedAt`, `Account.connectionId`, `Account.providerAccountId`, `Transaction.accountId`, `Transaction.providerTransactionId`, `Transaction.status`, `Transaction.deletedAt`, `Category.ruleVersion`, `Budget.ownerId`, `Budget.month`, `Budget.currency`, `Budget.limitAmount`, `Budget.categoryId`, `CardStatement.providerLimitAmount`, `CardStatement.manualLimitAmount`, `SynchronizationRun.errorCode`, `WebhookDelivery.providerEventId`, and `AuditEvent.occurredAt` per `data-model.md` in `src/infrastructure/persistence/migrations/001_financial_schema.sql`
- [ ] T008 Add RLS, immutable owner policies, and append-only redacted audit policy for `InstitutionConnection.ownerId`, `Budget.ownerId`, and `AuditEvent.ownerId` per `data-model.md` in `src/infrastructure/persistence/migrations/002_security_policies.sql`
- [ ] T009 [P] Implement encrypted server-only token storage for `InstitutionConnection.tokenKeyRef` per `data-model.md` in `src/infrastructure/persistence/encrypted-token.store.ts`
- [ ] T010 [P] Implement approved-identity OAuth guard and `finance.read` authorization in `src/infrastructure/mcp/mcp-auth.guard.ts`
- [ ] T011 Implement verified webhook receipt and idempotent `WebhookDelivery.providerEventId` processing per `data-model.md` in `src/infrastructure/pluggy/pluggy-webhook.adapter.ts`
- [ ] T012 Implement idempotent provider upsert for `Account.providerAccountId`, `Account.currentBalance`, `Account.availableBalance`, `Account.sourceUpdatedAt`, `Transaction.providerTransactionId`, `Transaction.postedAt`, `Transaction.amount`, `Transaction.direction`, `Transaction.currency`, and `Transaction.sourceUpdatedAt` per `data-model.md` in `src/application/sync/ingest-provider-update.use-case.ts`
- [ ] T013 Implement 08:00 reconciliation, three exponential retries, 36-hour stale marking, and known-item retrieval in `src/infrastructure/scheduling/reconcile-freshness.command.ts`
- [ ] T014 [P] Test RLS, token redaction, basic auditability, and deletion authorization in `test/integration/security/security.integration.spec.ts`
- [ ] T015 [P] Test duplicate webhook, missed webhook, repeated reconciliation, provider failure, and duplicate prevention in `test/integration/sync/reconciliation.integration.spec.ts`

## Phase 3: US1 Consolidated position

- [ ] T016 [P] [US1] Test Pluggy capability validation and consent states in `test/unit/connections/capability.spec.ts`
- [ ] T017 [US1] Implement Inter/Itaú capability validation and Connect flow using `FinancialInstitution.connectorId` and `InstitutionConnection.consentStatus` per `data-model.md` in `src/infrastructure/pluggy/pluggy-connect.adapter.ts`
- [ ] T018 [US1] Implement account and transaction mapping using `Account.connectionId`, `Account.providerAccountId`, `Account.currentBalance`, `Account.availableBalance`, `Transaction.accountId`, `Transaction.providerTransactionId`, `Transaction.postedAt`, `Transaction.amount`, and `Transaction.direction` per `data-model.md` in `src/infrastructure/pluggy/pluggy-data.adapter.ts`
- [ ] T019 [US1] Implement consolidated summary from `Account.currentBalance`, `Account.availableBalance`, `Transaction.postedAt`, `Transaction.amount`, and `Transaction.direction` with freshness and partial coverage per `data-model.md` in `src/application/queries/get-financial-summary.query.ts`
- [ ] T020 [US1] Implement and contract-test `get_financial_summary` in `src/infrastructure/mcp/tools/financial-summary.tool.ts`
- [ ] T021 [US1] Implement idempotent `disconnect_institution` MCP tool with `confirm: true`, Pluggy Item deletion, local token/data deletion, and basic redacted auditability in `src/infrastructure/mcp/tools/disconnect-institution.tool.ts`
- [ ] T022 [US1] Test explicit confirmation, disconnection, provider 404, token/data deletion, and retained redacted audit metadata in `test/integration/connections/disconnect.integration.spec.ts`

## Phase 4: US2 Spending and budgets

- [ ] T023 [P] [US2] Test deterministic categorization, budget totals, and recurring expenses in `test/unit/analysis/spending.spec.ts`
- [ ] T024 [US2] Implement categorization using `Category.ruleVersion` and `Transaction.categoryId` per `data-model.md` in `src/domain/categorization/categorization.engine.ts`
- [ ] T025 [US2] Implement create/update budget configuration using `Budget.ownerId`, `Budget.month`, `Budget.currency`, `Budget.limitAmount`, and `Budget.categoryId` per `data-model.md` in `src/application/budgets/set-budget.use-case.ts`
- [ ] T026 [US2] Implement and contract-test `set_budget`, `get_budget_status`, and `list_recurring_expenses` in `src/infrastructure/mcp/tools/budget.tools.ts`
- [ ] T027 [US2] Test that `set_budget` mutates only local budget configuration and never calls a bank in `test/integration/mcp/budget-configuration.integration.spec.ts`

## Phase 5: US3 Card forecast

- [ ] T028 [P] [US3] Test card forecast and manual-limit precedence in `test/unit/cards/forecast.spec.ts`
- [ ] T029 [US3] Implement card statement mapping using `CardStatement.providerLimitAmount` and `CardStatement.manualLimitAmount` per `data-model.md` in `src/application/cards/get-card-forecast.query.ts`
- [ ] T030 [US3] Implement and contract-test `get_card_forecast` in `src/infrastructure/mcp/tools/card-forecast.tool.ts`

## Phase 6: US4 Insights

- [ ] T031 [P] [US4] Test deterministic savings, stale disclosure, and partial coverage in `test/unit/insights/insights.spec.ts`
- [ ] T032 [US4] Implement deterministic insight inputs and calculation-period totals in `src/application/queries/get-financial-insights.query.ts`
- [ ] T033 [US4] Implement minimized OpenAI adapter in `src/infrastructure/openai/openai-insight.adapter.ts`
- [ ] T034 [US4] Implement and contract-test `get_financial_insights` with safe errors in `src/infrastructure/mcp/tools/financial-insights.tool.ts`

## Phase 7: Validation

- [ ] T035 [P] Add `get_sync_status` and stale/failure disclosure tests in `src/infrastructure/mcp/tools/sync-status.tool.ts`
- [ ] T036 [P] Add two-institution, 12-month, 5-second summary performance validation in `test/performance/summary.performance.spec.ts`
- [ ] T037 Validate Pluggy Meu Pluggy known-item read, delete, auto-sync, and Inter/Itaú scope capability before production in `docs/validation/pluggy-capability.md`
- [ ] T038 Execute quickstart scenarios and record evidence in `docs/validation/personal-finance-mvp.md`

## Dependencies

Setup → Foundational → US1 → US2 and US3 → US4 → Validation. US2 and US3 may proceed in parallel after US1.
