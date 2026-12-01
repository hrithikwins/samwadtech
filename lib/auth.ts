import { cookies } from "next/headers";

export interface ActiveSession {
  userId: string;
  displayName: string;
  email: string;
  roleCode: string;
  roleName: string;
  roleFamily: string;
  scopeType: string;
}

const COOKIE_NAME = "samwadtech_session";

const DEFAULT_SESSION: ActiveSession = {
  userId: "01900000-0000-7000-8000-000000000001",
  displayName: "SamwadTech Steward",
  email: "steward@samwadtech.com",
  roleCode: "super_admin",
  roleName: "Super Administrator",
  roleFamily: "platform_admin",
  scopeType: "platform",
};

/** Read active session from HTTP-only cookie, falling back to default steward. */
export async function getSession(): Promise<ActiveSession> {
  const store = await cookies();
  const raw = store.get(COOKIE_NAME)?.value;
  if (!raw) return DEFAULT_SESSION;
  try {
    const parsed = JSON.parse(raw) as Partial<ActiveSession>;
    return { ...DEFAULT_SESSION, ...parsed };
  } catch {
    return DEFAULT_SESSION;
  }
}

/** Persist active session into HTTP-only cookie. */
export async function setSessionCookie(session: ActiveSession): Promise<void> {
  const store = await cookies();
  store.set(COOKIE_NAME, JSON.stringify(session), {
    httpOnly: true,
    sameSite: "lax",
    path: "/",
    maxAge: 60 * 60 * 24 * 7,
  });
}

/** Clear active session cookie. */
export async function clearSessionCookie(): Promise<void> {
  const store = await cookies();
  store.delete(COOKIE_NAME);
}
