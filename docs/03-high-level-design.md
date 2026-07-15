# Day 3 - High-Level Design

## Executive Summary
The HTTPE target architecture is a distributed, stateless, event-driven fintech platform optimized for correctness on the write path and elasticity everywhere else. The design uses synchronous validation and booking for customer-visible transaction submission, with asynchronous fan-out for notifications, reconciliation, analytics, and some fraud-adjacent workloads.

## Architecture Overview
The platform consists of 13 required components:
1. API Gateway
2. Load Balancer
3. Transaction Orchestrator
4. Payment Processing Service
5. Account Service
6. Notification Service
7. Fraud Detection Service
8. Reconciliation Service
9. Audit and Compliance Service
10. Message Queue / Event Bus
11. Database Layer
12. Cache Layer
13. Observability Stack

## Component Design
### 1. API Gateway
Responsibilities: authentication, rate limiting, idempotency header validation, request routing, and canary control.
Interfaces: clients to internal services over HTTPS.
Scaling: horizontally stateless; 4+ instances.
Failure behavior: shed non-critical traffic, return explicit 429 or 503.

### 2. Load Balancer
Responsibilities: L7 balancing, health checks, draining, TLS edge routing.
Interfaces: external traffic to gateway and internal ingress.
Scaling: managed autoscaling.
Failure behavior: route only to healthy targets.

### 3. Transaction Orchestrator
Responsibilities: saga state machine, compensation, timeout supervision, transaction state progression.
Interfaces: payment service, account service, Kafka, audit store.
Scaling: partitioned workers keyed by saga or transaction id.
Failure behavior: resume from durable state and outbox.

### 4. Payment Processing Service
Responsibilities: payment validation, fee rules, transfer initiation, fraud invocation, write-path coordination.
Interfaces: account service, fraud service, orchestrator.
Scaling: autoscaled stateless compute.
Failure behavior: fail fast on dependency degradation with compensations.

### 5. Account Service
Responsibilities: balance reads, debit/credit booking, account lifecycle, account freeze controls.
Interfaces: orchestrator and payment service against shard-aware DB routing.
Scaling: route by account shard.
Failure behavior: OCC retries, replica reads for safe read paths.

### 6. Notification Service
Responsibilities: webhooks, websocket fan-out, email/SMS queueing.
Interfaces: Kafka event consumers and delivery providers.
Scaling: consumer-group based.
Failure behavior: queue for retry without blocking money movement.

### 7. Fraud Detection Service
Responsibilities: synchronous rule checks under 15ms budget and async enrichment.
Interfaces: payment service and Redis-backed feature reads.
Scaling: horizontally with warm model instances.
Failure behavior: circuit-breaker fallback to manual review flag where policy allows.

### 8. Reconciliation Service
Responsibilities: verify double-entry integrity, detect drift, produce repair workflows.
Interfaces: database snapshots, Kafka events, audit service.
Scaling: batch and stream hybrid.
Failure behavior: isolate discrepancies, never mutate primary records directly.

### 9. Audit and Compliance Service
Responsibilities: immutable transaction history, report generation, masked data views.
Interfaces: append-only event ingestion from orchestrator and Kafka consumers.
Scaling: partitioned by time.
Failure behavior: buffered ingest, alert on lag.

### 10. Message Queue / Event Bus
Responsibilities: decouple critical and non-critical workloads, retain replayable event streams.
Interfaces: outbox publishers and consumer groups.
Scaling: partition count sized to throughput domain.
Failure behavior: RF=3, DLQ, replay support.

### 11. Database Layer
Responsibilities: transactional persistence for accounts, transactions, ledger entries, and operational metadata.
Interfaces: shard-aware service access.
Scaling: PostgreSQL+Citus shards, replicas, partitions, PgBouncer.
Failure behavior: automated failover, replica promotion, retry semantics.

### 12. Cache Layer
Responsibilities: idempotency keys, rate limits, hot balances, fraud features, config flags.
Interfaces: services via Redis Cluster.
Scaling: 6-node cluster.
Failure behavior: controlled bypass and DB bulkheads.

### 13. Observability Stack
Responsibilities: metrics, traces, logs, SLO dashboards, alert routing.
Interfaces: OpenTelemetry, Prometheus, Grafana, log pipeline.
Scaling: independent platform services.
Failure behavior: sampling and buffering under spikes.

## Deployment Topology
Deploy all components within India regions across multiple availability zones. Keep the payment write path zone-local where possible to limit cross-AZ latency. Use autoscaling groups for stateless services and quorum-based replication for stateful layers.
