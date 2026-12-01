-- 0001_dharma_identity_foundation.sql
-- Additive migration for Identity Engine foundation

CREATE TABLE IF NOT EXISTS user_personas (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    persona_type VARCHAR(50) NOT NULL, -- 'SEEKER', 'PANDIT', 'VOLUNTEER'
    preferences JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, persona_type)
);

CREATE TABLE IF NOT EXISTS user_preferences (
    user_id UUID PRIMARY KEY REFERENCES dharma_users(id) ON DELETE CASCADE,
    global_preferences JSONB DEFAULT '{}',
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
