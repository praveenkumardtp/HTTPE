# Day 5 - Database Schema Design

## Executive Summary
The schema is designed around strong financial correctness, shard-aware routing, append-heavy event capture, and time-based partitioning for high-volume tables. The core entities are accounts, transactions, ledger_entries, users, transaction_events, fraud_rules, merchant_settlements, and notification_log.

## Design Principles
- UUIDv7-style identifiers for time ordering and distribution.
- Strict constraints for money columns and status transitions.
- Separate available_balance and ledger_balance.
- OCC version counters on mutable financial rows.
- JSONB metadata only for optional extensibility, not primary query paths.
- Time partitioning for transactions and ledger_entries.

## Indexing Strategy
- Accounts: primary key, user_id, shard_key, status.
- Transactions: primary key, unique idempotency_key, source_account_id, destination_account_id, created_at, status.
- Ledger: transaction_id, account_id, created_at.
- Events: saga_id, transaction_id, event_time.
- Notification log: delivery_status, next_retry_at.

## Partitioning Strategy
Transactions and ledger_entries are partitioned monthly by created_at to simplify retention, archival, and backfill operations. Hot data remains in current partitions while older partitions can be compressed, moved, or archived with low operational risk.

## ERD Summary
- One user to many accounts.
- One transaction to many ledger entries.
- One transaction to many transaction events.
- One merchant settlement to many transactions through aggregation references.
- One transaction to zero or many notification log entries.
