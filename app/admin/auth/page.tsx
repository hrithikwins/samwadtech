import { AppShell } from "@/components/layout/app-shell";
import { AuthPanel } from "@/components/auth/auth-panel";

export const dynamic = "force-dynamic";

export default function AuthPage() {
  return (
    <AppShell>
      <AuthPanel />
    </AppShell>
  );
}
