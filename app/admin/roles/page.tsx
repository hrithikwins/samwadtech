import { query } from "@/lib/db";
import { AppShell } from "@/components/layout/app-shell";
import {
  RolesWorkspace,
  type RoleFamilyItem,
  type RoleItem,
} from "@/components/roles/roles-workspace";

export const dynamic = "force-dynamic";

export default async function RolesPage() {
  let families: RoleFamilyItem[] = [];
  let roles: RoleItem[] = [];

  try {
    const familiesRes = await query<RoleFamilyItem>(
      `SELECT id, code, name, description FROM access.role_families ORDER BY code`
    );
    const rolesRes = await query<RoleItem>(
      `SELECT r.id, r.code, r.name, r.description, r.typical_scope_type,
              rf.code AS family_code, rf.name AS family_name
       FROM access.roles r
       LEFT JOIN access.role_families rf ON r.family_id = rf.id
       WHERE r.is_active = TRUE
       ORDER BY rf.code, r.name`
    );
    families = familiesRes.rows;
    roles = rolesRes.rows;
  } catch {
    families = [
      { id: "1", code: "agricultural_community", name: "Agricultural Community", description: "Farmers, producer groups, and agrarian stewards" },
      { id: "2", code: "grassroots_leadership", name: "Grassroots Leadership", description: "Panchayat representatives and community leaders" },
      { id: "3", code: "artisan_enterprise", name: "Artisans & Enterprises", description: "Rural MSMEs, weavers, and craft producers" },
      { id: "4", code: "education_research", name: "Education & Research", description: "Universities, students, and research scholars" },
      { id: "5", code: "institutional_governance", name: "Institutional Governance", description: "Government officers and public administrators" },
      { id: "6", code: "philanthropy_csr", name: "CSR & Foundations", description: "Corporate and philanthropic partners" },
      { id: "7", code: "field_operations", name: "Field Operations", description: "Extension workers and survey coordinators" },
      { id: "8", code: "civic_stewardship", name: "Civic Stewardship", description: "Environmental and watershed stewards" },
      { id: "9", code: "healthcare_social", name: "Health & Social Services", description: "Frontline health and nutrition facilitators" },
      { id: "10", code: "platform_operations", name: "Platform Operations", description: "Technical stewards and system administrators" },
    ];
    roles = [
      { id: "r1", code: "farmer", name: "Farmer (Kisan)", description: "Smallholder and progressive farmers", typical_scope_type: "village", family_code: "agricultural_community", family_name: "Agricultural Community" },
      { id: "r2", code: "fpo_lead", name: "FPO Director", description: "Farmer Producer Organisation coordinator", typical_scope_type: "block", family_code: "agricultural_community", family_name: "Agricultural Community" },
      { id: "r3", code: "sarpanch", name: "Sarpanch / Pradhan", description: "Elected Gram Panchayat leadership", typical_scope_type: "gram_panchayat", family_code: "grassroots_leadership", family_name: "Grassroots Leadership" },
      { id: "r4", code: "artisan", name: "Rural Artisan & Maker", description: "Handloom, craft, and food processing maker", typical_scope_type: "cluster", family_code: "artisan_enterprise", family_name: "Artisans & Enterprises" },
      { id: "r5", code: "student_intern", name: "Student Intern", description: "Accredited rural fieldwork apprentice", typical_scope_type: "district", family_code: "education_research", family_name: "Education & Research" },
      { id: "r6", code: "district_collector", name: "District Collector", description: "District administration oversight", typical_scope_type: "district", family_code: "institutional_governance", family_name: "Institutional Governance" },
      { id: "r7", code: "csr_head", name: "CSR Programme Head", description: "Philanthropic fund allocation lead", typical_scope_type: "state", family_code: "philanthropy_csr", family_name: "CSR & Foundations" },
      { id: "r8", code: "field_facilitator", name: "Field Sahayak", description: "Ground implementation coordinator", typical_scope_type: "block", family_code: "field_operations", family_name: "Field Operations" },
      { id: "r9", code: "asha_worker", name: "ASHA / Health Worker", description: "Frontline community health facilitator", typical_scope_type: "village", family_code: "healthcare_social", family_name: "Health & Social Services" },
      { id: "r10", code: "platform_admin", name: "Super Administrator", description: "Platform sovereign steward", typical_scope_type: "platform", family_code: "platform_operations", family_name: "Platform Operations" },
    ];
  }

  return (
    <AppShell>
      <RolesWorkspace families={families} roles={roles} />
    </AppShell>
  );
}
