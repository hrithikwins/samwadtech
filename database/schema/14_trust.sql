-- ============================================================================
-- LokSangam OS - 14: Trust Schema (Verification, Consent, Audit & Knowledge Gov)
-- Section 15: Reliability, accountability, responsible data handling &
-- tribal/community knowledge governance.
-- ============================================================================

-- 1. Verification Types (Section 15.1)
CREATE TABLE trust.verification_types (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    target_kind VARCHAR(40) NOT NULL
        CHECK (target_kind IN ('person', 'organisation', 'document', 'role', 'mission', 'evidence', 'enterprise')),
    name VARCHAR(150) NOT NULL,
    description TEXT,
    validity_days INTEGER
);

-- 2. Verification Requests (Section 15.1)
CREATE TABLE trust.verification_requests (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    verification_type_id UUID NOT NULL REFERENCES trust.verification_types(id),
    subject_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    subject_id UUID NOT NULL,
    requested_by UUID NOT NULL REFERENCES identity.users(id),
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('submitted', 'in_review', 'more_info_required', 'approved', 'rejected', 'expired')),
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    resolved_at TIMESTAMPTZ
);

CREATE INDEX idx_trust_verif_subject ON trust.verification_requests (subject_type, subject_id);

-- 3. Verification Checks (Section 15.1)
CREATE TABLE trust.verification_checks (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    verification_request_id UUID NOT NULL REFERENCES trust.verification_requests(id) ON DELETE CASCADE,
    check_name VARCHAR(150) NOT NULL,
    assigned_to UUID REFERENCES identity.users(id),
    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'in_progress', 'passed', 'failed', 'waived')),
    notes TEXT,
    checked_at TIMESTAMPTZ
);

