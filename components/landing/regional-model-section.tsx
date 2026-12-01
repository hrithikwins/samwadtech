import React from "react";
import { ArrowDown, Layers, MapPin, CheckCircle2 } from "lucide-react";
import { Badge } from "@/components/ui/badge";

const HIERARCHY = [
  { level: "State", mpCount: "1 State", chips: ["Policy Framework", "Corpus Allocation"] },
  { level: "District", mpCount: "55 Districts", chips: ["District Collectorate", "KVK Hubs", "Mandi Parity"] },
  { level: "Block", mpCount: "313 Blocks", chips: ["Janpad Panchayats", "Agri Clusters", "Local Logistics"] },
  { level: "Village / Ward", mpCount: "50,000+ Villages", chips: ["Gram Panchayats", "Sub-Centres", "Water Committees"] },
  { level: "Community", mpCount: "FPOs & Circles", chips: ["Producer Companies", "Self-Help Groups", "Artisan Collectives"] },
  { level: "Individual", mpCount: "Citizens & Farmers", chips: ["Farmer Profiles", "Crop Activity", "Fieldwork Credits"] },
];

export function RegionalModelSection() {
  return (
    <section className="py-20 border-t border-[#dfd2be] bg-cream">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 space-y-10">
        <div className="max-w-3xl space-y-2">
          <Badge variant="gold" className="font-mono text-[10px] uppercase tracking-[0.25em]">
            <MapPin className="w-3 h-3 mr-1" />
            05 · Regional Progression
          </Badge>
          <h2 className="font-heading text-3xl sm:text-5xl font-bold text-government-blue">
            One region. Multiple stakeholders. Shared infrastructure.
          </h2>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
          <div className="lg:col-span-7 space-y-2.5">
            {HIERARCHY.map((item, idx) => (
              <div
                key={item.level}
                className="p-3.5 rounded-xl bg-white/70 border border-[#dfd2be] hover:border-[#D4AF37] transition-all flex items-center justify-between gap-4"
              >
                <div className="flex items-center gap-3">
                  <div className="w-7 h-7 rounded-lg bg-government-blue/10 text-government-blue flex items-center justify-center shrink-0 font-mono text-xs font-bold">
                    0{idx + 1}
                  </div>
                  <div>
                    <span className="font-heading text-base font-bold text-government-blue block">
                      {item.level}
                    </span>
                    <span className="font-mono text-[10px] uppercase tracking-wider text-[#D4AF37] font-bold">
                      {item.mpCount}
                    </span>
                  </div>
                </div>

                <div className="flex flex-wrap gap-1.5 justify-end">
                  {item.chips.map((c) => (
                    <span key={c} className="px-2 py-0.5 rounded bg-[#ede3d4]/70 border border-[#dfd2be] font-mono text-[10px] text-charcoal/80 uppercase">
                      {c}
                    </span>
                  ))}
                </div>
              </div>
            ))}
          </div>

          <div className="lg:col-span-5 p-7 rounded-2xl bg-government-blue text-cream space-y-5 border border-[#D4AF37]/40 shadow-sm">
            <div className="flex items-center gap-2">
              <Layers className="w-5 h-5 text-[#D4AF37]" />
              <span className="font-mono text-xs uppercase tracking-widest text-[#D4AF37] font-bold">
                Bidirectional Data & Action Flow
              </span>
            </div>
            <h3 className="font-heading text-2xl font-bold leading-tight">
              Top-Down Directives · Bottom-Up Ground Truth
            </h3>
            <div className="space-y-3 font-mono text-xs uppercase tracking-wider text-cream/90 pt-1">
              <div className="p-3.5 rounded-xl bg-white/10 border border-white/10 space-y-1.5">
                <span className="text-[#D4AF37] font-bold block text-[10px]">
                  Downwards Stream
                </span>
                <div className="flex flex-wrap gap-1 text-[10px] text-cream/90">
                  <span className="bg-white/10 px-2 py-0.5 rounded">Mandi Parity Signals</span>
                  <span className="bg-white/10 px-2 py-0.5 rounded">Agronomic Advisories</span>
                  <span className="bg-white/10 px-2 py-0.5 rounded">CSR Grant Corpuses</span>
                </div>
              </div>
              <div className="flex justify-center">
                <ArrowDown className="w-4 h-4 text-[#D4AF37]" />
              </div>
              <div className="p-3.5 rounded-xl bg-white/10 border border-white/10 space-y-1.5">
                <span className="text-[#D4AF37] font-bold block text-[10px]">
                  Upwards Stream
                </span>
                <div className="flex flex-wrap gap-1 text-[10px] text-cream/90">
                  <span className="bg-white/10 px-2 py-0.5 rounded">Crop Stage Telemetry</span>
                  <span className="bg-white/10 px-2 py-0.5 rounded">Geo-Tagged Evidence</span>
                  <span className="bg-white/10 px-2 py-0.5 rounded">Collective Aggregation</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
