-- ============================================================================
-- LokSangam OS - 05: Organisations Schema
-- Section 5: Unified institution registry + 8 specialised extension tables.
-- ============================================================================

-- 1. Organisation Type Catalogue (Section 5.1 & 5.2)
CREATE TABLE organisations.organisation_types (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    parent_type_id UUID REFERENCES organisations.organisation_types(id),
    category VARCHAR(60) NOT NULL
        CHECK (category IN ('non_profit', 'education', 'business', 'agriculture', 'public_institution', 'community_institution')),
    code VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Main Organisations Table (Section 5.2)
CREATE TABLE organisations.organisations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-ORG'),
    name VARCHAR(255) NOT NULL,
    legal_name VARCHAR(255),

    slug VARCHAR(255) UNIQUE,
    registration_number VARCHAR(150),

    description TEXT,
    website_url TEXT,

    organisation_status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (organisation_status IN ('pending', 'active', 'verified', 'suspended', 'inactive', 'archived')),

    created_by UUID REFERENCES identity.users(id),
    updated_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_organisations_status ON organisations.organisations (organisation_status) WHERE deleted_at IS NULL;
CREATE INDEX idx_organisations_name_trgm ON organisations.organisations USING GIN (name gin_trgm_ops);

-- 3. Multi-Classification Type Assignments (M:N, Section 5.2)
CREATE TABLE organisations.organisation_type_assignments (
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    organisation_type_id UUID NOT NULL REFERENCES organisations.organisation_types(id),
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (organisation_id, organisation_type_id)
);

CREATE INDEX idx_org_type_assignments_type ON organisations.organisation_type_assignments (organisation_type_id);

-- 4. Organisation Public Profile (Section 5.2)
CREATE TABLE organisations.organisation_profiles (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    tagline VARCHAR(255),
    mission_statement TEXT,
    vision TEXT,
    logo_file_id UUID REFERENCES platform.files(id),
    banner_file_id UUID REFERENCES platform.files(id),
    founded_year SMALLINT CHECK (founded_year BETWEEN 1800 AND 2100),
    employee_count_band VARCHAR(40),
    annual_turnover_band VARCHAR(60),
    primary_language_id UUID REFERENCES platform.languages(id),
    visibility VARCHAR(30) NOT NULL DEFAULT 'public'
        CHECK (visibility IN ('public', 'platform', 'members_only', 'private')),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Organisation Addresses (Section 5.2)
CREATE TABLE organisations.organisation_addresses (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    address_type VARCHAR(30) NOT NULL DEFAULT 'registered'
        CHECK (address_type IN ('registered', 'operational', 'headquarters', 'regional_office', 'correspondence')),
    address_line_1 VARCHAR(255) NOT NULL,
    address_line_2 VARCHAR(255),
    landmark VARCHAR(150),
    pincode VARCHAR(12),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_org_addresses_org ON organisations.organisation_addresses (organisation_id);
CREATE INDEX idx_org_addresses_unit ON organisations.organisation_addresses (administrative_unit_id);
CREATE INDEX idx_org_addresses_earth
    ON organisations.organisation_addresses
    USING GIST (ll_to_earth(latitude, longitude))
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

-- 6. Organisation Contacts (Section 5.2)
CREATE TABLE organisations.organisation_contacts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    contact_type VARCHAR(30) NOT NULL
        CHECK (contact_type IN ('email', 'phone', 'whatsapp', 'helpdesk', 'social', 'other')),
    label VARCHAR(80),
    contact_value VARCHAR(255) NOT NULL,
    contact_person_name VARCHAR(150),
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    is_public BOOLEAN NOT NULL DEFAULT TRUE,
    verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Organisation Departments (Section 5.2)
CREATE TABLE organisations.organisation_departments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    parent_department_id UUID REFERENCES organisations.organisation_departments(id),
    name VARCHAR(150) NOT NULL,
    code VARCHAR(60),
    description TEXT,
    head_user_id UUID REFERENCES identity.users(id),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (organisation_id, name)
);

-- 8. Organisation Branches (Section 5.2)
CREATE TABLE organisations.organisation_branches (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    name VARCHAR(180) NOT NULL,
    branch_code VARCHAR(60),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    address_line_1 VARCHAR(255),
    pincode VARCHAR(12),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    is_headquarters BOOLEAN NOT NULL DEFAULT FALSE,
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'inactive', 'closed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. Organisation Memberships (Section 5.2 — separate from RBAC authority!)
CREATE TABLE organisations.organisation_memberships (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),

    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    department_id UUID REFERENCES organisations.organisation_departments(id),
    branch_id UUID REFERENCES organisations.organisation_branches(id),

    membership_type VARCHAR(50),
    designation VARCHAR(150),

    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'active', 'suspended', 'former', 'rejected')),
    joined_at TIMESTAMPTZ,
    left_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (organisation_id, user_id)
);

CREATE INDEX idx_org_memberships_user ON organisations.organisation_memberships (user_id, status);
CREATE INDEX idx_org_memberships_org ON organisations.organisation_memberships (organisation_id, status);

-- 10. Organisation Documents (Section 5.2)
CREATE TABLE organisations.organisation_documents (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    document_type VARCHAR(80) NOT NULL,
    document_number VARCHAR(120),
    title VARCHAR(200) NOT NULL,
    file_id UUID REFERENCES platform.files(id),
    issued_by VARCHAR(180),
    issued_date DATE,
    expiry_date DATE,
    verification_status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (verification_status IN ('pending', 'verified', 'rejected', 'expired')),
    uploaded_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 11. Organisation Verifications (Section 5.2)
CREATE TABLE organisations.organisation_verifications (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    verification_level VARCHAR(50) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'in_review', 'approved', 'rejected', 'expired', 'revoked')),
    verified_by UUID REFERENCES identity.users(id),
    verification_request_id UUID,
    notes TEXT,
    verified_at TIMESTAMPTZ,
    valid_until TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_org_verifications_org ON organisations.organisation_verifications (organisation_id, status);

