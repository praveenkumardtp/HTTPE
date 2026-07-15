CREATE TABLE fraud_rules (
    rule_id UUID PRIMARY KEY,
    rule_name VARCHAR(128) NOT NULL UNIQUE,
    rule_type VARCHAR(32) NOT NULL,
    threshold_value NUMERIC(18,4) NULL,
    window_seconds INTEGER NULL,
    action VARCHAR(32) NOT NULL CHECK (action IN ('ALLOW','REVIEW','BLOCK')),
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    priority INTEGER NOT NULL DEFAULT 100,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_fraud_rules_enabled_priority ON fraud_rules(enabled, priority);
