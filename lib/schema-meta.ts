import { query } from "@/lib/db";

export interface ColumnMeta {
  name: string;
  dataType: string;
  udtName: string;
  isNullable: boolean;
  hasDefault: boolean;
  defaultValue: string | null;
  isPrimaryKey: boolean;
  maxLength: number | null;
}

export interface TableMeta {
  schema: string;
  table: string;
  primaryKey: string | null;
  columns: ColumnMeta[];
}

/** Verify that a schema and table exist in samwadtechdb (SQL injection guard). */
export async function assertValidTable(
  schema: string,
  table: string
): Promise<boolean> {
  const res = await query<{ exists: boolean }>(
    `SELECT EXISTS (
      SELECT 1 FROM information_schema.tables
      WHERE table_schema = $1 AND table_name = $2
        AND table_schema NOT IN ('pg_catalog', 'information_schema', 'public')
    ) AS exists`,
    [schema, table]
  );
  return Boolean(res.rows[0]?.exists);
}

/** Introspect primary key and column definitions for a whitelisted table. */
export async function getTableMeta(
  schema: string,
  table: string
): Promise<TableMeta | null> {
  const valid = await assertValidTable(schema, table);
  if (!valid) return null;

  const pkRes = await query<{ attname: string }>(
    `SELECT a.attname
     FROM pg_index i
     JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY(i.indkey)
     JOIN pg_class c ON c.oid = i.indrelid
     JOIN pg_namespace n ON n.oid = c.relnamespace
     WHERE i.indisprimary AND n.nspname = $1 AND c.relname = $2
     LIMIT 1`,
    [schema, table]
  );
  const primaryKey = pkRes.rows[0]?.attname ?? null;

  const colRes = await query<{
    column_name: string;
    data_type: string;
    udt_name: string;
    is_nullable: string;
    column_default: string | null;
    character_maximum_length: number | null;
  }>(
    `SELECT column_name, data_type, udt_name, is_nullable,
            column_default, character_maximum_length
     FROM information_schema.columns
     WHERE table_schema = $1 AND table_name = $2
     ORDER BY ordinal_position`,
    [schema, table]
  );

  const columns: ColumnMeta[] = colRes.rows.map((row) => ({
    name: row.column_name,
    dataType: row.data_type,
    udtName: row.udt_name,
    isNullable: row.is_nullable === "YES",
    hasDefault: row.column_default !== null,
    defaultValue: row.column_default,
    isPrimaryKey: row.column_name === primaryKey,
    maxLength: row.character_maximum_length,
  }));

  return { schema, table, primaryKey, columns };
}

/** Quote a verified SQL identifier safely. */
export function quoteIdent(identifier: string): string {
  return `"${identifier.replace(/"/g, '""')}"`;
}
