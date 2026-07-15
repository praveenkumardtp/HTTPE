# Day 14 - Architecture Review Deck Outline

## Slide 1 - Problem Statement
- Current platform breaks near 1,800-2,000 TPS in critical layers.
- Business target is 12,000 TPS sustained with burst to 18,000 TPS.
- System must preserve correctness, availability, and India-only residency.

## Slide 2 - Design Goals
- 30ms p50, 100ms p99
- 99.99% availability
- zero loss for committed transactions
- safe retries and immutable auditability

## Slide 3 - Architecture Overview
- 13-component distributed platform
- sync write path plus async event fan-out
- shard-aware data tier and Kafka backbone

## Slide 4 - Key Decisions
- PostgreSQL + Citus
- Kafka over RabbitMQ
- Redis Cluster
- OCC + saga orchestration

## Slide 5 - Critical Transaction Flow
- request ingress to debit/credit/ledger commit
- outbox publish and downstream propagation

## Slide 6 - Sharding Strategy
- account_id hash sharding
- 4 primary shards with replicas
- cross-shard saga handling

## Slide 7 - Fault Tolerance
- circuit breakers
- bulkheads
- retries and DLQ
- failover behavior

## Slide 8 - Load and Cost
- performance budget
- scenario testing plan
- 12K TPS cost under $45K ceiling

## Slide 9 - FMEA and Risks
- top risk: hot merchant partition
- mitigation strategy and operational controls

## Slide 10 - Closing
- why this design is feasible for current team
- what would be validated next in sandbox mode
