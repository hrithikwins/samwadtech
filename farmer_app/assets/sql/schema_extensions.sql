-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS postgis;

-- Trigram Fuzzy Search Indices for temple_core
CREATE INDEX IF NOT EXISTS idx_temple_name_trgm ON temple_core USING gin (name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_temple_deity_trgm ON temple_core USING gin (deity gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_temple_district_trgm ON temple_core USING gin (district gin_trgm_ops);

-- pgvector Similarity Search Index
-- Note: Assuming 1536 dimensions as per OpenAI models mentioned in docs
CREATE INDEX IF NOT EXISTS idx_vector_cosine ON ai_vector_graph USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);

-- PostGIS Index for geospatial queries
CREATE INDEX IF NOT EXISTS idx_geo_sacred_location_geom ON geo_sacred_location USING gist (geom);

-- Additional Ecosystem Tables
CREATE TABLE IF NOT EXISTS yoga_ayurveda_services (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider_name VARCHAR(255) NOT NULL,
    service_type VARCHAR(50) NOT NULL, -- YOGA, AYURVEDA
    expertise TEXT,
    location_slug VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS travel_yatra_packages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    duration_days INTEGER,
    price_base DECIMAL(10, 2),
    start_city VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS institutional_broadcaster_feed (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    org_id UUID NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT,
    media_urls JSONB DEFAULT '[]',
    published_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Advanced Spiritual Ecosystem Tables
CREATE TABLE IF NOT EXISTS shastra_library_metadata (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    darshana VARCHAR(50) NOT NULL, -- NYAYA, YOGA, etc.
    author VARCHAR(255),
    content_url VARCHAR(512),
    vector_id UUID -- Reference to ai_vector_graph
);

CREATE TABLE IF NOT EXISTS user_sadhana_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES dharma_users(id),
    activity_type VARCHAR(50) NOT NULL, -- JAPA, HABIT, STUDY
    activity_name VARCHAR(255),
    count_value INTEGER DEFAULT 0,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS civilizational_leaderboard (
    user_id UUID PRIMARY KEY REFERENCES dharma_users(id),
    total_xp INTEGER DEFAULT 0,
    rank_tier VARCHAR(50) DEFAULT 'SEEKER',
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Professional & Societal Hub Tables
CREATE TABLE IF NOT EXISTS provider_hub_links (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider_id UUID NOT NULL,
    link_title VARCHAR(255),
    link_url VARCHAR(512),
    link_type VARCHAR(50), -- BOOKING, SOCIAL, DOC
    priority_order INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS institution_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    org_id UUID NOT NULL,
    user_id UUID REFERENCES dharma_users(id),
    role_in_org VARCHAR(100), -- HEAD, STAFF, PANDIT
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS societal_hub_catalog (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    item_name VARCHAR(255) NOT NULL,
    item_category VARCHAR(100), -- COMMERCE, WELLNESS, TRAVEL
    description TEXT,
    base_price DECIMAL(10, 2),
    provider_id UUID -- References provider or institution
);
