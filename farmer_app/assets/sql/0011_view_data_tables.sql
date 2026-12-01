-- 0011_view_data_tables.sql
-- Tables for view/widget data (replacing hardcoded/placeholder content in views)

-- 1. Home Feed Items
CREATE TABLE IF NOT EXISTS home_feed_items (
    id SERIAL PRIMARY KEY,
    user_id INTEGER,
    organization_id VARCHAR(100),
    title VARCHAR(255) NOT NULL,
    subtitle VARCHAR(255),
    content TEXT,
    icon_name VARCHAR(50) DEFAULT 'notifications',
    feed_type VARCHAR(50) DEFAULT 'update',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. AR Model Configs
CREATE TABLE IF NOT EXISTS ar_model_configs (
    id SERIAL PRIMARY KEY,
    entity_type VARCHAR(100) NOT NULL,
    model_url TEXT NOT NULL,
    scale_x DOUBLE PRECISION DEFAULT 0.2,
    scale_y DOUBLE PRECISION DEFAULT 0.2,
    scale_z DOUBLE PRECISION DEFAULT 0.2,
    position_x DOUBLE PRECISION DEFAULT 0.0,
    position_y DOUBLE PRECISION DEFAULT -0.3,
    position_z DOUBLE PRECISION DEFAULT -1.0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Home Recommendations
CREATE TABLE IF NOT EXISTS home_recommendations (
    id SERIAL PRIMARY KEY,
    user_id INTEGER,
    entity_type VARCHAR(100) NOT NULL,
    entity_id VARCHAR(100),
    title VARCHAR(255),
    description TEXT,
    priority VARCHAR(20) DEFAULT 'medium',
    source VARCHAR(50) DEFAULT 'algorithmic',
    confidence_score DOUBLE PRECISION DEFAULT 0.5,
    is_active BOOLEAN DEFAULT true,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Seasonal Dharma Info
CREATE TABLE IF NOT EXISTS seasonal_dharma (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    festival_name VARCHAR(255),
    event_date TIMESTAMP,
    suggestions TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Seed AR model configs
INSERT INTO ar_model_configs (entity_type, model_url, is_active)
SELECT 'default', 'https://github.com/KhronosGroup/glTF-Sample-Models/raw/master/2.0/Duck/glTF-Binary/Duck.glb', true
WHERE NOT EXISTS (SELECT 1 FROM ar_model_configs WHERE entity_type = 'default');

-- Seed home feed items
INSERT INTO home_feed_items (organization_id, title, subtitle, feed_type)
SELECT 'kashi-vishwanath', 'Ganga Aarti Timings Updated', 'Daily schedule for evening aarti has been updated.', 'update'
WHERE NOT EXISTS (SELECT 1 FROM home_feed_items WHERE title = 'Ganga Aarti Timings Updated');

INSERT INTO home_feed_items (organization_id, title, subtitle, feed_type)
SELECT 'iskcon-mumbai', 'New Bhagavad Gita Study Group', 'Join the new online study group starting this week.', 'event'
WHERE NOT EXISTS (SELECT 1 FROM home_feed_items WHERE title = 'New Bhagavad Gita Study Group');

-- Seed seasonal dharma info
INSERT INTO seasonal_dharma (title, description, festival_name, suggestions)
SELECT 'Upcoming Festival', 'Prepare for the upcoming celebrations.', 'Mahashivratri', 'Fast,Meditation,Visit Shiva Temple'
WHERE NOT EXISTS (SELECT 1 FROM seasonal_dharma WHERE festival_name = 'Mahashivratri');

-- Seed home recommendations
INSERT INTO home_recommendations (entity_type, title, description, priority, source, confidence_score)
SELECT 'volunteer_opportunity', 'Join Temple Seva', 'Matches your interest in Seva', 'high', 'nearby', 0.9
WHERE NOT EXISTS (SELECT 1 FROM home_recommendations WHERE title = 'Join Temple Seva');

INSERT INTO home_recommendations (entity_type, title, description, priority, source, confidence_score)
SELECT 'course', 'Continue Vedic Studies', 'Pick up where you left off', 'medium', 'algorithmic', 0.85
WHERE NOT EXISTS (SELECT 1 FROM home_recommendations WHERE title = 'Continue Vedic Studies');