-- 12. Organisation Relationships (Section 5.2)
CREATE TABLE organisations.organisation_relationships (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    source_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    target_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    relationship_type VARCHAR(50) NOT NULL
        CHECK (relationship_type IN ('parent', 'subsidiary', 'partner', 'affiliate', 'chapter', 'member_body', 'sponsor')),
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'ended', 'rejected')),
    valid_from DATE,
    valid_until DATE,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (source_organisation_id <> target_organisation_id),
    UNIQUE (source_organisation_id, target_organisation_id, relationship_type)
);

-- 13. Organisation Capabilities (Section 5.2)
CREATE TABLE organisations.organisation_capabilities (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    capability_type VARCHAR(40) NOT NULL
        CHECK (capability_type IN ('skill', 'resource', 'service', 'infrastructure', 'training', 'funding')),
    skill_id UUID REFERENCES identity.skills(id),
    title VARCHAR(180) NOT NULL,
    description TEXT,
    capacity_notes TEXT,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- Specialised Organisation Extension Tables (Section 5.3)
-- ----------------------------------------------------------------------------

-- 14. NGO Profiles
CREATE TABLE organisations.ngo_profiles (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    ngo_registration_type VARCHAR(60)
        CHECK (ngo_registration_type IN ('society', 'public_trust', 'section_8_company', 'other')),
    darpan_id VARCHAR(60),
    fcra_number VARCHAR(60),
    fcra_valid_until DATE,
    has_12a BOOLEAN NOT NULL DEFAULT FALSE,
    reg_12a_number VARCHAR(80),
    has_80g BOOLEAN NOT NULL DEFAULT FALSE,
    reg_80g_number VARCHAR(80),
    thematic_areas TEXT[],
    operational_districts_count INTEGER,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 15. Trust Profiles
CREATE TABLE organisations.trust_profiles (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    trust_type VARCHAR(50) CHECK (trust_type IN ('public_charitable', 'private', 'religious', 'endowment', 'other')),
    trust_deed_number VARCHAR(100),
    registration_date DATE,
    registrar_office VARCHAR(180),
    settlor_summary TEXT,
    corpus_amount_inr NUMERIC(16,2),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 16. Company Profiles
CREATE TABLE organisations.company_profiles (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    company_type VARCHAR(50)
        CHECK (company_type IN ('private_limited', 'public_limited', 'llp', 'opc', 'partnership', 'sole_proprietorship', 'section_8', 'producer_company')),
    cin VARCHAR(30),
    llpin VARCHAR(30),
    pan VARCHAR(20),
    gstin VARCHAR(20),
    incorporation_date DATE,
    industry_sector VARCHAR(120),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 17. MSME Profiles
CREATE TABLE organisations.msme_profiles (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    udyam_registration_number VARCHAR(40),
    enterprise_tier VARCHAR(20) CHECK (enterprise_tier IN ('micro', 'small', 'medium')),
    nic_code VARCHAR(20),
    major_activity VARCHAR(40) CHECK (major_activity IN ('manufacturing', 'services', 'trading')),
    is_women_owned BOOLEAN NOT NULL DEFAULT FALSE,
    is_sc_st_owned BOOLEAN NOT NULL DEFAULT FALSE,
    is_tribal_owned BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 18. Education Institution Profiles
CREATE TABLE organisations.education_institution_profiles (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    institution_category VARCHAR(50)
        CHECK (institution_category IN ('school', 'college', 'university', 'iti', 'polytechnic', 'research_institution', 'training_centre')),
    aishe_code VARCHAR(40),
    udise_code VARCHAR(40),
    affiliating_university VARCHAR(200),
    accreditation_body VARCHAR(80),
    accreditation_grade VARCHAR(30),
    establishment_year SMALLINT,
    is_autonomous BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 19. FPO Profiles
CREATE TABLE organisations.fpo_profiles (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    fpo_registration_type VARCHAR(50)
        CHECK (fpo_registration_type IN ('producer_company', 'cooperative_society', 'society', 'trust', 'other')),
    fpo_code VARCHAR(60),
    promoting_institution VARCHAR(200),
    nabard_supported BOOLEAN NOT NULL DEFAULT FALSE,
    sfac_supported BOOLEAN NOT NULL DEFAULT FALSE,
    producer_category VARCHAR(100),
    member_farmers_count INTEGER DEFAULT 0,
    share_capital_inr NUMERIC(16,2),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 20. Government Institution Profiles
CREATE TABLE organisations.government_institution_profiles (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    institution_level VARCHAR(40)
        CHECK (institution_level IN ('central', 'state', 'division', 'district', 'block', 'panchayat', 'municipality', 'statutory_body')),
    ministry_name VARCHAR(200),
    department_name VARCHAR(200),
    jurisdiction_unit_id UUID REFERENCES geography.administrative_units(id),
    statutory_authority_code VARCHAR(80),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 21. CSR Profiles
CREATE TABLE organisations.csr_profiles (
    organisation_id UUID PRIMARY KEY REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    csr_registration_number VARCHAR(60),
    csr_1_verified BOOLEAN NOT NULL DEFAULT FALSE,
    annual_csr_budget_inr NUMERIC(16,2),
    financial_year VARCHAR(15),
    schedule_vii_focus_areas TEXT[],
    preferred_geographies TEXT[],
    eligibility_notes TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
