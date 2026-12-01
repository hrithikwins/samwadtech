-- ============================================================================
-- LokSangam OS - 15: Intelligence Schema (AI Layer, Matching Engine & Impact)
-- Section 16: Reads domain data to generate suggestions & verified impact metrics.
-- ============================================================================

-- 1. AI Models & Prompts (Section 16.1)
CREATE TABLE intelligence.ai_models (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    provider VARCHAR(60) NOT NULL,
    model_name VARCHAR(120) NOT NULL,
    model_version VARCHAR(60),
    capability VARCHAR(60) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (provider, model_name, model_version)
);

CREATE TABLE intelligence.ai_prompts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(100) NOT NULL,
    version VARCHAR(30) NOT NULL,
    system_prompt TEXT NOT NULL,
    user_prompt_template TEXT NOT NULL,
    model_id UUID REFERENCES intelligence.ai_models(id),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (code, version)
);

-- 2. AI Jobs, Inputs & Outputs (Stores references, not raw PII — Sec 16.1)
CREATE TABLE intelligence.ai_jobs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    job_type VARCHAR(60) NOT NULL,
    model_id UUID REFERENCES intelligence.ai_models(id),
    prompt_id UUID REFERENCES intelligence.ai_prompts(id),
    requested_by UUID REFERENCES identity.users(id),
    status VARCHAR(30) NOT NULL DEFAULT 'queued'
        CHECK (status IN ('queued', 'running', 'completed', 'failed', 'cancelled')),
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    error_message TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_intel_ai_jobs_status ON intelligence.ai_jobs (status, created_at);

CREATE TABLE intelligence.ai_job_inputs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    ai_job_id UUID NOT NULL REFERENCES intelligence.ai_jobs(id) ON DELETE CASCADE,
    source_schema VARCHAR(60) NOT NULL,
    source_table VARCHAR(80) NOT NULL,
    source_id UUID NOT NULL,
    input_summary TEXT
);

