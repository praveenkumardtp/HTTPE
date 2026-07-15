# Day 2 - Technology Evaluation

## Executive Summary
This evaluation compares three candidate technologies each for the database, message queue, and cache layers. The final recommendation is PostgreSQL with Citus for the primary transactional store, Apache Kafka for the event backbone, and Redis Cluster for hot-path caching. These choices best balance throughput, operational risk, team familiarity, cost control, and regulatory feasibility.

## Scoring Method
Each option is scored from 1 to 5 on:
- Performance at 12,000+ TPS
- Operational complexity
- Cost efficiency
- Team expertise compatibility
- Ecosystem and community support

Weighted score formula:
- Performance: 30%
- Operational complexity: 20%
- Cost: 15%
- Team fit: 20%
- Community support: 15%

## Database Comparison
| Option | Performance | Ops | Cost | Team Fit | Community | Weighted Score | Notes |
|---|---:|---:|---:|---:|---:|---:|---|
| PostgreSQL + Citus | 4.5 | 3.5 | 4.0 | 5.0 | 5.0 | 4.35 | Best balance of scale and familiarity |
| CockroachDB | 4.0 | 3.0 | 3.0 | 2.5 | 4.0 | 3.35 | Strong distributed SQL, steeper adoption curve |
| TiDB | 4.0 | 2.5 | 3.0 | 2.0 | 3.5 | 3.08 | Good scaling, weaker team fit |

### Database Decision
PostgreSQL plus Citus is preferred because the team already understands PostgreSQL operations, MVCC behavior, indexing, and transactional semantics. Citus extends that foundation with horizontal sharding while preserving SQL ergonomics and reducing migration risk under a 15-day deadline.

## Message Queue Comparison
| Option | Performance | Ops | Cost | Team Fit | Community | Weighted Score | Notes |
|---|---:|---:|---:|---:|---:|---:|---|
| Apache Kafka | 5.0 | 3.0 | 4.0 | 3.0 | 5.0 | 4.10 | Best for durable streaming and partitioned scale |
| RabbitMQ | 3.0 | 4.0 | 4.0 | 4.0 | 4.5 | 3.80 | Easier ops, weaker at required backlog profile |
| Amazon SQS | 3.5 | 5.0 | 3.5 | 4.5 | 4.0 | 4.02 | Excellent managed ops, weaker ordering model |

### Message Queue Decision
Kafka is preferred because the system requires partitioned parallelism, durable event retention, replay, DLQ patterns, and support for exactly-once style workflows using outbox plus idempotent consumers. RabbitMQ is more familiar but has already shown backlog issues in the current bottleneck report and is less suitable for the long-lived event backbone envisioned here.

## Cache Comparison
| Option | Performance | Ops | Cost | Team Fit | Community | Weighted Score | Notes |
|---|---:|---:|---:|---:|---:|---:|---|
| Redis Cluster | 5.0 | 3.5 | 4.0 | 4.5 | 5.0 | 4.45 | Best for idempotency, counters, and hot reads |
| Memcached | 3.5 | 4.0 | 4.5 | 4.0 | 4.0 | 3.95 | Simple but feature-limited |
| Hazelcast | 4.0 | 2.5 | 3.0 | 2.5 | 3.5 | 3.18 | Rich features, higher complexity |

### Cache Decision
Redis Cluster is the best fit because the architecture needs more than a plain key-value cache. It must support idempotency keys, rate-limit counters, short-lived locks, feature flags, fraud feature lookups, and predictable TTL behavior.

## Final Stack Recommendation
- Database: PostgreSQL 15 with Citus sharding, replicas, and PgBouncer.
- Message backbone: Apache Kafka with outbox pattern.
- Cache: Redis Cluster with keyspace partitioning and TTL discipline.
- Core services: Java/Kotlin microservices.

## Trade-offs
The recommended stack is not the simplest to operate, but it minimizes deadline risk while preserving a realistic path to 12,000 TPS. The main trade-off is accepting moderate operational complexity in exchange for strong correctness, incremental migration feasibility, and better alignment with team skills.
