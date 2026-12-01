import React from "react";
import Link from "next/link";
import { Sprout, Store, GraduationCap, Building2, Trees, HeartPulse, ArrowRight } from "lucide-react";

const DOMAINS = [
  {
    icon: Sprout,
    title: "Agriculture",
    focus: "Farmer networks, market access, FPOs and agroforestry.",
    chips: ["Mandi Parity Linkage", "Soil Rejuvenation", "Crop Telemetry"],
  },
  {
    icon: Store,
    title: "Enterprise",
    focus: "MSME digitisation and local economic development.",
    chips: ["Artisan Catalogues", "Solar IT Labs", "Vendor Discovery"],
  },
  {
    icon: GraduationCap,
    title: "Education and Skills",
    focus: "Industry connections and real-world learning.",
    chips: ["Rural Credits (RDC)", "KVK Apprenticeships", "Field Problem-Solving"],
  },
  {
    icon: Building2,
    title: "Civic Development",
    focus: "Citizen participation and public infrastructure.",
    chips: ["Panchayati Raj Sync", "Public Works Auditing", "Citizen Resolutions"],
  },
  {
    icon: Trees,
    title: "Environment",
    focus: "Water, waste, conservation and green infrastructure.",
    chips: ["Waterbody Desilting", "Watershed Structures", "Community Forests"],
  },
  {
    icon: HeartPulse,
    title: "Healthcare",
    focus: "Community health access and innovation.",
    chips: ["Primary Sub-Centres", "Frontline ASHA Linkage", "Telemedicine Triaging"],
  },
];

export function ImpactDomainsSection() {
  return (
    <section className="py-20 border-t border-[#dfd2be] bg-[#ede3d4]/30">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 space-y-10">
        <div className="flex flex-wrap items-end justify-between gap-6">
          <div className="max-w-3xl space-y-2">
            <span className="font-mono text-[10px] sm:text-xs text-[#D4AF37] tracking-[0.25em] uppercase font-bold block">
              04 · Where We Create Impact
            </span>
            <h2 className="font-heading text-3xl sm:text-5xl font-bold text-government-blue">
              Six Regional Development Verticals
            </h2>
          </div>
          <Link href="/impact" className="font-mono text-xs text-government-blue hover:text-[#D4AF37] flex items-center gap-1">
            Indicators & Case Studies <ArrowRight className="w-3.5 h-3.5" />
          </Link>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
          {DOMAINS.map((domain) => {
            const Icon = domain.icon;
            return (
              <div
                key={domain.title}
                className="p-6 rounded-2xl bg-white/70 border border-[#dfd2be] hover:border-[#D4AF37] transition-all duration-300 flex flex-col justify-between space-y-4"
              >
                <div className="space-y-3">
                  <div className="flex items-center justify-between">
                    <div className="w-10 h-10 rounded-xl bg-government-blue text-cream flex items-center justify-center">
                      <Icon className="w-5 h-5 text-[#D4AF37]" />
                    </div>
                    <span className="font-mono text-[10px] uppercase font-bold text-[#D4AF37]">
                      Domain Active
                    </span>
                  </div>
                  <div>
                    <h3 className="font-heading text-2xl font-bold text-government-blue mb-1">
                      {domain.title}
                    </h3>
                    <p className="font-ui text-xs font-semibold text-heritage-brown">
                      {domain.focus}
                    </p>
                  </div>
                </div>

                <div className="flex flex-wrap gap-1.5 pt-2 border-t border-[#dfd2be]/60">
                  {domain.chips.map((chip) => (
                    <span
                      key={chip}
                      className="px-2.5 py-1 rounded-md bg-[#ede3d4]/70 border border-[#dfd2be] font-mono text-[10px] uppercase tracking-wider text-government-blue font-semibold"
                    >
                      {chip}
                    </span>
                  ))}
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
