-- ============================================================================
-- LokSangam OS - 07: Missions Schema (Central Collaboration Engine)
-- Section 8: Common mission structure shared across all development domains.
-- ============================================================================

-- 1. Mission Types (Section 8.1)
CREATE TABLE missions.mission_types (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    workflow_complexity VARCHAR(30) NOT NULL DEFAULT 'standard'
        CHECK (workflow_complexity IN ('lightweight', 'standard', 'formal_public')),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Mission Domains (Agriculture, Civic, Green, Health, Education, Enterprise, Media — Sec 8.1)
CREATE TABLE missions.mission_domains (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    local_brand_name VARCHAR(120),
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    display_order INTEGER NOT NULL DEFAULT 100
);

-- 3. Configurable Mission Status Catalogue & Workflow Transitions (Section 8.2 & 21.4)
CREATE TABLE missions.mission_statuses (
    code VARCHAR(40) PRIMARY KEY,
    label VARCHAR(100) NOT NULL,
    phase_order SMALLINT NOT NULL,
    is_terminal BOOLEAN NOT NULL DEFAULT FALSE,
    description TEXT
);

CREATE TABLE missions.mission_status_transitions (
    from_status VARCHAR(40) NOT NULL REFERENCES missions.mission_statuses(code),
    to_status VARCHAR(40) NOT NULL REFERENCES missions.mission_statuses(code),
    workflow_complexity VARCHAR(30) NOT NULL DEFAULT 'standard',
    requires_approval BOOLEAN NOT NULL DEFAULT FALSE,
    required_permission_code VARCHAR(150),

    PRIMARY KEY (from_status, to_status, workflow_complexity)
);

-- 4. Main Missions Table (Section 8.3)
CREATE TABLE missions.missions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-MSN'),

    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE,

    description TEXT,
    objectives TEXT,

    mission_type_id UUID REFERENCES missions.mission_types(id),
    primary_domain_id UUID REFERENCES missions.mission_domains(id),

    created_by UUID NOT NULL REFERENCES identity.users(id),
    updated_by UUID REFERENCES identity.users(id),

    lead_organisation_id UUID REFERENCES organisations.organisations(id),
    primary_community_id UUID REFERENCES communities.communities(id),
    geographic_scope_id UUID REFERENCES geography.administrative_units(id),

    status VARCHAR(40) NOT NULL DEFAULT 'draft' REFERENCES missions.mission_statuses(code),
    visibility VARCHAR(30) NOT NULL DEFAULT 'public'
        CHECK (visibility IN ('public', 'platform', 'community', 'organisation', 'private')),

    start_date DATE,
    target_end_date DATE,
    completed_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_missions_discovery ON missions.missions (status, primary_domain_id, created_at) WHERE deleted_at IS NULL;
CREATE INDEX idx_missions_geo ON missions.missions (geographic_scope_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_missions_title_trgm ON missions.missions USING GIN (title gin_trgm_ops);

-- 5. Mission-Domain M:N Assignments (Section 8.1)
CREATE TABLE missions.mission_domain_assignments (
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    domain_id UUID NOT NULL REFERENCES missions.mission_domains(id),
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (mission_id, domain_id)
);

-- 6. Mission Owners (Transferable / shared ownership — Section 8.1 & 8.3 note)
CREATE TABLE missions.mission_owners (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    owner_user_id UUID REFERENCES identity.users(id),
    owner_organisation_id UUID REFERENCES organisations.organisations(id),
    owner_community_id UUID REFERENCES communities.communities(id),
    ownership_role VARCHAR(40) NOT NULL DEFAULT 'primary_owner'
        CHECK (ownership_role IN ('primary_owner', 'co_owner', 'steward', 'sponsor_owner')),
    is_current BOOLEAN NOT NULL DEFAULT TRUE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    transferred_at TIMESTAMPTZ,

    CHECK (owner_user_id IS NOT NULL OR owner_organisation_id IS NOT NULL OR owner_community_id IS NOT NULL)
);

CREATE INDEX idx_mission_owners_mission ON missions.mission_owners (mission_id) WHERE is_current = TRUE;

-- 7. Participating Communities (Typed M:N — Section 8.1)
CREATE TABLE missions.mission_communities (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    community_id UUID NOT NULL REFERENCES communities.communities(id),
    participation_role VARCHAR(60) NOT NULL DEFAULT 'beneficiary_community',
    validation_status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (validation_status IN ('pending', 'validated', 'declined')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (mission_id, community_id)
);

-- 8. Partner Organisations (Typed M:N — Section 8.1)
CREATE TABLE missions.mission_organisations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    partner_role VARCHAR(60) NOT NULL DEFAULT 'implementing_partner',
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('invited', 'active', 'completed', 'withdrawn')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (mission_id, organisation_id)
);

-- 9. Mission Participants (Section 8.4 — with explicit non-null CHECK)
CREATE TABLE missions.mission_participants (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),

    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,

    user_id UUID REFERENCES identity.users(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    community_id UUID REFERENCES communities.communities(id),

    participation_role VARCHAR(80),
    contribution_type VARCHAR(80),

    status VARCHAR(30) NOT NULL DEFAULT 'invited'
        CHECK (status IN ('invited', 'applied', 'active', 'completed', 'declined', 'removed')),

    joined_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (user_id IS NOT NULL OR organisation_id IS NOT NULL OR community_id IS NOT NULL)
);

CREATE INDEX idx_mission_participants_user ON missions.mission_participants (mission_id, user_id);
CREATE INDEX idx_mission_participants_org ON missions.mission_participants (mission_id, organisation_id) WHERE organisation_id IS NOT NULL;

-- 10. Requirement Types (Section 8.5)
CREATE TABLE missions.requirement_types (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    description TEXT
);

-- 11. Mission Requirements (Powers intelligent matching — Section 8.5)
CREATE TABLE missions.mission_requirements (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    requirement_type_id UUID NOT NULL REFERENCES missions.requirement_types(id),
    title VARCHAR(200) NOT NULL,
    description TEXT,
    quantity_required NUMERIC(14,2) DEFAULT 1,
    quantity_fulfilled NUMERIC(14,2) NOT NULL DEFAULT 0,
    unit VARCHAR(40),
    priority VARCHAR(20) NOT NULL DEFAULT 'medium'
        CHECK (priority IN ('low', 'medium', 'high', 'critical')),
    needed_by_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'partially_fulfilled', 'fulfilled', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_mission_requirements_open ON missions.mission_requirements (mission_id, status);

-- 12. Required Skills (Section 8.5)
CREATE TABLE missions.requirement_skills (
    requirement_id UUID NOT NULL REFERENCES missions.mission_requirements(id) ON DELETE CASCADE,
    skill_id UUID NOT NULL REFERENCES identity.skills(id),
    minimum_proficiency VARCHAR(30) DEFAULT 'intermediate'
        CHECK (minimum_proficiency IN ('beginner', 'intermediate', 'advanced', 'expert')),
    headcount INTEGER NOT NULL DEFAULT 1 CHECK (headcount > 0),

    PRIMARY KEY (requirement_id, skill_id)
);

-- 13. Required Equipment / Material Resources (Section 8.5)
CREATE TABLE missions.requirement_resources (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    requirement_id UUID NOT NULL REFERENCES missions.mission_requirements(id) ON DELETE CASCADE,
    resource_name VARCHAR(180) NOT NULL,
    category VARCHAR(80),
    specifications TEXT,
    quantity NUMERIC(12,2) NOT NULL DEFAULT 1,
    unit VARCHAR(40),
    estimated_unit_cost_inr NUMERIC(14,2)
);

-- 14. Required Funding (Section 8.5)
CREATE TABLE missions.requirement_funding (
    requirement_id UUID PRIMARY KEY REFERENCES missions.mission_requirements(id) ON DELETE CASCADE,
    amount_required NUMERIC(16,2) NOT NULL CHECK (amount_required > 0),
    amount_committed NUMERIC(16,2) NOT NULL DEFAULT 0,
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    budget_head VARCHAR(100),
    purpose TEXT
);

-- 15. Mission Milestones (Section 8.1)
CREATE TABLE missions.mission_milestones (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    sequence_no INTEGER NOT NULL DEFAULT 1,
    target_date DATE,
    achieved_at TIMESTAMPTZ,
    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'in_progress', 'submitted', 'achieved', 'verified', 'missed')),
    verification_required BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 16. Mission Tasks (Section 8.1)
CREATE TABLE missions.mission_tasks (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    parent_task_id UUID REFERENCES missions.mission_tasks(id),
    milestone_id UUID REFERENCES missions.mission_milestones(id),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    priority VARCHAR(20) NOT NULL DEFAULT 'medium'
        CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    status VARCHAR(30) NOT NULL DEFAULT 'todo'
        CHECK (status IN ('todo', 'in_progress', 'blocked', 'in_review', 'completed', 'cancelled')),
    estimated_hours NUMERIC(7,2),
    due_date DATE,
    completed_at TIMESTAMPTZ,
    created_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_mission_tasks_lookup ON missions.mission_tasks (mission_id, status, due_date);

-- 17. Task Assignments (Section 8.1)
CREATE TABLE missions.mission_assignments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    task_id UUID NOT NULL REFERENCES missions.mission_tasks(id) ON DELETE CASCADE,
    assignee_user_id UUID REFERENCES identity.users(id),
    assignee_organisation_id UUID REFERENCES organisations.organisations(id),
    assigned_by UUID REFERENCES identity.users(id),
    role_in_task VARCHAR(60) DEFAULT 'assignee',
    status VARCHAR(30) NOT NULL DEFAULT 'assigned'
        CHECK (status IN ('assigned', 'accepted', 'in_progress', 'completed', 'reassigned')),
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ,

    CHECK (assignee_user_id IS NOT NULL OR assignee_organisation_id IS NOT NULL)
);

-- 18. Progress Updates (Section 8.1)
CREATE TABLE missions.mission_updates (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    author_user_id UUID NOT NULL REFERENCES identity.users(id),
    update_type VARCHAR(40) NOT NULL DEFAULT 'progress'
        CHECK (update_type IN ('progress', 'blocker', 'milestone', 'announcement', 'field_note')),
    title VARCHAR(200),
    body TEXT NOT NULL,
    progress_percent SMALLINT CHECK (progress_percent BETWEEN 0 AND 100),
    visibility VARCHAR(30) NOT NULL DEFAULT 'public'
        CHECK (visibility IN ('public', 'participants', 'internal')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 19. Mission Evidence (Distinct verification levels 1..5 per Section 15.2)
CREATE TABLE missions.mission_evidence (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    task_id UUID REFERENCES missions.mission_tasks(id),
    milestone_id UUID REFERENCES missions.mission_milestones(id),
    submitted_by UUID NOT NULL REFERENCES identity.users(id),
    evidence_type VARCHAR(40) NOT NULL
        CHECK (evidence_type IN ('photo', 'video', 'document', 'report', 'measurement', 'geo_log', 'attendance_sheet')),
    file_id UUID REFERENCES platform.files(id),
    caption TEXT,
    captured_at TIMESTAMPTZ,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    verification_level SMALLINT NOT NULL DEFAULT 1 CHECK (verification_level BETWEEN 1 AND 5),
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('submitted', 'community_reviewed', 'expert_checked', 'institution_approved', 'independently_verified', 'rejected')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_mission_evidence_mission ON missions.mission_evidence (mission_id, status);

-- 20. Mission Approvals (Section 8.1)
CREATE TABLE missions.mission_approvals (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    approval_stage VARCHAR(60) NOT NULL,
    approver_user_id UUID REFERENCES identity.users(id),
    approver_organisation_id UUID REFERENCES organisations.organisations(id),
    decision VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (decision IN ('pending', 'approved', 'rejected', 'changes_requested')),
    comments TEXT,
    decided_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 21. Mission Contributions (Time, skills, funds, equipment — Section 8.1)
CREATE TABLE missions.mission_contributions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    contributor_user_id UUID REFERENCES identity.users(id),
    contributor_organisation_id UUID REFERENCES organisations.organisations(id),
    contributor_community_id UUID REFERENCES communities.communities(id),
    contribution_type VARCHAR(40) NOT NULL
        CHECK (contribution_type IN ('time', 'skill', 'funds', 'equipment', 'material', 'space', 'data')),
    hours_logged NUMERIC(8,2),
    quantity NUMERIC(14,2),
    unit VARCHAR(40),
    monetary_value_inr NUMERIC(16,2),
    description TEXT,
    verified_by UUID REFERENCES identity.users(id),
    verified_at TIMESTAMPTZ,
    contributed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (contributor_user_id IS NOT NULL OR contributor_organisation_id IS NOT NULL OR contributor_community_id IS NOT NULL)
);

-- 22. Mission Outcomes (Section 8.1)
CREATE TABLE missions.mission_outcomes (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    outcome_title VARCHAR(200) NOT NULL,
    description TEXT,
    metric_name VARCHAR(120),
    baseline_value NUMERIC(16,4),
    achieved_value NUMERIC(16,4),
    unit VARCHAR(40),
    verification_status VARCHAR(30) NOT NULL DEFAULT 'reported'
        CHECK (verification_status IN ('reported', 'community_validated', 'verified', 'disputed')),
    verified_by UUID REFERENCES identity.users(id),
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 23. Mission Reviews (Section 8.1)
CREATE TABLE missions.mission_reviews (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    reviewer_user_id UUID NOT NULL REFERENCES identity.users(id),
    reviewer_type VARCHAR(40) NOT NULL
        CHECK (reviewer_type IN ('community', 'expert', 'beneficiary', 'peer', 'institutional')),
    rating SMALLINT CHECK (rating BETWEEN 1 AND 5),
    feedback TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 24. Mission Comments (Section 8.1)
CREATE TABLE missions.mission_comments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    parent_comment_id UUID REFERENCES missions.mission_comments(id),
    author_user_id UUID NOT NULL REFERENCES identity.users(id),
    body TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);
