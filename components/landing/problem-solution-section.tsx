import React from "react";
import { CheckCircle2, XCircle, ArrowRight, ShieldAlert, Sparkles } from "lucide-react";
import { Card } from "@/components/ui/card";

const COMPARISONS = [
  {
    challenge: "Farmers lack connected market access",
    approach: "Farmer and buyer networks",
    gain: "+₹180/Qtl mandi price parity",
  },
  {
    challenge: "Local enterprises lack visibility",
    approach: "Digital enterprise infrastructure",
    gain: "240+ artisan catalogues syndicated",
  },
  {
    challenge: "Students lack real-world opportunities",
    approach: "Local problem-solving networks",
    gain: "Accredited Rural Development Credits",
  },
  {
    challenge: "Communities lack coordinated resources",
    approach: "Community collaboration systems",
    gain: "Transparent multi-party ledgers",
  },
  {
    challenge: "Development projects lack shared visibility",
    approach: "Geographic and impact intelligence",
    gain: "Independent geo-tagged verification",
  },
];

export function ProblemSolutionSection() {
  return (
    <section className="py-20 border-t border-[#dfd2be] bg-[#ede3d4]/40">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 space-y-10">
        <div className="max-w-3xl space-y-2">
          <span className="font-mono text-[10px] sm:text-xs text-[#D4AF37] tracking-[0.25em] uppercase font-bold block">
            02 · Disconnected Systems → Integrated Action
          </span>
          <h2 className="font-heading text-3xl sm:text-5xl font-bold text-government-blue">
            India has talent, resources and institutions. But they do not always work together.
          </h2>
        </div>

        <Card className="overflow-hidden border border-[#dfd2be] bg-white/70 shadow-sm">
          <div className="grid grid-cols-1 md:grid-cols-2 divide-y md:divide-y-0 md:divide-x divide-[#dfd2be]">
            <div className="p-6 sm:p-8 bg-red-50/20 space-y-4">
              <div className="flex items-center gap-2">
                <ShieldAlert className="w-4 h-4 text-red-600" />
                <span className="font-mono text-xs font-bold uppercase tracking-[0.18em] text-red-900/80">
                  Existing Challenge · Siloed Reality
                </span>
              </div>
              <div className="space-y-4 pt-2">
                {COMPARISONS.map((item) => (
                  <div key={item.challenge} className="p-3 rounded-xl bg-white/60 border border-red-200/60 flex items-start gap-2.5">
                    <XCircle className="w-4 h-4 text-red-500 shrink-0 mt-0.5" />
                    <div>
                      <span className="font-ui text-xs font-semibold text-charcoal/90 block">
                        {item.challenge}
                      </span>
                      <span className="font-mono text-[10px] uppercase text-charcoal/60">
                        Information Asymmetry · Sub-Scale Impact
                      </span>
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <div className="p-6 sm:p-8 bg-government-blue/5 space-y-4">
              <div className="flex items-center gap-2">
                <Sparkles className="w-4 h-4 text-[#D4AF37]" />
                <span className="font-mono text-xs font-bold uppercase tracking-[0.18em] text-government-blue">
                  SamwadTech Approach · Connected Output
                </span>
              </div>
              <div className="space-y-4 pt-2">
                {COMPARISONS.map((item) => (
                  <div key={item.approach} className="p-3 rounded-xl bg-white/80 border border-[#dfd2be] flex items-start gap-2.5">
                    <CheckCircle2 className="w-4 h-4 text-liberty-green shrink-0 mt-0.5" />
                    <div>
                      <span className="font-ui text-xs font-bold text-government-blue flex items-center gap-1.5">
                        <ArrowRight className="w-3 h-3 text-[#D4AF37]" />
                        {item.approach}
                      </span>
                      <span className="font-mono text-[10px] uppercase font-bold text-liberty-green">
                        {item.gain}
                      </span>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </Card>
      </div>
    </section>
  );
}
