-- 0005_service_provider_foundation.sql
-- Additive migration for Service Provider Engine

CREATE TABLE IF NOT EXISTS universal_service_providers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    provider_type VARCHAR(50) NOT NULL, -- 'ASTROLOGER', 'PANDIT', 'PUROHIT', 'YOGA_TEACHER', 'AYURVEDACHARYA', 'TRAVEL_ORGANIZER', 'TEACHER', 'GUIDE'
    verification_status VARCHAR(50) DEFAULT 'PENDING', -- 'PENDING', 'VERIFIED', 'REJECTED'
    bio TEXT,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, provider_type)
);

-- Link to external records or verification documents (extends existing provider_hub_links context)
CREATE TABLE IF NOT EXISTS provider_kyc_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider_id UUID NOT NULL REFERENCES universal_service_providers(id) ON DELETE CASCADE,
    document_type VARCHAR(50) NOT NULL,
    document_url VARCHAR(512) NOT NULL,
    status VARCHAR(50) DEFAULT 'PENDING',
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
