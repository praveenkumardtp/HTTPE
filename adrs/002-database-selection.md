# ADR-002 - Use PostgreSQL with Citus rather than CockroachDB or TiDB

## Status
Accepted

## Context
The project requires ACID-compliant transaction processing, OCC-based balance updates, immutable audit trails, and a realistic migration path from a current PostgreSQL 15 single-primary deployment. The team already has expertise in Java/Kotlin and PostgreSQL, and the redesign must be defensible under a 15-day design horizon with a monthly budget ceiling of $45,000.

## Decision
Adopt PostgreSQL 15 as the core transactional engine and extend it using Citus-style sharding for horizontal scale. Use PgBouncer for connection pooling, read replicas for off-critical-path reads, monthly partitioning for large append-heavy tables, and shard-aware routing for high-write entities such as accounts and transactions.

## Alternatives Considered
| Option | Pros | Cons |
|---|---|---|
| PostgreSQL + Citus | Familiar SQL, strong ACID semantics, incremental migration path | Cross-shard design still requires care |
| CockroachDB | Native distributed SQL, built-in replication | Team ramp-up risk, cost and tuning complexity |
| TiDB | Horizontal scaling, MySQL-like ecosystem | Lower team familiarity, more moving parts |

CockroachDB and TiDB are valid long-term options, but both introduce more operational and behavioral change than necessary for the current scenario. PostgreSQL with Citus gives PayScale a path to scale while preserving known transactional behavior and operational knowledge.

## Consequences
The decision reduces migration and training risk while enabling scale through sharding, replicas, pooling, and partitioning. The accepted debt is that some cross-shard transaction patterns must be handled at the application and orchestration layers instead of relying on a fully transparent distributed SQL abstraction.

## Compliance
PostgreSQL deployed in India-resident cloud regions satisfies data-locality constraints when infrastructure placement is controlled. Encryption at rest, TLS in transit, audit logging, and retention policies can be implemented within standard PostgreSQL operational patterns.
