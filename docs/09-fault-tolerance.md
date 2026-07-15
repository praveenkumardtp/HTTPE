# Day 9 - Fault Tolerance

## Executive Summary
Fault tolerance is built using circuit breakers, bulkheads, bounded retries, idempotency, failover automation, and chaos-tested degradation paths. The design assumes failures will happen during peak campaigns and focuses on keeping committed money movement safe while allowing graceful degradation elsewhere.

## Circuit Breakers
| Name | Protected Service | Threshold | Reset | Fallback |
|---|---|---|---|---|
| CB-FRAUD | Fraud service | 3 failures / 10s | 15s | Manual review flag or policy reject |
| CB-NOTIFY | Notification service | 5 failures / 30s | 60s | Queue for later delivery |
| CB-DB-PRIMARY | Primary DB | 2 failures / 5s | 10s | Pause writes and trigger failover |
| CB-CACHE | Redis | 3 failures / 5s | 20s | Bypass cache; use DB bulkheads |
| CB-SETTLEMENT | Settlement service | 2 failures / 5s | 60s | Requeue next batch cycle |

## Bulkheads
- Separate thread pools for payment writes, reads, notifications, and fraud.
- Separate Kafka consumer groups per domain.
- Database connection pools partitioned by service and shard.
- Hard upper bounds on async backlog consumers to avoid critical-path starvation.

## Retry Policy
- OCC conflicts: short jittered retries.
- HTTP dependency timeouts: max 2 retries if idempotent.
- Kafka consumer retries: exponential backoff before DLQ.
- Webhook delivery: capped long-tail retries.

## Chaos Experiments
1. Kill primary DB node under 12K TPS.
2. Add 500ms latency to Kafka producer path.
3. Force Redis eviction storm.
4. Kill 50% payment-service pods.
5. Introduce 5s clock skew in one service pool.
