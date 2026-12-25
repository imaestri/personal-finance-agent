# Feature Specification: Personal Finance MVP

**Feature Branch**: `001-financial-agent-mvp`

**Created**: 2026-12-25

**Status**: Ready for planning

**Input**: User description: "Build the initial MVP of a Personal Finance Agent for a single user."

## Clarifications

### Session 2026-12-25

- Q: How will the single user authenticate and be authorized to access financial data through
  ChatGPT? → A: One fixed approved ChatGPT identity.
- Q: If the provider does not report the card limit, may the user set a manual limit? → A: Allow a
  user-provided manual limit.
- Q: What definition of “saved” should the MVP use? → A: Monthly income minus expenses.
- Q: How may the user change application budget settings without enabling financial transactions? →
  A: An authenticated `set_budget` MCP configuration operation limited to local budget records.
- Q: What is the synchronization policy? → A: Reconcile known connections daily at 08:00
  America/Sao_Paulo; retry transient failures with bounded exponential backoff; disclose data stale
  after 36 hours.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - View consolidated financial position (Priority: P1)

The user connects eligible Inter and Itaú accounts, then asks ChatGPT for a consolidated view of
accounts, current balances, and this month's spending.

**Why this priority**: Consolidated, trustworthy visibility is the foundational user value; all
other insights depend on imported data.

**Independent Test**: Connect two eligible institutions with available account and transaction
data, complete a synchronization, then request a consolidated position through ChatGPT.

**Acceptance Scenarios**:

1. **Given** eligible Inter and Itaú connections with available account data, **When** daily
   synchronization completes, **Then** the user can view all imported accounts and balances in one
   consolidated response.
2. **Given** a transaction was imported previously, **When** a later synchronization returns it
   again, **Then** it appears once in the consolidated history.
3. **Given** an institution is unavailable, **When** the user requests a summary, **Then** the
   response identifies the affected institution and freshness of the remaining data.
4. **Given** a Pluggy webhook was missed, **When** the 08:00 reconciliation runs, **Then** it
   retrieves available data for the known connection and ingests it without duplicate effects.
5. **Given** the user disconnects an institution, **When** deletion completes or Pluggy reports the
   item already absent, **Then** local tokens and financial data for that connection are deleted and
   the response confirms the disconnection without exposing sensitive details.

---

### User Story 2 - Understand spending and budget (Priority: P2)

The user asks ChatGPT how much they spent this month, their recurring expenses, and whether their
monthly budget is on track.

**Why this priority**: Categorized spending and budget status turn raw financial activity into
actionable daily monitoring.

**Independent Test**: Import transactions for a calendar month, assign categories and a monthly
budget, then request spending, recurring-expense, and budget-status summaries.

**Acceptance Scenarios**:

1. **Given** categorized transactions in the current calendar month, **When** the user asks how
   much they have spent, **Then** the response reports the total and its category breakdown.
2. **Given** a configured monthly budget, **When** the user asks about budget status, **Then** the
   response reports spending, remaining budget, and whether current spending is within it.
3. **Given** repeated similar expenses across periods, **When** the user asks about recurring
   expenses, **Then** the response identifies them and explains the supporting history.
4. **Given** an authenticated user provides a calendar month, amount, currency, and optional
   category, **When** they call `set_budget`, **Then** the corresponding local budget is created or
   updated and no bank or payment operation occurs.

---

### User Story 3 - Forecast credit-card spending (Priority: P2)

The user asks ChatGPT for current credit-card spending and an estimate of the upcoming statement
total.

**Why this priority**: Credit-card commitments materially affect short-term cash planning.

**Independent Test**: Import credit-card activity covering an open statement period, then request
the forecast through ChatGPT.

**Acceptance Scenarios**:

1. **Given** current-statement credit-card transactions, **When** the user asks for the upcoming
   total, **Then** the response reports current spending, its forecast, and the period used.
2. **Given** provider limit data is absent and the user has supplied a manual card limit, **When**
   the user asks how much remains available, **Then** the response calculates availability and
   identifies the limit as user-provided.

