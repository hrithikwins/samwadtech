import { NextRequest, NextResponse } from "next/server";
import { fetchDashboardData } from "@/lib/services/farmer-dashboard-service";

export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const role = searchParams.get("role") ?? "farmer";
    const data = await fetchDashboardData(role);
    return NextResponse.json({ success: true, data });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
