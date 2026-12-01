import { AppShell } from "@/components/layout/app-shell";
import { MediaWorkspace } from "@/components/media/media-workspace";

export const dynamic = "force-dynamic";

export default function MediaPage() {
  return (
    <AppShell>
      <MediaWorkspace />
    </AppShell>
  );
}
