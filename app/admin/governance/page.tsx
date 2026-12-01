import { AppShell } from "@/components/layout/app-shell";
import { GovernanceWorkspace } from "@/components/governance/governance-workspace";

export const dynamic = "force-dynamic";

export default function GovernancePage() {
  return (
    <AppShell>
      <GovernanceWorkspace />
    </AppShell>
  );
}
