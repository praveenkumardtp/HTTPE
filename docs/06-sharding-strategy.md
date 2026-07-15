# Day 6 - Sharding Strategy

## Executive Summary
The recommended sharding strategy is hash-based sharding on account_id with consistent-hash routing and 4 logical primary shards at launch, each with two replicas. This provides balanced write distribution, straightforward shard routing, and good alignment with account-centric balance operations.

## Shard Key Selection
### Evaluated Keys
- account_id
- user_id
- geographic region

### Decision
Use account_id as the primary shard key because the hottest correctness-critical operations are debit and credit mutations against accounts. Sharding by account_id localizes most balance writes and keeps OCC conflict domains bounded.

## Distribution Analysis
A hash(account_id) mod N strategy should give near-uniform distribution across shards for a large UUIDv7 population. Hot-account scenarios remain possible, especially for very large merchants, so hotspot controls are required above the shard layer.

## Initial Topology
- 4 primary shards
- replication factor 3 per shard
- PgBouncer in front of each shard group
- read replicas used for non-critical reads only

Assume each shard safely handles roughly 4,000 TPS write-heavy blended workload with headroom. Four shards provide target throughput with reserve capacity for rebalance and failover.

## Cross-Shard Transactions
Cross-shard P2P payments use a saga-based orchestration model:
1. Create transaction record and saga.
2. Debit source shard with OCC.
3. Credit destination shard.
4. Write ledger entries.
5. Emit completion event.
6. If credit fails after debit succeeds, run compensating credit to source.

This is favored over 2PC because 2PC increases lock duration and coordination overhead under scale.

## Rebalancing
Use consistent hashing so new shards move only a subset of keys. Rebalancing proceeds in phases: provision shard, add ring entry, stream historical data, dual-read verification, progressive cutover, and cleanup.

## Routing Layer
Services compute shard placement using a routing library fed by a centrally published ring map. Routing data is cached locally and refreshed periodically, with emergency override for failover.

## Failure Handling
If a shard primary fails, writes pause briefly while a replica is promoted. Transactions in progress are retried from orchestrator state. If a whole shard group is impaired, traffic for affected accounts is rejected or queued according to business criticality.

## Data Locality
All shards and replicas remain deployed within India regions to satisfy RBI data locality rules. Sharding is logical and operational, not cross-border.
