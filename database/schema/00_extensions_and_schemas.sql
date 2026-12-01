-- ============================================================================
-- LokSangam OS - 00: Extensions, Schemas, UUIDv7 & Core Functions
-- Target: PostgreSQL 12+ (tested on PostgreSQL 12.22 Alpine in community-v6)
-- ============================================================================

-- Extensions (all available in standard PostgreSQL contrib / Alpine)
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS ltree;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE EXTENSION IF NOT EXISTS unaccent;
CREATE EXTENSION IF NOT EXISTS cube;
CREATE EXTENSION IF NOT EXISTS earthdistance;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE EXTENSION IF NOT EXISTS btree_gin;

-- 15 Logical PostgreSQL Schemas (14 Domain/Core Schemas + Shared Platform)
CREATE SCHEMA IF NOT EXISTS platform;
CREATE SCHEMA IF NOT EXISTS identity;
CREATE SCHEMA IF NOT EXISTS access;
CREATE SCHEMA IF NOT EXISTS geography;
CREATE SCHEMA IF NOT EXISTS organisations;
CREATE SCHEMA IF NOT EXISTS communities;
CREATE SCHEMA IF NOT EXISTS missions;
CREATE SCHEMA IF NOT EXISTS domains;
CREATE SCHEMA IF NOT EXISTS education;
CREATE SCHEMA IF NOT EXISTS enterprise;
CREATE SCHEMA IF NOT EXISTS media;
CREATE SCHEMA IF NOT EXISTS partnerships;
CREATE SCHEMA IF NOT EXISTS finance;
CREATE SCHEMA IF NOT EXISTS trust;
CREATE SCHEMA IF NOT EXISTS intelligence;

COMMENT ON SCHEMA platform      IS 'Shared platform infrastructure: events, groups, messaging, notifications, files, localisation, workflows, forms, outbox';
COMMENT ON SCHEMA identity      IS 'Unified user accounts, authentication identities, person profiles, contacts, skills and capabilities';
COMMENT ON SCHEMA access        IS 'Hierarchical RBAC, role families, atomic permissions, universal scope nodes, delegations and access policies';
COMMENT ON SCHEMA geography     IS 'India administrative hierarchy (State to Village/Ward) plus spatial boundaries, points and geo assets';
COMMENT ON SCHEMA organisations IS 'Formal institutions (NGOs, trusts, companies, MSMEs, schools/colleges, FPOs, public bodies) and memberships';
COMMENT ON SCHEMA communities   IS 'Informal and geographic communities (villages, artisan collectives, youth/farmer groups), leadership and needs';
COMMENT ON SCHEMA missions      IS 'Central collaboration engine connecting participants, requirements, tasks, milestones, evidence and outcomes';
COMMENT ON SCHEMA domains       IS 'Sector-specific operational data: Agriculture (Krishi), Civic, Environment/Infrastructure (Green) and Health';
COMMENT ON SCHEMA education     IS 'Education network: schools, colleges, students, mentors, internships, scholarships and Rural Development Credits';
COMMENT ON SCHEMA enterprise    IS 'Rural businesses, MSMEs, artisans, solar IT labs, products, services, buyers, suppliers and orders';
COMMENT ON SCHEMA media         IS 'LokSangam Lok storytelling, regional creators, ambassadors, campaigns, distribution and media consent';
COMMENT ON SCHEMA partnerships  IS 'Multi-party institutional collaborations, MoUs, CSR programmes, proposals and allocations';
COMMENT ON SCHEMA finance       IS 'Funding sources, commitments, allocations, mission budgets, contributions, payments, disbursements and double-entry ledger';
COMMENT ON SCHEMA trust         IS 'Verification, consent, data access/audit logs, approvals, retention, moderation and community knowledge governance';
COMMENT ON SCHEMA intelligence  IS 'AI jobs, prompts, matching engine, document extractions, translations and impact measurement analytics';

-- ----------------------------------------------------------------------------
-- RFC 9562 UUIDv7 Generator (Time-ordered UUIDs for PostgreSQL 12+)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION platform.uuid_generate_v7()
RETURNS UUID
LANGUAGE plpgsql
VOLATILE
AS $$
DECLARE
    unix_ts_ms BIGINT;
    uuid_bytes BYTEA;
BEGIN
    unix_ts_ms := FLOOR(EXTRACT(EPOCH FROM clock_timestamp()) * 1000)::BIGINT;
    uuid_bytes := substring(int8send(unix_ts_ms) from 3 for 6) || gen_random_bytes(10);
    uuid_bytes := set_byte(uuid_bytes, 6, (get_byte(uuid_bytes, 6) & 15) | 112);
    uuid_bytes := set_byte(uuid_bytes, 8, (get_byte(uuid_bytes, 8) & 63) | 128);
    RETURN encode(uuid_bytes, 'hex')::UUID;
END;
$$;

COMMENT ON FUNCTION platform.uuid_generate_v7() IS 'Generates a time-ordered RFC 9562 UUIDv7 identifier using clock_timestamp() and pgcrypto.';

-- ----------------------------------------------------------------------------
-- Standard updated_at trigger function
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION platform.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

-- ----------------------------------------------------------------------------
-- Append-only immutability guard for audit logs & double-entry ledger entries
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION platform.prevent_mutation()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'Table %.% is append-only; % operations are prohibited.',
        TG_TABLE_SCHEMA, TG_TABLE_NAME, TG_OP;
END;
$$;

-- ----------------------------------------------------------------------------
-- Public ID Sequence Helper (e.g. JAN-USR-000001, JAN-MSN-000042)
-- ----------------------------------------------------------------------------
CREATE SEQUENCE IF NOT EXISTS platform.public_code_seq START WITH 1000 INCREMENT BY 1;

CREATE OR REPLACE FUNCTION platform.next_public_code(prefix TEXT)
RETURNS TEXT
LANGUAGE sql
VOLATILE
AS $$
    SELECT UPPER(prefix) || '-' || LPAD(nextval('platform.public_code_seq')::TEXT, 6, '0');
$$;
