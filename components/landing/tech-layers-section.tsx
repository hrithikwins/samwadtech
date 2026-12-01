import React from "react";
import Link from "next/link";
import { MapPin, Users, Compass, Cpu, Scale, ArrowRight, Check } from "lucide-react";
import { Button } from "@/components/ui/button";

const LAYERS = [
  {
    num: "01",
    name: "Geographic Intelligence",
    tagline: "Understand people, assets, resources, opportunities and development needs across regions.",
    icon: MapPin,
    phrases: ["Cadastral GIS Boundaries", "Watershed Hydrology", "Agro-Ecological Zones"],
  },
  {
    num: "02",
    name: "Community Networks",
    tagline: "Connect farmers, communities, institutions, businesses and public organisations.",
    icon: Users,
    phrases: ["79 Standardized Roles", "Federated Trust Graphs", "FPO Collective Circles"],
  },
  {
    num: "03",
    name: "Collaboration Infrastructure",
    tagline: "Organise initiatives, contributions, responsibilities, resources and execution.",
    icon: Compass,
    phrases: ["Mission Engine & Milestones", "Geo-Tagged Evidence", "Multi-Party MoUs"],
  },
  {
    num: "04",
    name: "Intelligence and Decision Support",
    tagline: "Use data and AI to identify needs, match capabilities and support informed decisions.",
    icon: Cpu,
    phrases: ["Vernacular Voice AI", "Produce-Buyer Matching", "Expert-Escalated Triage"],
  },
  {
    num: "05",
    name: "Impact Infrastructure",
    tagline: "Track participation, investments, project progress and independently verified outcomes.",
    icon: Scale,
    phrases: ["Double-Entry Ledgers", "Independent Audit Logs", "Rural Development Credits"],
  },
];

export function TechLayersSection() {
  return (
    <section className="py-20 border-t border-[#dfd2be] bg-cream">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 space-y-10">
        <div className="flex flex-wrap items-end justify-between gap-6">
          <div className="max-w-3xl space-y-2">
            <span className="font-mono text-[10px] sm:text-xs text-[#D4AF37] tracking-[0.25em] uppercase font-bold block">
              03 · Technology Stack
            </span>
            <h2 className="font-heading text-3xl sm:text-5xl font-bold text-government-blue">
              Five Interconnected Technology Layers
            </h2>
          </div>
          <Link href="/platform">
            <Button variant="outline" size="sm" className="font-mono text-xs border-government-blue/40 text-government-blue">
              Architecture Details
              <ArrowRight className="w-3.5 h-3.5 ml-1" />
            </Button>
          </Link>
        </div>

        <div className="space-y-3.5">
          {LAYERS.map((layer) => {
            const Icon = layer.icon;
            return (
              <div
                key={layer.num}
                className="p-5 sm:p-6 rounded-2xl bg-white/70 border border-[#dfd2be] hover:border-[#D4AF37] transition-all duration-300"
              >
                <div className="grid grid-cols-1 lg:grid-cols-12 gap-4 items-center">
                  <div className="lg:col-span-1 flex items-center gap-2.5">
                    <span className="font-mono text-xs font-bold text-[#D4AF37]">
                      {layer.num}
                    </span>
                    <div className="w-8 h-8 rounded-lg bg-government-blue/10 text-government-blue flex items-center justify-center">
                      <Icon className="w-4 h-4 text-government-blue" />
                    </div>
                  </div>
                  <div className="lg:col-span-5 space-y-0.5">
                    <h3 className="font-heading text-xl font-bold text-government-blue">
                      {layer.name}
                    </h3>
                    <p className="font-ui text-xs text-charcoal/80 font-medium">
                      {layer.tagline}
                    </p>
                  </div>
                  <div className="lg:col-span-6 flex flex-wrap gap-2">
                    {layer.phrases.map((p) => (
                      <span
                        key={p}
                        className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-[#ede3d4]/70 border border-[#dfd2be] font-mono text-[11px] text-government-blue font-semibold uppercase tracking-wider"
                      >
                        <Check className="w-3 h-3 text-liberty-green" />
                        {p}
                      </span>
                    ))}
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
