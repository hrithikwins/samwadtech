import { AppShell } from "@/components/layout/app-shell";
import { EducationWorkspace } from "@/components/education/education-workspace";

export const dynamic = "force-dynamic";

export default function EducationPage() {
  return (
    <AppShell>
      <EducationWorkspace />
    </AppShell>
  );
}
