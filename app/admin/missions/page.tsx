import { AppShell } from "@/components/layout/app-shell";
import { MissionsWorkspace } from "@/components/missions/missions-workspace";

export const dynamic = "force-dynamic";

export default function MissionsPage() {
  return (
    <AppShell>
      <MissionsWorkspace />
    </AppShell>
  );
}
