import React from "react";
import Link from "next/link";
import { ArrowRight, Building2, Landmark, Laptop, Users, ShieldCheck } from "lucide-react";
import { Button } from "@/components/ui/button";

const TRACKS = [
  { icon: Landmark, name: "Government & District Administrations", phrase: "Cadastral GIS & Mission Dashboards" },
  { icon: Building2, name: "CSR & Philanthropic Foundations", phrase: "Audited Milestones & Impact Ledgers" },
  { icon: Laptop, name: "Technology & Research Partners", phrase: "Agronomic AI Models & DPI Protocols" },
  { icon: Users, name: "FPOs & Grassroots Implementers", phrase: "Farmer Aggregation & Produce Parity" },
];

export function CtaPartnershipsSection() {
  return (
    <section className="py-20 border-t border-[#dfd2be] bg-gradient-to-b from-cream to-[#ede3d4]">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 space-y-10">
        <div className="max-w-3xl space-y-2">
          <span className="font-mono text-[10px] sm:text-xs text-[#D4AF37] tracking-[0.25em] uppercase font-bold block">
            07 · Build With SamwadTech
          </span>
          <h2 className="font-heading text-3xl sm:text-5xl font-bold text-government-blue">
            Technology becomes meaningful when it reaches the people who need it.
          </h2>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          {TRACKS.map((t) => {
            const Icon = t.icon;
            return (
              <div
                key={t.name}
                className="p-5 rounded-2xl bg-white/80 border border-[#dfd2be] hover:border-[#D4AF37] transition-all space-y-3 flex flex-col justify-between"
              >
                <div className="space-y-3">
                  <div className="w-8 h-8 rounded-lg bg-government-blue text-cream flex items-center justify-center">
                    <Icon className="w-4 h-4 text-[#D4AF37]" />
                  </div>
                  <h3 className="font-heading text-base font-bold text-government-blue">
                    {t.name}
                  </h3>
                </div>
                <div className="pt-2 border-t border-[#dfd2be]/60">
                  <span className="font-mono text-[11px] uppercase tracking-wider font-semibold text-government-blue block">
                    {t.phrase}
                  </span>
                </div>
              </div>
            );
          })}
        </div>

        <div className="p-8 sm:p-10 rounded-3xl bg-government-blue text-cream border border-[#D4AF37]/50 flex flex-wrap items-center justify-between gap-6 shadow-md">
          <div className="max-w-xl space-y-1.5">
            <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
              Collaborative Onboarding
            </span>
            <h3 className="font-heading text-2xl sm:text-3xl font-bold">
              Ready to deploy in your district or community?
            </h3>
            <div className="flex flex-wrap gap-2 pt-1 font-mono text-[11px] text-cream/90 uppercase tracking-wider">
              <span>Madhya Pradesh Pilot</span>
              <span>·</span>
              <span>Digital Public Infrastructure</span>
              <span>·</span>
              <span>Regional Stewardship</span>
            </div>
          </div>
          <div className="flex flex-wrap items-center gap-3">
            <Link href="/onboard">
              <Button variant="gold" size="lg" className="font-mono text-xs uppercase tracking-wider">
                <ShieldCheck className="w-4 h-4 mr-1" />
                Join the Network · Onboard
                <ArrowRight className="w-4 h-4 ml-1" />
              </Button>
            </Link>
            <Link href="/partnerships">
              <Button variant="outline" size="lg" className="font-mono text-xs uppercase tracking-wider bg-transparent text-cream border-white/30 hover:bg-white/10">
                Initiate Partnership
              </Button>
            </Link>
          </div>
        </div>
      </div>
    </section>
  );
}
