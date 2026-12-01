-- Table for tracking users following organizations (not full membership)
CREATE TABLE IF NOT EXISTS organization_followers (
    user_id UUID NOT NULL REFERENCES dharma_users(id) ON DELETE CASCADE,
    org_id VARCHAR(100) NOT NULL,
    followed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, org_id)
);
