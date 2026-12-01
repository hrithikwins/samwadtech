-- Table for broader user-organization relationships
CREATE TABLE IF NOT EXISTS organization_relationships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    org_id VARCHAR(100) NOT NULL, -- References temple_core(slug) or institutional_governance(id)
    org_type VARCHAR(50) NOT NULL, -- 'TEMPLE', 'ASHRAM', 'TRUST', etc.
    relationship_type VARCHAR(50) NOT NULL, -- 'MEMBER', 'VOLUNTEER', 'STUDENT', 'DONOR', etc.
    specific_role VARCHAR(100), -- 'ACHARYA', 'TRUSTEE', etc.
    status VARCHAR(50) DEFAULT 'ACTIVE', -- 'PENDING', 'ACTIVE', 'INACTIVE', etc.
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, org_id, relationship_type)
);
