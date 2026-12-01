-- ============================================================================
-- LokSangam OS - 10: Enterprise Schema (Udyam, MSMEs, Artisans & Solar IT Labs)
-- Section 11: Supports both formal organisations and informal artisans/collectives.
-- ============================================================================

-- 1. Enterprise Categories (Section 11.2)
CREATE TABLE enterprise.enterprise_categories (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    parent_category_id UUID REFERENCES enterprise.enterprise_categories(id),
    code VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT
);

-- 2. Enterprise Profiles (Section 11.2 & 11.3)
CREATE TABLE enterprise.enterprise_profiles (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-ENT'),
    organisation_id UUID REFERENCES organisations.organisations(id),
    owner_user_id UUID REFERENCES identity.users(id),
    community_id UUID REFERENCES communities.communities(id),

    enterprise_name VARCHAR(240) NOT NULL,
    slug VARCHAR(240) UNIQUE,
    enterprise_kind VARCHAR(50) NOT NULL
        CHECK (enterprise_kind IN ('msme', 'artisan_enterprise', 'tribal_enterprise', 'producer_enterprise', 'service_business', 'rural_tourism', 'community_enterprise')),
    is_community_owned BOOLEAN NOT NULL DEFAULT FALSE,
    governance_model VARCHAR(100),
    description TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'suspended', 'inactive', 'archived')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,

    CHECK (organisation_id IS NOT NULL OR owner_user_id IS NOT NULL OR community_id IS NOT NULL)
);

CREATE INDEX idx_enterprise_profiles_kind ON enterprise.enterprise_profiles (enterprise_kind, status);
CREATE INDEX idx_enterprise_profiles_name_trgm ON enterprise.enterprise_profiles USING GIN (enterprise_name gin_trgm_ops);

-- 3. Enterprise Category Assignments (M:N — Section 11.2)
CREATE TABLE enterprise.enterprise_category_assignments (
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES enterprise.enterprise_categories(id),
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,

    PRIMARY KEY (enterprise_id, category_id)
);

-- 4. Business Operating Locations (Section 11.2)
CREATE TABLE enterprise.business_locations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    location_type VARCHAR(40) NOT NULL DEFAULT 'workshop'
        CHECK (location_type IN ('workshop', 'office', 'showroom', 'lab', 'warehouse', 'outlet')),
    address TEXT,
    pincode VARCHAR(12),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_enterprise_locations_earth
    ON enterprise.business_locations USING GIST (ll_to_earth(latitude, longitude))
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

