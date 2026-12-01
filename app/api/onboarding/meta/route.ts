import { NextResponse } from "next/server";
import { getOnboardingMeta } from "@/lib/services/onboarding-service";

export async function GET() {
  try {
    const meta = await getOnboardingMeta();
    return NextResponse.json({ success: true, data: meta });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Failed to load onboarding metadata";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
