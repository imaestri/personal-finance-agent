-- Canonical initial schema. Monetary values use NUMERIC, never binary floating point.
create table if not exists financial_institutions (
  id uuid primary key default gen_random_uuid(),
  provider text not null check (provider = 'pluggy'),
  display_name text not null check (display_name in ('Inter', 'Itaú')),
  connector_id text not null unique,
  capability_snapshot jsonb not null default '{}'::jsonb
);

create table if not exists institution_connections (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null,
  institution_id uuid not null references financial_institutions(id),
  provider_item_id text not null unique,
  token_key_ref text not null,
  consent_status text not null check (consent_status in ('pending_consent', 'active', 'needs_user_action', 'failed', 'revoked')),
  sync_status text not null default 'pending',
  last_successful_sync_at timestamptz,
  disconnection_requested_at timestamptz,
  disconnected_at timestamptz,
  local_data_deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists accounts (
  id uuid primary key default gen_random_uuid(),
  connection_id uuid not null references institution_connections(id) on delete cascade,
  provider_account_id text not null,
  type text not null,
  name text not null,
  currency char(3) not null,
  current_balance numeric(20,2) not null,
  available_balance numeric(20,2),
  status text not null,
  source_updated_at timestamptz,
  last_imported_at timestamptz not null default now(),
  unique(connection_id, provider_account_id)
);

create table if not exists categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  parent_id uuid references categories(id),
  active boolean not null default true,
  rule_version text not null
);

create table if not exists transactions (
  id uuid primary key default gen_random_uuid(),
  account_id uuid not null references accounts(id) on delete cascade,
  provider_transaction_id text not null,
  posted_at timestamptz not null,
  description text not null,
  merchant text,
  amount numeric(20,2) not null,
  currency char(3) not null,
  direction text not null check (direction in ('inflow', 'outflow')),
  status text not null check (status in ('pending', 'posted', 'reversed', 'deleted')),
  category_id uuid references categories(id),
  category_confidence numeric(4,3),
  source_updated_at timestamptz,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(account_id, provider_transaction_id)
);

create table if not exists budgets (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null,
  month date not null,
  currency char(3) not null,
  limit_amount numeric(20,2) not null check (limit_amount >= 0),
  category_id uuid references categories(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique nulls not distinct(owner_id, month, category_id)
);

create table if not exists card_statements (
  id uuid primary key default gen_random_uuid(),
  account_id uuid not null references accounts(id) on delete cascade,
  cycle_start date not null,
  cycle_end date not null,
  due_date date,
  provider_limit_amount numeric(20,2),
  manual_limit_amount numeric(20,2),
  manual_limit_set_at timestamptz,
  current_spend numeric(20,2) not null default 0,
  forecast_total numeric(20,2) not null default 0
);

create table if not exists synchronization_runs (
  id uuid primary key default gen_random_uuid(),
  connection_id uuid not null references institution_connections(id) on delete cascade,
  trigger text not null,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  status text not null,
  imported_account_count integer not null default 0,
  imported_transaction_count integer not null default 0,
  error_code text
);

create table if not exists webhook_deliveries (
  provider_event_id text primary key,
  event_type text not null,
  received_at timestamptz not null default now(),
  signature_valid boolean not null,
  processing_status text not null,
  processed_at timestamptz
);

create table if not exists audit_events (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null,
  actor_id text not null,
  action text not null,
  redacted_parameters jsonb not null default '{}'::jsonb,
  outcome text not null,
  occurred_at timestamptz not null default now()
);
