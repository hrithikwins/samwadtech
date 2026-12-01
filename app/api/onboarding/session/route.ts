import { NextResponse } from "next/server";
import { getSession } from "@/lib/auth";
import { query } from "@/lib/db";

export async function GET() {
  try {
    const session = await getSession();
    if (!session || !session.userId) {
      return NextResponse.json({ success: false, error: "No active session" }, { status: 401 });
    }

    const [userRes, profileRes] = await Promise.all([
      query<{
        id: string;
        public_code: string;
        username: string;
        email: string;
        phone: string;
        account_status: string;
        created_at: string;
      }>(
        `SELECT id, public_code, username, email, phone, account_status, created_at
         FROM identity.users WHERE id = $1 LIMIT 1`,
        [session.userId]
      ),
      query<{
        display_name: string;
        participant_classification: string;
        bio: string;
      }>(
        `SELECT display_name, participant_classification, bio
         FROM identity.person_profiles WHERE user_id = $1 LIMIT 1`,
        [session.userId]
      ),
    ]);

    const user = userRes.rows[0];
    const profile = profileRes.rows[0];

    return NextResponse.json({
      success: true,
      data: {
        session,
        user,
        profile,
      },
    });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Failed to load session details";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
