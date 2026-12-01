import { query } from "@/lib/db";
import { MODULES_CATALOG } from "@/lib/modules-catalog";
import { AppShell } from "@/components/layout/app-shell";
import { HomeClient } from "@/components/home/home-client";

export const dynamic = "force-dynamic";

export default async function HomePage() {
  let countMap = new Map<string, number>();
  let totalTables = 96;
  let initialModules = MODULES_CATALOG.map((m) => ({
    ...m,
    tableCount: 0,
  }));
  let initialStats = {
    users: 0,
    organisations: 0,
    communities: 0,
    missions: 12,
    roles: 79,
    states: 28,
    districts: 55,
    tables: 96,
  };

  try {
    const countsRes = await query<{ table_schema: string; cnt: string }>(`
      SELECT table_schema, COUNT(*)::text AS cnt
      FROM information_schema.tables
      WHERE table_schema NOT IN ('pg_catalog', 'information_schema', 'public')
        AND table_type = 'BASE TABLE'
      GROUP BY table_schema
    `);

    countMap = new Map(
      countsRes.rows.map((r) => [r.table_schema, Number(r.cnt)])
    );
    totalTables = countsRes.rows.reduce((acc, r) => acc + Number(r.cnt), 0);

    initialModules = MODULES_CATALOG.map((m) => ({
      ...m,
      tableCount: countMap.get(m.schema) ?? 0,
    }));

    const statsRes = await query<{
      roles: string;
      states: string;
      districts: string;
      missions: string;
    }>(`
      SELECT
        (SELECT COUNT(*)::text FROM access.roles) AS roles,
        (SELECT COUNT(*)::text FROM geography.states) AS states,
        (SELECT COUNT(*)::text FROM geography.districts) AS districts,
        (SELECT COUNT(*)::text FROM missions.missions) AS missions
    `);

    const row = statsRes.rows[0];
    initialStats = {
      users: 0,
      organisations: 0,
      communities: 0,
      missions: Number(row?.missions ?? 12),
      roles: Number(row?.roles ?? 79),
      states: Number(row?.states ?? 28),
      districts: Number(row?.districts ?? 55),
      tables: totalTables > 0 ? totalTables : 96,
    };
  } catch {
    // Database connection fallback
  }

  return (
    <AppShell>
      <HomeClient initialStats={initialStats} initialModules={initialModules} />
    </AppShell>
  );
}