CREATE TABLE intelligence.ai_job_outputs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    ai_job_id UUID NOT NULL REFERENCES intelligence.ai_jobs(id) ON DELETE CASCADE,
    output_type VARCHAR(60) NOT NULL,
    target_schema VARCHAR(60),
    target_table VARCHAR(80),
    target_id UUID,
    structured_output JSONB NOT NULL DEFAULT '{}'::JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE intelligence.ai_evaluations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    ai_job_id UUID NOT NULL REFERENCES intelligence.ai_jobs(id) ON DELETE CASCADE,
    evaluator_user_id UUID REFERENCES identity.users(id),
    accuracy_score NUMERIC(4,3) CHECK (accuracy_score BETWEEN 0 AND 1),
    relevance_score NUMERIC(4,3) CHECK (relevance_score BETWEEN 0 AND 1),
    safety_passed BOOLEAN NOT NULL DEFAULT TRUE,
    notes TEXT,
    evaluated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE intelligence.ai_recommendations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    ai_job_id UUID REFERENCES intelligence.ai_jobs(id),
    target_user_id UUID REFERENCES identity.users(id),
    target_organisation_id UUID REFERENCES organisations.organisations(id),
    recommended_entity_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    recommended_entity_id UUID NOT NULL,
    score NUMERIC(5,4),
    rationale TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'suggested'
        CHECK (status IN ('suggested', 'viewed', 'accepted', 'dismissed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Matching Engine (Human-in-the-loop approvals — Section 16.2)
CREATE TABLE intelligence.matching_requests (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    requirement_id UUID REFERENCES missions.mission_requirements(id),
    requested_by UUID REFERENCES identity.users(id),
    criteria JSONB NOT NULL DEFAULT '{}'::JSONB,
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'matched', 'closed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE intelligence.matching_results (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    matching_request_id UUID NOT NULL REFERENCES intelligence.matching_requests(id) ON DELETE CASCADE,
    candidate_type VARCHAR(40) NOT NULL
        CHECK (candidate_type IN ('user', 'organisation', 'community', 'enterprise', 'mentor', 'supplier')),
    candidate_id UUID NOT NULL,
    match_score NUMERIC(5,4) NOT NULL CHECK (match_score BETWEEN 0 AND 1),
    score_breakdown JSONB NOT NULL DEFAULT '{}'::JSONB,
    status VARCHAR(30) NOT NULL DEFAULT 'suggested'
        CHECK (status IN ('suggested', 'approved_for_invite', 'invited', 'accepted', 'declined', 'rejected')),
    approved_by_user_id UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_intel_matching_results_req ON intelligence.matching_results (matching_request_id, match_score DESC);

CREATE TABLE intelligence.matching_feedback (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    matching_result_id UUID NOT NULL REFERENCES intelligence.matching_results(id) ON DELETE CASCADE,
    reviewer_user_id UUID NOT NULL REFERENCES identity.users(id),
    was_useful BOOLEAN NOT NULL,
    outcome_status VARCHAR(40),
    feedback_notes TEXT,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Document Extraction, Translation & Report Jobs (Section 16.1)
CREATE TABLE intelligence.document_extractions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    ai_job_id UUID REFERENCES intelligence.ai_jobs(id),
    file_id UUID NOT NULL REFERENCES platform.files(id),
    extraction_schema VARCHAR(80) NOT NULL,
    extracted_fields JSONB NOT NULL DEFAULT '{}'::JSONB,
    confidence_score NUMERIC(4,3),
    verified_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE intelligence.translation_jobs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    ai_job_id UUID REFERENCES intelligence.ai_jobs(id),
    source_language_id UUID NOT NULL REFERENCES platform.languages(id),
    target_language_id UUID NOT NULL REFERENCES platform.languages(id),
    source_entity_type VARCHAR(60) NOT NULL,
    source_entity_id UUID NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'queued'
        CHECK (status IN ('queued', 'processing', 'completed', 'needs_human_review', 'failed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE intelligence.report_generation_jobs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    ai_job_id UUID REFERENCES intelligence.ai_jobs(id),
    report_type VARCHAR(80) NOT NULL,
    scope_node_id UUID REFERENCES access.scope_nodes(id),
    period_start DATE,
    period_end DATE,
    output_file_id UUID REFERENCES platform.files(id),
    status VARCHAR(30) NOT NULL DEFAULT 'queued',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 16.3 IMPACT ANALYTICS
-- Standardised unit, collection method, reporting period, source & verification.
-- ----------------------------------------------------------------------------

CREATE TABLE intelligence.indicator_categories (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    description TEXT
);

CREATE TABLE intelligence.impact_indicators (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    category_id UUID NOT NULL REFERENCES intelligence.indicator_categories(id),
    code VARCHAR(80) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    unit VARCHAR(50) NOT NULL,
    collection_method VARCHAR(120) NOT NULL,
    reporting_period VARCHAR(40) NOT NULL DEFAULT 'monthly'
        CHECK (reporting_period IN ('event', 'weekly', 'monthly', 'quarterly', 'annual', 'mission_end')),
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE intelligence.impact_targets (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    indicator_id UUID NOT NULL REFERENCES intelligence.impact_indicators(id),
    mission_id UUID REFERENCES missions.missions(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    community_id UUID REFERENCES communities.communities(id),
    target_value NUMERIC(18,4) NOT NULL,
    target_date DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE intelligence.impact_measurements (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    indicator_id UUID NOT NULL REFERENCES intelligence.impact_indicators(id),
    mission_id UUID REFERENCES missions.missions(id),
    community_id UUID REFERENCES communities.communities(id),
    administrative_unit_id UUID REFERENCES geography.administrative_units(id),
    measured_value NUMERIC(18,4) NOT NULL,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    source_system VARCHAR(80) NOT NULL DEFAULT 'platform_manual',
    verification_status VARCHAR(30) NOT NULL DEFAULT 'reported'
        CHECK (verification_status IN ('reported', 'community_validated', 'verified', 'disputed')),
    recorded_by UUID REFERENCES identity.users(id),
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (period_end >= period_start)
);

CREATE INDEX idx_intel_impact_meas_lookup ON intelligence.impact_measurements (indicator_id, mission_id, period_start);

CREATE TABLE intelligence.impact_evidence (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    measurement_id UUID NOT NULL REFERENCES intelligence.impact_measurements(id) ON DELETE CASCADE,
    file_id UUID REFERENCES platform.files(id),
    mission_evidence_id UUID REFERENCES missions.mission_evidence(id),
    notes TEXT,

    CHECK (file_id IS NOT NULL OR mission_evidence_id IS NOT NULL)
);

CREATE TABLE intelligence.impact_verifications (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    measurement_id UUID NOT NULL REFERENCES intelligence.impact_measurements(id) ON DELETE CASCADE,
    verified_by UUID NOT NULL REFERENCES identity.users(id),
    verification_status VARCHAR(30) NOT NULL
        CHECK (verification_status IN ('verified', 'partially_verified', 'rejected', 'needs_recheck')),
    notes TEXT,
    verified_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE intelligence.impact_reports (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    title VARCHAR(240) NOT NULL,
    scope_node_id UUID REFERENCES access.scope_nodes(id),
    mission_id UUID REFERENCES missions.missions(id),
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    summary_metrics JSONB NOT NULL DEFAULT '{}'::JSONB,
    file_id UUID REFERENCES platform.files(id),
    published_at TIMESTAMPTZ
);

CREATE TABLE intelligence.community_impact_snapshots (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    community_id UUID NOT NULL REFERENCES communities.communities(id) ON DELETE CASCADE,
    snapshot_period VARCHAR(30) NOT NULL CHECK (snapshot_period IN ('monthly', 'quarterly', 'annual')),
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    metrics JSONB NOT NULL DEFAULT '{}'::JSONB,
    computed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (community_id, snapshot_period, period_start)
);

CREATE TABLE intelligence.district_impact_snapshots (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    district_unit_id UUID NOT NULL REFERENCES geography.administrative_units(id) ON DELETE CASCADE,
    snapshot_period VARCHAR(30) NOT NULL CHECK (snapshot_period IN ('monthly', 'quarterly', 'annual')),
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    metrics JSONB NOT NULL DEFAULT '{}'::JSONB,
    computed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (district_unit_id, snapshot_period, period_start)
);
