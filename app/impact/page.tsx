import React from "react";
import type { Metadata } from "next";
import { SiteHeader } from "@/components/landing/site-header";
import { SiteFooter } from "@/components/landing/site-footer";
import { ImpactView } from "@/components/impact/impact-view";

export const metadata: Metadata = {
  title: "Impact & Case Studies | SamwadTech",
  description:
    "Verifiable regional outcomes across Agriculture, Enterprise, Education, Civic Development, Environment, and Community Healthcare.",
};

export default function ImpactPage() {
  return (
    <div className="min-h-screen bg-cream text-charcoal flex flex-col">
      <SiteHeader />
      <main className="flex-1">
        <ImpactView />
      </main>
      <SiteFooter />
    </div>
  );
}
