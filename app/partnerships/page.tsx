import React from "react";
import type { Metadata } from "next";
import { SiteHeader } from "@/components/landing/site-header";
import { SiteFooter } from "@/components/landing/site-footer";
import { PartnershipsView } from "@/components/partnerships/partnerships-view";

export const metadata: Metadata = {
  title: "Institutional Partnerships | SamwadTech",
  description:
    "Collaborate with SamwadTech: Government & District Administrations, CSR Foundations, Technology & Academic Research, and FPOs.",
};

export default function PartnershipsPage() {
  return (
    <div className="min-h-screen bg-cream text-charcoal flex flex-col">
      <SiteHeader />
      <main className="flex-1">
        <PartnershipsView />
      </main>
      <SiteFooter />
    </div>
  );
}
