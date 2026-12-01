import { NextResponse } from "next/server";
import { query } from "@/lib/db";

export async function GET() {
  try {
    const res = await query<{
      users: string;
      organisations: string;
      communities: string;
      missions: string;
      roles: string;
      states: string;
      districts: string;
      tables: string;
    }>(`
      SELECT
        (SELECT COUNT(*)::text FROM identity.users) AS users,
        (SELECT COUNT(*)::text FROM organisations.organisations) AS organisations,
        (SELECT COUNT(*)::text FROM communities.communities) AS communities,
        (SELECT COUNT(*)::text FROM missions.missions) AS missions,
        (SELECT COUNT(*)::text FROM access.roles) AS roles,
        (SELECT COUNT(*)::text FROM geography.states) AS states,
        (SELECT COUNT(*)::text FROM geography.districts) AS districts,
        (SELECT COUNT(*)::text FROM information_schema.tables
         WHERE table_schema NOT IN ('pg_catalog','information_schema','public')
           AND table_type = 'BASE TABLE') AS tables
    `);

    const row = res.rows[0];
    return NextResponse.json({
      stats: {
        users: Number(row?.users ?? 0),
        organisations: Number(row?.organisations ?? 0),
        communities: Number(row?.communities ?? 0),
        missions: Number(row?.missions ?? 0),
        roles: Number(row?.roles ?? 0),
        states: Number(row?.states ?? 0),
        districts: Number(row?.districts ?? 0),
        tables: Number(row?.tables ?? 0),
      },
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Stats failed";
    return NextResponse.json({ error: message }, { status: 500 });
  }
}
