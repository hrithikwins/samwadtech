import React from "react";
import type { Metadata } from "next";
import { query } from "@/lib/db";
import { SiteHeader } from "@/components/landing/site-header";
import { SiteFooter } from "@/components/landing/site-footer";
import { StatsStrip } from "@/components/landing/stats-strip";
import { HeroSection } from "@/components/landing/hero-section";
import { ProblemSolutionSection } from "@/components/landing/problem-solution-section";
import { TechLayersSection } from "@/components/landing/tech-layers-section";
import { ImpactDomainsSection } from "@/components/landing/impact-domains-section";
import { RegionalModelSection } from "@/components/landing/regional-model-section";
import { PartnersSection } from "@/components/landing/partners-section";
import { CtaPartnershipsSection } from "@/components/landing/cta-partnerships-section";

export const metadata: Metadata = {
  title: "SamwadTech | Regional Development Technology Platform",
  description:
    "Connecting people. Empowering regions. Building progress. A digital public infrastructure platform connecting communities, institutions, enterprises and public systems.",
};

export const dynamic = "force-dynamic";

export default async function LandingPage() {
  let statsData = { roles: 0, districts: 0, tables: 0, missions: 0 };
  try {
    const res = await query<{
      roles: string;
      districts: string;
      tables: string;
      missions: string;
    }>(`
      SELECT
        (SELECT COUNT(*)::text FROM access.roles) AS roles,
        (SELECT COUNT(*)::text FROM geography.administrative_units
         WHERE unit_type = 'district') AS districts,
        (SELECT COUNT(*)::text FROM information_schema.tables
         WHERE table_schema NOT IN ('pg_catalog','information_schema','public')
           AND table_type = 'BASE TABLE') AS tables,
        (SELECT COUNT(*)::text FROM missions.missions) AS missions
    `);
    const row = res.rows[0];
    statsData = {
      roles: Number(row?.roles ?? 0),
      districts: Number(row?.districts ?? 0),
      tables: Number(row?.tables ?? 0),
      missions: Number(row?.missions ?? 0),
    };
  } catch {
    // DB may not be available; silently use zeros
  }

  return (
    <div className="min-h-screen bg-cream text-charcoal flex flex-col selection:bg-[#D4AF37]/30">
      <SiteHeader />
      <main className="flex-1">
        <HeroSection />
        <StatsStrip {...statsData} />
        <ProblemSolutionSection />
        <TechLayersSection />
        <ImpactDomainsSection />
        <RegionalModelSection />
        <PartnersSection />
        <CtaPartnershipsSection />
      </main>
      <SiteFooter />
    </div>
  );
}

