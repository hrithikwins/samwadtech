-- ============================================================================
-- LokSangam OS - 04: Geography Schema
-- Section 7: Administrative hierarchy (State -> Village / Urban Ward) + GIS.
-- Note: Uses PostgreSQL 12 native spatial (cube + earthdistance + POINT/BOX +
-- GeoJSON JSONB + ltree). See extras/postgis_upgrade.sql when PostGIS is enabled.
-- ============================================================================

-- 1. Authoritative Unified Administrative Units (Section 7.2 & 25)
CREATE TABLE geography.administrative_units (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    unit_type VARCHAR(30) NOT NULL
        CHECK (unit_type IN (
            'country', 'state', 'division', 'district', 'subdivision',
            'block', 'gram_panchayat', 'village', 'urban_local_body', 'ward', 'neighbourhood'
        )),
    parent_unit_id UUID REFERENCES geography.administrative_units(id),
    country_code CHAR(2) NOT NULL DEFAULT 'IN',
    lgd_code VARCHAR(40),
    census_code VARCHAR(40),
    official_code VARCHAR(60),
    name VARCHAR(200) NOT NULL,
    local_name VARCHAR(200),
    hierarchy_path LTREE,
    is_urban BOOLEAN NOT NULL DEFAULT FALSE,
    centroid_lat DOUBLE PRECISION,
    centroid_lng DOUBLE PRECISION,
    centroid_point POINT,
    area_sq_km NUMERIC(12,4),
    population BIGINT,
    source_name VARCHAR(150),
    source_reference TEXT,
    valid_from DATE,
    valid_until DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (unit_type, lgd_code)
);

CREATE INDEX idx_geography_admin_units_parent ON geography.administrative_units (parent_unit_id);
CREATE INDEX idx_geography_admin_units_type_name ON geography.administrative_units (unit_type, name);
CREATE INDEX idx_geography_admin_units_path ON geography.administrative_units USING GIST (hierarchy_path);
CREATE INDEX idx_geography_admin_units_name_trgm ON geography.administrative_units USING GIN (name gin_trgm_ops);
CREATE INDEX idx_geography_admin_units_earth
    ON geography.administrative_units
    USING GIST (ll_to_earth(centroid_lat, centroid_lng))
    WHERE centroid_lat IS NOT NULL AND centroid_lng IS NOT NULL;

COMMENT ON TABLE geography.administrative_units IS 'Master self-referencing administrative unit hierarchy from Country/State to Village/Ward/Neighbourhood.';

-- 2. Flexible Cross-Hierarchy Unit Links (handles non-1:1 boundaries per Sec 7.1)
CREATE TABLE geography.administrative_unit_links (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    parent_unit_id UUID NOT NULL REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    child_unit_id UUID NOT NULL REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    relationship_type VARCHAR(40) NOT NULL DEFAULT 'administrative_parent'
        CHECK (relationship_type IN ('administrative_parent', 'revenue_parent', 'development_block', 'urban_overlap', 'constituency')),
    source_name VARCHAR(150),
    valid_from DATE,
    valid_until DATE,
    is_primary BOOLEAN NOT NULL DEFAULT TRUE,

    CHECK (parent_unit_id <> child_unit_id),
    UNIQUE (parent_unit_id, child_unit_id, relationship_type)
);

-- 3–12. Typed Administrative Extension Tables (Section 7.2)
CREATE TABLE geography.states (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    state_code VARCHAR(10) UNIQUE,
    iso_3166_2 VARCHAR(10) UNIQUE,
    is_union_territory BOOLEAN NOT NULL DEFAULT FALSE,
    capital_name VARCHAR(120)
);

CREATE TABLE geography.divisions (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    state_unit_id UUID REFERENCES geography.administrative_units(id),
    division_code VARCHAR(30)
);

CREATE TABLE geography.districts (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    state_unit_id UUID REFERENCES geography.administrative_units(id),
    division_unit_id UUID REFERENCES geography.administrative_units(id),
    lgd_district_code VARCHAR(30),
    rto_code VARCHAR(20),
    headquarters_name VARCHAR(150)
);

CREATE TABLE geography.subdivisions (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    district_unit_id UUID REFERENCES geography.administrative_units(id),
    subdivision_kind VARCHAR(30) DEFAULT 'tehsil'
        CHECK (subdivision_kind IN ('tehsil', 'taluka', 'subdivision', 'circle', 'mandal'))
);

