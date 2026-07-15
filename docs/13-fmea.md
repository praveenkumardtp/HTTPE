# Day 13 - FMEA

## Executive Summary
This FMEA covers application, infrastructure, data, and operational failures. RPN values above 200 require immediate mitigation or redesign.

| ID | Failure Mode | Effect | S | O | D | RPN | Mitigation |
|---|---|---|---:|---:|---:|---:|---|
| FM-001 | Primary DB failure | Writes pause, failover needed | 8 | 4 | 2 | 64 | Replica promotion and retry |
| FM-002 | Kafka broker loss | Temporary lag spike | 5 | 5 | 2 | 50 | RF=3, min ISR=2 |
| FM-003 | Redis node loss | Cache miss surge | 6 | 4 | 2 | 48 | Cluster failover, DB bulkheads |
| FM-004 | AZ network partition | Replication lag, failover risk | 9 | 3 | 4 | 108 | Quorum control and fencing |
| FM-005 | OCC retry storm | Latency spike on hot account | 7 | 6 | 4 | 168 | Rate shaping and merchant queuing |
| FM-006 | Fraud timeout | Payment slowdown | 6 | 5 | 2 | 60 | CB-FRAUD fallback |
| FM-007 | Idempotency collision | Legitimate txn blocked | 7 | 2 | 5 | 70 | UUID discipline and alerting |
| FM-008 | Kafka disk full | Producer errors | 9 | 3 | 2 | 54 | Alerting and retention control |
| FM-009 | mTLS certificate expiry | Service comms fail | 10 | 2 | 3 | 60 | Auto rotation |
| FM-010 | Orchestrator memory leak | OOM and latency drift | 6 | 5 | 4 | 120 | Heap alerting and recycling |
| FM-011 | Hot merchant partition | Localized throughput collapse | 8 | 6 | 5 | 240 | Settlement pooling and workload split |
| FM-012 | Stale routing map | Writes routed to wrong shard | 9 | 3 | 5 | 135 | Versioned routing and safe refresh |
| FM-013 | Outbox publisher stuck | Async fan-out halted | 6 | 4 | 4 | 96 | Lag alerts and replay |
| FM-014 | DLQ ignored operationally | Silent downstream data loss | 8 | 4 | 6 | 192 | Runbook and ownership |
| FM-015 | Clock skew | Auth and ordering issues | 7 | 4 | 5 | 140 | NTP enforcement |
| FM-016 | Log pipeline overload | Observability blind spot | 5 | 6 | 5 | 150 | Sampling and backpressure |
| FM-017 | Settlement batch duplication | Merchant overpayment | 10 | 3 | 6 | 180 | Batch idempotency and approvals |
| FM-018 | Cache stale balance read | User sees stale data | 5 | 6 | 4 | 120 | Short TTL and invalidation |
| FM-019 | Wrong fraud rule deployment | Good txns blocked | 8 | 4 | 5 | 160 | Staged rollout and versioning |
| FM-020 | Backup restore corruption | Delayed disaster recovery | 9 | 2 | 7 | 126 | Restore drills and checksums |
| FM-021 | Webhook retry storm | Egress saturation | 4 | 6 | 5 | 120 | Capped retries and queues |
| FM-022 | Manual ops misconfiguration | Large blast radius | 8 | 4 | 6 | 192 | IaC and approvals |

## High-RPN Focus
FM-011 exceeds 200 and requires immediate mitigation through merchant workload shaping, pooled settlement design, and special handling for high-volume accounts.
