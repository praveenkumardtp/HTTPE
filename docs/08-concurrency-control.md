# Day 8 - Concurrency Control

## Executive Summary
The platform uses optimistic concurrency control for balance mutations, MVCC for snapshot safety, and saga orchestration for multi-step distributed transaction handling. This combination minimizes lock contention while preventing double spend, write skew, and duplicate side effects.

## OCC Strategy
Each account row carries a version counter. A debit or credit operation reads the current balance and version, validates business rules, then performs an update conditioned on the expected version. If no row is updated, a concurrent change occurred and the operation must retry.

## Correctness Argument
Write skew and double-spend are prevented because a stale writer cannot commit against a changed version. Two concurrent debits that both read balance 1000 cannot both succeed if the first update increments version from 10 to 11. The second update still expects version 10 and fails, forcing a retry that re-evaluates balance against the new state.

## Isolation Levels
- Critical debit/credit booking: SERIALIZABLE or tightly scoped repeatable-read plus OCC validation.
- Balance display: READ COMMITTED with cache assistance.
- Audit and reconciliation: snapshot or repeatable-read style semantics.
- Notification lookups: READ COMMITTED.

## Distributed Locking
Distributed locks are reserved for coarse operational workflows such as settlement batch ownership, not hot-path per-payment balance mutation. Locks use fencing tokens so stale holders cannot overwrite newer work after partial partitions.

## Saga Role
Saga orchestration coordinates cross-shard and multi-step operations while ensuring compensations are explicit, durable, and replayable.
