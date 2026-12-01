import React from "react";
import type { Metadata } from "next";
import { SiteHeader } from "@/components/landing/site-header";
import { SiteFooter } from "@/components/landing/site-footer";
import { AboutView } from "@/components/about/about-view";

export const metadata: Metadata = {
  title: "About SamwadTech | Regional Development Technology",
  description:
    "Connecting people. Empowering regions. Building progress. The mission, ethos, and positioning of SamwadTech.",
};

export default function AboutPage() {
  return (
    <div className="min-h-screen bg-cream text-charcoal flex flex-col">
      <SiteHeader />
      <main className="flex-1">
        <AboutView />
      </main>
      <SiteFooter />
    </div>
  );
}
