# ADR-003 - Use hash-based sharding on account_id with consistent hashing

## Status
Accepted

## Context
The system must scale account and transaction workloads from 1,200 TPS to 12,000+ TPS while preserving correctness for balance mutations. Shard routing must remain simple enough for Java/Kotlin services and operationally feasible under Indian data-residency constraints.

## Decision
Adopt account_id as the shard key and distribute data using hash-based sharding with a consistent-hash ring. Start with four logical shards and three replicas per shard group. Use shard-aware services, PgBouncer per shard, and orchestration-layer compensation for cross-shard flows.

## Alternatives Considered
| Option | Pros | Cons |
|---|---|---|
| Account hash | Uniformity, balance locality, simple routing | Hot-account risk for large merchants |
| User-based | Groups a user's accounts | Less aligned to hottest write object |
| Geographic | Locality semantics | Uneven distribution and weaker hot-key behavior |

## Consequences
This approach provides good write spreading and predictable routing. The main risk is hot partitions caused by very large accounts, which must be mitigated with tiered merchant settlement flows, queueing, and workload shaping.

## Compliance
The strategy is fully compatible with India-only deployment and avoids cross-border routing or residency issues.
