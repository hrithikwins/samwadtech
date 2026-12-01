import { notFound } from "next/navigation";
import { query } from "@/lib/db";
import { getModuleBySchema } from "@/lib/modules-catalog";
import { AppShell } from "@/components/layout/app-shell";
import { ModuleWorkspace } from "@/components/modules/module-workspace";

export const dynamic = "force-dynamic";

export default async function ModulePage({
  params,
}: {
  params: Promise<{ module: string }>;
}) {
  const { module } = await params;
  const moduleInfo = getModuleBySchema(module);
  if (!moduleInfo) notFound();

  let tables: { name: string; rowEstimate: number }[] = [];
  try {
    const res = await query<{ table_name: string; row_estimate: string }>(
      `SELECT
        t.table_name,
        GREATEST(COALESCE(c.reltuples::bigint, 0), 0)::text AS row_estimate
       FROM information_schema.tables t
       LEFT JOIN pg_namespace n ON n.nspname = t.table_schema
       LEFT JOIN pg_class c ON c.relnamespace = n.oid AND c.relname = t.table_name
       WHERE t.table_schema = $1 AND t.table_type = 'BASE TABLE'
       ORDER BY t.table_name`,
      [module]
    );

    tables = res.rows.map((r) => ({
      name: r.table_name,
      rowEstimate: Number(r.row_estimate),
    }));
  } catch {
    tables = moduleInfo.featuredTables.map((t) => ({
      name: t,
      rowEstimate: 0,
    }));
  }

  return (
    <AppShell>
      <ModuleWorkspace moduleInfo={moduleInfo} tables={tables} />
    </AppShell>
  );
}
