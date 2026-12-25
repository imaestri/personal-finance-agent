<!--
Sync Impact Report
- Version change: 1.1.0 → 1.2.0
- Modified principles:
  - Privacy and Least Privilege → Consent, Privacy, and Least Privilege
  - Accuracy, Traceability, and Honest Uncertainty → Accurate, Traceable Financial Intelligence
  - User Control Over Money Movement → Read-Only Financial Intelligence
  - Secure Boundaries and Safe Failure → Provider-Independent Secure Boundaries
  - Testable, Small, and Observable Changes → Quality and Deliberate Simplicity
- Modified sections: Product & Technology Boundaries; Specification-Driven Delivery
- Added sections: none
- Removed sections: none
- Follow-up TODOs: data retention/deletion policy; synchronization schedule timezone and retry
  policy; Supabase authorization model; Pluggy product and connection requirements.
-->

# Personal Finance Agent Constitution

## Core Principles

### I. Consent, Privacy, and Least Privilege

The product MUST obtain explicit, revocable consent before connecting a financial institution or
processing its data. It MUST request and retain only the data and scopes required for the approved
use case. Bank passwords MUST never be collected or stored; sensitive connection tokens MUST be
encrypted, excluded from logs and test data, and accessible only to the minimum authorized
service. Sensitive operations MUST produce privacy-safe audit records.

### II. Accurate, Traceable Financial Intelligence

Financial analysis MUST be deterministic and preserve its source, timestamp, inputs,
transformations, assumptions, currency, rounding, and timezone semantics. The product MUST expose
stale, missing, estimated, or conflicting data rather than imply false precision. Monetary values
MUST use decimal-safe representation; binary floating point MUST NOT determine stored or calculated
amounts.

### III. Read-Only Financial Intelligence

The agent exists to monitor and analyze a single user's finances through ChatGPT. It MUST NOT
initiate, schedule, approve, or execute payments, transfers, trades, or any other financial
transaction. The initial MVP MUST provide no custom frontend; interaction is through ChatGPT and
the MCP interface only.

### IV. Provider-Independent Secure Boundaries

The financial domain MUST remain independent of Inter, Itaú, Pluggy Meu Pluggy, and any other
provider. Provider adapters MUST translate external data at the infrastructure boundary and MUST
not leak provider-specific types into domain rules. External inputs and callbacks MUST be
validated, authorization MUST be enforced server-side, and failures MUST fail closed with
actionable, non-sensitive errors.

### V. Quality and Deliberate Simplicity

Production code MUST use strict TypeScript, automated tests proportionate to risk, clear error
handling, and documented architectural decisions. Important financial rules and provider
integrations MUST have automated tests. Synchronization and event consumers MUST be idempotent.
Event-driven processing MAY be used where it improves reliability or decoupling; the project MUST
remain a modular monolith unless a concrete operational need justifies a service boundary. Every
addition MUST avoid premature microservices and speculative abstraction.

## Product & Technology Boundaries

The initial product MUST provide daily financial monitoring, expense categorization, budget
tracking, credit-card forecasting, and financial insights. The initial institutions are Inter and
Itaú, connected only through Pluggy Meu Pluggy after its product, consent, and operational
requirements are validated. Financial data MUST synchronize daily; a retry MUST not create
duplicate records or duplicate downstream effects. The implementation MUST use TypeScript, NestJS,
PostgreSQL, and Hexagonal Architecture where appropriate. Supabase for database and Railway for
hosting MUST be evaluated for security, data residency, pricing, reliability, and integration fit
before adoption. OpenAI API and MCP MUST expose only controlled, read-only financial tools to
ChatGPT.

## Specification-Driven Delivery

Every feature MUST have an approved specification with testable acceptance criteria before
planning. Ambiguities that affect user behavior, financial data, security, or architecture MUST be
clarified before planning. Plans MUST identify domain boundaries, provider implications, consent,
failure behavior, and tests, and MUST be reviewed before implementation. Tasks and implementation
MUST link back to their specification; completed work MUST be validated against its acceptance
criteria and this constitution.

## Governance

This constitution supersedes conflicting project guidance. Amendments require a documented
rationale, impact assessment, and version update in this file. MAJOR versions remove or
incompatibly redefine a governing rule; MINOR versions add a principle or materially expand a
rule; PATCH versions clarify wording without changing governance. Specification, plan, task,
implementation, and release reviews MUST verify compliance. Exceptions require a time-bounded,
documented approval and a remediation task.

**Version**: 1.2.0 | **Ratified**: 2026-12-25 | **Last Amended**: 2026-12-25
