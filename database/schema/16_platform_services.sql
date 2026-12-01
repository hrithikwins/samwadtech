-- ============================================================================
-- LokSangam OS - 16: Platform Services (Events, Comms, Notifications, Localisation, Workflows & Forms)
-- Section 18: Common OS services referenced across all domain modules.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 18.1 EVENTS AND ACTIVITIES (10 tables)
-- ----------------------------------------------------------------------------

CREATE TABLE platform.event_types (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    description TEXT
);

CREATE TABLE platform.events (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-EVT'),
    event_type_id UUID REFERENCES platform.event_types(id),
    title VARCHAR(240) NOT NULL,
    slug VARCHAR(240) UNIQUE,
    description TEXT,
    mission_id UUID REFERENCES missions.missions(id),
    campaign_id UUID REFERENCES media.campaigns(id),
    community_id UUID REFERENCES communities.communities(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    start_at TIMESTAMPTZ NOT NULL,
    end_at TIMESTAMPTZ,
    timezone VARCHAR(60) NOT NULL DEFAULT 'Asia/Kolkata',
    delivery_mode VARCHAR(20) NOT NULL DEFAULT 'in_person'
        CHECK (delivery_mode IN ('in_person', 'virtual', 'hybrid')),
    max_capacity INTEGER,
    visibility VARCHAR(30) NOT NULL DEFAULT 'public'
        CHECK (visibility IN ('public', 'platform', 'community', 'organisation', 'invite_only')),
    status VARCHAR(30) NOT NULL DEFAULT 'scheduled'
        CHECK (status IN ('draft', 'scheduled', 'ongoing', 'completed', 'cancelled', 'postponed')),
    created_by UUID NOT NULL REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_platform_events_time ON platform.events (start_at, status);

CREATE TABLE platform.event_hosts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    event_id UUID NOT NULL REFERENCES platform.events(id) ON DELETE CASCADE,
    organisation_id UUID REFERENCES organisations.organisations(id),
    community_id UUID REFERENCES communities.communities(id),
    user_id UUID REFERENCES identity.users(id),
    host_role VARCHAR(50) NOT NULL DEFAULT 'primary_host',

    CHECK (organisation_id IS NOT NULL OR community_id IS NOT NULL OR user_id IS NOT NULL)
);

CREATE TABLE platform.event_locations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    event_id UUID NOT NULL REFERENCES platform.events(id) ON DELETE CASCADE,
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    venue_name VARCHAR(200),
    address TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    virtual_meeting_url TEXT,
    is_primary BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE INDEX idx_platform_event_loc_lookup ON platform.event_locations (administrative_unit_id, event_id);
CREATE INDEX idx_platform_event_loc_earth
    ON platform.event_locations USING GIST (ll_to_earth(latitude, longitude))
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL;

CREATE TABLE platform.event_sessions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    event_id UUID NOT NULL REFERENCES platform.events(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    start_at TIMESTAMPTZ NOT NULL,
    end_at TIMESTAMPTZ,
    room_or_link VARCHAR(200),
    sequence_no INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE platform.event_speakers (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    event_id UUID NOT NULL REFERENCES platform.events(id) ON DELETE CASCADE,
    session_id UUID REFERENCES platform.event_sessions(id) ON DELETE CASCADE,
    user_id UUID REFERENCES identity.users(id),
    speaker_name VARCHAR(160) NOT NULL,
    speaker_affiliation VARCHAR(200),
    role_label VARCHAR(80) DEFAULT 'speaker'
);

CREATE TABLE platform.event_registrations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    event_id UUID NOT NULL REFERENCES platform.events(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    registration_status VARCHAR(30) NOT NULL DEFAULT 'registered'
        CHECK (registration_status IN ('registered', 'waitlisted', 'confirmed', 'cancelled')),
    registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (event_id, user_id)
);

CREATE TABLE platform.event_attendance (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    event_id UUID NOT NULL REFERENCES platform.events(id) ON DELETE CASCADE,
    session_id UUID REFERENCES platform.event_sessions(id),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    checked_in_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    checked_in_by UUID REFERENCES identity.users(id),
    attendance_method VARCHAR(30) DEFAULT 'manual'
        CHECK (attendance_method IN ('manual', 'qr_code', 'online_join', 'field_register'))
);

CREATE INDEX idx_platform_event_attendance_event ON platform.event_attendance (event_id, checked_in_at);

CREATE TABLE platform.event_resources (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    event_id UUID NOT NULL REFERENCES platform.events(id) ON DELETE CASCADE,
    session_id UUID REFERENCES platform.event_sessions(id),
    title VARCHAR(200) NOT NULL,
    file_id UUID REFERENCES platform.files(id),
    external_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.event_feedback (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    event_id UUID NOT NULL REFERENCES platform.events(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES identity.users(id),
    rating SMALLINT CHECK (rating BETWEEN 1 AND 5),
    comments TEXT,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (event_id, user_id)
);

-- ----------------------------------------------------------------------------
-- 18.2 GROUPS AND COMMUNICATION (12 tables)
-- Distinct privacy/retention separation between stories, private messages & discussions.
-- ----------------------------------------------------------------------------

CREATE TABLE platform.groups (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    name VARCHAR(200) NOT NULL,
    slug VARCHAR(200) UNIQUE,
    group_type VARCHAR(40) NOT NULL DEFAULT 'working_group'
        CHECK (group_type IN ('working_group', 'community_circle', 'mission_team', 'committee', 'cohort', 'regional_chapter')),
    description TEXT,
    community_id UUID REFERENCES communities.communities(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    mission_id UUID REFERENCES missions.missions(id),
    visibility VARCHAR(30) NOT NULL DEFAULT 'members_only'
        CHECK (visibility IN ('public', 'platform', 'members_only', 'private')),
    created_by UUID NOT NULL REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.group_members (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    group_id UUID NOT NULL REFERENCES platform.groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    member_role VARCHAR(30) NOT NULL DEFAULT 'member'
        CHECK (member_role IN ('owner', 'moderator', 'member')),
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('invited', 'active', 'muted', 'left', 'removed')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (group_id, user_id)
);

CREATE TABLE platform.conversations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    conversation_type VARCHAR(30) NOT NULL
        CHECK (conversation_type IN ('direct', 'group', 'mission_channel', 'support')),
    title VARCHAR(200),
    group_id UUID REFERENCES platform.groups(id),
    mission_id UUID REFERENCES missions.missions(id),
    created_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.conversation_participants (
    conversation_id UUID NOT NULL REFERENCES platform.conversations(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    role VARCHAR(30) NOT NULL DEFAULT 'participant',
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    muted_until TIMESTAMPTZ,

    PRIMARY KEY (conversation_id, user_id)
);

CREATE TABLE platform.messages (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    conversation_id UUID NOT NULL REFERENCES platform.conversations(id) ON DELETE CASCADE,
    sender_user_id UUID NOT NULL REFERENCES identity.users(id),
    reply_to_message_id UUID REFERENCES platform.messages(id),
    body TEXT NOT NULL,
    message_type VARCHAR(30) NOT NULL DEFAULT 'text'
        CHECK (message_type IN ('text', 'system', 'attachment_only', 'location')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    edited_at TIMESTAMPTZ,
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_platform_messages_conv_time ON platform.messages (conversation_id, created_at DESC);

CREATE TABLE platform.message_attachments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    message_id UUID NOT NULL REFERENCES platform.messages(id) ON DELETE CASCADE,
    file_id UUID NOT NULL REFERENCES platform.files(id),
    caption TEXT
);

CREATE TABLE platform.message_reads (
    message_id UUID NOT NULL REFERENCES platform.messages(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    read_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (message_id, user_id)
);

CREATE TABLE platform.announcements (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    title VARCHAR(240) NOT NULL,
    body TEXT NOT NULL,
    scope_node_id UUID REFERENCES access.scope_nodes(id),
    author_user_id UUID NOT NULL REFERENCES identity.users(id),
    priority VARCHAR(20) NOT NULL DEFAULT 'normal'
        CHECK (priority IN ('normal', 'important', 'urgent')),
    published_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ
);

CREATE TABLE platform.discussions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    group_id UUID REFERENCES platform.groups(id),
    mission_id UUID REFERENCES missions.missions(id),
    community_id UUID REFERENCES communities.communities(id),
    author_user_id UUID NOT NULL REFERENCES identity.users(id),
    title VARCHAR(240) NOT NULL,
    body TEXT NOT NULL,
    is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
    is_locked BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.discussion_replies (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    discussion_id UUID NOT NULL REFERENCES platform.discussions(id) ON DELETE CASCADE,
    parent_reply_id UUID REFERENCES platform.discussion_replies(id),
    author_user_id UUID NOT NULL REFERENCES identity.users(id),
    body TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE TABLE platform.reactions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    entity_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    entity_id UUID NOT NULL,
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    reaction_type VARCHAR(30) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (entity_type, entity_id, user_id, reaction_type)
);

CREATE TABLE platform.reports (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    reporter_user_id UUID NOT NULL REFERENCES identity.users(id),
    entity_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    entity_id UUID NOT NULL,
    reason_code VARCHAR(60) NOT NULL,
    description TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'triaged', 'resolved', 'dismissed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 18.3 NOTIFICATIONS (6 tables)
-- ----------------------------------------------------------------------------

CREATE TABLE platform.notification_channels (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(40) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE platform.notification_templates (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(100) UNIQUE NOT NULL,
    channel_id UUID NOT NULL REFERENCES platform.notification_channels(id),
    language_id UUID REFERENCES platform.languages(id),
    subject_template TEXT,
    body_template TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.notification_preferences (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    channel_id UUID NOT NULL REFERENCES platform.notification_channels(id),
    event_category VARCHAR(80) NOT NULL,
    is_enabled BOOLEAN NOT NULL DEFAULT TRUE,

    UNIQUE (user_id, channel_id, event_category)
);

CREATE TABLE platform.notifications (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    category VARCHAR(80) NOT NULL,
    title VARCHAR(220) NOT NULL,
    body TEXT NOT NULL,
    action_url TEXT,
    entity_type VARCHAR(60),
    entity_id UUID,
    read_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_platform_notifications_user_unread
    ON platform.notifications (user_id, read_at, created_at DESC);

CREATE TABLE platform.notification_deliveries (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    notification_id UUID NOT NULL REFERENCES platform.notifications(id) ON DELETE CASCADE,
    channel_id UUID NOT NULL REFERENCES platform.notification_channels(id),
    template_id UUID REFERENCES platform.notification_templates(id),
    recipient_address VARCHAR(255),
    status VARCHAR(30) NOT NULL DEFAULT 'queued'
        CHECK (status IN ('queued', 'sent', 'delivered', 'failed', 'bounced')),
    provider_message_id VARCHAR(180),
    error_message TEXT,
    attempted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.device_tokens (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    device_platform VARCHAR(20) NOT NULL CHECK (device_platform IN ('android', 'ios', 'web')),
    token TEXT NOT NULL,
    device_name VARCHAR(150),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    last_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (device_platform, token)
);

-- ----------------------------------------------------------------------------
-- 18.5 LOCALISATION (Remaining 3 tables alongside platform.languages)
-- ----------------------------------------------------------------------------

CREATE TABLE platform.translations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    entity_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    entity_id UUID NOT NULL,
    field_name VARCHAR(80) NOT NULL,
    language_id UUID NOT NULL REFERENCES platform.languages(id),
    translated_text TEXT NOT NULL,
    is_machine_translated BOOLEAN NOT NULL DEFAULT FALSE,
    verified_by UUID REFERENCES identity.users(id),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (entity_type, entity_id, field_name, language_id)
);

CREATE TABLE platform.localised_names (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    entity_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    entity_id UUID NOT NULL,
    language_id UUID NOT NULL REFERENCES platform.languages(id),
    local_name VARCHAR(255) NOT NULL,
    transliteration VARCHAR(255),

    UNIQUE (entity_type, entity_id, language_id)
);

CREATE TABLE platform.localisation_jobs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    entity_type VARCHAR(60) NOT NULL,
    entity_id UUID NOT NULL,
    source_language_id UUID NOT NULL REFERENCES platform.languages(id),
    target_language_id UUID NOT NULL REFERENCES platform.languages(id),
    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'in_progress', 'needs_review', 'completed', 'failed')),
    assigned_to UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 18.6 WORKFLOWS AND FORMS (9 tables)
-- Structured approvals & dynamic intake without replacing core business tables.
-- ----------------------------------------------------------------------------

CREATE TABLE platform.workflow_definitions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(180) NOT NULL,
    target_entity_type VARCHAR(60) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.workflow_versions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    workflow_definition_id UUID NOT NULL REFERENCES platform.workflow_definitions(id) ON DELETE CASCADE,
    version_number INTEGER NOT NULL CHECK (version_number > 0),
    definition_spec JSONB NOT NULL,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (workflow_definition_id, version_number)
);

CREATE TABLE platform.workflow_instances (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    workflow_version_id UUID NOT NULL REFERENCES platform.workflow_versions(id),
    entity_type VARCHAR(60) NOT NULL,
    entity_id UUID NOT NULL,
    current_step_code VARCHAR(80),
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'completed', 'cancelled', 'rejected', 'paused')),
    started_by UUID REFERENCES identity.users(id),
    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

CREATE TABLE platform.workflow_steps (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    workflow_version_id UUID NOT NULL REFERENCES platform.workflow_versions(id) ON DELETE CASCADE,
    step_code VARCHAR(80) NOT NULL,
    step_name VARCHAR(150) NOT NULL,
    step_order INTEGER NOT NULL,
    assigned_role_id UUID REFERENCES access.roles(id),
    sla_hours INTEGER,

    UNIQUE (workflow_version_id, step_code)
);

CREATE TABLE platform.workflow_actions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    workflow_instance_id UUID NOT NULL REFERENCES platform.workflow_instances(id) ON DELETE CASCADE,
    step_id UUID REFERENCES platform.workflow_steps(id),
    actor_user_id UUID NOT NULL REFERENCES identity.users(id),
    action_name VARCHAR(60) NOT NULL,
    from_step_code VARCHAR(80),
    to_step_code VARCHAR(80),
    comments TEXT,
    acted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.form_definitions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(80) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    target_entity_type VARCHAR(60),
    description TEXT,
    version INTEGER NOT NULL DEFAULT 1,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.form_fields (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    form_definition_id UUID NOT NULL REFERENCES platform.form_definitions(id) ON DELETE CASCADE,
    field_key VARCHAR(80) NOT NULL,
    label VARCHAR(200) NOT NULL,
    field_type VARCHAR(40) NOT NULL
        CHECK (field_type IN ('text', 'textarea', 'number', 'date', 'select', 'multi_select', 'boolean', 'file', 'location', 'email', 'phone')),
    is_required BOOLEAN NOT NULL DEFAULT FALSE,
    options_json JSONB,
    validation_rules JSONB,
    display_order INTEGER NOT NULL DEFAULT 1,

    UNIQUE (form_definition_id, field_key)
);

CREATE TABLE platform.form_submissions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    form_definition_id UUID NOT NULL REFERENCES platform.form_definitions(id),
    submitted_by UUID NOT NULL REFERENCES identity.users(id),
    entity_type VARCHAR(60),
    entity_id UUID,
    workflow_instance_id UUID REFERENCES platform.workflow_instances(id),
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('draft', 'submitted', 'under_review', 'approved', 'rejected')),
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE platform.form_answers (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    submission_id UUID NOT NULL REFERENCES platform.form_submissions(id) ON DELETE CASCADE,
    field_id UUID NOT NULL REFERENCES platform.form_fields(id),
    answer_text TEXT,
    answer_json JSONB,
    file_id UUID REFERENCES platform.files(id),

    UNIQUE (submission_id, field_id)
);