---

### User Story 4 - Receive grounded financial insights (Priority: P3)

The user asks ChatGPT for financial insights, including how much they saved, and receives
read-only observations grounded in synchronized data.

**Why this priority**: Insights help the user interpret trends after the monitoring foundation is
reliable.

**Independent Test**: Import a period with income and expense transactions, then request savings
and spending insights through ChatGPT.

**Acceptance Scenarios**:

1. **Given** a period with identifiable income and expenses, **When** the user asks how much they
   saved, **Then** the response reports the result, period, and calculation basis.
2. **Given** incomplete or stale data, **When** the user asks for insights, **Then** the response
   discloses the limitation and avoids unsupported recommendations.

### Edge Cases

- A provider does not support Inter or Itaú, required account data, or credit-card data; the
  connection is not offered as complete support and the user is informed of the unavailable scope.
- A daily synchronization partially succeeds; successfully imported data remains usable and the
  failed source is identified with its last successful synchronization time.
- A transaction is reversed, pending, edited, or appears in multiple provider responses; the
  stored history remains non-duplicated and reflects the latest provider state.
- A webhook is missed or replayed; daily reconciliation retrieves available known-item data and
  repeated processing produces no duplicate records or calculation effects.
- A provider deletion returns `404`; the system treats the institution as already disconnected and
  completes local deletion idempotently.
- Categorization is uncertain; the response identifies the category as uncertain rather than
  representing it as confirmed.
- No financial action can be initiated from any conversation or exposed tool.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST support exactly one user in the MVP and MUST expose financial data
  only to that user through a controlled, read-only ChatGPT interaction.
- **FR-002**: The system MUST obtain explicit consent before connecting an institution and MUST
  never collect or store bank passwords.
- **FR-003**: The system MUST connect only to Inter and Itaú through Pluggy, conditional on
  validated provider capability for the needed account, balance, transaction, and card data.
- **FR-004**: The system MUST import available accounts, balances, and transactions at least once
  per day and report the freshness and status of each institution's data.
- **FR-005**: The system MUST retain a unified financial history and prevent duplicate transaction
  records and duplicate effects when a synchronization is retried.
- **FR-006**: The system MUST categorize expenses with an internal categorization engine and make
  the category and any uncertainty available in summaries.
- **FR-007**: The system MUST consolidate balances and transactions across both supported
  institutions while retaining their source and timestamps for traceability.
- **FR-008**: The system MUST let the authenticated user create or update monthly spending budgets
  through `set_budget`, a narrowly scoped application-configuration MCP operation. It MUST modify
  only local budget records and MUST NOT access a bank, move money, or make a financial decision.
- **FR-009**: The system MUST report credit-card spending for the applicable statement period and
  estimate the upcoming statement total from available card data.
- **FR-010**: The system MUST provide summaries and insights for monthly spending, recurring
  expenses, budget status, credit-card availability where determinable, and savings.
- **FR-011**: The system MUST expose only controlled, read-only financial tools to ChatGPT and
  MUST reject every attempted payment, transfer, PIX action, trade, or automatic financial
  decision.
- **FR-012**: The system MUST audit institution connections, synchronization attempts, access to
  sensitive data, and failures without storing sensitive credentials in audit records.
- **FR-013**: The system MUST expose financial data only to one fixed, approved ChatGPT identity
  and MUST reject access from every other identity.
- **FR-014**: The system MUST calculate credit-card available spending when statement-period data
  and either a provider-supplied or user-provided manual card limit are available; responses MUST
  identify a user-provided limit as manual.
- **FR-015**: The system MUST calculate saved money as recognized income minus recognized expenses
  within the requested calendar month and disclose the calculation period in every result.
- **FR-016**: The system MUST let the authenticated user disconnect an institution. It MUST request
  deletion of the known Pluggy Item, delete the local encrypted provider-token reference and all
  local financial data for that connection, and treat a provider `404` as already disconnected.
