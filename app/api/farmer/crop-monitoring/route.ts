import { NextRequest, NextResponse } from "next/server";
import { getCropMonitoringData } from "@/lib/services/farmer-tools-service";

export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const crop = searchParams.get("crop") ?? "wheat";
    const symptomsParam = searchParams.get("symptoms");
    const symptoms = symptomsParam ? symptomsParam.split(",").map((s) => s.trim()) : [];

    const data = await getCropMonitoringData(crop, symptoms);
    return NextResponse.json({ success: true, data });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const crop = body.crop ?? "wheat";
    const symptoms = Array.isArray(body.symptoms) ? body.symptoms : [];

    const data = await getCropMonitoringData(crop, symptoms);
    return NextResponse.json({ success: true, data });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