-- 5. Business Capabilities (Services, machinery, production capacity — Sec 11.2)
CREATE TABLE enterprise.business_capabilities (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    capability_type VARCHAR(50) NOT NULL
        CHECK (capability_type IN ('service', 'machinery', 'production_capacity', 'bpo_data_entry', 'craft_technique', 'logistics')),
    title VARCHAR(180) NOT NULL,
    description TEXT,
    capacity_metric VARCHAR(120),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Product Categories (Section 11.2)
CREATE TABLE enterprise.product_categories (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    parent_category_id UUID REFERENCES enterprise.product_categories(id),
    code VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT
);

-- 7. Business Products (Section 11.2)
CREATE TABLE enterprise.business_products (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    category_id UUID REFERENCES enterprise.product_categories(id),
    sku VARCHAR(80),
    name VARCHAR(220) NOT NULL,
    description TEXT,
    base_price_inr NUMERIC(14,2) CHECK (base_price_inr >= 0),
    unit VARCHAR(40) DEFAULT 'piece',
    min_order_qty INTEGER DEFAULT 1,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. Product Variants (Section 11.2)
CREATE TABLE enterprise.product_variants (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    product_id UUID NOT NULL REFERENCES enterprise.business_products(id) ON DELETE CASCADE,
    variant_sku VARCHAR(100),
    variant_name VARCHAR(150) NOT NULL,
    attributes JSONB NOT NULL DEFAULT '{}'::JSONB,
    price_inr NUMERIC(14,2) CHECK (price_inr >= 0),
    stock_qty INTEGER DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 9. Product Media (Section 11.2)
CREATE TABLE enterprise.product_media (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    product_id UUID NOT NULL REFERENCES enterprise.business_products(id) ON DELETE CASCADE,
    variant_id UUID REFERENCES enterprise.product_variants(id),
    file_id UUID NOT NULL REFERENCES platform.files(id),
    media_type VARCHAR(30) NOT NULL DEFAULT 'image' CHECK (media_type IN ('image', 'video', 'brochure')),
    display_order INTEGER NOT NULL DEFAULT 1,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE
);

-- 10. Business Services (Data-entry, BPO, craft, tourism, etc. — Sec 11.2)
CREATE TABLE enterprise.business_services (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    service_name VARCHAR(200) NOT NULL,
    category VARCHAR(80) NOT NULL,
    description TEXT,
    pricing_model VARCHAR(40) CHECK (pricing_model IN ('hourly', 'per_task', 'fixed', 'retainer', 'custom')),
    rate_inr NUMERIC(14,2),
    delivery_mode VARCHAR(30) DEFAULT 'remote' CHECK (delivery_mode IN ('on_site', 'remote', 'hybrid')),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 11. Business Buyers (Section 11.2)
CREATE TABLE enterprise.business_buyers (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID REFERENCES organisations.organisations(id),
    user_id UUID REFERENCES identity.users(id),
    buyer_name VARCHAR(200) NOT NULL,
    buyer_type VARCHAR(50) NOT NULL,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (organisation_id IS NOT NULL OR user_id IS NOT NULL)
);

-- 12. Business Suppliers (Section 11.2)
CREATE TABLE enterprise.business_suppliers (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID REFERENCES enterprise.enterprise_profiles(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    supplier_name VARCHAR(200) NOT NULL,
    supply_category VARCHAR(100) NOT NULL,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 13. Business Relationships (Section 11.2)
CREATE TABLE enterprise.business_relationships (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    partner_enterprise_id UUID REFERENCES enterprise.enterprise_profiles(id),
    partner_organisation_id UUID REFERENCES organisations.organisations(id),
    relationship_type VARCHAR(50) NOT NULL
        CHECK (relationship_type IN ('supplier', 'buyer', 'distributor', 'technology_partner', 'contract_client', 'mentor_partner')),
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    started_at DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (partner_enterprise_id IS NOT NULL OR partner_organisation_id IS NOT NULL)
);

-- 14. Business Orders (Section 11.2)
CREATE TABLE enterprise.business_orders (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    order_number VARCHAR(60) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-ORD'),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id),
    buyer_id UUID NOT NULL REFERENCES enterprise.business_buyers(id),
    mission_id UUID REFERENCES missions.missions(id),
    order_type VARCHAR(30) NOT NULL DEFAULT 'product'
        CHECK (order_type IN ('product', 'service', 'work_contract', 'mixed')),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    total_amount_inr NUMERIC(16,2) NOT NULL DEFAULT 0 CHECK (total_amount_inr >= 0),
    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('draft', 'pending', 'confirmed', 'in_production', 'dispatched', 'delivered', 'completed', 'cancelled')),
    ordered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 15. Business Order Items (Section 11.2)
CREATE TABLE enterprise.business_order_items (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    order_id UUID NOT NULL REFERENCES enterprise.business_orders(id) ON DELETE CASCADE,
    product_id UUID REFERENCES enterprise.business_products(id),
    variant_id UUID REFERENCES enterprise.product_variants(id),
    service_id UUID REFERENCES enterprise.business_services(id),
    item_description VARCHAR(240) NOT NULL,
    quantity NUMERIC(12,2) NOT NULL CHECK (quantity > 0),
    unit_price_inr NUMERIC(14,2) NOT NULL CHECK (unit_price_inr >= 0),
    line_total_inr NUMERIC(16,2) NOT NULL CHECK (line_total_inr >= 0)
);

-- 16. Business Leads (Commercial enquiries — Section 11.2)
CREATE TABLE enterprise.business_leads (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    inquirer_user_id UUID REFERENCES identity.users(id),
    inquirer_organisation_id UUID REFERENCES organisations.organisations(id),
    subject VARCHAR(220) NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'new'
        CHECK (status IN ('new', 'contacted', 'qualified', 'converted', 'closed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 17. Business Opportunities (External contracts & procurement — Sec 11.2)
CREATE TABLE enterprise.business_opportunities (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    posted_by_organisation_id UUID REFERENCES organisations.organisations(id),
    mission_id UUID REFERENCES missions.missions(id),
    title VARCHAR(220) NOT NULL,
    opportunity_type VARCHAR(50) NOT NULL
        CHECK (opportunity_type IN ('procurement', 'bpo_contract', 'artisan_commission', 'distribution', 'export', 'training_contract')),
    description TEXT NOT NULL,
    budget_inr NUMERIC(16,2),
    deadline_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('draft', 'open', 'awarded', 'closed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 18. Business Facilities (Workshops, Solar IT Labs, Processing Units — Sec 11.2 & 11.3)
CREATE TABLE enterprise.business_facilities (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    community_id UUID REFERENCES communities.communities(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    facility_name VARCHAR(200) NOT NULL,
    facility_type VARCHAR(50) NOT NULL
        CHECK (facility_type IN ('solar_it_lab', 'workshop', 'processing_unit', 'craft_studio', 'training_centre', 'packaging_centre')),
    power_source VARCHAR(60),
    workstations_count INTEGER DEFAULT 0,
    connectivity_notes TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 19. Business Equipment (Machinery & hardware — Section 11.2)
CREATE TABLE enterprise.business_equipment (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    facility_id UUID REFERENCES enterprise.business_facilities(id),
    equipment_name VARCHAR(180) NOT NULL,
    equipment_type VARCHAR(80) NOT NULL,
    serial_number VARCHAR(120),
    quantity INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
    condition_status VARCHAR(30) DEFAULT 'operational',
    acquired_on DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 20. Business Employment Opportunities & Workforce (Section 11.2 & 11.3)
CREATE TABLE enterprise.business_employment (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    facility_id UUID REFERENCES enterprise.business_facilities(id),
    role_title VARCHAR(180) NOT NULL,
    employment_type VARCHAR(40) NOT NULL
        CHECK (employment_type IN ('full_time', 'part_time', 'contract', 'apprenticeship', 'piece_rate', 'gig')),
    positions_count INTEGER NOT NULL DEFAULT 1 CHECK (positions_count > 0),
    compensation_range VARCHAR(100),
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('draft', 'open', 'filled', 'closed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE enterprise.business_employment_skills (
    employment_id UUID NOT NULL REFERENCES enterprise.business_employment(id) ON DELETE CASCADE,
    skill_id UUID NOT NULL REFERENCES identity.skills(id),
    is_mandatory BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (employment_id, skill_id)
);

-- 21. Business Digitisation Projects (Section 11.2)
CREATE TABLE enterprise.business_digitisation_projects (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    enterprise_id UUID NOT NULL REFERENCES enterprise.enterprise_profiles(id) ON DELETE CASCADE,
    mission_id UUID REFERENCES missions.missions(id),
    title VARCHAR(200) NOT NULL,
    digitisation_scope VARCHAR(60) NOT NULL
        CHECK (digitisation_scope IN ('online_storefront', 'digital_payments', 'inventory_system', 'accounting', 'branding', 'bpo_readiness', 'comprehensive')),
    partner_organisation_id UUID REFERENCES organisations.organisations(id),
    status VARCHAR(30) NOT NULL DEFAULT 'planned'
        CHECK (status IN ('planned', 'in_progress', 'completed', 'on_hold')),
    started_at DATE,
    completed_at DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
