-- ============================================================================
-- LokSangam OS - 12: Partnerships Schema (Multi-Party, MoUs & CSR)
-- Section 13: Supports multi-organisation & community collaborations.
-- ============================================================================

-- 1. Partnership Types (Section 13.1 & 13.2)
CREATE TABLE partnerships.partnership_types (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT
);

-- 2. Main Partnerships Record (Section 13.2)
CREATE TABLE partnerships.partnerships (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    public_code VARCHAR(40) UNIQUE NOT NULL DEFAULT platform.next_public_code('JAN-PRT'),
    title VARCHAR(240) NOT NULL,
    slug VARCHAR(240) UNIQUE,
    partnership_type_id UUID REFERENCES partnerships.partnership_types(id),
    summary TEXT,
    objectives TEXT,
    start_date DATE,
    end_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'proposed'
        CHECK (status IN ('draft', 'proposed', 'negotiating', 'active', 'paused', 'completed', 'terminated')),
    created_by UUID REFERENCES identity.users(id),
    updated_by UUID REFERENCES identity.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ
);

-- 3. Participating Parties (Supports N organisations/communities — Sec 13.2)
CREATE TABLE partnerships.partnership_parties (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    partnership_id UUID NOT NULL REFERENCES partnerships.partnerships(id) ON DELETE CASCADE,
    organisation_id UUID REFERENCES organisations.organisations(id),
    community_id UUID REFERENCES communities.communities(id),
    party_role VARCHAR(60) NOT NULL
        CHECK (party_role IN ('lead_partner', 'implementing_partner', 'csr_partner', 'funding_sponsor', 'academic_partner', 'government_partner', 'technical_partner', 'media_partner', 'community_partner', 'research_partner')),
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('invited', 'pending_approval', 'active', 'withdrawn', 'completed')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (organisation_id IS NOT NULL OR community_id IS NOT NULL)
);

CREATE INDEX idx_partnerships_parties_org ON partnerships.partnership_parties (organisation_id) WHERE organisation_id IS NOT NULL;
CREATE INDEX idx_partnerships_parties_comm ON partnerships.partnership_parties (community_id) WHERE community_id IS NOT NULL;

