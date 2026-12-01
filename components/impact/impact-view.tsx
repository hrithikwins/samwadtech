import React from "react";
import Link from "next/link";
import { Trees, Sprout, Store, GraduationCap, Building2, HeartPulse, ArrowRight } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";

const IMPACT_CASE_STUDIES = [
  {
    icon: Trees,
    title: "Shivna River & Waterbody Restoration",
    location: "Mandsaur District, MP",
    kpi: "459 Trollies Silt Cleared · 17,000 Citizens",
    desc: "Citizen mobilization and municipal coordination to remove water hyacinth and silt, reviving the natural river basin ahead of monsoon season.",
  },
  {
    icon: Sprout,
    title: "FPO Wheat & Soybean Aggregation",
    location: "Dewas & Ujjain, MP",
    kpi: "1,200+ Farmers · ₹180/Qtl Margin Gain",
    desc: "Collective bargaining and verified mandi parity price discovery, eliminating predatory middlemen for smallholder cultivators.",
  },
  {
    icon: Store,
    title: "Rural Artisan & MSME Digitisation",
    location: "Indore & Maheshwar, MP",
    kpi: "85 Weaving Clusters · 240+ Products",
    desc: "Onboarding handloom and brass craft cooperatives into verified buyer catalogs with institutional procurement channels.",
  },
  {
    icon: GraduationCap,
    title: "Rural Development Credits for Universities",
    location: "Bhopal & Jabalpur, MP",
    kpi: "4 Colleges · 320 Field Internships",
    desc: "Engineering and agriculture students conduct verified rural water and soil audits, earning academic credits while aiding village stewards.",
  },
  {
    icon: Building2,
    title: "Panchayat Public Works Transparency",
    location: "Sehore & Raisen, MP",
    kpi: "18 Gram Panchayats · 100% Geo-tagged",
    desc: "Road, check-dam and school repair missions verified through multi-party photo evidence before disbursal of village funds.",
  },
  {
    icon: HeartPulse,
    title: "Community Telemedicine & Wellness",
    location: "Khargone (Nimar), MP",
    kpi: "28 Sub-Centres · 4,500 Consults",
    desc: "Empowering frontline ASHA and Anganwadi workers with digital symptom screening and doctor escalation.",
  },
];

export function ImpactView() {
  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 space-y-16">
      <div className="max-w-3xl space-y-4">
        <Badge variant="gold" className="font-mono text-[10px] uppercase tracking-[0.25em]">
          Evidence-Based Regional Transformation
        </Badge>
        <h1 className="font-heading text-4xl sm:text-6xl font-bold text-government-blue">
          Where Progress is Independently Measured
        </h1>
        <p className="font-body text-2xl text-charcoal/80 leading-relaxed">
          Real change happens in fields, riverbeds, and workshops. SamwadTech captures ground truth and pairs it with transparent verification.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {IMPACT_CASE_STUDIES.map((c) => {
          const Icon = c.icon;
          return (
            <Card
              key={c.title}
              className="p-6 bg-white/80 border border-[#EFE9DC] hover:border-[#D4AF37] transition-all flex flex-col justify-between space-y-4"
            >
              <div className="space-y-3">
                <div className="flex items-center justify-between gap-2">
                  <div className="w-9 h-9 rounded-xl bg-government-blue text-cream flex items-center justify-center">
                    <Icon className="w-4 h-4 text-[#D4AF37]" />
                  </div>
                  <span className="font-mono text-[10px] uppercase tracking-wider text-heritage-brown">
                    {c.location}
                  </span>
                </div>
                <div>
                  <h3 className="font-heading text-xl font-bold text-government-blue mb-1">
                    {c.title}
                  </h3>
                  <span className="font-mono text-xs font-bold text-liberty-green block mb-2">
                    {c.kpi}
                  </span>
                  <p className="font-ui text-xs text-charcoal/80 leading-relaxed">
                    {c.desc}
                  </p>
                </div>
              </div>
            </Card>
          );
        })}
      </div>

      <div className="p-8 rounded-3xl bg-cream border border-[#EFE9DC] flex flex-wrap items-center justify-between gap-6">
        <div className="max-w-xl space-y-1">
          <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
            CSR & Impact Verification
          </span>
          <h3 className="font-heading text-2xl font-bold text-government-blue">
            Verify Outcomes with SamwadTech Trust Infrastructure
          </h3>
          <p className="font-ui text-xs text-charcoal/70">
            Every impact measurement in SamwadTech links to audit logs, photo evidence, and jurisdictional steward signatures.
          </p>
        </div>
        <Link href="/partnerships">
          <Button variant="gold" size="default" className="font-mono text-xs uppercase tracking-wider">
            Partner on Impact Programmes
            <ArrowRight className="w-3.5 h-3.5 ml-1" />
          </Button>
        </Link>
      </div>
    </div>
  );
}
