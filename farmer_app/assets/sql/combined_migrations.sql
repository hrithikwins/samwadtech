-- combined_migrations.sql
-- Unified database migrations for Dharma Kendra

-- 1. Sample Institutions Table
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
    event_name VARCHAR(255) NOT NULL,
    start_time TIME NOT NULL,
    is_special BOOLEAN DEFAULT FALSE,
    special_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 3. Unified Events Table
CREATE TABLE IF NOT EXISTS events (
    event_id VARCHAR(50) PRIMARY KEY, -- String identifier matching temple_core slugs
    id SERIAL UNIQUE,
    institution_id INTEGER REFERENCES institutions(id) ON DELETE SET NULL,
    organization_id VARCHAR(50),
    category_id VARCHAR(50),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    event_type VARCHAR(50), -- festival, kirtan, seva, pilgrimage_group, voice_gathering, retreat
    lat DOUBLE PRECISION,
    lon DOUBLE PRECISION,
    location_name TEXT,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) DEFAULT 'published',
    max_participants INTEGER,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 4. Follows Table (Relationships)
CREATE TABLE IF NOT EXISTS follows (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES dharma_users(id) ON DELETE CASCADE,
    entity_type VARCHAR(50) NOT NULL, -- institution, event, teacher, study_circle
    entity_id VARCHAR(50) NOT NULL, -- String reference to support both temple_uid and serial ids
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, entity_type, entity_id)
);

