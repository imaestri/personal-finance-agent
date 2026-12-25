# Data Model: Personal Finance MVP

All monetary values are decimal-safe amounts with ISO currency codes. Every user-scoped row carries
the immutable single-user owner identifier and is protected by RLS.

## Core entities

### FinancialInstitution

Represents an allowed provider connector: `id`, `provider`, `displayName`, `connectorId`,
`capabilitySnapshot`. Only Inter and Itaú are valid in the MVP.

### InstitutionConnection

Represents the consented link: `id`, `ownerId`, `institutionId`, `providerItemId`, `tokenKeyRef`,
`consentStatus`, `syncStatus`, `lastSuccessfulSyncAt`, `disconnectionRequestedAt`,
`disconnectedAt`, `localDataDeletedAt`, and timestamps.
It transitions from `pending_consent` to `active`, `needs_user_action`, `failed`, or `revoked`.

### Account

Represents an imported bank or card account: `id`, `connectionId`, `providerAccountId`, `type`,
`name`, `currency`, `currentBalance`, `availableBalance`, `status`, `sourceUpdatedAt`, and
`lastImportedAt`. The pair `(connectionId, providerAccountId)` is unique.

### Transaction

Represents an imported financial movement: `id`, `accountId`, `providerTransactionId`, `postedAt`,
`description`, `merchant`, `amount`, `currency`, `direction`, `status`, `categoryId`,
`categoryConfidence`, `sourceUpdatedAt`, `deletedAt`, and timestamps. The pair
`(accountId, providerTransactionId)` is unique. Pending, posted, reversed, and deleted provider
states update the same logical transaction; deleted records are tombstoned, not counted.

### Category

Represents a controlled expense category: `id`, `name`, `parentId`, `active`, and `ruleVersion`. The initial
engine assigns a category and confidence deterministically from internal rules; it retains the rule
version used for the assignment.

### Budget

Represents a calendar-month spending limit: `id`, `ownerId`, `month`, `currency`, `limitAmount`,
optional `categoryId`, and timestamps. Only one budget exists per owner/month/category scope.

### CardStatement

Represents a card billing window: `id`, `accountId`, `cycleStart`, `cycleEnd`, `dueDate`,
`providerLimitAmount`, `manualLimitAmount`, `manualLimitSetAt`, `currentSpend`, and
`forecastTotal`. Provider limits take precedence over manual limits; a manual value is labeled in
all outputs.

### SynchronizationRun and WebhookDelivery

`SynchronizationRun` records a reconciliation or item ingestion: `id`, `connectionId`, `trigger`,
`startedAt`, `finishedAt`, `status`, `importedAccountCount`, `importedTransactionCount`, and
`errorCode`. `WebhookDelivery` records `providerEventId`, `eventType`, `receivedAt`,
`signatureValid`, `processingStatus`, and `processedAt`. Provider event IDs
are unique, making delivery processing idempotent.

### AuditEvent

Records sensitive operations without credential or financial payloads: `id`, `ownerId`, `actorId`,
`action`, `redactedParameters`, `outcome`, and `occurredAt`. It is append-only.

## Derived financial views

- **Monthly spending**: posted, non-deleted outflows in the requested calendar month; transfers
  and excluded internal movements do not count.
- **Saved money**: recognized income minus recognized expenses for the requested calendar month.
- **Recurring expense**: a deterministic rule finds comparable categorized outflows across periods;
  outputs include the evidence period and confidence.
- **Card forecast**: current statement spend plus deterministic expected installments or recurring
  charges only when their source data supports the estimate.

## Integrity rules

- All imports and webhook handlers are safe to repeat.
- A transaction contributes to a balance, budget, forecast, or insight at most once.
- Every output has `asOf`, `dataThrough`, included sources, and a freshness status.
- A revoked or disconnected connection is excluded from future imports and all linked local
  financial records are deleted after the provider-deletion outcome is terminal.
- Disconnecting a connection deletes its `InstitutionConnection.tokenKeyRef` and all linked
  Account, Transaction, and CardStatement records after provider deletion. FinancialInsight is
  runtime-computed and is not persisted. Basic redacted AuditEvent metadata remains; automated
  expiration is intentionally out of scope.
