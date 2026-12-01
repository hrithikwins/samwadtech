import { NextResponse } from "next/server";
import { fetchMarketData } from "@/lib/services/farmer-market-service";

export async function GET() {
  try {
    const data = await fetchMarketData();
    return NextResponse.json({ success: true, data });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
