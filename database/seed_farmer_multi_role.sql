-- Seed multi-role agricultural, tribal, agritech, msme, and skill provider data
BEGIN;

-- 1. Seed crop catalogue
INSERT INTO domains.crop_catalogue (id, code, name, scientific_name, crop_category, season_type, typical_duration_days)
VALUES
  ('01900000-0000-7000-8000-000000001001', 'CROP-WHEAT-01', 'Sharbati Wheat', 'Triticum aestivum', 'cereal', 'rabi', 120),
  ('01900000-0000-7000-8000-000000001002', 'CROP-SOY-01', 'Yellow Soybean', 'Glycine max', 'oilseed', 'kharif', 95),
  ('01900000-0000-7000-8000-000000001003', 'CROP-CHANA-01', 'Desi Chana', 'Cicer arietinum', 'pulse', 'rabi', 110),
  ('01900000-0000-7000-8000-000000001004', 'CROP-GARLIC-01', 'Amleta Garlic', 'Allium sativum', 'spices', 'rabi', 135),
  ('01900000-0000-7000-8000-000000001005', 'CROP-ONION-01', 'Nashik Red Onion', 'Allium cepa', 'vegetable', 'rabi', 120)
ON CONFLICT (code) DO UPDATE SET
  name = EXCLUDED.name,
  scientific_name = EXCLUDED.scientific_name,
  crop_category = EXCLUDED.crop_category;

-- 2. Seed forest produce (NTFP / Tribal)
INSERT INTO domains.forest_produce (id, code, name, botanical_name, ntfp_category, harvest_season, sustainable_guidelines)
VALUES
  ('01900000-0000-7000-8000-000000002001', 'NTFP-MAHUA-01', 'Mahua Flowers', 'Madhuca longifolia', 'flowers', 'March-May', 'Collect naturally fallen corollas on clean nets; dry in shade to maintain golden grade'),
  ('01900000-0000-7000-8000-000000002002', 'NTFP-HONEY-01', 'Wild Forest Honey', 'Apis dorsata', 'honey', 'Oct-Nov and April-May', 'Harvest only lower two-thirds of honeycomb without harming brood combs'),
  ('01900000-0000-7000-8000-000000002003', 'NTFP-AMLA-01', 'Wild Amla', 'Phyllanthus emblica', 'fruit', 'Nov-Jan', 'Manual tree picking; avoid cutting tree branches'),
  ('01900000-0000-7000-8000-000000002004', 'NTFP-HARRA-01', 'Harra / Myrobalan', 'Terminalia chebula', 'medicinal', 'Dec-Feb', 'Grade according to size and tannin content')
ON CONFLICT (code) DO UPDATE SET
  name = EXCLUDED.name,
  botanical_name = EXCLUDED.botanical_name;

-- 3. Seed Organizations (FPO, VDVK, CHC)
INSERT INTO organisations.organisations (id, public_code, name, legal_name, slug, registration_number, description, organisation_status)
VALUES
  ('01900000-0000-7000-8000-000000003001', 'ORG-FPO-MALWA', 'Malwa Kisan FPC', 'Malwa Krishi Producer Company Limited', 'malwa-kisan-fpc', 'U01100MP2022PTC061245', 'Producer company representing 840 farmers across Indore and Dewas.', 'active'),
  ('01900000-0000-7000-8000-000000003002', 'ORG-VDVK-MANDLA', 'Narmada Van Dhan', 'Narmada Van Dhan Vikas Kendra Co-operative', 'narmada-van-dhan', 'COOP-MP-2021-098', 'Tribal forest produce federation with 320 members in Mandla district.', 'active'),
  ('01900000-0000-7000-8000-000000003003', 'ORG-CHC-HATOD', 'Hatod CHC', 'Hatod Krishi Yantra Sewa Kendra', 'hatod-chc', 'MSME-MP-2023-412', 'Custom Hiring Center providing modern mechanized farming assets.', 'active')
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  legal_name = EXCLUDED.legal_name;

-- Seed FPO Details
INSERT INTO domains.fpo_details (organisation_id, fpo_code, board_size, authorised_capital_inr, operational_blocks_count, services_offered)
VALUES
  ('01900000-0000-7000-8000-000000003001', 'FPO-MALWA-01', 5, 2500000.00, 3, ARRAY['collective_input_procurement', 'mandi_aggregation', 'cleaning_grading', 'soil_testing'])
ON CONFLICT (organisation_id) DO UPDATE SET
  services_offered = EXCLUDED.services_offered;

-- 4. Seed Agri Equipment (Agritech / CHC)
INSERT INTO domains.agri_equipment (id, owner_organisation_id, equipment_name, equipment_type, hourly_rate_inr, daily_rate_inr, availability_status, administrative_unit_id)
VALUES
  ('01900000-0000-7000-8000-000000004001', '01900000-0000-7000-8000-000000003003', 'Mahindra 575 DI Tractor with 7ft Rotavator', 'tractor', 650.00, 4800.00, 'available', '01900000-0000-7000-8000-000000000406'),
  ('01900000-0000-7000-8000-000000004002', '01900000-0000-7000-8000-000000003003', 'Agras 16L Precision Agriculture Spray Drone', 'drone', 450.00, 3600.00, 'available', '01900000-0000-7000-8000-000000000406'),
  ('01900000-0000-7000-8000-000000004003', '01900000-0000-7000-8000-000000003003', 'Multi-Crop Auto Thresher (50 HP PTO)', 'thresher', 500.00, 3800.00, 'available', '01900000-0000-7000-8000-000000000406')
