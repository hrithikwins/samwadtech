-- ============================================================================
-- SamwadTech Database - Seed Onboarding Lookup Data
-- Administrative Units, Educational Institutions, Academic Programmes & Scopes
-- ============================================================================

BEGIN;

-- 1. Administrative Units (Madhya Pradesh Districts)
INSERT INTO geography.administrative_units (id, parent_unit_id, unit_type, name, local_name, is_active)
VALUES
  ('01900000-0000-7000-8000-000000000407', '01900000-0000-7000-8000-000000000023', 'district', 'Ujjain', 'उज्जैन', true),
  ('01900000-0000-7000-8000-000000000408', '01900000-0000-7000-8000-000000000023', 'district', 'Dewas', 'देवास', true),
  ('01900000-0000-7000-8000-000000000409', '01900000-0000-7000-8000-000000000023', 'district', 'Dhar', 'धार', true),
  ('01900000-0000-7000-8000-000000000410', '01900000-0000-7000-8000-000000000023', 'district', 'Bhopal', 'भोपाल', true),
  ('01900000-0000-7000-8000-000000000411', '01900000-0000-7000-8000-000000000023', 'district', 'Jabalpur', 'जबलपुर', true),
  ('01900000-0000-7000-8000-000000000412', '01900000-0000-7000-8000-000000000023', 'district', 'Khargone', 'खरगोन', true),
  ('01900000-0000-7000-8000-000000000413', '01900000-0000-7000-8000-000000000023', 'district', 'Dindori', 'डिंडौरी', true)
ON CONFLICT (id) DO NOTHING;

-- 2. Scope Nodes
INSERT INTO access.scope_nodes (id, scope_type, resource_id, parent_scope_id, label, is_active)
VALUES
  ('01900000-0000-7000-8000-100000000407', 'district', '01900000-0000-7000-8000-000000000407', '01900000-0000-7000-8000-100000000023', 'Ujjain District', true),
  ('01900000-0000-7000-8000-100000000408', 'district', '01900000-0000-7000-8000-000000000408', '01900000-0000-7000-8000-100000000023', 'Dewas District', true),
  ('01900000-0000-7000-8000-100000000409', 'district', '01900000-0000-7000-8000-000000000409', '01900000-0000-7000-8000-100000000023', 'Dhar District', true),
  ('01900000-0000-7000-8000-100000000410', 'district', '01900000-0000-7000-8000-000000000410', '01900000-0000-7000-8000-100000000023', 'Bhopal District', true),
  ('01900000-0000-7000-8000-100000000411', 'district', '01900000-0000-7000-8000-000000000411', '01900000-0000-7000-8000-100000000023', 'Jabalpur District', true)
ON CONFLICT (id) DO NOTHING;

-- 3. Educational Institutions
INSERT INTO organisations.organisations (id, public_code, name, legal_name, slug, registration_number, description, organisation_status)
VALUES
  ('01900000-0000-7000-8000-000000009001', 'ORG-EDU-DAVV', 'Devi Ahilya Vishwavidyalaya (DAVV)', 'Devi Ahilya Vishwavidyalaya', 'davv-indore', 'U-0312', 'State university in Indore offering agricultural, engineering, and rural social science faculties.', 'active'),
  ('01900000-0000-7000-8000-000000009002', 'ORG-EDU-IITI', 'IIT Indore', 'Indian Institute of Technology Indore', 'iit-indore', 'CFTI-MP-001', 'Premier institute of national importance advancing agri-tech, robotics, and water sensor technologies.', 'active'),
  ('01900000-0000-7000-8000-000000009003', 'ORG-EDU-JNKVV', 'JNKVV Jabalpur', 'Jawaharlal Nehru Krishi Vishwa Vidyalaya', 'jnkvv-jabalpur', 'AGRI-MP-001', 'Leading state agricultural university driving crop genomics, agronomy and extension across MP.', 'active'),
  ('01900000-0000-7000-8000-000000009004', 'ORG-EDU-ITI-IND', 'Government ITI Indore', 'Industrial Training Institute Indore', 'iti-indore', 'ITI-MP-042', 'State polytechnic and vocational training institute providing solar, drone, and electrical mechanics.', 'active')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name;

-- 4. Institution Details
INSERT INTO education.institution_details (organisation_id, institution_type, aishe_or_udise_code, campus_unit_id, accreditation_summary, has_rural_credit_cell)
VALUES
  ('01900000-0000-7000-8000-000000009001', 'university', 'U-0312', '01900000-0000-7000-8000-000000000406', 'NAAC A+ Accredited State University', true),
  ('01900000-0000-7000-8000-000000009002', 'university', 'U-0624', '01900000-0000-7000-8000-000000000406', 'Institute of National Importance NIRF Top 20', true),
  ('01900000-0000-7000-8000-000000009003', 'university', 'U-0318', '01900000-0000-7000-8000-000000000411', 'ICAR Accredited State Agricultural University', true),
  ('01900000-0000-7000-8000-000000009004', 'iti', 'ITI-IND-01', '01900000-0000-7000-8000-000000000406', 'NCVT Certified Skill Excellence Centre', true)
ON CONFLICT (organisation_id) DO UPDATE SET has_rural_credit_cell = EXCLUDED.has_rural_credit_cell;

-- 5. Academic Programmes
INSERT INTO education.academic_programmes (id, institution_organisation_id, programme_name, code, degree_level, duration_years, total_credits, is_active)
VALUES
  ('01900000-0000-7000-8000-000000009101', '01900000-0000-7000-8000-000000009003', 'B.Sc. (Hons) Agriculture & Agronomy', 'BSC-AGRI', 'undergraduate', 4.0, 160.00, true),
  ('01900000-0000-7000-8000-000000009102', '01900000-0000-7000-8000-000000009002', 'B.Tech Computer Science & AI Systems', 'BTECH-CS', 'undergraduate', 4.0, 160.00, true),
  ('01900000-0000-7000-8000-000000009103', '01900000-0000-7000-8000-000000009001', 'Master of Social Work (Rural Development)', 'MSW-RD', 'postgraduate', 2.0, 80.00, true),
  ('01900000-0000-7000-8000-000000009104', '01900000-0000-7000-8000-000000009004', 'Solar Technician & Smart Irrigation Certificate', 'CERT-SOLAR', 'iti', 1.0, 40.00, true),
  ('01900000-0000-7000-8000-000000009105', '01900000-0000-7000-8000-000000009001', 'B.A. Journalism & Media Production', 'BA-MEDIA', 'undergraduate', 3.0, 120.00, true)
ON CONFLICT (id) DO UPDATE SET programme_name = EXCLUDED.programme_name;

COMMIT;
