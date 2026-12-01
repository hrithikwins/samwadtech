import { NextRequest, NextResponse } from "next/server";
import { query } from "@/lib/db";
import { createProduceListing } from "@/lib/services/farmer-market-service";

export async function GET() {
  try {
    const res = await query(
      `SELECT id, produce_name, variety, grade, is_organic, unit, available_quantity, created_at 
       FROM domains.agricultural_produce 
       ORDER BY created_at DESC`
    );
    return NextResponse.json({ success: true, data: res.rows });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    if (!body.produceName || !body.unit || !body.quantity) {
      return NextResponse.json(
        { success: false, error: "Missing required fields: produceName, unit, quantity" },
        { status: 400 }
      );
    }
    const result = await createProduceListing({
      produceName: String(body.produceName),
      variety: body.variety ? String(body.variety) : undefined,
      grade: body.grade ? String(body.grade) : undefined,
      unit: String(body.unit),
      quantity: Number(body.quantity),
      isOrganic: Boolean(body.isOrganic),
    });
    return NextResponse.json({ success: true, data: result });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
