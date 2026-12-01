import { AppShell } from "@/components/layout/app-shell";
import { DomainsWorkspace } from "@/components/domains/domains-workspace";

export const dynamic = "force-dynamic";

export default function DomainsPage() {
  return (
    <AppShell>
      <DomainsWorkspace />
    </AppShell>
  );
}
