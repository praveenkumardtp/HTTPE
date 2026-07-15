CREATE TABLE merchant_settlements (
    settlement_id UUID PRIMARY KEY,
    merchant_account_id UUID NOT NULL,
    settlement_window_start TIMESTAMPTZ NOT NULL,
    settlement_window_end TIMESTAMPTZ NOT NULL,
    gross_amount NUMERIC(18,4) NOT NULL CHECK (gross_amount >= 0),
    fee_amount NUMERIC(18,4) NOT NULL DEFAULT 0,
    net_amount NUMERIC(18,4) NOT NULL,
    status VARCHAR(16) NOT NULL CHECK (status IN ('PENDING','PROCESSING','COMPLETED','FAILED','REVERSED')),
    batch_reference VARCHAR(64) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    completed_at TIMESTAMPTZ NULL
);
CREATE INDEX idx_settlements_merchant_window ON merchant_settlements(merchant_account_id, settlement_window_end DESC);
CREATE INDEX idx_settlements_status_created_at ON merchant_settlements(status, created_at DESC);
