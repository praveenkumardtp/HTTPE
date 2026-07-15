# Day 10 - API Specification

## Executive Summary
The API layer exposes payment initiation, balance retrieval, transaction status, webhook registration, and settlement visibility endpoints. The design uses REST with JSON, idempotency keys for mutating transaction endpoints, cursor pagination for list views, and consistent error envelopes.

## Endpoint Groups
- Accounts: get balance, get account details, freeze/unfreeze admin actions.
- Transactions: create payment, reverse payment, fetch transaction, list transactions.
- Settlements: list merchant settlement batches, fetch settlement details.
- Webhooks: register endpoint, rotate secret, view delivery status.

## Design Rules
- All mutating payment requests require Idempotency-Key.
- Cursor pagination on all list endpoints.
- Rate limits vary by tier: BASIC, PREMIUM, MERCHANT.
- Error format contains code, message, trace_id, retryable.

## Error Handling
Common mappings:
- 400 malformed request
- 401 unauthenticated
- 403 forbidden
- 404 not found
- 409 idempotency conflict or OCC conflict
- 422 business rule violation
- 429 throttled
- 503 dependency degraded
