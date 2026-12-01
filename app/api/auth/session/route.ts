import { NextRequest, NextResponse } from "next/server";
import { query } from "@/lib/db";
import { clearSessionCookie, getSession, setSessionCookie } from "@/lib/auth";

export async function GET() {
  const session = await getSession();
  return NextResponse.json({ session });
}

export async function POST(req: NextRequest) {
  try {
    const body = (await req.json()) as {
      displayName: string;
      email: string;
    };
    const email = body.email.trim().toLowerCase();
    const displayName = body.displayName.trim() || "SamwadTech Member";
    const username = email.split("@")[0].replace(/[^a-z0-9_]/gi, "_");

    let userRes = await query<{ id: string; username: string | null; email: string }>(
      `SELECT id, username, email FROM identity.users
       WHERE LOWER(email) = $1 OR LOWER(username) = $2 LIMIT 1`,
      [email, username]
    );

    if (userRes.rows.length === 0) {
      const safeUsername = `${username}_${Date.now().toString().slice(-4)}`;
      userRes = await query<{ id: string; username: string | null; email: string }>(
        `INSERT INTO identity.users (email, username, account_status)
         VALUES ($1, $2, 'active')
         ON CONFLICT (email) DO UPDATE SET updated_at = NOW()
         RETURNING id, username, email`,
        [email, safeUsername]
      );
    }

    const user = userRes.rows[0];

    // Fetch user primary role if assigned
    const roleRes = await query<{ role_code: string; role_name: string }>(
      `SELECT r.code AS role_code, r.name AS role_name
       FROM access.user_role_assignments ura
       JOIN access.roles r ON ura.role_id = r.id
       WHERE ura.user_id = $1 AND ura.status = 'active'
       LIMIT 1`,
      [user.id]
    );

    const current = await getSession();
    const nextSession = {
      ...current,
      userId: user.id,
      displayName,
      email: user.email ?? email,
      roleCode: roleRes.rows[0]?.role_code ?? current.roleCode,
      roleName: roleRes.rows[0]?.role_name ?? current.roleName,
    };
    await setSessionCookie(nextSession);
    return NextResponse.json({ session: nextSession });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Auth failed";
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

export async function DELETE() {
  await clearSessionCookie();
  return NextResponse.json({ ok: true });
}
