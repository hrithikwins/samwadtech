import { NextRequest, NextResponse } from "next/server";

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const query = String(body.query ?? "").toLowerCase();

    let responseText = "For comprehensive crop advice, contact KVK Agronomist Dr. Arvind Shrivastava at +91-731-2527501.";
    let category = "General Agronomy";

    if (query.includes("peele") || query.includes("yellow") || query.includes("wheat") || query.includes("gehun")) {
      category = "Wheat Crop Health";
      responseText = "Yellowing in wheat leaves at CRI stage typically indicates Nitrogen deficiency or mild zinc shortage. Recommended ICAR protocol: Foliar spray of 2% Urea (20g/L water) or Zinc Sulphate (0.5% with 0.25% lime) on a clear sunny morning.";
    } else if (query.includes("mahua") || query.includes("honey") || query.includes("forest")) {
      category = "NTFP Quality Advisory";
      responseText = "Shade-dry Mahua flowers on elevated clean green mesh nets for 4-5 days until moisture drops below 10%. Avoid direct hot metal contact to preserve natural golden color for Grade-A procurement.";
    } else if (query.includes("tractor") || query.includes("pump") || query.includes("drone")) {
      category = "Mechanization / Service";
      responseText = "Hatod Custom Hiring Center has 3 tractor rotavators and 1 Agras spray drone available for booking today. Call operator Vikram Singh at +91-9826012345.";
    }

    return NextResponse.json({
      success: true,
      data: {
        category,
        response: responseText,
        source: "ICAR / KVK Malwa Agronomy Directory",
        timestamp: new Date().toISOString(),
      },
    });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Internal Error";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}

export async function GET() {
  return NextResponse.json({
    success: true,
    data: {
      bulletin: "Rabi Wheat Sowing Window Concluding. Focus on Crown Root Initiation (CRI) irrigation between 21-25 days.",
      pestWarning: "Low incidence of semi-looper reported in irrigated pockets. Monitor weekly.",
      date: new Date().toLocaleDateString("en-IN"),
    },
  });
}
