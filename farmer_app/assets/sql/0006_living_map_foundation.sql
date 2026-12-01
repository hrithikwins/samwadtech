-- Dharma Kendra Migration: Living Map & Relationship Layer

-- 1. Institutions Table
CREATE TABLE IF NOT EXISTS institutions (
    id SERIAL PRIMARY KEY,
    type VARCHAR(50) NOT NULL, -- temple, ashram, gurukul, seva_center, study_circle, pilgrimage_site
    name VARCHAR(255) NOT NULL,
    lat DOUBLE PRECISION NOT NULL,
    lon DOUBLE PRECISION NOT NULL,
    address TEXT,
    description TEXT,
    phone VARCHAR(20),
    website VARCHAR(255),
    safety_verified BOOLEAN DEFAULT FALSE,
    is_permanent BOOLEAN DEFAULT TRUE,
    metadata JSONB DEFAULT '{}',
    follow_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2. Institution Schedules
CREATE TABLE IF NOT EXISTS institution_schedules (
    id SERIAL PRIMARY KEY,
    institution_id INTEGER REFERENCES institutions(id) ON DELETE CASCADE,
    day_of_week INTEGER NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),
    event_name VARCHAR(255) NOT NULL, -- mangala_arati, darshan_open, etc.
    start_time TIME NOT NULL,
    is_special BOOLEAN DEFAULT FALSE,
    special_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 3. Events Table (Temporary Entities)
CREATE TABLE IF NOT EXISTS events (
    id SERIAL PRIMARY KEY,
    institution_id INTEGER REFERENCES institutions(id) ON DELETE SET NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    event_type VARCHAR(50) NOT NULL, -- festival, kirtan, seva, pilgrimage_group, voice_gathering, retreat
    lat DOUBLE PRECISION,
    lon DOUBLE PRECISION,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE NOT NULL,
    max_participants INTEGER,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 4. Follows Table (Relationships)
CREATE TABLE IF NOT EXISTS follows (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    entity_type VARCHAR(50) NOT NULL, -- institution, event, teacher, study_circle
    entity_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, entity_type, entity_id)
);

-- 5. Entity Messages
CREATE TABLE IF NOT EXISTS entity_messages (
    id SERIAL PRIMARY KEY,
    entity_type VARCHAR(50) NOT NULL,
    entity_id INTEGER NOT NULL,
    sender_id UUID,
    message_type VARCHAR(50) NOT NULL, -- announcement, update, event_reminder, voice_invite
    content JSONB NOT NULL,
    phoenix_message_id VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 6. Dharma Buddy Presence
CREATE TABLE IF NOT EXISTS dharma_buddy_presence (
    user_id UUID PRIMARY KEY,
    presence_mode VARCHAR(50) NOT NULL, -- pilgrim, volunteer, guide, etc.
    lat DOUBLE PRECISION,
    lon DOUBLE PRECISION,
    is_public BOOLEAN DEFAULT TRUE,
    phoenix_presence_id VARCHAR(255),
    last_seen_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 7. Crowd Reports
CREATE TABLE IF NOT EXISTS crowd_reports (
    id SERIAL PRIMARY KEY,
    institution_id INTEGER REFERENCES institutions(id) ON DELETE CASCADE,
    crowd_level INTEGER CHECK (crowd_level BETWEEN 1 AND 5),
    reported_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    source VARCHAR(50) DEFAULT 'manual' -- sensor, manual, prediction
);

-- 8. Safety Points
CREATE TABLE IF NOT EXISTS safety_points (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    point_type VARCHAR(50) NOT NULL, -- police, hospital, safe_house, help_desk
    lat DOUBLE PRECISION NOT NULL,
    lon DOUBLE PRECISION NOT NULL,
    contact VARCHAR(20),
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 9. Sankalpas (Vows)
CREATE TABLE IF NOT EXISTS sankalpas (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(50) NOT NULL, -- daily_japa, reading, temple_visit, arati_practice, custom
    target_value INTEGER NOT NULL,
    unit VARCHAR(50) NOT NULL, -- rounds, pages, visits, minutes
    current_value INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    start_date DATE DEFAULT CURRENT_DATE,
    end_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 10. Sadhana Logs
CREATE TABLE IF NOT EXISTS sadhana_logs (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    sankalpa_id INTEGER REFERENCES sankalpas(id) ON DELETE SET NULL,
    log_type VARCHAR(50) NOT NULL, -- japa, reading, visit, journal
    value INTEGER,
    notes TEXT,
    logged_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 11. Sadhana Achievements
CREATE TABLE IF NOT EXISTS sadhana_achievements (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL,
    achievement_key VARCHAR(255) NOT NULL,
    unlocked_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'
);

-- Indexes for Geospatial Queries
CREATE INDEX IF NOT EXISTS idx_institutions_location ON institutions(lat, lon);
CREATE INDEX IF NOT EXISTS idx_events_location ON events(lat, lon);
CREATE INDEX IF NOT EXISTS idx_presence_location ON dharma_buddy_presence(lat, lon);
CREATE INDEX IF NOT EXISTS idx_safety_points_location ON safety_points(lat, lon);
