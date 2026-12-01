-- 0002_organization_relationships.sql
-- Additive migration for Membership Engine relationships

-- Core membership link between users and organizations (mandirs/trusts)
CREATE TABLE IF NOT EXISTS user_organization_memberships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    org_id UUID NOT NULL, -- Relates to temple_core(slug) or institutional_governance(id)
    org_type VARCHAR(50) NOT NULL, -- 'MANDIR', 'TRUST', 'GURUKUL'
    role_status VARCHAR(50) DEFAULT 'PENDING', -- 'PENDING', 'ACTIVE', 'ALUMNI'
    role_name VARCHAR(100),
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, org_id)
);

-- Volunteer specific relationships
CREATE TABLE IF NOT EXISTS user_volunteer_relationships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    org_id UUID NOT NULL,
    status VARCHAR(50) DEFAULT 'ACTIVE',
    total_hours INTEGER DEFAULT 0,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Follower relationships for notifications/bookmarks
CREATE TABLE IF NOT EXISTS user_followed_organizations (
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    org_id UUID NOT NULL,
    followed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, org_id)
);
