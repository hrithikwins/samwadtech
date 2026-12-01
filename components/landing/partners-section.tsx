import React from "react";
import { Landmark, Users2, GraduationCap, Building2, HeartHandshake, Award, BookOpen, Briefcase } from "lucide-react";

const STAKEHOLDERS = [
  { icon: Landmark, name: "State & District Administrations", phrase: "Integrated Collectorate Dashboards" },
  { icon: Users2, name: "Panchayati Raj Institutions", phrase: "Gram Sabha Resolution Tracking" },
  { icon: GraduationCap, name: "Agricultural Universities & KVKs", phrase: "Agronomic Research Protocols" },
  { icon: Building2, name: "Farmer Producer Organisations", phrase: "Collective Aggregation & Parity" },
  { icon: HeartHandshake, name: "NGOs & Foundations", phrase: "Grassroots Mission Execution" },
  { icon: Award, name: "CSR Programmes", phrase: "Milestone-Tied Fund Allocations" },
  { icon: BookOpen, name: "Educational Institutions", phrase: "Rural Development Credits (RDC)" },
  { icon: Briefcase, name: "MSMEs & Industry", phrase: "Supply-Chain Localization" },
];

export function PartnersSection() {
  return (
    <section className="py-20 border-t border-[#dfd2be] bg-[#ede3d4]/30">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 space-y-10">
        <div className="max-w-3xl space-y-2">
          <span className="font-mono text-[10px] sm:text-xs text-[#D4AF37] tracking-[0.25em] uppercase font-bold block">
            06 · Who We Work With
          </span>
          <h2 className="font-heading text-3xl sm:text-5xl font-bold text-government-blue">
            Multi-Stakeholder Institutional Ecosystem
          </h2>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          {STAKEHOLDERS.map((item) => {
            const Icon = item.icon;
            return (
              <div
                key={item.name}
                className="p-5 rounded-2xl bg-white/70 border border-[#dfd2be] hover:border-[#D4AF37] transition-all space-y-3 flex flex-col justify-between"
              >
                <div className="space-y-3">
                  <div className="w-9 h-9 rounded-xl bg-government-blue/10 text-government-blue flex items-center justify-center">
                    <Icon className="w-4 h-4 text-government-blue" />
                  </div>
                  <h3 className="font-heading text-base font-bold text-government-blue leading-snug">
                    {item.name}
                  </h3>
                </div>
                <div className="pt-2 border-t border-[#dfd2be]/60">
                  <span className="font-mono text-[11px] uppercase tracking-wider font-semibold text-[#D4AF37] block">
                    {item.phrase}
                  </span>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
