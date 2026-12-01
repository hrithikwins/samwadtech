-- 0004_reputation_framework.sql
-- Additive migration for Universal Reputation Framework

CREATE TABLE IF NOT EXISTS reputation_types (
    domain VARCHAR(50) PRIMARY KEY, -- 'VOLUNTEER', 'PILGRIM', 'CONTRIBUTOR', 'TEACHER', 'PROVIDER', 'ORGANIZATION'
    description TEXT
);

CREATE TABLE IF NOT EXISTS user_reputation_scores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    domain VARCHAR(50) NOT NULL REFERENCES reputation_types(domain),
    score INTEGER DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, domain)
);

CREATE TABLE IF NOT EXISTS reputation_ledgers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    domain VARCHAR(50) NOT NULL REFERENCES reputation_types(domain),
    change_amount INTEGER NOT NULL,
    reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