- **FR-017**: The system MUST retain basic, non-financial, redacted audit metadata for sensitive
  operations. It MUST retain no provider token, account, balance, transaction, or card data for a
  disconnected connection after deletion completes. Financial insights are computed at runtime and
  are never persisted in the MVP. Automated audit-retention purge is out of scope for the MVP.
- **FR-018**: The system MUST reconcile each known connection daily at 08:00
  America/Sao_Paulo. It MUST retrieve available provider data without forcing a provider refresh,
  retry transient failures with at most three attempts using exponential backoff, and mark data
  stale after 36 hours without a successful source update.
- **FR-019**: The system MUST disclose synchronization failure or stale/partial coverage in every
  affected financial response.
- **FR-020**: The system MUST return each read-only financial summary within 5 seconds for two
  institutions and up to 12 months of imported transaction history when dependent services are
  available.
- **FR-021**: The system MUST provide `get_financial_insights` as a read-only MCP tool that returns
  its calculation period, supporting deterministic totals, freshness, partial-data coverage, and
  safe errors.

### Key Entities *(include if feature involves data)*

- **Financial Institution Connection**: The user-approved, read-only connection to an eligible
  institution, including consent and synchronization status.
- **Account**: A bank or card account from an institution, with its type, current balance, source,
  and last refresh time.
- **Transaction**: A dated financial movement with amount, status, source identity, category, and
  traceability to its account and synchronization.
- **Budget**: A user-defined monthly spending limit, optionally scoped to a category, with a
  current-period consumption status; it is created or updated only by the local `set_budget`
  configuration operation.
- **Credit-Card Statement**: The card spending period, current transactions, available-limit data
  with its source, and forecast total.
- **Financial Insight**: A read-only, runtime-computed conclusion containing the supporting period,
  data sources, calculation basis, and freshness. It is not persisted in the MVP.
- **Deletion Request**: The idempotent institution-disconnection workflow and its provider/local
  deletion outcome, with no retained financial payload.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: After a successful daily synchronization, the user can view a consolidated balance
  and monthly spending summary for all available supported accounts in one conversation.
- **SC-002**: Repeating a synchronization with the same provider data creates zero duplicate
  transactions or duplicate changes to budget and card calculations.
- **SC-003**: For a complete month of categorized data, the user can obtain monthly spending,
  budget status, recurring expenses, and a savings result with source period and calculation basis
  in each answer.
- **SC-004**: For a card with available statement data, the user can obtain current statement
  spending and a forecast without any ability to initiate a financial transaction.
- **SC-005**: 100% of responses based on incomplete, unavailable, or stale source data disclose
  that limitation to the user.
- **SC-006**: For a known connection with an intentionally missed webhook, the 08:00 reconciliation
  imports available changed data once, retries a transient failure no more than three times, and
  reports stale data after 36 hours without a successful source update.
- **SC-007**: An authenticated user can create or update a local budget configuration and explicitly
  confirm institution disconnection without any payment, transfer, PIX, trade, or automatic decision.

## Assumptions

- The user grants explicit, revocable consent for each eligible institution connection.
- The 08:00 reconciliation is an application check of known connection data, not a request for a
  real-time Pluggy refresh. Pluggy auto-sync timing and availability require external validation.
- Initial budget periods are calendar months and use the user's primary currency; multi-currency
  conversion is out of scope.
- Expense categorization uses an internal rules-based starting point; changes to categories can be
  introduced in a later feature unless planning confirms a lightweight user override is required.
- Provider capability validation occurs before the MVP is considered ready for an institution.
- Before production, validate that the selected Pluggy Meu Pluggy product permits retrieval of
  current data for known proxy Items, supports the required Inter/Itaú scopes, and supports Item
  deletion for the chosen connection type. The design does not rely on listing Items.
- Audit-retention duration and automated purge are intentionally deferred; they require legal and
  operational review before production scale or multi-user use.
- No custom frontend, multiple users, real-time monitoring, financial transactions, or automated
  decisions are in scope.
