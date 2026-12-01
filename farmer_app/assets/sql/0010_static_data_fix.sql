-- 0010_static_data_fix.sql
-- Tables for backend-driven data (replacing all hardcoded/static data in controllers)

-- 1. Trusts
CREATE TABLE IF NOT EXISTS trusts (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Trustees
CREATE TABLE IF NOT EXISTS trustees (
    id SERIAL PRIMARY KEY,
    trust_id INTEGER REFERENCES trusts(id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    role VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Transparency Reports
CREATE TABLE IF NOT EXISTS transparency_reports (
    id SERIAL PRIMARY KEY,
    trust_id INTEGER REFERENCES trusts(id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    report_date VARCHAR(100),
    status VARCHAR(50) DEFAULT 'Draft',
    file_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Ashram Rooms
CREATE TABLE IF NOT EXISTS ashram_rooms (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    room_type VARCHAR(255) NOT NULL,
    available INTEGER DEFAULT 0,
    total INTEGER DEFAULT 0,
    status VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. Ashram Retreats
CREATE TABLE IF NOT EXISTS ashram_retreats (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    date_range VARCHAR(100),
    capacity VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. Campaigns
CREATE TABLE IF NOT EXISTS campaigns (
    id VARCHAR(100) PRIMARY KEY,
    organization_id VARCHAR(100) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    target_amount DOUBLE PRECISION DEFAULT 0,
    current_amount DOUBLE PRECISION DEFAULT 0,
    start_date TIMESTAMP,
    end_date TIMESTAMP,
    status VARCHAR(50) DEFAULT 'active',
    image_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 7. Campaign Milestones
CREATE TABLE IF NOT EXISTS campaign_milestones (
    id VARCHAR(100) PRIMARY KEY,
    campaign_id VARCHAR(100) REFERENCES campaigns(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    amount_threshold DOUBLE PRECISION DEFAULT 0,
    is_reached BOOLEAN DEFAULT false,
    reached_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 8. Campaign Progress
CREATE TABLE IF NOT EXISTS campaign_progress (
    id SERIAL PRIMARY KEY,
    campaign_id VARCHAR(100) REFERENCES campaigns(id) ON DELETE CASCADE,
    donor_count INTEGER DEFAULT 0,
    percentage DOUBLE PRECISION DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 9. Followed Causes
CREATE TABLE IF NOT EXISTS followed_causes (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    cause_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 10. User Recognitions
CREATE TABLE IF NOT EXISTS user_recognitions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    category VARCHAR(255) NOT NULL,
    recognition_level VARCHAR(100) NOT NULL,
    awarded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 11. Annadanam Pricing
CREATE TABLE IF NOT EXISTS annadanam_pricing (
    id SERIAL PRIMARY KEY,
    type_key VARCHAR(50) NOT NULL UNIQUE,
    unit_price DOUBLE PRECISION NOT NULL,
    label VARCHAR(100)
);

-- 12. Support Commitments
CREATE TABLE IF NOT EXISTS support_commitments (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    organization_id VARCHAR(100),
    category VARCHAR(255),
    amount DOUBLE PRECISION DEFAULT 0,
    status VARCHAR(50) DEFAULT 'ACTIVE',
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 13. Kundli Records
CREATE TABLE IF NOT EXISTS kundli_records (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    chart_style VARCHAR(20) DEFAULT 'North',
    birth_date TIMESTAMP,
    birth_place VARCHAR(255),
    report_url TEXT,
    generated_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Seed campaigns
INSERT INTO campaigns (id, organization_id, title, description, target_amount, current_amount, start_date, status, image_url)
SELECT 'ganga-ghat-maintenance', 'kashi-vishwanath', 'Ganga Ghat Maintenance',
       'Supporting daily cleaning, lighting, and upkeep around sacred ghats.',
       500000, 325000, CURRENT_TIMESTAMP, 'active',
       NULL
WHERE NOT EXISTS (SELECT 1 FROM campaigns WHERE id = 'ganga-ghat-maintenance');

INSERT INTO campaigns (id, organization_id, title, description, target_amount, current_amount, start_date, status, image_url)
SELECT 'tribal-school-meals', 'iskcon-mumbai', 'Tribal School Mid-day Meals',
       'Providing nutritious sanctified meals to children in Palghar schools.',
       1000000, 750000, CURRENT_TIMESTAMP, 'active',
       NULL
WHERE NOT EXISTS (SELECT 1 FROM campaigns WHERE id = 'tribal-school-meals');

INSERT INTO annadanam_pricing (type_key, unit_price, label)
SELECT 'PERSON', 50.0, 'Person'
WHERE NOT EXISTS (SELECT 1 FROM annadanam_pricing WHERE type_key = 'PERSON');

INSERT INTO annadanam_pricing (type_key, unit_price, label)
SELECT 'FAMILY', 250.0, 'Family'
WHERE NOT EXISTS (SELECT 1 FROM annadanam_pricing WHERE type_key = 'FAMILY');

INSERT INTO annadanam_pricing (type_key, unit_price, label)
SELECT 'EVENT', 5000.0, 'Event'
WHERE NOT EXISTS (SELECT 1 FROM annadanam_pricing WHERE type_key = 'EVENT');

INSERT INTO annadanam_pricing (type_key, unit_price, label)
SELECT 'DAY', 25000.0, 'Day'
WHERE NOT EXISTS (SELECT 1 FROM annadanam_pricing WHERE type_key = 'DAY');
