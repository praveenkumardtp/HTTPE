CREATE TABLE notification_log (
    notification_id UUID PRIMARY KEY,
    transaction_id UUID NULL,
    user_id UUID NULL,
    channel VARCHAR(16) NOT NULL CHECK (channel IN ('WEBSOCKET','WEBHOOK','SMS','EMAIL','PUSH')),
    destination VARCHAR(255) NOT NULL,
    delivery_status VARCHAR(16) NOT NULL CHECK (delivery_status IN ('PENDING','SENT','DELIVERED','FAILED','ABANDONED')),
    attempt_count INTEGER NOT NULL DEFAULT 0,
    next_retry_at TIMESTAMPTZ NULL,
    payload JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    delivered_at TIMESTAMPTZ NULL
);
CREATE INDEX idx_notification_status_retry ON notification_log(delivery_status, next_retry_at);
CREATE INDEX idx_notification_txn_created_at ON notification_log(transaction_id, created_at DESC);
