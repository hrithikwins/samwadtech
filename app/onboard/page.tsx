import React from "react";
import type { Metadata } from "next";
import { SiteHeader } from "@/components/landing/site-header";
import { SiteFooter } from "@/components/landing/site-footer";
import { OnboardingWizard } from "@/components/onboarding/onboarding-wizard";
import { Badge } from "@/components/ui/badge";
import {
  Tractor,
  GraduationCap,
  Video,
  TreePine,
  Store,
  Wrench,
  HeartHandshake,
  ShieldCheck,
  Compass,
} from "lucide-react";

export const metadata: Metadata = {
  title: "Join & Onboard | SamwadTech Regional Platform",
  description:
    "Unified regional onboarding for Farmers, Students, Creators, Tribal Harvesters, MSMEs, and Technical Skill Providers across Madhya Pradesh.",
};

export default function OnboardPage() {
  return (
    <div className="min-h-screen bg-cream text-charcoal flex flex-col selection:bg-[#D4AF37]/30">
      <SiteHeader />

      <main className="flex-1 py-12 sm:py-16">
        <div className="max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 space-y-10">
          {/* Header Title Section */}
          <div className="text-center max-w-3xl mx-auto space-y-4">
            <div className="flex flex-wrap items-center justify-center gap-2">
              <Badge variant="gold" className="font-mono text-xs py-1.5 px-3 uppercase tracking-[0.25em]">
                <ShieldCheck className="w-3.5 h-3.5 mr-1.5 text-government-blue" />
                Unified Regional Identity Onboarding
              </Badge>
              <Badge variant="outline" className="font-mono text-xs py-1.5 px-3 border-[#198754]/40 text-[#198754] bg-[#198754]/5">
                <span className="w-2 h-2 rounded-full bg-[#198754] mr-1.5 inline-block animate-pulse" />
                सुगम्य भारत · Divyangjan & Inclusive Enabled
              </Badge>
            </div>

            <h1 className="font-heading text-4xl sm:text-5xl lg:text-6xl font-bold text-government-blue tracking-tight leading-[1.1]">
              One Digital Identity. Every Regional Role.
            </h1>

            <p className="font-mono text-xs text-[#5a4632] max-w-xl mx-auto leading-relaxed">
              Equipped with audio voice guidance, high contrast, text zoom, and dedicated Divyangjan (differently-abled) welfare facilitation for citizens of Madhya Pradesh.
            </p>

            <div className="flex flex-wrap items-center justify-center gap-2 pt-1 font-mono text-xs text-[#5a4632]">
              <span className="bg-white/80 px-2.5 py-1 rounded-lg border border-[#ebdcd9]">
                Farmers (किसान)
              </span>
              <span>·</span>
              <span className="bg-white/80 px-2.5 py-1 rounded-lg border border-[#ebdcd9]">
                Students (विद्यार्थी)
              </span>
              <span>·</span>
              <span className="bg-white/80 px-2.5 py-1 rounded-lg border border-[#ebdcd9]">
                Creators (संचारकर्ता)
              </span>
              <span>·</span>
              <span className="bg-white/80 px-2.5 py-1 rounded-lg border border-[#ebdcd9]">
                Tribal NTFP (वन धन)
              </span>
              <span>·</span>
              <span className="bg-white/80 px-2.5 py-1 rounded-lg border border-[#ebdcd9]">
                MSMEs (उद्यम)
              </span>
              <span>·</span>
              <span className="bg-white/80 px-2.5 py-1 rounded-lg border border-[#ebdcd9]">
                Technicians (कौशल)
              </span>
              <span>·</span>
              <span className="bg-[#198754]/10 text-[#198754] px-2.5 py-1 rounded-lg border border-[#198754]/30 font-bold">
                दिव्यांगजन (Divyangjan)
              </span>
            </div>
          </div>

          {/* Interactive Onboarding Wizard */}
          <OnboardingWizard />

          {/* Institutional Trust Footnote */}
          <div className="border-t border-[#ebdcd9] pt-8 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6 text-center md:text-left">
            <div className="p-4 rounded-2xl bg-white/60 border border-[#ebdcd9] space-y-2">
              <span className="font-mono text-[10px] uppercase tracking-wider text-[#D4AF37] font-bold block">
                Single Unified Record
              </span>
              <h4 className="font-heading text-lg font-bold text-government-blue">
                No Sector Fragmentation
              </h4>
              <p className="font-mono text-xs text-[#5a4632]">
                Your account is housed in the Unified Citizen Registry and shared across agriculture, education, media, and enterprise modules.
              </p>
            </div>

            <div className="p-4 rounded-2xl bg-white/60 border border-[#ebdcd9] space-y-2">
              <span className="font-mono text-[10px] uppercase tracking-wider text-[#D4AF37] font-bold block">
                Verifiable Credential
              </span>
              <h4 className="font-heading text-lg font-bold text-government-blue">
                Instant Digital Passport
              </h4>
              <p className="font-mono text-xs text-[#5a4632]">
                Every member receives an authenticated JAN-USR identifier with QR verification and role-specific permissions.
              </p>
            </div>

            <div className="p-4 rounded-2xl bg-white/60 border border-[#ebdcd9] space-y-2">
              <span className="font-mono text-[10px] uppercase tracking-wider text-[#D4AF37] font-bold block">
                Inclusive DPI Design
              </span>
              <h4 className="font-heading text-lg font-bold text-government-blue">
                Divyangjan Accessible
              </h4>
              <p className="font-mono text-xs text-[#5a4632]">
                Aligned with Accessible India (सुगम्य भारत) with UDID registration, TTS voice guidance, and doorstep Sahayak support.
              </p>
            </div>

            <div className="p-4 rounded-2xl bg-white/60 border border-[#ebdcd9] space-y-2">
              <span className="font-mono text-[10px] uppercase tracking-wider text-[#D4AF37] font-bold block">
                Multi-Channel Gateway
              </span>
              <h4 className="font-heading text-lg font-bold text-government-blue">
                Web & Mobile Synchronized
              </h4>
              <p className="font-mono text-xs text-[#5a4632]">
                Access your account seamlessly across both the institutional web console and the official mobile application.
              </p>
            </div>
          </div>
        </div>
      </main>

      <SiteFooter />
    </div>
  );
}
