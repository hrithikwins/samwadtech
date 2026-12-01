import { NextRequest, NextResponse } from "next/server";
import { calculateCropSynthesis } from "@/lib/services/farmer-tools-service";

export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const crop = searchParams.get("crop") ?? "wheat";
    const targetYield = Number(searchParams.get("targetYield") ?? 20);
    const acres = Number(searchParams.get("acres") ?? 3.8);
    const soilStatus = (searchParams.get("soilStatus") ?? "medium") as "low" | "medium" | "high";

    const result = calculateCropSynthesis(crop, targetYield, acres, soilStatus);
    return NextResponse.json({ success: true, data: result });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const crop = String(body.crop ?? "wheat");
    const targetYield = Number(body.targetYield ?? 20);
    const acres = Number(body.acres ?? 3.8);
    const soilStatus = (body.soilStatus ?? "medium") as "low" | "medium" | "high";

    const result = calculateCropSynthesis(crop, targetYield, acres, soilStatus);
    return NextResponse.json({ success: true, data: result });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
