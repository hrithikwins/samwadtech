import { NextResponse } from "next/server";
import { query } from "@/lib/db";

export async function GET() {
  try {
    const res = await query<{ schemas: string; tables: string }>(
      `SELECT
        COUNT(DISTINCT table_schema)::text AS schemas,
        COUNT(*)::text AS tables
       FROM information_schema.tables
       WHERE table_schema NOT IN ('pg_catalog', 'information_schema', 'public')`
    );
    return NextResponse.json({
      status: "ok",
      database: "samwadtechdb",
      schemas: Number(res.rows[0]?.schemas ?? 0),
      tables: Number(res.rows[0]?.tables ?? 0),
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Database error";
    return NextResponse.json({ status: "error", message }, { status: 500 });
  }
}
