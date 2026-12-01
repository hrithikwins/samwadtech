import { NextResponse } from "next/server";
import { fetchCommunityNetworks } from "@/lib/services/farmer-assets-service";

export async function GET() {
  try {
    const data = await fetchCommunityNetworks();
    return NextResponse.json({ success: true, data });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
