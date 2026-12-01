import React from "react";
import type { Metadata } from "next";
import { SiteHeader } from "@/components/landing/site-header";
import { SiteFooter } from "@/components/landing/site-footer";
import { PlatformView } from "@/components/platform/platform-view";

export const metadata: Metadata = {
  title: "Platform Architecture | SamwadTech",
  description:
    "Five interconnected technology layers: Geographic Intelligence, Community Networks, Collaboration Infrastructure, Intelligence & Decision Support, and Impact Infrastructure.",
};

export default function PlatformPage() {
  return (
    <div className="min-h-screen bg-cream text-charcoal flex flex-col">
      <SiteHeader />
      <main className="flex-1">
        <PlatformView />
      </main>
      <SiteFooter />
    </div>
  );
}
