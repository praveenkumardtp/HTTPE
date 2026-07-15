CREATE TABLE transaction_events (
    event_id UUID PRIMARY KEY,
    transaction_id UUID NOT NULL,
    saga_id UUID NOT NULL,
    event_type VARCHAR(64) NOT NULL,
    from_state VARCHAR(32) NULL,
    to_state VARCHAR(32) NULL,
    event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
    event_time TIMESTAMPTZ NOT NULL DEFAULT now(),
    producer_service VARCHAR(64) NOT NULL
);
CREATE INDEX idx_transaction_events_txn_time ON transaction_events(transaction_id, event_time DESC);
CREATE INDEX idx_transaction_events_saga_time ON transaction_events(saga_id, event_time DESC);
