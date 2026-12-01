-- Seeding Data for Dharma Kendra

-- 1. Sample Institutions
INSERT INTO institutions (type, name, lat, lon, address, description, phone, website, safety_verified)
VALUES
('temple', 'Kashi Vishwanath Temple', 25.3109, 83.0107, 'Varanasi, Uttar Pradesh', 'One of the most famous Hindu temples dedicated to Lord Shiva.', '0542-2392685', 'https://shrikashivishwanath.org', true),
('temple', 'ISKCON Juhu', 19.1136, 72.8214, 'Juhu, Mumbai, Maharashtra', 'A spiritual oasis in the heart of Mumbai.', '022-26206860', 'https://www.iskconjuhu.com', true),
('ashram', 'Sivananda Ashram', 30.1261, 78.3262, 'Rishikesh, Uttarakhand', 'Focus on Yoga and Vedanta.', '0135-2430035', 'https://www.sivanandaonline.org', true),
('gurukul', 'Sandipani Muni School', 27.5756, 77.6744, 'Vrindavan, Uttar Pradesh', 'Providing traditional and modern education.', '0565-2442487', 'https://fflv.org', true),
('temple', 'Somnath Temple', 20.8880, 70.4012, 'Prabhas Patan, Gujarat', 'The first among the twelve Jyotirlinga shrines of Shiva.', '02876-231200', 'https://www.somnath.org', true),
('temple', 'Kedarnath Temple', 30.7352, 79.0669, 'Kedarnath, Uttarakhand', 'Dedicated to Lord Shiva, located in the Himalayas.', '', 'https://badrinath-kedarnath.gov.in', true),
('temple', 'Jagannath Temple', 19.8049, 85.8179, 'Puri, Odisha', 'Famous for its annual Ratha Yatra.', '', 'https://shreejagannath.otdc.in', true),
('temple', 'Meenakshi Temple', 9.9195, 78.1193, 'Madurai, Tamil Nadu', 'Dedicated to Meenakshi, a form of Parvati.', '', 'https://www.maduraimeenakshi.org', true),
('temple', 'Siddhivinayak Temple', 19.0169, 72.8304, 'Mumbai, Maharashtra', 'Dedicated to Lord Ganesha.', '', 'https://www.siddhivinayak.org', true),
('temple', 'Kamakhya Temple', 26.1662, 91.7056, 'Guwahati, Assam', 'Dedicated to the mother goddess Kamakhya.', '', 'https://www.kamakhyatemple.org', true);

-- 2. Sample Institution Schedules
-- Kashi Vishwanath (ID 1)
INSERT INTO institution_schedules (institution_id, day_of_week, event_name, start_time)
VALUES
(1, 0, 'mangala_arati', '03:00:00'),
(1, 0, 'darshan_open', '04:00:00'),
(1, 0, 'bhoga_offering', '11:30:00'),
(1, 0, 'darshan_close', '12:30:00'),
(1, 0, 'darshan_open', '13:30:00'),
(1, 0, 'sandhya_arati', '19:00:00'),
(1, 0, 'shayana', '22:30:00');

-- Repeat for other days (simplified for seeding)
INSERT INTO institution_schedules (institution_id, day_of_week, event_name, start_time)
SELECT 1, d, event_name, start_time FROM institution_schedules WHERE institution_id = 1 AND day_of_week = 0 AND d BETWEEN 1 AND 6;

-- 3. Sample Events
INSERT INTO events (institution_id, title, description, event_type, lat, lon, start_time, end_time)
VALUES
(1, 'Maha Shivaratri Celebration', 'Grand celebration of Shivaratri with overnight chants.', 'festival', 25.3109, 83.0107, '2025-02-26 18:00:00+05:30', '2025-02-27 06:00:00+05:30'),
(2, 'Janmashtami Festival', 'Appearance day of Lord Krishna.', 'festival', 19.1136, 72.8214, '2025-08-15 04:30:00+05:30', '2025-08-16 01:00:00+05:30'),
(NULL, 'Vrindavan Parikrama Group', 'A guided walking tour around sacred Vrindavan.', 'pilgrimage_group', 27.5756, 77.6744, '2025-03-10 06:00:00+05:30', '2025-03-10 12:00:00+05:30');

-- 4. Sample Safety Points
INSERT INTO safety_points (name, point_type, lat, lon, contact, is_verified)
VALUES
('Varanasi Police Station', 'police', 25.3115, 83.0100, '100', true),
('Mumbai City Hospital', 'hospital', 19.1150, 72.8200, '102', true);
