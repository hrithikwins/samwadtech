-- ============================================================================
-- LokSangam OS - 01: Platform Core (Languages, Files, Outbox, Settings)
-- Created early so identity, organisations, geography, missions and domain
-- modules can hold real foreign keys to languages and digital file records.
-- ============================================================================

-- 1. Languages (Section 18.5)
CREATE TABLE platform.languages (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    iso_639_1 VARCHAR(10),
    iso_639_3 VARCHAR(10),
    code VARCHAR(20) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    native_name VARCHAR(100) NOT NULL,
    script VARCHAR(50),
    is_rtl BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    display_order INTEGER NOT NULL DEFAULT 100,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE platform.languages IS 'Global language catalogue supporting English, Hindi and regional/tribal languages.';

-- 2. System Settings (Section 1)
CREATE TABLE platform.system_settings (
    key VARCHAR(120) PRIMARY KEY,
    value_json JSONB NOT NULL DEFAULT '{}'::JSONB,
    category VARCHAR(60) NOT NULL DEFAULT 'general',
    description TEXT,
    is_public BOOLEAN NOT NULL DEFAULT FALSE,
    updated_by UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Controlled Polymorphic Entity Registry (Section 26.3)
CREATE TABLE platform.polymorphic_entity_registry (
    entity_type VARCHAR(60) PRIMARY KEY,
    schema_name VARCHAR(60) NOT NULL,
    table_name VARCHAR(80) NOT NULL,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE platform.polymorphic_entity_registry IS 'Controlled mapping table enumerating valid entity_type values for genuinely cross-cutting polymorphic attachments.';

-- 4. Transactional Outbox Events (Section 23.1)
CREATE TABLE platform.outbox_events (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    aggregate_type VARCHAR(80) NOT NULL,
    aggregate_id UUID NOT NULL,
    event_name VARCHAR(150) NOT NULL,
    event_version SMALLINT NOT NULL DEFAULT 1,
    payload JSONB NOT NULL,
    metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
    status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'processing', 'published', 'failed', 'dead_letter')),
    retry_count INTEGER NOT NULL DEFAULT 0,
    next_retry_at TIMESTAMPTZ,
    published_at TIMESTAMPTZ,
    last_error TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_platform_outbox_pending
    ON platform.outbox_events (status, next_retry_at, created_at)
    WHERE status IN ('pending', 'failed');

CREATE INDEX idx_platform_outbox_aggregate
    ON platform.outbox_events (aggregate_type, aggregate_id);

-- 5. File Categories (Section 18.4)
CREATE TABLE platform.file_categories (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    code VARCHAR(60) UNIQUE NOT NULL,
    name VARCHAR(120) NOT NULL,
    description TEXT,
    allowed_mime_types TEXT[],
    max_size_bytes BIGINT,
    default_visibility VARCHAR(30) NOT NULL DEFAULT 'private'
        CHECK (default_visibility IN ('public', 'authenticated', 'scoped', 'private', 'restricted')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Files (Object storage metadata — never raw binary blobs, Section 18.4)
CREATE TABLE platform.files (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    category_id UUID REFERENCES platform.file_categories(id),
    storage_provider VARCHAR(40) NOT NULL DEFAULT 'do_spaces',
    bucket VARCHAR(120) NOT NULL,
    object_key TEXT NOT NULL,
    original_filename VARCHAR(255) NOT NULL,
    mime_type VARCHAR(150) NOT NULL,
    size_bytes BIGINT NOT NULL CHECK (size_bytes >= 0),
    checksum_sha256 VARCHAR(64),
    cdn_path TEXT,
    visibility VARCHAR(30) NOT NULL DEFAULT 'private'
        CHECK (visibility IN ('public', 'authenticated', 'scoped', 'private', 'restricted')),
    scan_status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (scan_status IN ('pending', 'clean', 'quarantined', 'skipped')),
    uploaded_by UUID,
    metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    deleted_at TIMESTAMPTZ,

    UNIQUE (bucket, object_key)
);

CREATE INDEX idx_platform_files_uploaded_by ON platform.files (uploaded_by);
CREATE INDEX idx_platform_files_category ON platform.files (category_id);

-- 7. File Versions (Section 18.4)
CREATE TABLE platform.file_versions (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    file_id UUID NOT NULL REFERENCES platform.files(id) ON DELETE CASCADE,
    version_number INTEGER NOT NULL CHECK (version_number > 0),
    object_key TEXT NOT NULL,
    size_bytes BIGINT NOT NULL CHECK (size_bytes >= 0),
    checksum_sha256 VARCHAR(64),
    uploaded_by UUID,
    change_note TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (file_id, version_number)
);

-- 8. File Links (Section 18.4)
CREATE TABLE platform.file_links (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    file_id UUID NOT NULL REFERENCES platform.files(id) ON DELETE CASCADE,
    entity_type VARCHAR(60) NOT NULL REFERENCES platform.polymorphic_entity_registry(entity_type),
    entity_id UUID NOT NULL,
    link_role VARCHAR(60) NOT NULL DEFAULT 'attachment',
    linked_by UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    UNIQUE (file_id, entity_type, entity_id, link_role)
);

CREATE INDEX idx_platform_file_links_entity ON platform.file_links (entity_type, entity_id);

-- 9. File Access Policies (Section 18.4)
CREATE TABLE platform.file_access_policies (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    file_id UUID NOT NULL REFERENCES platform.files(id) ON DELETE CASCADE,
    principal_type VARCHAR(30) NOT NULL
        CHECK (principal_type IN ('user', 'role', 'organisation', 'community', 'scope')),
    principal_id UUID NOT NULL,
    can_view BOOLEAN NOT NULL DEFAULT TRUE,
    can_download BOOLEAN NOT NULL DEFAULT TRUE,
    can_manage BOOLEAN NOT NULL DEFAULT FALSE,
    expires_at TIMESTAMPTZ,
    created_by UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 10. File Processing Jobs (Section 18.4)
CREATE TABLE platform.file_processing_jobs (
    id UUID PRIMARY KEY DEFAULT platform.uuid_generate_v7(),
    file_id UUID NOT NULL REFERENCES platform.files(id) ON DELETE CASCADE,
    job_type VARCHAR(50) NOT NULL
        CHECK (job_type IN ('thumbnail', 'transcode', 'ocr', 'virus_scan', 'watermark', 'compression')),
    status VARCHAR(30) NOT NULL DEFAULT 'queued'
        CHECK (status IN ('queued', 'processing', 'completed', 'failed')),
    output_file_id UUID REFERENCES platform.files(id),
    result_metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
    error_message TEXT,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
