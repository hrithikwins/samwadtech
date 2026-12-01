import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";

/**
 * Admin route protection middleware.
 * Redirects unauthenticated requests to /admin/auth (login).
 *
 * Token check: looks for `samwad_admin_session` cookie.
 * In production, replace with a proper JWT verification.
 */
export function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl;

  // Only guard /admin routes — but NOT the auth page itself to avoid redirect loops
  if (pathname.startsWith("/admin") && !pathname.startsWith("/admin/auth")) {
    const sessionCookie = request.cookies.get("samwadtech_session");

    // Allow requests that have a valid session token
    if (sessionCookie?.value) {
      return NextResponse.next();
    }

    // No session — redirect to admin login
    const loginUrl = new URL("/admin/auth", request.url);
    loginUrl.searchParams.set("callbackUrl", pathname);
    return NextResponse.redirect(loginUrl);
  }

  return NextResponse.next();
}

export const config = {
  matcher: ["/admin/:path*"],
};
