import React from "react";
import type { Metadata } from "next";
import { SiteHeader } from "@/components/landing/site-header";
import { SiteFooter } from "@/components/landing/site-footer";
import { SolutionsView } from "@/components/solutions/solutions-view";

export const metadata: Metadata = {
  title: "Solutions | SamwadTech Dual Product Model",
  description:
    "SamwadTech Mobile App delivers farmer-first value on the ground, while SamwadTech Console provides institutional governance and geographic intelligence.",
};

export default function SolutionsPage() {
  return (
    <div className="min-h-screen bg-cream text-charcoal flex flex-col">
      <SiteHeader />
      <main className="flex-1">
        <SolutionsView />
      </main>
      <SiteFooter />
    </div>
  );
}
