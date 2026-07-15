# Performance Budget

| Stage | Budget (ms) | Notes |
|---|---:|---|
| API Gateway | 4 | TLS, routing, rate limit |
| Authentication | 3 | JWT validation |
| Idempotency check | 2 | Redis GET/SET |
| Fraud detection | 12 | Fast-path rules/model |
| Account read | 4 | Local shard indexed read |
| Business validation | 2 | In-memory checks |
| Debit/Credit write | 12 | OCC and ledger booking |
| Kafka outbox publish handoff | 4 | Async handoff |
| Response serialization | 3 | JSON + network |
| Total | 46 | Leaves retry headroom under p99 target |