-- 4. Relationship Contacts (Section 13.2)
CREATE TABLE partnerships.partnership_contacts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    partnership_id UUID NOT NULL REFERENCES partnerships.partnerships(id) ON DELETE CASCADE,
    party_id UUID REFERENCES partnerships.partnership_parties(id) ON DELETE CASCADE,
    user_id UUID REFERENCES identity.users(id),
    contact_name VARCHAR(150) NOT NULL,
    role_title VARCHAR(120),
    email VARCHAR(255),
    phone VARCHAR(20),
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. MoUs and Agreements (Section 13.2)
CREATE TABLE partnerships.partnership_agreements (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    partnership_id UUID NOT NULL REFERENCES partnerships.partnerships(id) ON DELETE CASCADE,
    agreement_type VARCHAR(50) NOT NULL
        CHECK (agreement_type IN ('mou', 'grant_agreement', 'csr_agreement', 'sla', 'nda', 'letter_of_intent', 'tripartite_agreement')),
    reference_number VARCHAR(120),
    title VARCHAR(240) NOT NULL,
    effective_date DATE,
    expiry_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'draft'
        CHECK (status IN ('draft', 'under_legal_review', 'signed', 'active', 'expired', 'terminated')),
    file_id UUID REFERENCES platform.files(id),
    signed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Supporting Documents (Section 13.2)
CREATE TABLE partnerships.partnership_documents (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    partnership_id UUID NOT NULL REFERENCES partnerships.partnerships(id) ON DELETE CASCADE,
    agreement_id UUID REFERENCES partnerships.partnership_agreements(id),
    document_type VARCHAR(60) NOT NULL,
    title VARCHAR(200) NOT NULL,
    file_id UUID NOT NULL REFERENCES platform.files(id),
    uploaded_by UUID REFERENCES identity.users(id),
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Linked Missions (M:N — Section 13.2)
CREATE TABLE partnerships.partnership_missions (
    partnership_id UUID NOT NULL REFERENCES partnerships.partnerships(id) ON DELETE CASCADE,
    mission_id UUID NOT NULL REFERENCES missions.missions(id) ON DELETE CASCADE,
    relationship_role VARCHAR(60) DEFAULT 'supported_mission',
    linked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    PRIMARY KEY (partnership_id, mission_id)
);

-- 8. Committed Contributions (Section 13.2)
CREATE TABLE partnerships.partnership_contributions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    partnership_id UUID NOT NULL REFERENCES partnerships.partnerships(id) ON DELETE CASCADE,
    party_id UUID NOT NULL REFERENCES partnerships.partnership_parties(id) ON DELETE CASCADE,
    contribution_type VARCHAR(50) NOT NULL
        CHECK (contribution_type IN ('funding', 'equipment', 'expertise', 'training', 'infrastructure', 'market_access', 'media_reach')),
    description TEXT NOT NULL,
    committed_amount_inr NUMERIC(16,2),
    in_kind_value_inr NUMERIC(16,2),
    due_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'committed'
        CHECK (status IN ('committed', 'in_progress', 'fulfilled', 'overdue', 'waived')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. Partnership Milestones (Section 13.2)
CREATE TABLE partnerships.partnership_milestones (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    partnership_id UUID NOT NULL REFERENCES partnerships.partnerships(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    target_date DATE,
    achieved_at TIMESTAMPTZ,
    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'in_progress', 'achieved', 'delayed', 'waived'))
);

-- 10. Partnership Reviews (Section 13.2)
CREATE TABLE partnerships.partnership_reviews (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    partnership_id UUID NOT NULL REFERENCES partnerships.partnerships(id) ON DELETE CASCADE,
    reviewer_user_id UUID NOT NULL REFERENCES identity.users(id),
    review_period VARCHAR(60),
    rating SMALLINT CHECK (rating BETWEEN 1 AND 5),
    summary TEXT,
    reviewed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 11. CSR Programmes (Section 13.2)
CREATE TABLE partnerships.csr_programmes (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    corporate_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    title VARCHAR(240) NOT NULL,
    financial_year VARCHAR(15) NOT NULL,
    schedule_vii_category VARCHAR(150),
    total_budget_inr NUMERIC(16,2) CHECK (total_budget_inr >= 0),
    target_unit_id UUID REFERENCES geography.administrative_units(id),
    description TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'open'
        CHECK (status IN ('draft', 'open', 'closed', 'completed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 12. CSR Proposals (Section 13.2)
CREATE TABLE partnerships.csr_proposals (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    csr_programme_id UUID NOT NULL REFERENCES partnerships.csr_programmes(id) ON DELETE CASCADE,
    proposing_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    mission_id UUID REFERENCES missions.missions(id),
    title VARCHAR(240) NOT NULL,
    requested_amount_inr NUMERIC(16,2) NOT NULL CHECK (requested_amount_inr > 0),
    summary TEXT,
    proposal_file_id UUID REFERENCES platform.files(id),
    status VARCHAR(30) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('draft', 'submitted', 'shortlisted', 'approved', 'rejected', 'withdrawn')),
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    decided_at TIMESTAMPTZ
);

-- 13. CSR Allocations (Section 13.2)
CREATE TABLE partnerships.csr_allocations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    csr_programme_id UUID NOT NULL REFERENCES partnerships.csr_programmes(id),
    csr_proposal_id UUID REFERENCES partnerships.csr_proposals(id),
    partnership_id UUID REFERENCES partnerships.partnerships(id),
    mission_id UUID REFERENCES missions.missions(id),
    recipient_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    allocated_amount_inr NUMERIC(16,2) NOT NULL CHECK (allocated_amount_inr > 0),
    allocation_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'approved'
        CHECK (status IN ('approved', 'partially_disbursed', 'fully_disbursed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 14. Joint Institutional Programmes (Section 13.2)
CREATE TABLE partnerships.institutional_programmes (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    partnership_id UUID REFERENCES partnerships.partnerships(id),
    host_organisation_id UUID NOT NULL REFERENCES organisations.organisations(id),
    title VARCHAR(240) NOT NULL,
    programme_category VARCHAR(80) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
