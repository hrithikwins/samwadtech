-- ============================================================================
-- LokSangam OS - 11: Media Schema (LokSangam Lok & Ambassador Network)
-- Section 12: Creators, ambassadors, stories, campaigns & granular consent.
-- ============================================================================

-- 1. Creator Profiles (Section 12.2)
CREATE TABLE media.creator_profiles (
    user_id UUID PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
    creator_type VARCHAR(50) NOT NULL
        CHECK (creator_type IN ('video_creator', 'photographer', 'journalist', 'writer', 'folk_artist', 'podcaster', 'multimedia')),
    display_handle VARCHAR(100) UNIQUE,
    bio TEXT,
    primary_language_id UUID REFERENCES platform.languages(id),
    home_unit_id UUID REFERENCES geography.administrative_units(id),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Creator Platform Accounts (Section 12.2)
CREATE TABLE media.creator_platform_accounts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    creator_user_id UUID NOT NULL REFERENCES media.creator_profiles(user_id) ON DELETE CASCADE,
    platform_name VARCHAR(50) NOT NULL
        CHECK (platform_name IN ('instagram', 'youtube', 'facebook', 'x', 'linkedin', 'whatsapp_channel', 'website', 'other')),
    handle VARCHAR(150) NOT NULL,
    profile_url TEXT NOT NULL,
    follower_count INTEGER CHECK (follower_count >= 0),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (creator_user_id, platform_name, handle)
);

-- 3. Ambassador Profiles (Section 12.2)
CREATE TABLE media.ambassador_profiles (
    user_id UUID PRIMARY KEY REFERENCES identity.users(id) ON DELETE CASCADE,
    ambassador_category VARCHAR(50) NOT NULL
        CHECK (ambassador_category IN ('state', 'district', 'cultural', 'youth', 'enterprise', 'agriculture', 'environment', 'education')),
    bio TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'inactive', 'revoked')),
    appointed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Ambassador Applications (Section 12.2)
CREATE TABLE media.ambassador_applications (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    applicant_user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    requested_category VARCHAR(50) NOT NULL,
    requested_unit_id UUID REFERENCES geography.administrative_units(id),
    motivation TEXT NOT NULL,
    portfolio_notes TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('submitted', 'under_review', 'approved', 'rejected', 'withdrawn')),
    reviewed_by UUID REFERENCES identity.users(id),
    reviewed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Campaigns (Section 12.2)
CREATE TABLE media.campaigns (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-CMP'),
    title VARCHAR(220) NOT NULL,
    slug VARCHAR(220) UNIQUE,
    description TEXT,
    lead_organisation_id UUID REFERENCES organisations.organisations(id),
    target_unit_id UUID REFERENCES geography.administrative_units(id),
    start_date DATE,
    end_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'planned'
        CHECK (status IN ('draft', 'planned', 'active', 'completed', 'archived')),
    created_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Ambassador Assignments (Section 12.2)
CREATE TABLE media.ambassador_assignments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    ambassador_user_id UUID NOT NULL REFERENCES media.ambassador_profiles(user_id) ON DELETE CASCADE,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    domain_id UUID REFERENCES missions.mission_domains(id),
    campaign_id UUID REFERENCES media.campaigns(id),
    role_title VARCHAR(150) NOT NULL,
    valid_from DATE NOT NULL DEFAULT CURRENT_DATE,
    valid_until DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'completed', 'revoked')),
    assigned_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Story Categories & Tags (Section 12.2)
CREATE TABLE media.story_categories (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    parent_category_id UUID REFERENCES media.story_categories(id),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    description TEXT
);

CREATE TABLE media.story_tags (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    tag_name VARCHAR(80) UNIQUE NOT NULL,
    slug VARCHAR(80) UNIQUE NOT NULL
);