CREATE TABLE geography.blocks (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    district_unit_id UUID REFERENCES geography.administrative_units(id),
    subdivision_unit_id UUID REFERENCES geography.administrative_units(id),
    lgd_block_code VARCHAR(30),
    is_tribal_block BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE geography.gram_panchayats (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    block_unit_id UUID REFERENCES geography.administrative_units(id),
    district_unit_id UUID REFERENCES geography.administrative_units(id),
    lgd_gp_code VARCHAR(30)
);

CREATE TABLE geography.villages (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    gram_panchayat_unit_id UUID REFERENCES geography.administrative_units(id),
    block_unit_id UUID REFERENCES geography.administrative_units(id),
    subdivision_unit_id UUID REFERENCES geography.administrative_units(id),
    district_unit_id UUID REFERENCES geography.administrative_units(id),
    lgd_village_code VARCHAR(30),
    primary_pincode VARCHAR(10),
    households_count INTEGER
);

CREATE TABLE geography.urban_local_bodies (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    district_unit_id UUID REFERENCES geography.administrative_units(id),
    state_unit_id UUID REFERENCES geography.administrative_units(id),
    ulb_type VARCHAR(40) NOT NULL DEFAULT 'municipality'
        CHECK (ulb_type IN ('municipal_corporation', 'municipal_council', 'nagar_panchayat', 'cantonment_board', 'municipality')),
    lgd_ulb_code VARCHAR(30)
);

CREATE TABLE geography.wards (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    ulb_unit_id UUID REFERENCES geography.administrative_units(id),
    ward_number VARCHAR(30),
    primary_pincode VARCHAR(10)
);

CREATE TABLE geography.neighbourhoods (
    administrative_unit_id UUID PRIMARY KEY REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    ward_unit_id UUID REFERENCES geography.administrative_units(id),
    village_unit_id UUID REFERENCES geography.administrative_units(id),
    locality_kind VARCHAR(40) DEFAULT 'neighbourhood'
        CHECK (locality_kind IN ('neighbourhood', 'hamlet', 'tola', 'basti', 'colony', 'sector'))
);

-- 13. Geographic Boundaries (Section 7.2 — PG 12 native spatial + GeoJSON)
CREATE TABLE geography.geo_boundaries (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),

    entity_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    entity_id UUID NOT NULL,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),

    boundary_geojson JSONB,
    boundary_bbox BOX,
    centroid_lat DOUBLE PRECISION,
    centroid_lng DOUBLE PRECISION,
    centroid_point POINT,

    source_name VARCHAR(255),
    source_reference TEXT,

    valid_from DATE,
    valid_until DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_geography_boundaries_entity ON geography.geo_boundaries (entity_type, entity_id);
CREATE INDEX idx_geography_boundaries_admin_unit ON geography.geo_boundaries (administrative_unit_id);
CREATE INDEX idx_geography_boundaries_geojson ON geography.geo_boundaries USING GIN (boundary_geojson);
CREATE INDEX idx_geography_boundaries_earth
    ON geography.geo_boundaries
    USING GIST (ll_to_earth(centroid_lat, centroid_lng))
    WHERE centroid_lat IS NOT NULL AND centroid_lng IS NOT NULL;

-- 14. Point-Based Locations (Section 7.2)
CREATE TABLE geography.geo_points (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    entity_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    entity_id UUID NOT NULL,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    label VARCHAR(180),
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    location_point POINT,
    altitude_meters NUMERIC(8,2),
    accuracy_meters NUMERIC(8,2),
    source_name VARCHAR(150),
    captured_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_geography_points_entity ON geography.geo_points (entity_type, entity_id);
CREATE INDEX idx_geography_points_earth ON geography.geo_points USING GIST (ll_to_earth(latitude, longitude));

-- 15. Physical Geo Assets (Waterbodies, schools, roads, centres — Section 7.2)
CREATE TABLE geography.geo_assets (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    asset_category VARCHAR(60) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    location_point POINT,
    geometry_geojson JSONB,
    external_reference VARCHAR(150),
    source_name VARCHAR(150),
    verified_status VARCHAR(30) NOT NULL DEFAULT 'unverified'
        CHECK (verified_status IN ('unverified', 'community_reported', 'verified', 'deprecated')),
    created_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_geography_assets_unit_cat ON geography.geo_assets (administrative_unit_id, asset_category);
CREATE INDEX idx_geography_assets_earth
    ON geography.geo_assets
    USING GIST (ll_to_earth(latitude, longitude))
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

-- 16. Geographic Aliases & Local-Language Names (Section 7.2)
CREATE TABLE geography.geo_aliases (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    administrative_unit_id UUID NOT NULL REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    language_id UUID REFERENCES platform.languages(id),
    alias_name VARCHAR(200) NOT NULL,
    alias_type VARCHAR(40) NOT NULL DEFAULT 'local_name'
        CHECK (alias_type IN ('local_name', 'historical_name', 'short_name', 'transliteration', 'official_variant')),
    is_preferred BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (administrative_unit_id, language_id, alias_name)
);

CREATE INDEX idx_geography_aliases_trgm ON geography.geo_aliases USING GIN (alias_name gin_trgm_ops);
