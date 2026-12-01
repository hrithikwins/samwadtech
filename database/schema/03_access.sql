-- ============================================================================
-- LokSangam OS - 03: Access Schema (Hierarchical Scoped RBAC & ABAC Policies)
-- Section 4: Roles, subroles, permissions, scopes, delegations, SoD rules.
-- ============================================================================

-- 1. Role Families (Section 4.3)
CREATE TABLE access.role_families (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    name VARCHAR(100) NOT NULL,
    code VARCHAR(80) UNIQUE NOT NULL,
    description TEXT,
    display_order INTEGER NOT NULL DEFAULT 100,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Roles & Subroles (Section 4.3)
CREATE TABLE access.roles (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    family_id UUID REFERENCES access.role_families(id),
    parent_role_id UUID REFERENCES access.roles(id),

    code VARCHAR(100) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    typical_scope_type VARCHAR(50),

    is_system_role BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_access_roles_family ON access.roles (family_id);
CREATE INDEX idx_access_roles_parent ON access.roles (parent_role_id);

-- 3. Atomic Permissions (Section 4.3 & 4.5)
CREATE TABLE access.permissions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(150) UNIQUE NOT NULL,
    resource VARCHAR(100) NOT NULL,
    action VARCHAR(50) NOT NULL,
    description TEXT,
    is_sensitive BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (resource, action)
);

-- 4. Role-Permission Mapping (Section 4.3)
CREATE TABLE access.role_permissions (
    role_id UUID NOT NULL REFERENCES access.roles(id) ON DELETE CASCADE,
    permission_id UUID NOT NULL REFERENCES access.permissions(id) ON DELETE CASCADE,
    granted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    granted_by UUID REFERENCES identity.users(id),

    PRIMARY KEY (role_id, permission_id)
);

-- 5. Universal Scope Nodes (Section 4.4)
CREATE TABLE access.scope_nodes (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    scope_type VARCHAR(50) NOT NULL
        CHECK (scope_type IN (
            'platform', 'state', 'division', 'district', 'subdivision',
            'block', 'gram_panchayat', 'village', 'urban_local_body', 'ward',
            'organisation', 'community', 'mission', 'institution', 'programme', 'campaign'
        )),
    resource_id UUID NOT NULL,
    parent_scope_id UUID REFERENCES access.scope_nodes(id),
    label VARCHAR(200),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (scope_type, resource_id)
);

CREATE INDEX idx_access_scope_nodes_parent ON access.scope_nodes (parent_scope_id);

-- 6. Scope Hierarchy Closure Table (Section 4.3)
CREATE TABLE access.scope_hierarchy (
    ancestor_scope_id UUID NOT NULL REFERENCES access.scope_nodes(id) ON DELETE CASCADE,
    descendant_scope_id UUID NOT NULL REFERENCES access.scope_nodes(id) ON DELETE CASCADE,
    depth INTEGER NOT NULL CHECK (depth >= 0),

    PRIMARY KEY (ancestor_scope_id, descendant_scope_id)
);

CREATE INDEX idx_access_scope_hierarchy_descendant ON access.scope_hierarchy (descendant_scope_id);

-- 7. Scoped User Role Assignments (Section 4.4)
CREATE TABLE access.user_role_assignments (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),

    user_id UUID NOT NULL REFERENCES identity.users(id) ON DELETE CASCADE,
    role_id UUID NOT NULL REFERENCES access.roles(id),
    scope_id UUID NOT NULL REFERENCES access.scope_nodes(id),

    assigned_by UUID REFERENCES identity.users(id),
    valid_from TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    valid_until TIMESTAMPTZ,

    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'suspended', 'expired', 'revoked')),
    revoked_at TIMESTAMPTZ,
    revoked_by UUID REFERENCES identity.users(id),
    revocation_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (valid_until IS NULL OR valid_until >= valid_from)
);

CREATE INDEX idx_access_assignments_lookup
    ON access.user_role_assignments (user_id, scope_id, status);
CREATE INDEX idx_access_assignments_role_scope
    ON access.user_role_assignments (role_id, scope_id)
    WHERE status = 'active';
CREATE UNIQUE INDEX uq_access_active_user_role_scope
    ON access.user_role_assignments (user_id, role_id, scope_id)
    WHERE status = 'active';

-- 8. Temporary Role Delegations (Section 4.3)
CREATE TABLE access.role_delegations (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    source_assignment_id UUID NOT NULL REFERENCES access.user_role_assignments(id),
    delegator_user_id UUID NOT NULL REFERENCES identity.users(id),
    delegate_user_id UUID NOT NULL REFERENCES identity.users(id),
    role_id UUID NOT NULL REFERENCES access.roles(id),
    scope_id UUID NOT NULL REFERENCES access.scope_nodes(id),
    reason TEXT NOT NULL,
    valid_from TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    valid_until TIMESTAMPTZ NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'expired', 'revoked')),
    revoked_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (delegator_user_id <> delegate_user_id),
    CHECK (valid_until > valid_from)
);

CREATE INDEX idx_access_delegations_delegate ON access.role_delegations (delegate_user_id, status);

-- 9. Attribute-Based Access Policies (Section 4.3 & 4.5)
CREATE TABLE access.access_policies (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(120) UNIQUE NOT NULL,
    name VARCHAR(180) NOT NULL,
    description TEXT,
    resource VARCHAR(100) NOT NULL,
    action VARCHAR(50) NOT NULL,
    effect VARCHAR(20) NOT NULL DEFAULT 'allow' CHECK (effect IN ('allow', 'deny')),
    policy_type VARCHAR(40) NOT NULL DEFAULT 'abac'
        CHECK (policy_type IN ('abac', 'separation_of_duty', 'visibility', 'time_window', 'consent_required')),
    conditions JSONB NOT NULL DEFAULT '{}'::JSONB,
    priority INTEGER NOT NULL DEFAULT 100,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 10. Separation-of-Duty Conflict Rules (Section 4.1 & 4.5)
CREATE TABLE access.role_conflicts (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    role_a_id UUID NOT NULL REFERENCES access.roles(id) ON DELETE CASCADE,
    role_b_id UUID NOT NULL REFERENCES access.roles(id) ON DELETE CASCADE,
    conflict_scope VARCHAR(30) NOT NULL DEFAULT 'same_scope'
        CHECK (conflict_scope IN ('global', 'same_scope', 'same_mission', 'same_organisation')),
    enforcement_mode VARCHAR(30) NOT NULL DEFAULT 'block'
        CHECK (enforcement_mode IN ('block', 'require_override_approval', 'audit_alert')),
    rationale TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (role_a_id <> role_b_id),
    UNIQUE (role_a_id, role_b_id, conflict_scope)
);