-- 5. Entity Messages
CREATE TABLE IF NOT EXISTS entity_messages (
    id SERIAL PRIMARY KEY,
    entity_type VARCHAR(50) NOT NULL,
    entity_id VARCHAR(50) NOT NULL,
    sender_id INTEGER REFERENCES dharma_users(id) ON DELETE SET NULL,
    message_type VARCHAR(50) NOT NULL, -- announcement, update, event_reminder, voice_invite
    content JSONB NOT NULL,
    phoenix_message_id VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 6. Dharma Buddy Presence
CREATE TABLE IF NOT EXISTS dharma_buddy_presence (
    user_id INTEGER PRIMARY KEY REFERENCES dharma_users(id) ON DELETE CASCADE,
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
    source VARCHAR(50) DEFAULT 'manual'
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
    user_id INTEGER REFERENCES dharma_users(id) ON DELETE CASCADE,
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
    user_id INTEGER REFERENCES dharma_users(id) ON DELETE CASCADE,
    sankalpa_id INTEGER REFERENCES sankalpas(id) ON DELETE SET NULL,
    log_type VARCHAR(50) NOT NULL, -- japa, reading, visit, journal
    value INTEGER,
    notes TEXT,
    logged_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 11. Sadhana Achievements
CREATE TABLE IF NOT EXISTS sadhana_achievements (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES dharma_users(id) ON DELETE CASCADE,
    achievement_key VARCHAR(255) NOT NULL,
    unlocked_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}'
);

-- 12. Dharma Passport Entries
CREATE TABLE IF NOT EXISTS dharma_passport_entries (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES dharma_users(id) ON DELETE CASCADE,
    entry_type VARCHAR(50) NOT NULL, -- event, yatra, kyc, service
    reference_id VARCHAR(100),
    timestamp TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    metadata JSONB DEFAULT '{}'
);

-- 13. Event Attendance
CREATE TABLE IF NOT EXISTS event_attendance (
    id SERIAL PRIMARY KEY,
    event_id VARCHAR(50) REFERENCES events(event_id) ON DELETE CASCADE,
    session_id VARCHAR(50),
    user_id INTEGER REFERENCES dharma_users(id) ON DELETE CASCADE,
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    verification_method VARCHAR(50) DEFAULT 'manual',
    verified_by INTEGER REFERENCES dharma_users(id)
);

-- 14. User Sadhana Logs (from schema_extensions.sql)
CREATE TABLE IF NOT EXISTS user_sadhana_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES dharma_users(id) ON DELETE CASCADE,
    activity_type VARCHAR(50) NOT NULL, -- JAPA, HABIT, STUDY
    activity_name VARCHAR(255),
    count_value INTEGER DEFAULT 0,
    logged_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 15. Civilizational Leaderboard
CREATE TABLE IF NOT EXISTS civilizational_leaderboard (
    user_id INTEGER PRIMARY KEY REFERENCES dharma_users(id) ON DELETE CASCADE,
    total_xp INTEGER DEFAULT 0,
    rank_tier VARCHAR(50) DEFAULT 'SEEKER',
    last_updated TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 16. Yoga Ayurveda Services
CREATE TABLE IF NOT EXISTS yoga_ayurveda_services (
    id SERIAL PRIMARY KEY,
    provider_name VARCHAR(255) NOT NULL,
    service_type VARCHAR(50) NOT NULL, -- YOGA, AYURVEDA
    expertise TEXT,
    location_slug VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 17. Travel Yatra Packages
CREATE TABLE IF NOT EXISTS travel_yatra_packages (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    duration_days INTEGER,
    price_base DECIMAL(10, 2),
    start_city VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 18. Institutional Broadcaster Feed
CREATE TABLE IF NOT EXISTS institutional_broadcaster_feed (
    id SERIAL PRIMARY KEY,
    org_id VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT,
    media_urls JSONB DEFAULT '[]',
    published_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 19. Shastra Library Metadata
CREATE TABLE IF NOT EXISTS shastra_library_metadata (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    darshana VARCHAR(50) NOT NULL, -- NYAYA, YOGA, etc.
    author VARCHAR(255),
    content_url VARCHAR(512),
    vector_id VARCHAR(50)
);

-- 20. Seed Data
-- Sample Institutions
INSERT INTO institutions (type, name, lat, lon, address, description, phone, website, safety_verified)
VALUES
('temple', 'Kashi Vishwanath Temple', 25.3109, 83.0107, 'Varanasi, Uttar Pradesh', 'One of the most famous Hindu temples dedicated to Lord Shiva.', '0542-2392685', 'https://shrikashivishwanath.org', true),
('temple', 'ISKCON Juhu', 19.1136, 72.8214, 'Juhu, Mumbai, Maharashtra', 'A spiritual oasis in the heart of Mumbai.', '022-26206860', 'https://www.iskconjuhu.com', true),
('ashram', 'Sivananda Ashram', 30.1261, 78.3262, 'Rishikesh, Uttarakhand', 'Focus on Yoga and Vedanta.', '0135-2430035', 'https://www.sivanandaonline.org', true),
('gurukul', 'Sandipani Muni School', 27.5756, 77.6744, 'Vrindavan, Uttar Pradesh', 'Providing traditional and modern education.', '0565-2442487', 'https://fflv.org', true),
('temple', 'Somnath Temple', 20.8880, 70.4012, 'Prabhas Patan, Gujarat', 'The first among the twelve Jyotirlinga shrines of Shiva.', '02876-231200', 'https://www.somnath.org', true)
ON CONFLICT DO NOTHING;

-- Sample Schedules
INSERT INTO institution_schedules (institution_id, day_of_week, event_name, start_time)
VALUES
(1, 0, 'mangala_arati', '03:00:00'),
(1, 0, 'darshan_open', '04:00:00'),
(1, 0, 'bhoga_offering', '11:30:00'),
(1, 0, 'darshan_close', '12:30:00'),
(1, 0, 'darshan_open', '13:30:00'),
(1, 0, 'sandhya_arati', '19:00:00'),
(1, 0, 'shayana', '22:30:00')
ON CONFLICT DO NOTHING;

-- Repeat for other days
INSERT INTO institution_schedules (institution_id, day_of_week, event_name, start_time)
SELECT 1, d, event_name, start_time 
FROM institution_schedules, generate_series(1, 6) AS d 
WHERE institution_id = 1 AND day_of_week = 0
ON CONFLICT DO NOTHING;

-- Sample Events
INSERT INTO events (event_id, title, description, event_type, lat, lon, start_time, end_time, location_name, organization_id)
VALUES
('maha-shivaratri', 'Maha Shivaratri Celebration', 'Grand celebration of Shivaratri with overnight chants.', 'festival', 25.3109, 83.0107, '2026-06-15 18:00:00+05:30', '2026-06-16 06:00:00+05:30', 'Kashi Vishwanath', 'AP_bugga_ramalingeswara_temple'),
('janmashtami', 'Janmashtami Festival', 'Appearance day of Lord Krishna.', 'festival', 19.1136, 72.8214, '2026-08-15 04:30:00+05:30', '2026-08-16 01:00:00+05:30', 'ISKCON Juhu', 'AP_veerabhadra_temple_lepakshi'),
('vrindavan-yatra', 'Vrindavan Parikrama Group', 'A guided walking tour around sacred Vrindavan.', 'pilgrimage_group', 27.5756, 77.6744, '2026-06-20 06:00:00+05:30', '2026-06-20 12:00:00+05:30', 'Vrindavan', 'AP_veerabhadra_temple_lepakshi')
ON CONFLICT DO NOTHING;

-- Sample Safety Points
INSERT INTO safety_points (name, point_type, lat, lon, contact, is_verified)
VALUES
('Varanasi Police Station', 'police', 25.3115, 83.0100, '100', true),
('Mumbai City Hospital', 'hospital', 19.1150, 72.8200, '102', true)
ON CONFLICT DO NOTHING;
