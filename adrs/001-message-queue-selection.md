# ADR-001 - Use Apache Kafka over RabbitMQ and Amazon SQS

## Status
Accepted

## Context
The current PayScale system uses a single-node RabbitMQ deployment and already experiences acknowledgment backlog and consumer lag beyond 2,000 TPS. The target architecture must sustain 12,000 TPS with burst support to 18,000 TPS, support event replay, preserve durable transaction event streams, and isolate non-critical downstream consumers from the synchronous payment path. The architecture also requires DLQ handling, partition-aware horizontal scaling, and support for outbox-driven reliable publishing.

## Decision
Adopt Apache Kafka as the primary event backbone. Core topics will be partitioned by transaction_id or account-based routing key depending on the stream. The platform will use replication factor 3, min.insync.replicas 2, idempotent producers where applicable, and a transactional outbox pattern between the database and the message bus. Kafka will carry transaction lifecycle events, settlement jobs, notification events, reconciliation signals, and fraud-side asynchronous enrichment streams.

## Alternatives Considered
| Option | Pros | Cons |
|---|---|---|
| Kafka | High throughput, replayability, partition parallelism, retention control | Higher ops complexity, steeper learning curve |
| RabbitMQ | Easier mental model, routing flexibility, team familiarity | Less suited for high-scale retained event backbone |
| Amazon SQS | Managed service, low ops burden, highly available | Ordering, replay, and event-stream semantics less natural |

RabbitMQ was rejected because it already appears in the bottleneck report as a critical scaling limitation. Amazon SQS remains attractive for low-ops workloads, but the design needs replayable event streams and tighter partition-control semantics than SQS naturally provides.

## Consequences
Kafka improves throughput scalability, consumer decoupling, event retention, and auditability of asynchronous workflows. The trade-off is higher platform complexity: broker sizing, consumer lag monitoring, partition planning, and offset management must be designed carefully.

## Compliance
Kafka supports retained, durable, India-resident event storage when deployed in-region. Sensitive payloads will be minimized, encrypted in transit, and governed by retention controls aligned with regulatory and audit requirements.
