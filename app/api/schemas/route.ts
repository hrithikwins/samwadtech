import { NextResponse } from "next/server";
import { query } from "@/lib/db";
import { MODULES_CATALOG } from "@/lib/modules-catalog";

interface SchemaTableRow {
  table_schema: string;
  table_name: string;
  row_estimate: string;
}

export async function GET() {
  try {
    const res = await query<SchemaTableRow>(
      `SELECT
        t.table_schema,
        t.table_name,
        GREATEST(COALESCE(c.reltuples::bigint, 0), 0)::text AS row_estimate
       FROM information_schema.tables t
       LEFT JOIN pg_namespace n ON n.nspname = t.table_schema
       LEFT JOIN pg_class c ON c.relnamespace = n.oid AND c.relname = t.table_name
       WHERE t.table_schema NOT IN ('pg_catalog', 'information_schema', 'public')
         AND t.table_type = 'BASE TABLE'
       ORDER BY t.table_schema, t.table_name`
    );

    const grouped: Record<string, { name: string; rowEstimate: number }[]> = {};
    for (const row of res.rows) {
      if (!grouped[row.table_schema]) grouped[row.table_schema] = [];
      grouped[row.table_schema].push({
        name: row.table_name,
        rowEstimate: Number(row.row_estimate),
      });
    }

    const modules = MODULES_CATALOG.map((mod) => ({
      ...mod,
      tableCount: grouped[mod.schema]?.length ?? 0,
      tables: grouped[mod.schema] ?? [],
    }));

    return NextResponse.json({
      totalSchemas: modules.length,
      totalTables: res.rows.length,
      modules,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Schema error";
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
