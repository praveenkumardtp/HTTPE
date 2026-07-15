# Day 1 - Scenario Analysis

## Problem Context
PayScale Financial Technologies is preparing for a Diwali campaign expected to increase transaction demand by roughly ten times. The current platform is sized for 1,200 TPS, but the target state requires 12,000 TPS sustained and burst support up to 18,000 TPS for 15 minutes. At the same time, the system must preserve strict financial correctness, sub-100ms tail latency, 99.99% availability, and full compliance with Indian payment-data regulations. This makes the assignment a classic high-scale financial systems redesign problem rather than a simple infrastructure expansion exercise.

## Current-State Weaknesses
The present architecture has several bottlenecks that show it will fail before the projected traffic surge. PostgreSQL runs as a single-primary system and exhausts its connection pool at about 1,800 TPS, creating deep query queues. RabbitMQ as a single node cannot keep up with acknowledgment throughput and builds significant consumer lag at just over 2,000 TPS. The application layer suffers thread pool saturation, which already causes large timeout rates under test conditions. Redis also becomes unstable under pressure, with hit ratio collapse and memory eviction behavior that undermines the value of caching.

The most dangerous issue is row-level contention on the accounts table, producing a deadlock rate of 15 percent under stress. In a fintech environment, this is not just a performance issue; it is a correctness risk. A transaction platform can tolerate slower dashboards or delayed notifications, but it cannot tolerate balance corruption, duplicate charges, or inconsistent ledger state.

## Core Architecture Challenge
The central challenge is to design a system that scales horizontally while still behaving like a trustworthy financial ledger. The platform must process atomic debit-credit flows, support idempotent retries, maintain separate available and ledger balances, provide a complete immutable audit trail, and reverse failed transactions within 30 seconds. These requirements mean that the architecture cannot simply chase throughput. It must balance throughput with serializable correctness in critical paths, exactly-once event handling where needed, and recoverability across service and infrastructure failures.

This pushes the design toward a hybrid model: synchronous processing for customer-visible transaction initiation and validation, paired with asynchronous event propagation for reconciliation, notifications, reporting, and some fraud workflows. The architecture must also adopt patterns suited to high-scale distributed systems, including saga orchestration, optimistic concurrency control, sharding, connection pooling, backpressure, circuit breakers, dead-letter handling, and end-to-end observability.

## Regulatory and Organizational Constraints
The solution is heavily shaped by non-technical constraints. RBI requirements demand that all payment data remain in India and that transaction records remain available with strong auditability. PCI-DSS expectations require encryption in transit and at rest. The system must also remain implementable by an engineering team whose current strengths are Java/Kotlin and PostgreSQL, so the best design is not the most exotic one, but the one that meaningfully improves throughput and resilience without creating unnecessary operational complexity.

## Initial Design Direction
The best redesign direction is a distributed transaction platform built around a stateless API and service layer, Kafka-based event streaming, PostgreSQL-compatible horizontal scaling, Redis clustering, and strong observability. High-conflict balance updates should use optimistic concurrency control with version checks and account-aware routing. Messaging should separate critical transaction events from non-critical background processing. Overall, PayScale's problem is not just insufficient capacity. It is architectural fragility under financial-grade workloads, and the redesign must address scale, safety, compliance, and operational realism together.

## Top 5 Bottlenecks and Preliminary Remedies
1. **PostgreSQL connection pool exhaustion** - introduce PgBouncer, read/write separation where valid, and horizontal data distribution to reduce single-primary pressure.
2. **RabbitMQ consumer lag** - replace the single-node queue with a multi-broker Kafka event backbone designed for partitioned parallelism.
3. **Application thread saturation** - move to stateless autoscaled services with bounded queues, backpressure, and async offloading for non-critical tasks.
4. **Redis hit-ratio collapse** - redesign cache topology using Redis Cluster, memory sizing discipline, TTL strategy, and hot-key mitigation.
5. **Accounts-table deadlocks** - adopt optimistic concurrency control, shard-aware routing, and transaction-path isolation to reduce write contention.