ON CONFLICT (id) DO UPDATE SET
  equipment_name = EXCLUDED.equipment_name,
  hourly_rate_inr = EXCLUDED.hourly_rate_inr;

-- 5. Seed Users & Person Profiles
INSERT INTO identity.users (id, public_code, username, email, phone, account_status)
VALUES
  ('01900000-0000-7000-8000-000000005001', 'USR-PATIDAR-01', 'ramesh_patidar', 'ramesh.farmer@samwadtech.in', '+919826012345', 'active'),
  ('01900000-0000-7000-8000-000000005002', 'USR-MARAVI-01', 'mangilal_maravi', 'mangilal.tribal@samwadtech.in', '+919826054321', 'active'),
  ('01900000-0000-7000-8000-000000005003', 'USR-SUNIL-01', 'sunil_technician', 'sunil.skills@samwadtech.in', '+919826098765', 'active')
ON CONFLICT (id) DO UPDATE SET
  username = EXCLUDED.username;

INSERT INTO identity.person_profiles (user_id, first_name, last_name, display_name, participant_classification, bio)
VALUES
  ('01900000-0000-7000-8000-000000005001', 'Ramesh', 'Patidar', 'Ramesh Patidar', 'farmer', 'Farmer in Hatod, Indore cultivating Sharbati Wheat and Yellow Soybean with certified micro-irrigation.'),
  ('01900000-0000-7000-8000-000000005002', 'Mangilal', 'Maravi', 'Mangilal Maravi', 'tribal_collector', 'Lead forest produce harvester at Narmada Van Dhan Kendra, Mandla specializing in wild honey and shade-dried Mahua.'),
  ('01900000-0000-7000-8000-000000005003', 'Sunil', 'Sharma', 'Sunil Sharma', 'skill_technician', 'Certified solar technician and agricultural pump specialist serving 12 villages in Indore district.')
ON CONFLICT (user_id) DO UPDATE SET
  display_name = EXCLUDED.display_name,
  bio = EXCLUDED.bio;

-- 6. Seed Farmer Profile & Plot
INSERT INTO domains.farmer_profiles (user_id, farmer_category, primary_administrative_unit_id, total_land_acres, irrigation_access, kcc_holder, primary_crops_summary)
VALUES
  ('01900000-0000-7000-8000-000000005001', 'small', '01900000-0000-7000-8000-000000000406', 3.80, true, true, 'Sharbati Wheat (Rabi), Yellow Soybean (Kharif), Desi Chana')
ON CONFLICT (user_id) DO UPDATE SET
  total_land_acres = EXCLUDED.total_land_acres,
  irrigation_access = EXCLUDED.irrigation_access;

INSERT INTO domains.farm_plots (id, farmer_user_id, administrative_unit_id, plot_name, survey_number, area_acres, soil_type, irrigation_source, latitude, longitude)
VALUES
  ('01900000-0000-7000-8000-000000006001', '01900000-0000-7000-8000-000000005001', '01900000-0000-7000-8000-000000000406', 'Khasra 142/2 (Nahar Wala Khet)', '142/2', 3.80, 'Deep Black Cotton Soil', 'Borewell + Canal Micro-Drip', 22.8124, 75.7231)
ON CONFLICT (id) DO UPDATE SET
  plot_name = EXCLUDED.plot_name,
  area_acres = EXCLUDED.area_acres;

-- Active Crop on Plot
INSERT INTO domains.farm_crops (id, farm_plot_id, crop_id, season, sowing_year, planted_area_acres, expected_yield_kg, status)
VALUES
  ('01900000-0000-7000-8000-000000007001', '01900000-0000-7000-8000-000000006001', '01900000-0000-7000-8000-000000001001', 'rabi', 2026, 3.80, 4800.00, 'growing')
ON CONFLICT (id) DO UPDATE SET
  planted_area_acres = EXCLUDED.planted_area_acres,
  status = EXCLUDED.status;

-- 7. Seed Produce Listings (Agricultural + Forest)
INSERT INTO domains.agricultural_produce (id, crop_id, forest_produce_id, farmer_user_id, fpo_organisation_id, produce_name, variety, grade, is_organic, unit, available_quantity)
VALUES
  ('01900000-0000-7000-8000-000000008001', '01900000-0000-7000-8000-000000001001', NULL, '01900000-0000-7000-8000-000000005001', '01900000-0000-7000-8000-000000003001', 'Sharbati Wheat (Grade A)', 'C-306 Sharbati', 'Grade A', true, 'quintal', 45.00),
  ('01900000-0000-7000-8000-000000008002', '01900000-0000-7000-8000-000000001002', NULL, '01900000-0000-7000-8000-000000005001', '01900000-0000-7000-8000-000000003001', 'Yellow Soybean', 'JS 20-34', 'Grade A', false, 'quintal', 30.00),
  ('01900000-0000-7000-8000-000000008003', NULL, '01900000-0000-7000-8000-000000002002', '01900000-0000-7000-8000-000000005002', '01900000-0000-7000-8000-000000003002', 'Narmada Wild Forest Honey', 'Raw Rock Bee', 'Organic Wild', true, 'kg', 150.00),
  ('01900000-0000-7000-8000-000000008004', NULL, '01900000-0000-7000-8000-000000002001', '01900000-0000-7000-8000-000000005002', '01900000-0000-7000-8000-000000003002', 'Sun-Dried Mahua Flowers', 'Grade A Golden', 'Grade A', true, 'quintal', 80.00)
ON CONFLICT (id) DO UPDATE SET
  available_quantity = EXCLUDED.available_quantity;

COMMIT;