-- 4. Verification Evidence (Section 15.1)
CREATE TABLE trust.verification_evidence (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    verification_request_id UUID NOT NULL REFERENCES trust.verification_requests(id) ON DELETE CASCADE,
    check_id UUID REFERENCES trust.verification_checks(id),
    file_id UUID REFERENCES platform.files(id),
    evidence_summary TEXT,
    submitted_by UUID NOT NULL REFERENCES identity.users(id),
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Verification Decisions (Section 15.1)
CREATE TABLE trust.verification_decisions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    verification_request_id UUID NOT NULL REFERENCES trust.verification_requests(id) ON DELETE CASCADE,
    decided_by UUID NOT NULL REFERENCES identity.users(id),
    decision VARCHAR(30) NOT NULL
        CHECK (decision IN ('approved', 'rejected', 'more_info_required', 'revoked')),
    reason TEXT,
    valid_until TIMESTAMPTZ,
    decided_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Consent Types (Section 15.1)
CREATE TABLE trust.consent_types (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    purpose_description TEXT NOT NULL,
    is_revocable BOOLEAN NOT NULL DEFAULT TRUE,
    version VARCHAR(30) NOT NULL DEFAULT '1.0',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Consent Records (Section 15.1)
CREATE TABLE trust.consent_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    consent_type_id UUID NOT NULL REFERENCES trust.consent_types(id),
    user_id UUID REFERENCES identity.users(id),
    community_id UUID REFERENCES communities.communities(id),
    organisation_id UUID REFERENCES organisations.organisations(id),
    granted_by_user_id UUID NOT NULL REFERENCES identity.users(id),
    legal_basis VARCHAR(80) NOT NULL DEFAULT 'explicit_consent',
    scope_description TEXT,
    granted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ,
    status VARCHAR(30) NOT NULL DEFAULT 'granted'
        CHECK (status IN ('granted', 'withdrawn', 'expired')),

    CHECK (user_id IS NOT NULL OR community_id IS NOT NULL OR organisation_id IS NOT NULL)
);

CREATE INDEX idx_trust_consent_user ON trust.consent_records (user_id, consent_type_id, status);

-- 8. Consent Withdrawals (Section 15.1)
CREATE TABLE trust.consent_withdrawals (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    consent_record_id UUID NOT NULL REFERENCES trust.consent_records(id),
    withdrawn_by UUID NOT NULL REFERENCES identity.users(id),
    reason TEXT,
    withdrawn_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. Sensitive Data Access Logs (Append-only — Section 15.1)
CREATE TABLE trust.data_access_logs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    actor_user_id UUID REFERENCES identity.users(id),
    resource_schema VARCHAR(60) NOT NULL,
    resource_table VARCHAR(80) NOT NULL,
    resource_id UUID,
    access_purpose VARCHAR(150) NOT NULL,
    ip_address INET,
    user_agent TEXT,
    accessed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_trust_data_access_time ON trust.data_access_logs (accessed_at);
CREATE INDEX idx_trust_data_access_actor ON trust.data_access_logs (actor_user_id, accessed_at);

-- 10. System Audit Logs (Append-only — Section 15.1 & 21.6)
CREATE TABLE trust.audit_logs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    actor_user_id UUID REFERENCES identity.users(id),
    action VARCHAR(60) NOT NULL,
    schema_name VARCHAR(60) NOT NULL,
    table_name VARCHAR(80) NOT NULL,
    record_id UUID,
    old_values JSONB,
    new_values JSONB,
    approval_id UUID,
    evidence_id UUID,
    request_id VARCHAR(100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_trust_audit_logs_time ON trust.audit_logs (created_at);
CREATE INDEX idx_trust_audit_logs_record ON trust.audit_logs (schema_name, table_name, record_id);

-- 11. Approval Workflows, Steps & Records (Section 15.1)
CREATE TABLE trust.approval_workflows (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(180) NOT NULL,
    target_entity_type VARCHAR(60) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE trust.approval_steps (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    workflow_id UUID NOT NULL REFERENCES trust.approval_workflows(id) ON DELETE CASCADE,
    step_order SMALLINT NOT NULL CHECK (step_order > 0),
    step_name VARCHAR(150) NOT NULL,
    required_role_id UUID REFERENCES access.roles(id),
    require_distinct_actor BOOLEAN NOT NULL DEFAULT TRUE,

    UNIQUE (workflow_id, step_order)
);

CREATE TABLE trust.approval_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    workflow_id UUID NOT NULL REFERENCES trust.approval_workflows(id),
    step_id UUID REFERENCES trust.approval_steps(id),
    entity_type VARCHAR(60) NOT NULL,
    entity_id UUID NOT NULL,
    actor_user_id UUID NOT NULL REFERENCES identity.users(id),
    decision VARCHAR(30) NOT NULL
        CHECK (decision IN ('approved', 'rejected', 'changes_requested', 'delegated')),
    comments TEXT,
    decided_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 12. Data Retention Policies & Deletion Requests (Section 15.1)
CREATE TABLE trust.data_retention_policies (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    policy_code VARCHAR(80) UNIQUE NOT NULL,
    schema_name VARCHAR(60) NOT NULL,
    table_name VARCHAR(80) NOT NULL,
    retention_days INTEGER NOT NULL CHECK (retention_days > 0),
    disposal_action VARCHAR(30) NOT NULL
        CHECK (disposal_action IN ('anonymise', 'soft_delete', 'hard_delete', 'archive')),
    legal_basis TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE trust.data_deletion_requests (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    user_id UUID NOT NULL REFERENCES identity.users(id),
    requested_by UUID NOT NULL REFERENCES identity.users(id),
    scope VARCHAR(80) NOT NULL DEFAULT 'personal_profile',
    reason TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('submitted', 'in_review', 'approved', 'completed', 'rejected_legal_hold')),
    requested_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

-- 13. Security & Privacy Incidents (Section 15.1)
CREATE TABLE trust.incident_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    incident_code VARCHAR(50) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-INC'),
    severity VARCHAR(20) NOT NULL CHECK (severity IN ('low', 'medium', 'high', 'critical')),
    category VARCHAR(60) NOT NULL,
    title VARCHAR(220) NOT NULL,
    description TEXT NOT NULL,
    reported_by UUID REFERENCES identity.users(id),
    assigned_to UUID REFERENCES identity.users(id),
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'investigating', 'mitigated', 'resolved', 'closed')),
    occurred_at TIMESTAMPTZ,
    resolved_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 14. Moderation Reports & Actions (Section 15.1)
CREATE TABLE trust.moderation_reports (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    reported_by UUID NOT NULL REFERENCES identity.users(id),
    target_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    target_id UUID NOT NULL,
    reason_category VARCHAR(60) NOT NULL,
    details TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'in_review', 'resolved', 'dismissed')),
    reported_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE trust.moderation_actions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    report_id UUID NOT NULL REFERENCES trust.moderation_reports(id) ON DELETE CASCADE,
    moderator_user_id UUID NOT NULL REFERENCES identity.users(id),
    action_taken VARCHAR(50) NOT NULL
        CHECK (action_taken IN ('no_action', 'warning', 'content_hidden', 'content_removed', 'account_suspended', 'escalated')),
    rationale TEXT NOT NULL,
    acted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 15.3 COMMUNITY KNOWLEDGE GOVERNANCE (Tribal & Cultural Knowledge Protection)
-- ----------------------------------------------------------------------------

CREATE TABLE trust.knowledge_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-KNW'),
    title VARCHAR(240) NOT NULL,
    knowledge_domain VARCHAR(80) NOT NULL,
    summary TEXT,
    content_reference TEXT,
    file_id UUID REFERENCES platform.files(id),
    cultural_sensitivity VARCHAR(30) NOT NULL DEFAULT 'community_only'
        CHECK (cultural_sensitivity IN ('public', 'community_only', 'restricted', 'sacred_elder_only')),
    created_by UUID NOT NULL REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE trust.knowledge_subjects (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    knowledge_record_id UUID NOT NULL REFERENCES trust.knowledge_records(id) ON DELETE CASCADE,
    community_id UUID REFERENCES communities.communities(id),
    contributor_user_id UUID REFERENCES identity.users(id),
    relationship_role VARCHAR(60) NOT NULL DEFAULT 'custodian',

    CHECK (community_id IS NOT NULL OR contributor_user_id IS NOT NULL)
);

CREATE TABLE trust.knowledge_access_policies (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    knowledge_record_id UUID NOT NULL REFERENCES trust.knowledge_records(id) ON DELETE CASCADE,
    access_level VARCHAR(40) NOT NULL
        CHECK (access_level IN ('public', 'authenticated', 'community_members', 'authorised_researchers', 'custodian_elders_only')),
    allowed_community_id UUID REFERENCES communities.communities(id),
    allowed_role_id UUID REFERENCES access.roles(id),
    requires_community_approval BOOLEAN NOT NULL DEFAULT TRUE,
    policy_notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE trust.knowledge_usage_permissions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    knowledge_record_id UUID NOT NULL REFERENCES trust.knowledge_records(id) ON DELETE CASCADE,
    usage_type VARCHAR(50) NOT NULL
        CHECK (usage_type IN ('community_preservation', 'education', 'non_commercial_research', 'public_publication', 'commercial_use', 'ai_model_training')),
    is_permitted BOOLEAN NOT NULL DEFAULT FALSE,
    conditions TEXT,
    approved_by_community_id UUID REFERENCES communities.communities(id),

    UNIQUE (knowledge_record_id, usage_type)
);

CREATE TABLE trust.knowledge_attributions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    knowledge_record_id UUID NOT NULL REFERENCES trust.knowledge_records(id) ON DELETE CASCADE,
    community_id UUID REFERENCES communities.communities(id),
    user_id UUID REFERENCES identity.users(id),
    attribution_text VARCHAR(255) NOT NULL,
    attribution_order SMALLINT NOT NULL DEFAULT 1
);

CREATE TABLE trust.knowledge_publication_records (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    knowledge_record_id UUID NOT NULL REFERENCES trust.knowledge_records(id) ON DELETE CASCADE,
    published_channel VARCHAR(80) NOT NULL,
    approved_by UUID NOT NULL REFERENCES identity.users(id),
    consent_record_id UUID REFERENCES trust.consent_records(id),
    published_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    revoked_at TIMESTAMPTZ
);
