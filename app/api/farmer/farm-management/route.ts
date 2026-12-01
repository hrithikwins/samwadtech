import { NextRequest, NextResponse } from "next/server";
import { getFarmManagementData, logFarmActivity } from "@/lib/services/farmer-tools-service";

export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const plotId = searchParams.get("plotId") ?? undefined;
    const data = await getFarmManagementData(plotId);
    return NextResponse.json({ success: true, data });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    if (!body.title || !body.activityType) {
      return NextResponse.json(
        { success: false, error: "Missing required fields: title, activityType" },
        { status: 400 }
      );
    }

    const activity = await logFarmActivity({
      plotName: body.plotName ?? "Khasra 142/2 (Nahar Wala Khet)",
      activityType: body.activityType,
      title: body.title,
      date: body.date ?? new Date().toISOString().split("T")[0],
      costInr: Number(body.costInr ?? 0),
      notes: body.notes ?? "",
      status: body.status ?? "completed",
    });

    return NextResponse.json({ success: true, data: activity }, { status: 201 });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
