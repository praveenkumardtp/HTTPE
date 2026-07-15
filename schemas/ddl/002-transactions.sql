CREATE TABLE transactions (
    transaction_id UUID PRIMARY KEY,
    idempotency_key VARCHAR(128) UNIQUE NOT NULL,
    transaction_type VARCHAR(32) NOT NULL CHECK (transaction_type IN ('P2P','MERCHANT_PAYMENT','SETTLEMENT','REVERSAL','FEE')),
    source_account_id UUID NULL,
    destination_account_id UUID NULL,
    amount NUMERIC(18,4) NOT NULL CHECK (amount > 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    status VARCHAR(16) NOT NULL CHECK (status IN ('INITIATED','PROCESSING','COMPLETED','FAILED','REVERSED')),
    saga_id UUID NOT NULL,
    failure_reason VARCHAR(500) NULL,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at TIMESTAMPTZ NULL
);
CREATE INDEX idx_transactions_source_account ON transactions(source_account_id, created_at DESC);
CREATE INDEX idx_transactions_destination_account ON transactions(destination_account_id, created_at DESC);
CREATE INDEX idx_transactions_status_created_at ON transactions(status, created_at DESC);