-- 8. Stories (LokSangam Lok — Section 12.2 & 12.3)
CREATE TABLE media.stories (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-STR'),
    author_user_id UUID NOT NULL REFERENCES identity.users(id),
    category_id UUID REFERENCES media.story_categories(id),
    language_id UUID REFERENCES platform.languages(id),
    primary_unit_id UUID REFERENCES geography.administrative_units(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    enterprise_id UUID REFERENCES enterprise.enterprise_profiles(id),
    campaign_id UUID REFERENCES media.campaigns(id),
    event_id UUID,

    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE,
    summary TEXT,
    body TEXT,

    status VARCHAR(30) NOT NULL DEFAULT 'draft'
        CHECK (status IN ('draft', 'submitted', 'in_review', 'approved', 'published', 'archived', 'taken_down')),
    visibility VARCHAR(30) NOT NULL DEFAULT 'public'
        CHECK (visibility IN ('public', 'platform', 'community', 'private')),
    published_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_media_stories_published ON media.stories (status, published_at) WHERE deleted_at IS NULL;
CREATE INDEX idx_media_stories_title_trgm ON media.stories USING GIN (title gin_trgm_ops);

CREATE TABLE media.story_tag_assignments (
    story_id UUID NOT NULL REFERENCES media.stories(id) ON DELETE CASCADE,
    tag_id UUID NOT NULL REFERENCES media.story_tags(id) ON DELETE CASCADE,

    PRIMARY KEY (story_id, tag_id)
);

-- 9. Story Media (Section 12.2)
CREATE TABLE media.story_media (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    story_id UUID NOT NULL REFERENCES media.stories(id) ON DELETE CASCADE,
    file_id UUID NOT NULL REFERENCES platform.files(id),
    media_type VARCHAR(30) NOT NULL
        CHECK (media_type IN ('photo', 'video', 'audio', 'document', 'cover_image')),
    caption TEXT,
    credit_text VARCHAR(200),
    display_order INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 10. Story Communities & Story Missions Junction Tables (Section 12.2 & 12.3)
CREATE TABLE media.story_communities (
    story_id UUID NOT NULL REFERENCES media.stories(id) ON DELETE CASCADE,
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    relationship_note VARCHAR(120),

    PRIMARY KEY (story_id, community_id)
);

CREATE TABLE media.story_missions (
    story_id UUID NOT NULL REFERENCES media.stories(id) ON DELETE CASCADE,
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    relationship_note VARCHAR(120),

    PRIMARY KEY (story_id, mission_id)
);

-- 11. Content Releases (Distribution history — Section 12.2)
CREATE TABLE media.content_releases (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    story_id UUID NOT NULL REFERENCES media.stories(id) ON DELETE CASCADE,
    release_channel VARCHAR(60) NOT NULL,
    released_by UUID REFERENCES identity.users(id),
    released_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    external_url TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'published'
        CHECK (status IN ('scheduled', 'published', 'retracted'))
);

-- 12. Campaign Participants & Campaign Missions (Section 12.2)
CREATE TABLE media.campaign_participants (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    campaign_id UUID NOT NULL REFERENCES media.campaigns(id) ON DELETE CASCADE,
    user_id UUID REFERENCES identity.users(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    community_id UUID REFERENCES communities.communities(id),
    role VARCHAR(80),
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (user_id IS NOT NULL OR organisation_id IS NOT NULL OR community_id IS NOT NULL)
);

CREATE TABLE media.campaign_missions (
    campaign_id UUID NOT NULL REFERENCES media.campaigns(id) ON DELETE CASCADE,
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,

    PRIMARY KEY (campaign_id, mission_id)
);

-- 13. Content Submissions, Editorial Reviews, Collaborations & Analytics (Sec 12.2)
CREATE TABLE media.content_submissions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    submitted_by UUID NOT NULL REFERENCES identity.users(id),
    campaign_id UUID REFERENCES media.campaigns(id),
    mission_id UUID REFERENCES missions.missions(id),
    story_id UUID REFERENCES media.stories(id),
    title VARCHAR(240) NOT NULL,
    submission_notes TEXT,
    file_id UUID REFERENCES platform.files(id),
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('submitted', 'in_review', 'revision_requested', 'approved', 'rejected')),
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE media.content_reviews (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    submission_id UUID REFERENCES media.content_submissions(id) ON DELETE CASCADE,
    story_id UUID REFERENCES media.stories(id) ON DELETE CASCADE,
    reviewer_user_id UUID NOT NULL REFERENCES identity.users(id),
    decision VARCHAR(30) NOT NULL
        CHECK (decision IN ('approved', 'changes_requested', 'rejected', 'escalated')),
    editorial_notes TEXT,
    reviewed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (submission_id IS NOT NULL OR story_id IS NOT NULL)
);

CREATE TABLE media.creator_collaborations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    campaign_id UUID REFERENCES media.campaigns(id),
    story_id UUID REFERENCES media.stories(id),
    lead_creator_user_id UUID NOT NULL REFERENCES identity.users(id),
    collaborator_user_id UUID NOT NULL REFERENCES identity.users(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    collaboration_role VARCHAR(80) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (lead_creator_user_id <> collaborator_user_id)
);

CREATE TABLE media.content_analytics (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    story_id UUID NOT NULL REFERENCES media.stories(id) ON DELETE CASCADE,
    release_id UUID REFERENCES media.content_releases(id),
    metric_date DATE NOT NULL DEFAULT CURRENT_DATE,
    views_count INTEGER NOT NULL DEFAULT 0,
    shares_count INTEGER NOT NULL DEFAULT 0,
    engagement_count INTEGER NOT NULL DEFAULT 0,
    referral_clicks INTEGER NOT NULL DEFAULT 0,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (story_id, release_id, metric_date)
);

-- ----------------------------------------------------------------------------
-- 12.4 MEDIA CONSENT & TAKEDOWN GOVERNANCE
-- Granular, revocable consent with special safeguards for children & tribal knowledge.
-- ----------------------------------------------------------------------------

CREATE TABLE media.media_releases (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    story_id UUID REFERENCES media.stories(id),
    file_id UUID REFERENCES platform.files(id),
    release_scope VARCHAR(60) NOT NULL DEFAULT 'story_publication',
    cultural_sensitivity_level VARCHAR(30) NOT NULL DEFAULT 'standard'
        CHECK (cultural_sensitivity_level IN ('standard', 'community_sensitive', 'tribal_knowledge', 'sacred_restricted')),
    includes_minors BOOLEAN NOT NULL DEFAULT FALSE,
    recorded_by UUID NOT NULL REFERENCES identity.users(id),
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'partially_revoked', 'revoked')),

    CHECK (story_id IS NOT NULL OR file_id IS NOT NULL)
);

CREATE TABLE media.media_release_subjects (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    media_release_id UUID NOT NULL REFERENCES media.media_releases(id) ON DELETE CASCADE,
    subject_user_id UUID REFERENCES identity.users(id),
    subject_community_id UUID REFERENCES communities.communities(id),
    subject_name VARCHAR(180),
    is_minor BOOLEAN NOT NULL DEFAULT FALSE,
    guardian_name VARCHAR(180),
    guardian_user_id UUID REFERENCES identity.users(id),
    consent_method VARCHAR(50) NOT NULL
        CHECK (consent_method IN ('written_signed', 'digital_consent', 'recorded_verbal', 'community_resolution', 'guardian_signed')),
    consent_evidence_file_id UUID REFERENCES platform.files(id),
    consented_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (NOT is_minor OR guardian_name IS NOT NULL OR guardian_user_id IS NOT NULL)
);

CREATE TABLE media.media_usage_permissions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    media_release_id UUID NOT NULL REFERENCES media.media_releases(id) ON DELETE CASCADE,
    permitted_use VARCHAR(50) NOT NULL
        CHECK (permitted_use IN ('platform_display', 'social_media', 'print_material', 'partner_reporting', 'educational_use', 'commercial_use', 'archival')),
    is_permitted BOOLEAN NOT NULL DEFAULT TRUE,
    expiry_date DATE,
    restrictions TEXT,

    UNIQUE (media_release_id, permitted_use)
);

CREATE TABLE media.media_takedown_requests (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    story_id UUID REFERENCES media.stories(id),
    file_id UUID REFERENCES platform.files(id),
    requested_by_user_id UUID REFERENCES identity.users(id),
    requester_contact VARCHAR(200),
    reason TEXT NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('submitted', 'under_review', 'approved_taken_down', 'rejected')),
    resolved_by UUID REFERENCES identity.users(id),
    requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    resolved_at TIMESTAMPTZ,

    CHECK (story_id IS NOT NULL OR file_id IS NOT NULL)
);
