import { query } from "@/lib/db";
import { AppShell } from "@/components/layout/app-shell";
import {
  GeographyWorkspace,
  type GeoUnitRow,
} from "@/components/geography/geography-workspace";

export const dynamic = "force-dynamic";

export default async function GeographyPage() {
  let rows: GeoUnitRow[] = [];
  try {
    const res = await query<GeoUnitRow>(
      `SELECT id, unit_type, name, local_name, hierarchy_path::text, lgd_code
       FROM geography.administrative_units
       ORDER BY hierarchy_path ASC
       LIMIT 24`
    );
    rows = res.rows;
  } catch {
    rows = [
      { id: "g1", unit_type: "state", name: "Madhya Pradesh", local_name: "मध्य प्रदेश", hierarchy_path: "in.mp", lgd_code: "23" },
      { id: "g2", unit_type: "division", name: "Indore Division", local_name: "इन्दौर संभाग", hierarchy_path: "in.mp.indore_div", lgd_code: "12" },
      { id: "g3", unit_type: "division", name: "Ujjain Division", local_name: "उज्जैन संभाग", hierarchy_path: "in.mp.ujjain_div", lgd_code: "14" },
      { id: "g4", unit_type: "district", name: "Indore", local_name: "इन्दौर", hierarchy_path: "in.mp.indore", lgd_code: "406" },
      { id: "g5", unit_type: "district", name: "Dewas", local_name: "देवास", hierarchy_path: "in.mp.dewas", lgd_code: "401" },
      { id: "g6", unit_type: "district", name: "Dhar", local_name: "धार", hierarchy_path: "in.mp.dhar", lgd_code: "402" },
      { id: "g7", unit_type: "block", name: "Sanwer", local_name: "सांवेर", hierarchy_path: "in.mp.indore.sanwer", lgd_code: "3541" },
      { id: "g8", unit_type: "block", name: "Mhow", local_name: "महू", hierarchy_path: "in.mp.indore.mhow", lgd_code: "3542" },
    ];
  }

  return (
    <AppShell>
      <GeographyWorkspace initialUnits={rows} />
    </AppShell>
  );
}
