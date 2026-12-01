-- ============================================================================
-- LokSangam OS - 02: Identity Schema
-- One unified individual identity across all roles, organisations & domains.
-- ============================================================================

-- 1. Users (Section 3.1)
CREATE TABLE identity.users (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-USR'),
    username VARCHAR(60) UNIQUE,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(20) UNIQUE,

    password_hash TEXT,
    account_status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (account_status IN ('pending', 'active', 'suspended', 'locked', 'deactivated', 'deleted')),

    email_verified_at TIMESTAMPTZ,
    phone_verified_at TIMESTAMPTZ,

    last_login_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_identity_users_status ON identity.users (account_status) WHERE deleted_at IS NULL;
CREATE INDEX idx_identity_users_email_lower ON identity.users (LOWER(email)) WHERE email IS NOT NULL;

COMMENT ON TABLE identity.users IS 'Central authenticated individual account record. Do not create separate login tables per sector.';

-- 2. User Auth Identities (Passkeys, OAuth, external IdP — Section 3.1 note)
CREATE TABLE identity.user_auth_identities (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    provider VARCHAR(50) NOT NULL
        CHECK (provider IN ('password', 'otp_sms', 'otp_email', 'passkey', 'google', 'github', 'digilocker', 'oidc', 'saml')),
    provider_subject VARCHAR(255) NOT NULL,
    credential_data JSONB NOT NULL DEFAULT '{}'::JSONB,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    verified_at TIMESTAMPTZ,
    last_used_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (provider, provider_subject)
);

CREATE INDEX idx_identity_auth_user ON identity.user_auth_identities (user_id);

-- 3. User Sessions
CREATE TABLE identity.user_sessions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    refresh_token_hash TEXT NOT NULL,
    device_name VARCHAR(150),
    ip_address INET,
    user_agent TEXT,
    expires_at TIMESTAMPTZ NOT NULL,
    revoked_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_identity_sessions_user ON identity.user_sessions (user_id) WHERE revoked_at IS NULL;

-- 4. Person Profiles (1:1 with identity.users — Section 3.1)
CREATE TABLE identity.person_profiles (
    user_id UUID PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,

    first_name VARCHAR(100),
    middle_name VARCHAR(100),
    last_name VARCHAR(100),

    display_name VARCHAR(180),
    participant_classification VARCHAR(60),
    date_of_birth DATE,
    gender VARCHAR(30),

    profile_photo_file_id UUID REFERENCES platform.files(id),
    profile_photo_url TEXT,
    bio TEXT,

    primary_language_id UUID REFERENCES platform.languages(id),
    profile_visibility VARCHAR(30) NOT NULL DEFAULT 'platform'
        CHECK (profile_visibility IN ('public', 'platform', 'community', 'private')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE identity.person_profiles IS '1:1 personal profile storing attributes and participant classifications separately from RBAC roles.';

-- 5. User Contacts (Section 3.1)
CREATE TABLE identity.user_contacts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    contact_type VARCHAR(30) NOT NULL
        CHECK (contact_type IN ('mobile', 'whatsapp', 'email', 'landline', 'telegram', 'website')),
    contact_value VARCHAR(255) NOT NULL,
    label VARCHAR(60),
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    is_public BOOLEAN NOT NULL DEFAULT FALSE,
    verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (user_id, contact_type, contact_value)
);

CREATE INDEX idx_identity_contacts_user ON identity.user_contacts (user_id);

-- 6. User Addresses (FK to geography.administrative_units attached in 17_cross_schema_fks)
CREATE TABLE identity.user_addresses (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    address_type VARCHAR(30) NOT NULL DEFAULT 'residential'
        CHECK (address_type IN ('residential', 'correspondence', 'work', 'permanent')),
    address_line_1 VARCHAR(255) NOT NULL,
    address_line_2 VARCHAR(255),
    landmark VARCHAR(150),
    pincode VARCHAR(12),
    administrative_unit_id UUID,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    visibility VARCHAR(30) NOT NULL DEFAULT 'private'
        CHECK (visibility IN ('public', 'platform', 'community', 'private')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_identity_addresses_user ON identity.user_addresses (user_id);

-- 7. User Languages (Section 3.1)
CREATE TABLE identity.user_languages (
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    language_id UUID NOT NULL REFERENCES platform.languages(id),
    proficiency VARCHAR(30) NOT NULL DEFAULT 'conversational'
        CHECK (proficiency IN ('native', 'fluent', 'conversational', 'basic', 'reading_only')),
    can_read BOOLEAN NOT NULL DEFAULT TRUE,
    can_write BOOLEAN NOT NULL DEFAULT TRUE,
    can_speak BOOLEAN NOT NULL DEFAULT TRUE,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (user_id, language_id)
);

-- 8. Skill Categories (Hierarchical catalogue — Section 3.2)
CREATE TABLE identity.skill_categories (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    parent_id UUID REFERENCES identity.skill_categories(id),
    code VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    description TEXT,
    hierarchy_path LTREE,
    display_order INTEGER NOT NULL DEFAULT 100,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_identity_skill_categories_path ON identity.skill_categories USING GIST (hierarchy_path);

-- 9. Skills Catalogue (Section 3.2)
CREATE TABLE identity.skills (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    category_id UUID NOT NULL REFERENCES identity.skill_categories(id),
    code VARCHAR(100) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_identity_skills_category ON identity.skills (category_id);
CREATE INDEX idx_identity_skills_name_trgm ON identity.skills USING GIN (name gin_trgm_ops);

-- 10. User Skills (Section 3.2)
CREATE TABLE identity.user_skills (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    skill_id UUID NOT NULL REFERENCES identity.skills(id),
    proficiency VARCHAR(30) NOT NULL DEFAULT 'intermediate'
        CHECK (proficiency IN ('beginner', 'intermediate', 'advanced', 'expert')),
    experience_years NUMERIC(4,1) CHECK (experience_years >= 0),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    verified_by UUID REFERENCES identity.users(id),
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (user_id, skill_id)
);

CREATE INDEX idx_identity_user_skills_skill ON identity.user_skills (skill_id, proficiency);

-- 11. User Qualifications (Section 3.2)
CREATE TABLE identity.user_qualifications (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    qualification VARCHAR(180) NOT NULL,
    field_of_study VARCHAR(180),
    institution_name VARCHAR(255) NOT NULL,
    institution_organisation_id UUID,
    completion_year SMALLINT CHECK (completion_year BETWEEN 1940 AND 2100),
    grade_or_score VARCHAR(50),
    certificate_file_id UUID REFERENCES platform.files(id),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_identity_qualifications_user ON identity.user_qualifications (user_id);

-- 12. User Experiences (Section 3.2)
CREATE TABLE identity.user_experiences (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    organisation_id UUID,
    organisation_name VARCHAR(255),
    title VARCHAR(180) NOT NULL,
    experience_type VARCHAR(40) NOT NULL DEFAULT 'employment'
        CHECK (experience_type IN ('employment', 'volunteering', 'internship', 'fellowship', 'self_employed', 'community_service')),
    description TEXT,
    start_date DATE,
    end_date DATE,
    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date)
);

CREATE INDEX idx_identity_experiences_user ON identity.user_experiences (user_id);

-- 13. User Interests (Section 3.1)
CREATE TABLE identity.user_interests (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    topic_code VARCHAR(80) NOT NULL,
    topic_name VARCHAR(150) NOT NULL,
    interest_level VARCHAR(30) DEFAULT 'interested'
        CHECK (interest_level IN ('casual', 'interested', 'committed', 'specialist')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (user_id, topic_code)
);

-- 14. User Availability (Section 3.1)
CREATE TABLE identity.user_availability (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    availability_type VARCHAR(40) NOT NULL
        CHECK (availability_type IN ('volunteering', 'mission_execution', 'mentoring', 'fieldwork', 'advisory', 'employment')),
    hours_per_week NUMERIC(5,1) CHECK (hours_per_week >= 0 AND hours_per_week <= 168),
    preferred_mode VARCHAR(30) DEFAULT 'hybrid'
        CHECK (preferred_mode IN ('on_site', 'remote', 'hybrid')),
    days_of_week SMALLINT[],
    available_from DATE,
    available_until DATE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_identity_availability_user ON identity.user_availability (user_id) WHERE is_active = TRUE;

-- 15. User Preferences (Section 3.1)
CREATE TABLE identity.user_preferences (
    user_id UUID PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
    notification_preferences JSONB NOT NULL DEFAULT '{}'::JSONB,
    privacy_preferences JSONB NOT NULL DEFAULT '{}'::JSONB,
    accessibility_preferences JSONB NOT NULL DEFAULT '{}'::JSONB,
    app_preferences JSONB NOT NULL DEFAULT '{}'::JSONB,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 16. User Emergency Contacts (Strictly governed, Section 3.1)
CREATE TABLE identity.user_emergency_contacts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    contact_name VARCHAR(150) NOT NULL,
    relationship VARCHAR(60) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    alternate_phone VARCHAR(20),
    email VARCHAR(255),
    purpose VARCHAR(150) NOT NULL DEFAULT 'field_safety',
    consent_recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_identity_emergency_user ON identity.user_emergency_contacts (user_id);
