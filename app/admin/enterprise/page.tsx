import { AppShell } from "@/components/layout/app-shell";
import { EnterpriseWorkspace } from "@/components/enterprise/enterprise-workspace";

export const dynamic = "force-dynamic";

export default function EnterprisePage() {
  return (
    <AppShell>
      <EnterpriseWorkspace />
    </AppShell>
  );
}
