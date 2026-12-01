-- 0008_event_screen_tab.sql
-- Events screen schema for Dharma Kendra
-- Creates the complete events ecosystem from scratch

-- 1. Event Categories
CREATE TABLE IF NOT EXISTS event_categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    icon_name VARCHAR(50),
    color_hex VARCHAR(7),
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Events
CREATE TABLE IF NOT EXISTS events (
    id SERIAL PRIMARY KEY,
    category_id INTEGER REFERENCES event_categories(id),
    organization_id TEXT,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    banner_url TEXT,
    event_type VARCHAR(20) DEFAULT 'physical',
    status VARCHAR(50) DEFAULT 'DRAFT',
    location_name TEXT,
    meeting_url TEXT,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE,
    timezone VARCHAR(50) DEFAULT 'Asia/Kolkata',
    max_participants INTEGER,
    registration_deadline TIMESTAMP WITH TIME ZONE,
    is_free BOOLEAN DEFAULT TRUE,
    price_amount NUMERIC(10, 2),
    currency VARCHAR(3) DEFAULT 'INR',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Event Participation (tracks user registration/interest)
CREATE TABLE IF NOT EXISTS event_participation (
    id SERIAL PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    status VARCHAR(50) DEFAULT 'interested',
    roles TEXT[] DEFAULT '{ATTENDEE}',
    ticket_count INTEGER DEFAULT 1,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    metadata JSONB DEFAULT '{}',
    UNIQUE(event_id, user_id)
);

-- 4. Event Attendance (proof of presence)
CREATE TABLE IF NOT EXISTS event_attendance (
    id SERIAL PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES events(id) ON DELETE CASCADE,
    session_id INTEGER,
    user_id INTEGER NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verification_method VARCHAR(50) DEFAULT 'manual',
    verified_by INTEGER REFERENCES dharma_users(id)
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_events_category ON events(category_id);
CREATE INDEX IF NOT EXISTS idx_events_start ON events(start_time);
CREATE INDEX IF NOT EXISTS idx_events_status ON events(status);
CREATE INDEX IF NOT EXISTS idx_events_org ON events(organization_id);
CREATE INDEX IF NOT EXISTS idx_event_participation_user ON event_participation(user_id);
CREATE INDEX IF NOT EXISTS idx_event_participation_event ON event_participation(event_id);
CREATE INDEX IF NOT EXISTS idx_event_attendance_user ON event_attendance(user_id);

-- 5. Seed Categories
INSERT INTO event_categories (name, description, icon_name, color_hex, sort_order) VALUES
('Festival', 'Large-scale sacred celebrations and observances', 'celebration', '#D4AF37', 1),
('Yatra', 'Sacred pilgrimages and spiritual journeys', 'directions_walk', '#FF6B35', 2),
('Satsang', 'Community gatherings for truth and wisdom', 'group', '#4ECDC4', 3),
('Retreat', 'Immersive spiritual experiences', 'nature', '#45B7D1', 4),
('Katha', 'Narrative spiritual discourses', 'book', '#96CEB4', 5),
('Seva', 'Service-oriented programs', 'handshake', '#FFEAA7', 6)
ON CONFLICT (name) DO NOTHING;

-- 6. Seed Events

-- Festivals
INSERT INTO events (category_id, organization_id, title, description, event_type, location_name, start_time, end_time, status, is_free, banner_url, max_participants)
SELECT c.id, 'Kashi_Vishwanath', 'Maha Shivaratri at Kashi Vishwanath', 'Grand overnight celebration with abhishekam, mantras, and jagran at the sacred Jyotirlinga.', 'physical', 'Kashi Vishwanath Temple, Varanasi', '2026-02-26 18:00:00+05:30', '2026-02-27 06:00:00+05:30', 'published', true, NULL, 5000
FROM event_categories c WHERE c.name = 'Festival'
UNION ALL
SELECT c.id, 'ISKCON_Juhu', 'Janmashtami Celebration', 'The appearance day of Lord Krishna with midnight abhishekam, bhajans, and feast.', 'physical', 'ISKCON Juhu, Mumbai', '2026-08-15 04:30:00+05:30', '2026-08-16 01:00:00+05:30', 'published', true, NULL, 3000
FROM event_categories c WHERE c.name = 'Festival'
UNION ALL
SELECT c.id, 'Somnath_Temple', 'Diwali Mahotsav at Somnath', 'Five-day festival of lights with special aartis, firework display, and community feast.', 'physical', 'Somnath Temple, Gujarat', '2026-10-31 10:00:00+05:30', '2026-11-04 22:00:00+05:30', 'published', true, NULL, 10000
FROM event_categories c WHERE c.name = 'Festival';

-- Yatras
INSERT INTO events (category_id, organization_id, title, description, event_type, location_name, start_time, end_time, status, is_free, price_amount, max_participants)
SELECT c.id, 'Vrindavan_Trust', 'Vrindavan Parikrama Yatra', 'Guided 7-day walking pilgrimage covering 12 forests and 108 sacred sites of Vrindavan.', 'physical', 'Vrindavan, Uttar Pradesh', '2026-06-20 06:00:00+05:30', '2026-06-26 18:00:00+05:30', 'published', false, 15000, 50
FROM event_categories c WHERE c.name = 'Yatra'
UNION ALL
SELECT c.id, 'Kashi_Trust', 'Kashi Yatra: Journey to the City of Light', 'A spiritual journey through the ghats, temples, and ashrams of Varanasi with Ganga aarti experience.', 'physical', 'Varanasi, Uttar Pradesh', '2026-07-10 06:00:00+05:30', '2026-07-20 18:00:00+05:30', 'published', false, 25000, 30
FROM event_categories c WHERE c.name = 'Yatra'
UNION ALL
SELECT c.id, 'Jyotirlinga_Circuit', 'Pancha Jyotirlinga Yatra', 'A 10-day pilgrimage covering five sacred Jyotirlinga temples across India.', 'physical', 'Multiple locations, India', '2026-09-05 06:00:00+05:30', '2026-09-14 20:00:00+05:30', 'published', false, 45000, 25
FROM event_categories c WHERE c.name = 'Yatra';

-- Satsangs
INSERT INTO events (category_id, organization_id, title, description, event_type, location_name, meeting_url, start_time, end_time, status, is_free, max_participants)
SELECT c.id, 'Gita_Sangh', 'Bhagavad Gita Study Circle', 'Weekly online study of Gita verses with commentary and group discussion.', 'virtual', NULL, 'https://meet.dharmakendra.com/gita-circle', '2026-06-12 18:00:00+05:30', '2026-06-12 19:30:00+05:30', 'published', true, 500
FROM event_categories c WHERE c.name = 'Satsang'
UNION ALL
SELECT c.id, 'ISKCON_Juhu', 'Weekend Bhajan Sandhya', 'Evening of devotional bhajans, kirtan, and spiritual discourse at the temple.', 'physical', 'ISKCON Juhu, Mumbai', NULL, '2026-06-14 17:00:00+05:30', '2026-06-14 20:00:00+05:30', 'published', true, 200
FROM event_categories c WHERE c.name = 'Satsang'
UNION ALL
SELECT c.id, 'Vedanta_Society', 'Vedanta Webinar: Self and Self-Knowledge', 'An online lecture series exploring Advaita Vedanta philosophy.', 'virtual', NULL, 'https://meet.dharmakendra.com/vedanta', '2026-06-16 19:00:00+05:30', '2026-06-16 20:30:00+05:30', 'published', true, 300
FROM event_categories c WHERE c.name = 'Satsang'
UNION ALL
SELECT c.id, 'Chinmaya_Mission', 'Sanskrit Chanting Group', 'Learn and practice Vedic chanting in a group setting.', 'hybrid', 'Chinmaya Mission, Bangalore', 'https://meet.dharmakendra.com/sanskrit', '2026-06-18 07:00:00+05:30', '2026-06-18 08:00:00+05:30', 'published', true, 100
FROM event_categories c WHERE c.name = 'Satsang';

-- Retreats
INSERT INTO events (category_id, organization_id, title, description, event_type, location_name, start_time, end_time, status, is_free, price_amount, max_participants)
SELECT c.id, 'Himalayan_Ashram', '7-Day Silent Meditation Retreat', 'Complete silence, mindful walking, and inner exploration in the Himalayan foothills.', 'physical', 'Rishikesh, Uttarakhand', '2026-07-10 06:00:00+05:30', '2026-07-17 12:00:00+05:30', 'published', false, 35000, 30
FROM event_categories c WHERE c.name = 'Retreat'
UNION ALL
SELECT c.id, 'Yoga_Ashram', 'Yoga and Pranayama Intensive', 'A 5-day deep dive into asanas, pranayama, and meditation techniques.', 'physical', 'Mysore, Karnataka', '2026-07-05 06:00:00+05:30', '2026-07-09 18:00:00+05:30', 'published', false, 22000, 20
FROM event_categories c WHERE c.name = 'Retreat'
UNION ALL
SELECT c.id, 'Vedanta_Academy', 'Vedanta Sadhana Camp', 'Immersive retreat on Vedantic texts with guided meditation and discussions.', 'physical', 'Coimbatore, Tamil Nadu', '2026-08-01 06:00:00+05:30', '2026-08-10 12:00:00+05:30', 'published', false, 28000, 40
FROM event_categories c WHERE c.name = 'Retreat';
