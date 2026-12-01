-- ============================================================================
-- LokSangam OS - 06: Communities Schema
-- Section 6: Informal & geographic collectives separate from legal organisations.
-- ============================================================================

-- 1. Community Type Catalogue (Section 6.1 & 6.2)
CREATE TABLE communities.community_types (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    parent_type_id UUID REFERENCES communities.community_types(id),
    category VARCHAR(40) NOT NULL
        CHECK (category IN ('geographic', 'interest', 'professional', 'mission')),
    code VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Main Communities Table (Section 6.2)
CREATE TABLE communities.communities (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-COM'),
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE,
    primary_type_id UUID REFERENCES communities.community_types(id),
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'inactive', 'archived')),
    visibility VARCHAR(30) NOT NULL DEFAULT 'public'
        CHECK (visibility IN ('public', 'platform', 'members_only', 'restricted')),
    is_formally_registered BOOLEAN NOT NULL DEFAULT FALSE,
    linked_organisation_id UUID REFERENCES organisations.organisations(id),
    formed_on DATE,
    created_by UUID REFERENCES identity.users(id),
    updated_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_communities_status_vis ON communities.communities (status, visibility) WHERE deleted_at IS NULL;
CREATE INDEX idx_communities_name_trgm ON communities.communities USING GIN (name gin_trgm_ops);

-- 3. Multiple Classifications (M:N, Section 6.2)
CREATE TABLE communities.community_type_assignments (
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    community_type_id UUID NOT NULL REFERENCES communities.community_types(id),
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (community_id, community_type_id)
);

-- 4. Community Profiles (Section 6.2)
CREATE TABLE communities.community_profiles (
    community_id UUID PRIMARY KEY REFERENCES communities.communities(id) ON DELETE CASCADE,
    tagline VARCHAR(255),
    description TEXT,
    identity_heritage TEXT,
    objectives TEXT,
    cultural_context TEXT,
    primary_language_id UUID REFERENCES platform.languages(id),
    cover_file_id UUID REFERENCES platform.files(id),
    emblem_file_id UUID REFERENCES platform.files(id),
    estimated_member_count INTEGER,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Community Memberships (Individual Users, Section 6.3)
CREATE TABLE communities.community_memberships (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),

    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,

    membership_type VARCHAR(50),
    role_label VARCHAR(100),
    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'active', 'suspended', 'former', 'rejected')),

    joined_at TIMESTAMPTZ,
    left_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (community_id, user_id)
);

CREATE INDEX idx_comm_memberships_comm ON communities.community_memberships (community_id, status);
CREATE INDEX idx_comm_memberships_user ON communities.community_memberships (user_id, status);

-- 6. Community-Organisation Relationships (Explicitly required in Section 6.3)
CREATE TABLE communities.community_organisation_relationships (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id) ON DELETE CASCADE,
    relationship_type VARCHAR(50) NOT NULL
        CHECK (relationship_type IN ('member', 'partner', 'facilitator', 'sponsor', 'host', 'promoter', 'academic_partner')),
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'ended', 'suspended')),
    started_at DATE,
    ended_at DATE,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (community_id, organisation_id, relationship_type)
);

-- 7. Community-to-Community Relationships (Section 6.2)
CREATE TABLE communities.community_relationships (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    source_community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    target_community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    relationship_type VARCHAR(50) NOT NULL
        CHECK (relationship_type IN ('parent', 'chapter', 'federation', 'affiliated', 'partner', 'neighbour')),
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'ended')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (source_community_id <> target_community_id),
    UNIQUE (source_community_id, target_community_id, relationship_type)
);

-- 8. Community Leadership History (Section 6.2)
CREATE TABLE communities.community_leadership (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES identity.users(id),
    leadership_title VARCHAR(120) NOT NULL,
    selection_method VARCHAR(60),
    term_start DATE,
    term_end DATE,
    is_current BOOLEAN NOT NULL DEFAULT TRUE,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_comm_leadership_current ON communities.community_leadership (community_id) WHERE is_current = TRUE;

-- 9. Community Locations (Section 6.2)
CREATE TABLE communities.community_locations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    administrative_unit_id UUID NOT NULL REFERENCES geography.administrative_units(id),
    location_role VARCHAR(40) NOT NULL DEFAULT 'primary'
        CHECK (location_role IN ('primary', 'operational', 'catchment', 'origin')),
    locality_description TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (community_id, administrative_unit_id, location_role)
);

CREATE INDEX idx_comm_locations_unit ON communities.community_locations (administrative_unit_id);
CREATE INDEX idx_comm_locations_earth
    ON communities.community_locations
    USING GIST (ll_to_earth(latitude, longitude))
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

-- 10. Community Capabilities (Section 6.2)
CREATE TABLE communities.community_capabilities (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    skill_id UUID REFERENCES identity.skills(id),
    capability_type VARCHAR(40) NOT NULL DEFAULT 'skill'
        CHECK (capability_type IN ('skill', 'craft', 'resource', 'infrastructure', 'traditional_knowledge')),
    title VARCHAR(180) NOT NULL,
    description TEXT,
    available_capacity VARCHAR(120),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 11. Community Needs (Section 6.2 — linked_mission_id FK attached after missions)
CREATE TABLE communities.community_needs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    need_category VARCHAR(60) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    priority VARCHAR(20) NOT NULL DEFAULT 'medium'
        CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    estimated_beneficiaries INTEGER,
    status VARCHAR(30) NOT NULL DEFAULT 'identified'
        CHECK (status IN ('identified', 'validated', 'mission_planned', 'in_progress', 'addressed', 'deferred')),
    reported_by UUID REFERENCES identity.users(id),
    verified_by UUID REFERENCES identity.users(id),
    linked_mission_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 12. Community Events & Local Meetings (Section 6.2)
CREATE TABLE communities.community_events (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    platform_event_id UUID,
    title VARCHAR(200) NOT NULL,
    meeting_type VARCHAR(50) NOT NULL DEFAULT 'community_meeting',
    scheduled_at TIMESTAMPTZ NOT NULL,
    venue VARCHAR(255),
    summary TEXT,
    attendance_count INTEGER,
    minutes_file_id UUID REFERENCES platform.files(id),
    created_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 13. Shared Community Resources (Section 6.2)
CREATE TABLE communities.community_resources (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    resource_type VARCHAR(60) NOT NULL,
    name VARCHAR(180) NOT NULL,
    description TEXT,
    quantity NUMERIC(12,2),
    unit VARCHAR(40),
    condition_status VARCHAR(30) DEFAULT 'good',
    governance_rules TEXT,
    is_shared BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 14. Community Consultations (Section 6.2)
CREATE TABLE communities.community_consultations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    topic VARCHAR(180),
    consultation_date DATE NOT NULL,
    facilitator_user_id UUID REFERENCES identity.users(id),
    participants_count INTEGER,
    summary TEXT,
    consent_outcome VARCHAR(40)
        CHECK (consent_outcome IN ('approved', 'conditional', 'deferred', 'declined', 'informational')),
    supporting_file_id UUID REFERENCES platform.files(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
