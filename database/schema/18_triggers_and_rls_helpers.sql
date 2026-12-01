-- ============================================================================
-- LokSangam OS - 18: Triggers (updated_at, Immutability) & Multi-Tenant RLS Helpers
-- Section 21.6 & 22.3
-- ============================================================================

-- 1. Automatically attach updated_at trigger to every table carrying updated_at
DO $$
DECLARE
    tbl RECORD;
BEGIN
    FOR tbl IN
        SELECT table_schema, table_name
        FROM information_schema.columns
        WHERE column_name = 'updated_at'
          AND table_schema IN (
              'platform', 'identity', 'access', 'geography', 'organisations',
              'communities', 'missions', 'domains', 'education', 'enterprise',
              'media', 'partnerships', 'finance', 'trust', 'intelligence'
          )
    LOOP
        EXECUTE format(
            'DROP TRIGGER IF EXISTS trg_set_updated_at ON %I.%I; ' ||
            'CREATE TRIGGER trg_set_updated_at ' ||
            'BEFORE UPDATE ON %I.%I ' ||
            'FOR EACH ROW EXECUTE FUNCTION platform.set_updated_at();',
            tbl.table_schema, tbl.table_name,
            tbl.table_schema, tbl.table_name
        );
    END LOOP;
END;
$$;

-- 2. Enforce append-only immutability on critical audit & accounting tables (Sec 21.6)
DROP TRIGGER IF EXISTS trg_immutable_audit_logs ON trust.audit_logs;
CREATE TRIGGER trg_immutable_audit_logs
    BEFORE UPDATE OR DELETE ON trust.audit_logs
    FOR EACH ROW EXECUTE FUNCTION platform.prevent_mutation();

DROP TRIGGER IF EXISTS trg_immutable_data_access_logs ON trust.data_access_logs;
CREATE TRIGGER trg_immutable_data_access_logs
    BEFORE UPDATE OR DELETE ON trust.data_access_logs
    FOR EACH ROW EXECUTE FUNCTION platform.prevent_mutation();

DROP TRIGGER IF EXISTS trg_immutable_ledger_entries ON finance.ledger_entries;
CREATE TRIGGER trg_immutable_ledger_entries
    BEFORE UPDATE OR DELETE ON finance.ledger_entries
    FOR EACH ROW EXECUTE FUNCTION platform.prevent_mutation();

-- 3. Transactional Session Context Helpers for Multi-Tenant RLS (Section 22.3)
-- Application services call SET LOCAL loksangam.current_user_id / current_org_id
-- inside each transaction when connection pooling is used.
CREATE OR REPLACE FUNCTION platform.current_user_id()
RETURNS UUID
LANGUAGE sql
STABLE
AS $$
    SELECT NULLIF(current_setting('loksangam.current_user_id', TRUE), '')::UUID;
$$;

CREATE OR REPLACE FUNCTION platform.current_organisation_id()
RETURNS UUID
LANGUAGE sql
STABLE
AS $$
    SELECT NULLIF(current_setting('loksangam.current_organisation_id', TRUE), '')::UUID;
$$;

CREATE OR REPLACE FUNCTION platform.set_session_context(
    p_user_id UUID,
    p_organisation_id UUID DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM set_config('loksangam.current_user_id', COALESCE(p_user_id::TEXT, ''), TRUE);
    PERFORM set_config('loksangam.current_organisation_id', COALESCE(p_organisation_id::TEXT, ''), TRUE);
END;
$$;

COMMENT ON FUNCTION platform.set_session_context(UUID, UUID) IS
'Sets transaction-local user and organisation context for PostgreSQL RLS safely across connection pools.';

-- Note: RLS is kept prepared with helper policies on sensitive tables; enable
-- per-table ALTER TABLE ... ENABLE ROW LEVEL SECURITY once the NestJS API
-- connection role (non-superuser) and transaction wrapper are configured.
