import React from "react";
import { Landmark, Building2, Laptop, Users, ShieldCheck } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { PartnershipStepperForm } from "@/components/partnerships/partnership-stepper-form";

const TRACKS = [
  {
    icon: Landmark,
    title: "Government & District Administrations",
    desc: "Deploy cadastral and district GIS layers, coordinate Gram Panchayat mission monitoring, and link public welfare delivery.",
  },
  {
    icon: Building2,
    title: "CSR & Philanthropic Foundations",
    desc: "Allocate funding with verifiable milestone evidence, transparent double-entry ledgers, and independent impact audits.",
  },
  {
    icon: Laptop,
    title: "Technology & Academic Institutions",
    desc: "Integrate agronomic AI models, remote sensing satellite datasets, and deploy accredited student fieldwork credits.",
  },
  {
    icon: Users,
    title: "FPOs & Grassroots Cooperatives",
    desc: "Empower farmer clusters with collective produce marketing, fair mandi price transparency, and shared machinery sharing.",
  },
];

export function PartnershipsView() {
  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 space-y-16">
      <div className="max-w-3xl space-y-4">
        <Badge variant="gold" className="font-mono text-[10px] uppercase tracking-[0.25em]">
          Institutional Collaboration
        </Badge>
        <h1 className="font-heading text-4xl sm:text-6xl font-bold text-government-blue">
          Partner With SamwadTech
        </h1>
        <p className="font-body text-2xl text-charcoal/80 leading-relaxed">
          Technology becomes meaningful when it reaches the people who need it. We welcome long-term institutional partnerships to accelerate regional development.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-5">
        {TRACKS.map((t) => {
          const Icon = t.icon;
          return (
            <div
              key={t.title}
              className="p-5 rounded-2xl bg-white/70 border border-[#EFE9DC] hover:border-[#D4AF37] transition-all space-y-3"
            >
              <div className="w-9 h-9 rounded-xl bg-government-blue text-cream flex items-center justify-center">
                <Icon className="w-4 h-4 text-[#D4AF37]" />
              </div>
              <h3 className="font-heading text-lg font-bold text-government-blue leading-snug">
                {t.title}
              </h3>
              <p className="font-ui text-xs text-charcoal/70 leading-relaxed">
                {t.desc}
              </p>
            </div>
          );
        })}
      </div>

      <div className="space-y-6">
        <div className="border-b border-[#EFE9DC] pb-3">
          <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
            Initiate Collaboration
          </span>
          <h2 className="font-heading text-3xl font-bold text-government-blue">
            Institutional Onboarding & Partnership Inquiry
          </h2>
        </div>
        <PartnershipStepperForm />
      </div>
    </div>
  );
}
