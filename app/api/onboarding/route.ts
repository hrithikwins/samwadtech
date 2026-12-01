import { NextRequest, NextResponse } from "next/server";
import { processOnboarding, type OnboardingPayload } from "@/lib/services/onboarding-service";
import { setSessionCookie } from "@/lib/auth";

export async function POST(req: NextRequest) {
  try {
    const body = (await req.json()) as OnboardingPayload;

    if (!body.roleCode || !body.fullName || !body.phone || !body.email || !body.districtId) {
      return NextResponse.json(
        {
          success: false,
          error: "Missing required fields: roleCode, fullName, phone, email, districtId",
        },
        { status: 400 }
      );
    }
    // Extract IP and User-Agent from headers if not explicitly supplied
    const forwarded = req.headers.get("x-forwarded-for");
    const ip = forwarded ? forwarded.split(",")[0].trim() : (req.headers.get("x-real-ip") || "127.0.0.1");
    const ua = req.headers.get("user-agent") || "Web Client";

    body.deviceInfo = {
      ...body.deviceInfo,
      ipAddress: body.deviceInfo?.ipAddress || ip,
      userAgent: body.deviceInfo?.userAgent || ua,
      deviceName: body.deviceInfo?.deviceName || (ua.includes("Mobile") ? "Mobile Device" : "Desktop Browser"),
    };

    const result = await processOnboarding(body);
    // Set active session cookie so the user is immediately authenticated
    await setSessionCookie(result.session);

    return NextResponse.json({
      success: true,
      data: result,
    });
  } catch (err: unknown) {
    const message = err instanceof Error ? err.message : "Onboarding failed";
    return NextResponse.json({ success: false, error: message }, { status: 500 });
  }
}
