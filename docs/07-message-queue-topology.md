# Day 7 - Message Queue Topology

## Executive Summary
Kafka is used as the durable asynchronous backbone for transaction lifecycle events, notifications, reconciliation, settlement, and audit propagation. Topic design emphasizes partition parallelism, replay, bounded retries, and separation between critical and non-critical event domains.

## Topics
| Topic | Partitions | Key | Retention | Purpose |
|---|---:|---|---|---|
| txn.lifecycle | 48 | transaction_id | 7 days | Transaction state changes |
| txn.outbox | 24 | shard_key | 3 days | Publisher handoff |
| settlement.jobs | 12 | merchant_account_id | 14 days | Batch settlements |
| notification.events | 24 | user_id | 3 days | User notifications |
| reconciliation.events | 12 | transaction_id | 30 days | Drift detection and audits |
| fraud.enrichment | 24 | account_id | 7 days | Async fraud enrichment |
| dlq.txn | 12 | original_key | 14 days | Poison or exhausted retries |

## Consumer Groups
- notification-service
- reconciliation-service
- audit-service
- fraud-enrichment-service
- settlement-service

Partition counts are sized so each consumer group can scale horizontally without becoming partition-starved during peak.

## Exactly-Once Strategy
The system uses the outbox pattern rather than relying on end-to-end broker transactions. The business transaction commits both domain rows and an outbox row in the same database transaction. A publisher service streams outbox rows to Kafka, marks them published idempotently, and retries on transient failures.

## Retry and DLQ Policy
Transient processing failures get capped exponential backoff. Messages exceeding retry budgets or failing schema/business validation move to domain-specific DLQs with preserved headers, root-cause metadata, and replay tooling.

## Ordering Rules
Strict ordering is guaranteed only within a partition. For flows needing per-entity ordering, keys are chosen on transaction_id, account_id, or merchant_account_id.
