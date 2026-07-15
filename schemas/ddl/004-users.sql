CREATE TABLE users (
    user_id UUID PRIMARY KEY,
    full_name VARCHAR(200) NOT NULL,
    phone_e164 VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(255) NULL,
    kyc_status VARCHAR(16) NOT NULL CHECK (kyc_status IN ('PENDING','VERIFIED','REJECTED','EXPIRED')),
    risk_tier VARCHAR(16) NOT NULL CHECK (risk_tier IN ('LOW','MEDIUM','HIGH')),
    status VARCHAR(16) NOT NULL CHECK (status IN ('ACTIVE','SUSPENDED','CLOSED')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_users_kyc_status ON users(kyc_status);
CREATE INDEX idx_users_status ON users(status);
