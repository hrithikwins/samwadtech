-- 0003_event_engine_foundation.sql
-- Additive migration for Event Engine foundation

-- Categories for events (Festival, Katha, Satsang, etc.)
CREATE TABLE IF NOT EXISTS event_categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    icon_name VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Event Series for recurring events
CREATE TABLE IF NOT EXISTS event_series (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    organization_id UUID NOT NULL, -- References temple_core(slug) or institutional_governance(id)
    recurrence_rule TEXT, -- iCal format
    start_date DATE NOT NULL,
    end_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Core Event table
CREATE TABLE IF NOT EXISTS events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    series_id UUID REFERENCES event_series(id) ON DELETE SET NULL,
    category_id UUID REFERENCES event_categories(id),
    organization_id UUID NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    location_text TEXT,
    virtual_link TEXT,
    status VARCHAR(50) DEFAULT 'DRAFT', -- DRAFT, PUBLISHED, etc.
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sessions within an event
CREATE TABLE IF NOT EXISTS event_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NOT NULL,
    location_text TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Participation tracking (Who is attending/volunteering)
CREATE TABLE IF NOT EXISTS event_participants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    roles VARCHAR[] DEFAULT '{ATTENDEE}', -- ATTENDEE, VOLUNTEER, TEACHER, etc.
    status VARCHAR(50) DEFAULT 'REGISTERED',
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(event_id, user_id)
);

-- Attendance tracking (Presence records)
CREATE TABLE IF NOT EXISTS event_attendance (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    session_id UUID REFERENCES event_sessions(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verified_by UUID REFERENCES dharma_users(id),
    UNIQUE(event_id, session_id, user_id)
);

-- Capacity constraints
CREATE TABLE IF NOT EXISTS event_capacity (
    event_id UUID PRIMARY KEY REFERENCES events(id) ON DELETE CASCADE,
    total_limit INTEGER,
    registration_limit INTEGER,
    waitlist_enabled BOOLEAN DEFAULT FALSE,
    waitlist_limit INTEGER
);

-- Certificates issued for events
CREATE TABLE IF NOT EXISTS event_certificates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    certificate_type VARCHAR(50) NOT NULL, -- PARTICIPATION, VOLUNTEER, etc.
    certificate_url TEXT,
    issued_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    issued_by UUID NOT NULL -- Organization ID
);

-- Relationships between events and multiple organizations
CREATE TABLE IF NOT EXISTS event_organization_relationships (
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    organization_id UUID NOT NULL,
    relationship_type VARCHAR(50) DEFAULT 'HOST', -- HOST, SPONSOR, etc.
    PRIMARY KEY(event_id, organization_id)
);

-- Experiences captured during events
CREATE TABLE IF NOT EXISTS event_experiences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    experience_category VARCHAR(100),
    outcomes TEXT[],
    metadata JSONB DEFAULT '{}',
    captured_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
