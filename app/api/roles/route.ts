import { NextRequest, NextResponse } from "next/server";
import { query } from "@/lib/db";
import { getSession, setSessionCookie } from "@/lib/auth";

export async function GET() {
  try {
    const session = await getSession();
    const familiesRes = await query(
      `SELECT id, code, name, description FROM access.role_families ORDER BY code`
    );
    const rolesRes = await query(
      `SELECT r.id, r.code, r.name, r.description, r.typical_scope_type,
              r.is_system_role, rf.code AS family_code, rf.name AS family_name
       FROM access.roles r
       LEFT JOIN access.role_families rf ON r.family_id = rf.id
       WHERE r.is_active = TRUE
       ORDER BY rf.code, r.name`
    );
    return NextResponse.json({
      activeRole: session.roleCode,
      families: familiesRes.rows,
      roles: rolesRes.rows,
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Roles error";
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function POST(req: NextRequest) {
  try {
    const { roleCode } = (await req.json()) as { roleCode: string };
    const res = await query<{
      code: string;
      name: string;
      typical_scope_type: string;
      family_code: string;
    }>(
      `SELECT r.code, r.name, COALESCE(r.typical_scope_type, 'platform') AS typical_scope_type,
              COALESCE(rf.code, 'platform_admin') AS family_code
       FROM access.roles r
       LEFT JOIN access.role_families rf ON r.family_id = rf.id
       WHERE r.code = $1 LIMIT 1`,
      [roleCode]
    );
    const role = res.rows[0];
    if (!role) {
      return NextResponse.json({ error: "Role not found" }, { status: 404 });
    }
    const current = await getSession();
    const updated = {
      ...current,
      roleCode: role.code,
      roleName: role.name,
      roleFamily: role.family_code,
      scopeType: role.typical_scope_type,
    };
    await setSessionCookie(updated);
    return NextResponse.json({ session: updated });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Switch failed";
    return NextResponse.json({ error: message }, { status: 400 });
  }
}
