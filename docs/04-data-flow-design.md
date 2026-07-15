# Day 4 - Data Flow Design

## Executive Summary
This document defines the critical synchronous and asynchronous flows for P2P payment execution, batch merchant settlement, and failover recovery. The guiding principle is to keep money movement correct and auditable while allowing non-critical propagation to complete asynchronously.

## P2P Payment Flow
1. Client submits payment with JWT and idempotency key.
2. API Gateway authenticates, rate-limits, and forwards request.
3. Payment Service validates payload and fetches idempotency status.
4. Fraud service runs synchronous checks within latency budget.
5. Transaction Orchestrator creates saga record.
6. Account Service debits source account with OCC version validation.
7. Account Service credits destination account.
8. Ledger entries are written as balanced double-entry records.
9. Transaction status moves to COMPLETED.
10. Outbox record is committed in the same DB transaction.
11. Kafka publisher emits txn.completed.
12. Notification, reconciliation, and audit consumers process downstream work.

### Failure Scenarios
- Insufficient balance: transaction fails before debit.
- Debit succeeds, credit fails: compensation credits sender back and marks saga reversed.
- Fraud service timeout: circuit breaker policy can route to manual review or reject high-risk tiers.

## Batch Merchant Settlement Flow
Merchant settlement jobs aggregate completed merchant transactions by settlement window. The orchestrator opens a settlement batch, locks the batch metadata, computes net payable, books a transfer from settlement pool to merchant account, emits settlement events, and marks the batch complete. Failed batches are retried idempotently using settlement batch IDs.

## System Failover Flow
If a primary shard fails, health checks and replication monitors trigger failover. New writes are briefly paused, a replica is promoted, PgBouncer target routing is updated, and orchestrator retries resume from durable saga state. Reads may be temporarily rate-limited to protect recovery.

## Sync vs Async Boundaries
### Synchronous
- Auth and rate limiting
- Idempotency pre-check
- Fraud fast-path decision
- Debit, credit, and ledger commit
- Immediate transaction response

### Asynchronous
- Notification delivery
- Analytics and BI exports
- Reconciliation scans
- Extended fraud enrichment
- Webhook retries

## Retry and Timeout Policy
Critical synchronous steps use short bounded retries with jitter only when operations are known to be safe and idempotent. Async consumers use exponential backoff, retry caps, and DLQ forwarding for poison messages.
