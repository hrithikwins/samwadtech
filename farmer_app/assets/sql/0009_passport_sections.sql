-- 0009_passport_sections.sql
-- Passport sections and entries for Dharma Kendra
-- Creates tables for passport achievements (volunteering, yatra, events, support, courses)

-- 1. Passport Sections
CREATE TABLE IF NOT EXISTS passport_sections (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    title VARCHAR(100) NOT NULL,
    icon_name VARCHAR(50) NOT NULL,
    accent_color VARCHAR(7) NOT NULL DEFAULT '#1D0A69',
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Passport Entries
CREATE TABLE IF NOT EXISTS passport_entries (
    id SERIAL PRIMARY KEY,
    section_id INTEGER REFERENCES passport_sections(id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL,
    label VARCHAR(255) NOT NULL,
    subtitle VARCHAR(255),
    status_icon VARCHAR(50) DEFAULT 'check_circle',
    status_color VARCHAR(7) DEFAULT '#198754',
    completed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Seed default passport entries for user 1 (Hrithik)
INSERT INTO passport_sections (user_id, title, icon_name, accent_color, sort_order)
VALUES
    (1, 'Volunteering', 'volunteer_activism_outlined', '#7B1FA2', 1),
    (1, 'Yatra Completed', 'flight_takeoff', '#1D0A69', 2),
    (1, 'Participated', 'event', '#0D47A1', 3),
    (1, 'Supported', 'favorite_outline', '#C62828', 4),
    (1, 'Courses', 'menu_book', '#1565C0', 5)
ON CONFLICT DO NOTHING;

INSERT INTO passport_entries (section_id, user_id, label, subtitle, status_icon, status_color)
VALUES
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Volunteering' LIMIT 1), 1, 'ISKCON', NULL, 'check_circle', '#198754'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Volunteering' LIMIT 1), 1, 'Chinmaya Mission', NULL, 'check_circle', '#198754'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Volunteering' LIMIT 1), 1, 'Ramakrishna Mission', NULL, 'check_circle', '#198754'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Yatra Completed' LIMIT 1), 1, 'Kedarnath', 'Uttarakhand', 'star', '#D4AF37'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Yatra Completed' LIMIT 1), 1, 'Somnath', 'Gujarat', 'star', '#D4AF37'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Yatra Completed' LIMIT 1), 1, 'Mahakaleshwar', 'Ujjain', 'star', '#D4AF37'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Participated' LIMIT 1), 1, 'Gita Jayanti 2026', 'International', 'emoji_events', '#D4AF37'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Participated' LIMIT 1), 1, 'Kumbh Seva Camp', 'Volunteer', 'emoji_events', '#D4AF37'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Supported' LIMIT 1), 1, 'Annadanam', 'Food donation drive', 'favorite', '#C62828'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Supported' LIMIT 1), 1, 'Gau Seva', 'Cow protection', 'favorite', '#C62828'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Courses' LIMIT 1), 1, 'Bhagavad Gita', '18 chapters', 'play_circle_outline', '#1D0A69'),
    ((SELECT id FROM passport_sections WHERE user_id = 1 AND title = 'Courses' LIMIT 1), 1, 'Sanskrit Level 1', 'Basics completed', 'play_circle_outline', '#1D0A69')
ON CONFLICT DO NOTHING;
