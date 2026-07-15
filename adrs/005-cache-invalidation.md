# ADR-005 - Use cache-aside with TTL plus targeted invalidation

## Status
Accepted

## Context
The platform uses cache for idempotency keys, hot account reads, fraud features, rate limits, and config data. Cached financial data cannot become the source of truth, but the system still needs very low-latency reads and reduced database pressure.

## Decision
Use cache-aside with short TTLs for read-heavy data and targeted invalidation on balance mutations. Idempotency keys and rate-limit counters are written directly to Redis as authoritative ephemeral state. Account balances are cached only as accelerators and invalidated or refreshed after successful writes.

## Alternatives Considered
| Option | Pros | Cons |
|---|---|---|
| Write-through | Simpler coherence | Adds write-path latency and coupling |
| Write-behind | High throughput | Dangerous for financial correctness |
| Cache-aside + TTL | Flexible, safe for DB-first truth | Requires careful invalidation discipline |

## Consequences
This strategy preserves the database as the source of truth while still improving read performance and protecting shard primaries. The main risk is stale balance reads, which is managed through very short TTLs, targeted eviction, and avoiding cache-only correctness decisions.

## Compliance
No regulated monetary source of truth is shifted into cache. Sensitive cached data remains in-region and encrypted where supported.
