import { AppShell } from "@/components/layout/app-shell";
import { OrganisationsWorkspace } from "@/components/organisations/organisations-workspace";

export const dynamic = "force-dynamic";

export default function OrganisationsPage() {
  return (
    <AppShell>
      <OrganisationsWorkspace />
    </AppShell>
  );
}
