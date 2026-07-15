# ADR-004 - Use a hybrid synchronous and asynchronous communication pattern

## Status
Accepted

## Context
The payment platform needs low-latency immediate customer responses for transaction submission while also supporting resilient downstream processing for notifications, reconciliation, fraud enrichment, and analytics. A purely synchronous design would amplify cascade failures, while a purely asynchronous design would complicate user-visible payment confirmation semantics.

## Decision
Adopt a hybrid model. Customer-facing payment initiation, fraud fast-path checks, and balance mutations remain synchronous. Downstream fan-out, notifications, reconciliation, analytics, and recoverable side effects are handled asynchronously through Kafka.

## Alternatives Considered
| Option | Pros | Cons |
|---|---|---|
| Fully synchronous | Simpler request tracing | Tight coupling, poor resilience |
| Fully async | Better decoupling | Harder UX for payment confirmation |
| Hybrid | Best balance of UX and resilience | More design discipline required |

## Consequences
The hybrid model preserves a fast user experience and protects the critical path from downstream instability. The trade-off is that system state must be explicitly modeled across sync and async boundaries, especially through saga and outbox mechanisms.

## Compliance
The hybrid design preserves auditable transaction completion semantics while ensuring downstream compliance data can be propagated durably and replayed when needed.
