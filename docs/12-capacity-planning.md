# Day 12 - Capacity Planning

## Executive Summary
Capacity is planned at 1,200 TPS, 12,000 TPS, and 24,000 TPS. The target architecture remains under the $45,000 monthly ceiling at 12,000 TPS by using shard-aware database scaling, bounded fraud compute, and right-sized stateless services.

## Estimated Monthly Cost Table
| Service Group | 1,200 TPS | 12,000 TPS | 24,000 TPS |
|---|---:|---:|---:|
| API and edge | $600 | $1,200 | $2,100 |
| Orchestrator and payment services | $1,800 | $9,200 | $16,500 |
| Fraud service | $900 | $3,600 | $6,400 |
| Kafka cluster | $1,200 | $3,600 | $6,000 |
| PostgreSQL shard groups | $4,200 | $14,400 | $25,200 |
| Redis cluster | $1,200 | $4,800 | $8,000 |
| Observability | $700 | $1,800 | $3,000 |
| Total | $10,600 | $38,600 | $67,200 |

## Optimization Opportunities
- Reserved instances for steady state databases.
- Spot or burstable use only for non-critical async workers.
- Tiered storage and retention for older logs and events.
- Right-size fraud service once model latency is proven.
- Reduce overprovisioned consumer groups outside campaign windows.
