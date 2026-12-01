-- ============================================================================
-- LokSangam OS - 08: Domains Schema (Agriculture, Civic, Environment, Health)
-- Section 9: Sector-specific tables linked to the shared missions & identity core.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 9.1 AGRICULTURE (Krishi)
-- ----------------------------------------------------------------------------

CREATE TABLE domains.crop_catalogue (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    scientific_name VARCHAR(180),
    crop_category VARCHAR(60) NOT NULL,
    season_type VARCHAR(40),
    typical_duration_days INTEGER,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.farming_practices (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    practice_type VARCHAR(50) NOT NULL
        CHECK (practice_type IN ('organic', 'natural', 'agroforestry', 'regenerative', 'zbnf', 'precision', 'traditional')),
    description TEXT
);

CREATE TABLE domains.forest_produce (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    botanical_name VARCHAR(180),
    ntfp_category VARCHAR(80) NOT NULL,
    harvest_season VARCHAR(80),
    sustainable_guidelines TEXT
);

CREATE TABLE domains.farmer_profiles (
    user_id UUID PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
    farmer_category VARCHAR(40)
        CHECK (farmer_category IN ('marginal', 'small', 'semi_medium', 'medium', 'large', 'landless_tenant', 'sharecropper')),
    primary_administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    total_land_acres NUMERIC(10,2) CHECK (total_land_acres >= 0),
    irrigation_access BOOLEAN NOT NULL DEFAULT FALSE,
    kcc_holder BOOLEAN NOT NULL DEFAULT FALSE,
    primary_crops_summary TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.farm_plots (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    farmer_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    plot_name VARCHAR(150) NOT NULL,
    survey_number VARCHAR(80),
    area_acres NUMERIC(10,2) CHECK (area_acres > 0),
    soil_type VARCHAR(60),
    irrigation_source VARCHAR(80),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    boundary_geojson JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_domains_farm_plots_farmer ON domains.farm_plots (farmer_user_id);
CREATE INDEX idx_domains_farm_plots_earth
    ON domains.farm_plots USING GIST (ll_to_earth(latitude, longitude))
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

CREATE TABLE domains.farm_crops (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    farm_plot_id UUID NOT NULL REFERENCES domains.farm_plots(id) ON DELETE CASCADE,
    crop_id UUID NOT NULL REFERENCES domains.crop_catalogue(id),
    season VARCHAR(40) NOT NULL CHECK (season IN ('kharif', 'rabi', 'zaid', 'perennial', 'annual')),
    sowing_year SMALLINT NOT NULL,
    planted_area_acres NUMERIC(10,2),
    expected_yield_kg NUMERIC(14,2),
    actual_yield_kg NUMERIC(14,2),
    status VARCHAR(30) NOT NULL DEFAULT 'planned'
        CHECK (status IN ('planned', 'sown', 'growing', 'harvested', 'failed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.farm_plot_practices (
    farm_plot_id UUID NOT NULL REFERENCES domains.farm_plots(id) ON DELETE CASCADE,
    practice_id UUID NOT NULL REFERENCES domains.farming_practices(id),
    adopted_since DATE,
    certification_notes TEXT,

    PRIMARY KEY (farm_plot_id, practice_id)
);

CREATE TABLE domains.farmer_groups (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID REFERENCES communities.communities(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    name VARCHAR(200) NOT NULL,
    group_type VARCHAR(50) NOT NULL DEFAULT 'collective',
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    member_count INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (community_id IS NOT NULL OR organisation_id IS NOT NULL)
);

CREATE TABLE domains.fpo_details (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    fpo_code VARCHAR(60) UNIQUE,
    ceo_user_id UUID REFERENCES identity.users(id),
    board_size SMALLINT,
    authorised_capital_inr NUMERIC(16,2),
    operational_blocks_count INTEGER,
    services_offered TEXT[],
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.fpo_members (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    fpo_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    farmer_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    folio_number VARCHAR(60),
    shares_held INTEGER DEFAULT 0,
    joined_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'inactive', 'exited')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (fpo_organisation_id, farmer_user_id)
);

CREATE TABLE domains.agri_storage_facilities (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID REFERENCES organisations.organisations(id),
    community_id UUID REFERENCES communities.communities(id),
    name VARCHAR(200) NOT NULL,
    facility_type VARCHAR(50) NOT NULL
        CHECK (facility_type IN ('warehouse', 'cold_storage', 'godown', 'packhouse', 'silo', 'drying_yard')),
    capacity_mt NUMERIC(12,2),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    status VARCHAR(30) NOT NULL DEFAULT 'operational',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.agricultural_produce (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    crop_id UUID REFERENCES domains.crop_catalogue(id),
    forest_produce_id UUID REFERENCES domains.forest_produce(id),
    farmer_user_id UUID REFERENCES identity.users(id),
    fpo_organisation_id UUID REFERENCES organisations.organisations(id),
    produce_name VARCHAR(180) NOT NULL,
    variety VARCHAR(120),
    grade VARCHAR(50),
    is_organic BOOLEAN NOT NULL DEFAULT FALSE,
    unit VARCHAR(30) NOT NULL DEFAULT 'kg',
    available_quantity NUMERIC(14,2) NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.produce_batches (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    produce_id UUID NOT NULL REFERENCES domains.agricultural_produce(id) ON DELETE CASCADE,
    batch_code VARCHAR(80) UNIQUE NOT NULL,
    harvest_date DATE,
    quantity NUMERIC(14,2) NOT NULL CHECK (quantity >= 0),
    unit VARCHAR(30) NOT NULL DEFAULT 'kg',
    quality_grade VARCHAR(40),
    moisture_percent NUMERIC(5,2),
    storage_facility_id UUID REFERENCES domains.agri_storage_facilities(id),
    status VARCHAR(30) NOT NULL DEFAULT 'available'
        CHECK (status IN ('available', 'reserved', 'sold', 'spoiled', 'withdrawn')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.agri_buyers (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID REFERENCES organisations.organisations(id),
    user_id UUID REFERENCES identity.users(id),
    buyer_name VARCHAR(200) NOT NULL,
    buyer_type VARCHAR(50) NOT NULL
        CHECK (buyer_type IN ('processor', 'wholesaler', 'retailer', 'exporter', 'institution', 'aggregator')),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (organisation_id IS NOT NULL OR user_id IS NOT NULL)
);

CREATE TABLE domains.agri_orders (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    order_code VARCHAR(60) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-AGO'),
    buyer_id UUID NOT NULL REFERENCES domains.agri_buyers(id),
    fpo_organisation_id UUID REFERENCES organisations.organisations(id),
    produce_batch_id UUID REFERENCES domains.produce_batches(id),
    quantity NUMERIC(14,2) NOT NULL CHECK (quantity > 0),
    unit VARCHAR(30) NOT NULL DEFAULT 'kg',
    unit_price_inr NUMERIC(12,2) NOT NULL CHECK (unit_price_inr >= 0),
    total_amount_inr NUMERIC(16,2) NOT NULL CHECK (total_amount_inr >= 0),
    order_status VARCHAR(30) NOT NULL DEFAULT 'placed'
        CHECK (order_status IN ('draft', 'placed', 'confirmed', 'dispatched', 'delivered', 'settled', 'cancelled')),
    ordered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    delivered_at TIMESTAMPTZ
);

CREATE TABLE domains.agri_equipment (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    owner_organisation_id UUID REFERENCES organisations.organisations(id),
    owner_community_id UUID REFERENCES communities.communities(id),
    equipment_name VARCHAR(180) NOT NULL,
    equipment_type VARCHAR(80) NOT NULL,
    hourly_rate_inr NUMERIC(10,2),
    daily_rate_inr NUMERIC(10,2),
    availability_status VARCHAR(30) NOT NULL DEFAULT 'available'
        CHECK (availability_status IN ('available', 'in_use', 'maintenance', 'retired')),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.agri_experts (
    user_id UUID PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
    specialisation VARCHAR(150) NOT NULL,
    institution_organisation_id UUID REFERENCES organisations.organisations(id),
    credentials TEXT,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.agri_advisory_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    expert_user_id UUID NOT NULL REFERENCES identity.users(id),
    farmer_user_id UUID REFERENCES identity.users(id),
    farm_plot_id UUID REFERENCES domains.farm_plots(id),
    mission_id UUID REFERENCES missions.missions(id),
    topic VARCHAR(180) NOT NULL,
    advisory_text TEXT NOT NULL,
    season VARCHAR(40),
    issued_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.agroforestry_projects (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID REFERENCES missions.missions(id),
    community_id UUID REFERENCES communities.communities(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    project_name VARCHAR(200) NOT NULL,
    area_hectares NUMERIC(10,2),
    species_planted TEXT[],
    trees_count INTEGER DEFAULT 0,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 9.2 CIVIC GOVERNANCE
-- Note: Preserves source_authority & legal_status on every governance record.
-- ----------------------------------------------------------------------------

CREATE TABLE domains.public_assets (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-AST'),
    geo_asset_id UUID REFERENCES geography.geo_assets(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    asset_type VARCHAR(60) NOT NULL
        CHECK (asset_type IN ('road', 'pond', 'stepwell', 'school', 'anganwadi', 'health_centre', 'community_hall', 'handpump', 'drainage', 'streetlight', 'market', 'other')),
    name VARCHAR(200) NOT NULL,
    custodian_organisation_id UUID REFERENCES organisations.organisations(id),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'needs_repair', 'under_restoration', 'decommissioned')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_domains_public_assets_earth
    ON domains.public_assets USING GIST (ll_to_earth(latitude, longitude))
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

CREATE TABLE domains.asset_conditions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_asset_id UUID NOT NULL REFERENCES domains.public_assets(id) ON DELETE CASCADE,
    inspected_by UUID NOT NULL REFERENCES identity.users(id),
    inspection_date DATE NOT NULL DEFAULT CURRENT_DATE,
    condition_rating VARCHAR(30) NOT NULL
        CHECK (condition_rating IN ('excellent', 'good', 'fair', 'poor', 'critical')),
    findings TEXT,
    recommended_action TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.civic_issues (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-CIV'),
    mission_id UUID REFERENCES missions.missions(id),
    public_asset_id UUID REFERENCES domains.public_assets(id),
    reported_by UUID NOT NULL REFERENCES identity.users(id),
    community_id UUID REFERENCES communities.communities(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    category VARCHAR(80) NOT NULL,
    title VARCHAR(220) NOT NULL,
    description TEXT NOT NULL,
    severity VARCHAR(20) NOT NULL DEFAULT 'medium'
        CHECK (severity IN ('low', 'medium', 'high', 'critical')),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    status VARCHAR(30) NOT NULL DEFAULT 'reported'
        CHECK (status IN ('reported', 'verified', 'acknowledged', 'in_progress', 'resolved', 'closed', 'rejected')),
    reported_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.civic_proposals (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    issue_id UUID REFERENCES domains.civic_issues(id),
    mission_id UUID REFERENCES missions.missions(id),
    proposed_by UUID NOT NULL REFERENCES identity.users(id),
    community_id UUID REFERENCES communities.communities(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    title VARCHAR(220) NOT NULL,
    proposal_summary TEXT NOT NULL,
    estimated_cost_inr NUMERIC(16,2),
    source_type VARCHAR(50) NOT NULL DEFAULT 'community_submission',
    legal_status VARCHAR(50) NOT NULL DEFAULT 'non_binding_proposal',
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('draft', 'submitted', 'under_review', 'approved', 'deferred', 'rejected')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.civic_consultations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID REFERENCES communities.communities(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    mission_id UUID REFERENCES missions.missions(id),
    title VARCHAR(220) NOT NULL,
    purpose TEXT,
    source_type VARCHAR(60) NOT NULL,
    legal_status VARCHAR(60) NOT NULL DEFAULT 'informational_consultation'
        CHECK (legal_status IN ('informational_consultation', 'community_validated', 'official_public_hearing', 'statutory_record')),
    consultation_date DATE NOT NULL,
    summary TEXT,
    created_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.civic_meetings (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    consultation_id UUID REFERENCES domains.civic_consultations(id),
    community_id UUID REFERENCES communities.communities(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    meeting_type VARCHAR(50) NOT NULL
        CHECK (meeting_type IN ('gram_sabha', 'ward_sabha', 'panchayat_meeting', 'community_meeting', 'public_review')),
    source_authority VARCHAR(180) NOT NULL,
    legal_status VARCHAR(60) NOT NULL DEFAULT 'community_meeting_notes'
        CHECK (legal_status IN ('community_meeting_notes', 'verified_minutes', 'official_statutory_proceedings')),
    held_at TIMESTAMPTZ NOT NULL,
    venue VARCHAR(255),
    quorum_met BOOLEAN,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.civic_meeting_participants (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    meeting_id UUID NOT NULL REFERENCES domains.civic_meetings(id) ON DELETE CASCADE,
    user_id UUID REFERENCES identity.users(id),
    participant_name VARCHAR(160),
    role_in_meeting VARCHAR(80),
    attendance_verified BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE domains.civic_resolutions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    meeting_id UUID NOT NULL REFERENCES domains.civic_meetings(id) ON DELETE CASCADE,
    resolution_number VARCHAR(80),
    title VARCHAR(220) NOT NULL,
    resolution_text TEXT NOT NULL,
    source_authority VARCHAR(180) NOT NULL,
    legal_status VARCHAR(60) NOT NULL DEFAULT 'community_resolution'
        CHECK (legal_status IN ('community_resolution', 'submitted_petition', 'official_gram_sabha_resolution', 'municipal_resolution')),
    is_official_statutory_record BOOLEAN NOT NULL DEFAULT FALSE,
    adopted_at TIMESTAMPTZ,
    document_file_id UUID REFERENCES platform.files(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.civic_project_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID REFERENCES missions.missions(id),
    proposal_id UUID REFERENCES domains.civic_proposals(id),
    public_asset_id UUID REFERENCES domains.public_assets(id),
    scheme_name VARCHAR(180),
    implementing_organisation_id UUID REFERENCES organisations.organisations(id),
    sanction_number VARCHAR(100),
    sanction_date DATE,
    source_reference TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'planned',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.civic_budget_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    civic_project_id UUID NOT NULL REFERENCES domains.civic_project_records(id) ON DELETE CASCADE,
    financial_year VARCHAR(15) NOT NULL,
    funding_scheme VARCHAR(150),
    sanctioned_amount_inr NUMERIC(16,2) NOT NULL DEFAULT 0,
    released_amount_inr NUMERIC(16,2) NOT NULL DEFAULT 0,
    utilised_amount_inr NUMERIC(16,2) NOT NULL DEFAULT 0,
    source_reference TEXT,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.civic_service_requests (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    requested_by UUID NOT NULL REFERENCES identity.users(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    service_category VARCHAR(80) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    priority VARCHAR(20) NOT NULL DEFAULT 'medium',
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'assigned', 'in_progress', 'resolved', 'closed')),
    assigned_organisation_id UUID REFERENCES organisations.organisations(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.civic_evidence (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    issue_id UUID REFERENCES domains.civic_issues(id) ON DELETE CASCADE,
    public_asset_id UUID REFERENCES domains.public_assets(id),
    civic_project_id UUID REFERENCES domains.civic_project_records(id),
    file_id UUID NOT NULL REFERENCES platform.files(id),
    submitted_by UUID NOT NULL REFERENCES identity.users(id),
    caption TEXT,
    source_type VARCHAR(60) NOT NULL DEFAULT 'citizen_photo',
    captured_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 9.3 ENVIRONMENT AND INFRASTRUCTURE (Green)
-- ----------------------------------------------------------------------------

CREATE TABLE domains.environment_projects (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID REFERENCES missions.missions(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    community_id UUID REFERENCES communities.communities(id),
    project_type VARCHAR(60) NOT NULL
        CHECK (project_type IN ('water_conservation', 'afforestation', 'waste_management', 'biodiversity', 'clean_energy', 'soil_restoration', 'other')),
    title VARCHAR(220) NOT NULL,
    area_hectares NUMERIC(12,2),
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.waterbodies (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_asset_id UUID REFERENCES domains.public_assets(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    name VARCHAR(200) NOT NULL,
    waterbody_type VARCHAR(50) NOT NULL
        CHECK (waterbody_type IN ('pond', 'lake', 'stepwell', 'tank', 'reservoir', 'stream', 'well')),
    area_sq_m NUMERIC(14,2),
    storage_capacity_kl NUMERIC(14,2),
    current_condition VARCHAR(40),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.water_structures (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    waterbody_id UUID REFERENCES domains.waterbodies(id),
    environment_project_id UUID REFERENCES domains.environment_projects(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    structure_type VARCHAR(60) NOT NULL
        CHECK (structure_type IN ('check_dam', 'gabion', 'percolation_tank', 'recharge_well', 'contour_trench', 'bund', 'stepwell_channel')),
    name VARCHAR(180) NOT NULL,
    capacity_kl NUMERIC(14,2),
    built_year SMALLINT,
    condition_status VARCHAR(40) DEFAULT 'good',
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.waste_material_types (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    category VARCHAR(50) NOT NULL
        CHECK (category IN ('plastic', 'organic', 'ewaste', 'metal', 'glass', 'paper', 'textile', 'hazardous', 'construction', 'mixed')),
    is_recyclable BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE domains.waste_sites (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    site_name VARCHAR(200) NOT NULL,
    site_type VARCHAR(40) NOT NULL
        CHECK (site_type IN ('hotspot', 'collection_point', 'mrf', 'compost_pit', 'landfill', 'transfer_station')),
    severity VARCHAR(20) DEFAULT 'medium',
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.recycling_partners (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    partner_name VARCHAR(200) NOT NULL,
    authorisation_number VARCHAR(100),
    accepted_materials TEXT[],
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.waste_collection_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    waste_site_id UUID REFERENCES domains.waste_sites(id),
    mission_id UUID REFERENCES missions.missions(id),
    material_type_id UUID NOT NULL REFERENCES domains.waste_material_types(id),
    recycling_partner_id UUID REFERENCES domains.recycling_partners(id),
    collected_kg NUMERIC(12,2) NOT NULL CHECK (collected_kg >= 0),
    diverted_from_landfill_kg NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (diverted_from_landfill_kg >= 0),
    collected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    recorded_by UUID NOT NULL REFERENCES identity.users(id)
);

CREATE TABLE domains.green_assets (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_asset_id UUID REFERENCES domains.public_assets(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    name VARCHAR(200) NOT NULL,
    asset_type VARCHAR(50) NOT NULL
        CHECK (asset_type IN ('park', 'sacred_grove', 'plantation', 'nursery', 'wetland', 'urban_forest', 'grassland')),
    area_hectares NUMERIC(10,3),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.tree_plantations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    green_asset_id UUID REFERENCES domains.green_assets(id),
    environment_project_id UUID REFERENCES domains.environment_projects(id),
    mission_id UUID REFERENCES missions.missions(id),
    species_name VARCHAR(150) NOT NULL,
    saplings_planted INTEGER NOT NULL CHECK (saplings_planted >= 0),
    saplings_surviving INTEGER CHECK (saplings_surviving >= 0),
    planted_at DATE NOT NULL,
    last_survival_check_at DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.biodiversity_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    green_asset_id UUID REFERENCES domains.green_assets(id),
    observed_by UUID NOT NULL REFERENCES identity.users(id),
    taxon_group VARCHAR(60) NOT NULL,
    species_name VARCHAR(180) NOT NULL,
    common_name VARCHAR(150),
    observation_count INTEGER DEFAULT 1,
    observed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    evidence_file_id UUID REFERENCES platform.files(id),
    notes TEXT
);

CREATE TABLE domains.conservation_projects (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    environment_project_id UUID NOT NULL REFERENCES domains.environment_projects(id) ON DELETE CASCADE,
    mission_id UUID REFERENCES missions.missions(id),
    conservation_focus VARCHAR(150) NOT NULL,
    target_ecosystem VARCHAR(150),
    interventions TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.renewable_energy_assets (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_asset_id UUID REFERENCES domains.public_assets(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    mission_id UUID REFERENCES missions.missions(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    asset_name VARCHAR(200) NOT NULL,
    asset_type VARCHAR(50) NOT NULL
        CHECK (asset_type IN ('solar_microgrid', 'solar_rooftop', 'solar_pump', 'solar_it_lab_power', 'biogas', 'wind', 'hybrid')),
    capacity_kw NUMERIC(10,3) NOT NULL CHECK (capacity_kw > 0),
    commissioned_at DATE,
    operational_status VARCHAR(30) NOT NULL DEFAULT 'active',
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.infrastructure_inspections (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_asset_id UUID REFERENCES domains.public_assets(id),
    renewable_energy_asset_id UUID REFERENCES domains.renewable_energy_assets(id),
    water_structure_id UUID REFERENCES domains.water_structures(id),
    inspector_user_id UUID NOT NULL REFERENCES identity.users(id),
    inspection_date DATE NOT NULL DEFAULT CURRENT_DATE,
    condition_score SMALLINT CHECK (condition_score BETWEEN 1 AND 10),
    findings TEXT,
    next_due_date DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (public_asset_id IS NOT NULL OR renewable_energy_asset_id IS NOT NULL OR water_structure_id IS NOT NULL)
);

-- ----------------------------------------------------------------------------
-- 9.4 HEALTH AND MEDICAL INNOVATION (Swasthya)
-- Privacy Note: Keep clinical records out of general profiles.
-- ----------------------------------------------------------------------------

CREATE TABLE domains.health_programmes (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID REFERENCES missions.missions(id),
    lead_organisation_id UUID REFERENCES organisations.organisations(id),
    title VARCHAR(220) NOT NULL,
    programme_type VARCHAR(50) NOT NULL
        CHECK (programme_type IN ('awareness', 'outreach', 'preventive', 'maternal_child', 'nutrition', 'menstrual_hygiene', 'telemedicine_coordination')),
    target_group VARCHAR(150),
    description TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.health_events (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    health_programme_id UUID NOT NULL REFERENCES domains.health_programmes(id) ON DELETE CASCADE,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    community_id UUID REFERENCES communities.communities(id),
    event_type VARCHAR(50) NOT NULL
        CHECK (event_type IN ('health_camp', 'awareness_session', 'screening_drive', 'training', 'hygiene_distribution')),
    title VARCHAR(200) NOT NULL,
    event_date DATE NOT NULL,
    venue VARCHAR(255),
    participants_count INTEGER,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.health_providers (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID REFERENCES identity.users(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    provider_type VARCHAR(50) NOT NULL
        CHECK (provider_type IN ('doctor', 'nurse', 'asha', 'anm', 'chw', 'clinic', 'hospital', 'diagnostic_lab')),
    registration_council VARCHAR(150),
    license_number VARCHAR(100),
    specialisation VARCHAR(150),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (user_id IS NOT NULL OR organisation_id IS NOT NULL)
);

CREATE TABLE domains.health_resource_partners (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    resource_type VARCHAR(80) NOT NULL,
    support_scope TEXT,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.health_referrals (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    health_event_id UUID REFERENCES domains.health_events(id),
    referred_by_provider_id UUID NOT NULL REFERENCES domains.health_providers(id),
    target_provider_id UUID REFERENCES domains.health_providers(id),
    referral_category VARCHAR(80) NOT NULL,
    urgency VARCHAR(20) NOT NULL DEFAULT 'routine'
        CHECK (urgency IN ('routine', 'priority', 'urgent')),
    status VARCHAR(30) NOT NULL DEFAULT 'initiated'
        CHECK (status IN ('initiated', 'scheduled', 'completed', 'cancelled')),
    consent_record_id UUID,
    referred_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.health_products (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID REFERENCES organisations.organisations(id),
    product_name VARCHAR(200) NOT NULL,
    product_category VARCHAR(80) NOT NULL,
    compliance_standard VARCHAR(120),
    distribution_model VARCHAR(80),
    unit_price_inr NUMERIC(12,2),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE domains.medical_innovation_projects (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID REFERENCES missions.missions(id),
    lead_organisation_id UUID REFERENCES organisations.organisations(id),
    device_or_solution_name VARCHAR(220) NOT NULL,
    stage VARCHAR(40) NOT NULL DEFAULT 'concept'
        CHECK (stage IN ('concept', 'prototype', 'lab_testing', 'field_trial', 'regulatory_review', 'certified', 'deployed')),
    regulatory_pathway VARCHAR(150),
    summary TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
