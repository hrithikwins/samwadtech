import React from "react";
import { AppHeader } from "@/components/layout/app-header";
import { AppSidebar } from "@/components/layout/app-sidebar";

export function AppShell({ children }: { children: React.ReactNode }) {
  return (
    <div className="min-h-screen bg-cream text-charcoal flex flex-col">
      <AppHeader />
      <div className="flex-1 flex max-w-[1440px] w-full mx-auto">
        <AppSidebar />
        <main className="flex-1 min-w-0 px-4 sm:px-8 lg:px-10 py-8">
          {children}
        </main>
      </div>
    </div>
  );
}
