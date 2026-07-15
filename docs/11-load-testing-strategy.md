# Day 11 - Load Testing Strategy

## Executive Summary
The load-testing program validates baseline behavior, peak target throughput, burst tolerance, failover recovery, long-running stability, and hot-partition contention. It uses scenario-driven tests with latency, error-rate, and recovery thresholds tied to the stated non-functional requirements.

## Core Scenarios
| ID | Scenario | Duration | TPS | Pass Criteria |
|---|---|---:|---:|---|
| LT-001 | Baseline | 30 min | 1,200 | p99 < 100ms, errors < 0.2% |
| LT-002 | Target Load | 60 min | 12,000 | p50 < 30ms, p99 < 100ms, errors < 1% |
| LT-003 | Burst | 15 min | 18,000 | No data loss, controlled degradation |
| LT-004 | Soak | 4 hours | 9,600 | No memory leak or growing lag |
| LT-005 | Ramp | 30 min | 0→15K | Inflection point identified |
| LT-006 | Failover Under Load | 30 min | 12,000 | RTO < 30s, zero committed txn loss |
| LT-007 | Mixed Workload | 60 min | 12,000 | Tiered SLOs hold under realistic mix |
| LT-008 | Hot Partition | 10 min | 5,000 | OCC retries bounded, no double spend |

## Metrics
- txn_requests_total
- txn_processing_duration_seconds
- txn_in_flight
- account_balance_update_retries
- circuit_breaker_state
- kafka_consumer_lag
- db_connection_pool_active
- db_query_duration_seconds
- redis_memory_utilization

## Test Script Pseudocode
Provide Locust or k6 scripts for LT-002, LT-006, and LT-007 using staged ramping, realistic auth headers, idempotency key generation, and mix-based weighted endpoints.
