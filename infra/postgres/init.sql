cat << 'EOF' > infra/postgres/init.sql
CREATE TABLE accounts (
    account_number VARCHAR(20) PRIMARY KEY,
    owner_name VARCHAR(100) NOT NULL,
    balance NUMERIC(15, 2) NOT NULL CHECK (balance >= 0),
    currency VARCHAR(3) NOT NULL DEFAULT 'COP',
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE transactions (
    transaction_id UUID PRIMARY KEY,
    correlation_id VARCHAR(64) NOT NULL,
    idempotency_key VARCHAR(64) UNIQUE NOT NULL,
    source_account VARCHAR(20) NOT NULL REFERENCES accounts(account_number),
    target_account VARCHAR(20) NOT NULL REFERENCES accounts(account_number),
    amount NUMERIC(15, 2) NOT NULL CHECK (amount > 0),
    status VARCHAR(30) NOT NULL,
    error_code VARCHAR(50),
    error_message TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE idempotency_records (
    idempotency_key VARCHAR(64) PRIMARY KEY,
    request_hash VARCHAR(64) NOT NULL,
    response_status INT NOT NULL,
    response_body TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_transactions_correlation ON transactions(correlation_id);
CREATE INDEX idx_transactions_status ON transactions(status);

INSERT INTO accounts (account_number, owner_name, balance, currency, status) VALUES
('1001002001', 'Ana María Gómez', 5000000.00, 'COP', 'ACTIVE'),
('1001002002', 'Carlos Andrés Pérez', 1200000.00, 'COP', 'ACTIVE'),
('1001002003', 'Cuenta Comercio Prueba', 250000.00, 'COP', 'BLOCKED');
EOF