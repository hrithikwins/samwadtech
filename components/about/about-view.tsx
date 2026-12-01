import React from "react";
import Link from "next/link";
import { Compass, Sparkles, MapPin, Target, Eye, ArrowRight } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";

const POSITIONING = [
  { label: "Brand", val: "SamwadTech" },
  { label: "Category", val: "Regional Development Technology" },
  { label: "Primary Focus", val: "Community-powered development" },
  { label: "Initial Implementation", val: "Farmer-first digital infrastructure" },
  { label: "Geographic Starting Point", val: "Madhya Pradesh (Central India)" },
  { label: "Long-Term Vision", val: "Scalable regional development networks nationwide" },
];

export function AboutView() {
  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 space-y-16">
      <div className="max-w-3xl space-y-4">
        <Badge variant="gold" className="font-mono text-[10px] uppercase tracking-[0.25em]">
          About SamwadTech · Ethos & Positioning
        </Badge>
        <h1 className="font-heading text-4xl sm:text-6xl font-bold text-government-blue">
          Connecting People. Empowering Regions. Building Progress.
        </h1>
        <p className="font-body text-2xl text-charcoal/80 leading-relaxed">
          SamwadTech is not merely an agtech solution. Agriculture is our first and most vital foundation, but the broader platform links institutions, enterprises, and civic governance into an integrated regional operating system.
        </p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-8 items-start">
        <Card className="p-8 bg-white/80 border border-[#EFE9DC] space-y-6">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-government-blue text-cream flex items-center justify-center">
              <Eye className="w-5 h-5 text-[#D4AF37]" />
            </div>
            <div>
              <h2 className="font-heading text-2xl font-bold text-government-blue">
                Brand Positioning Matrix
              </h2>
              <span className="font-mono text-xs text-heritage-brown">
                Strategic Foundation
              </span>
            </div>
          </div>

          <div className="space-y-3 divide-y divide-[#EFE9DC]">
            {POSITIONING.map((p) => (
              <div key={p.label} className="pt-3 first:pt-0 flex flex-wrap justify-between items-baseline gap-2">
                <span className="font-mono text-xs uppercase tracking-wider text-charcoal/70">
                  {p.label}
                </span>
                <span className="font-ui text-xs font-semibold text-government-blue text-right">
                  {p.val}
                </span>
              </div>
            ))}
          </div>
        </Card>

        <Card className="p-8 bg-white/80 border border-[#EFE9DC] space-y-6">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-government-blue text-cream flex items-center justify-center">
              <Target className="w-5 h-5 text-[#D4AF37]" />
            </div>
            <div>
              <h2 className="font-heading text-2xl font-bold text-government-blue">
                Why Central India First?
              </h2>
              <span className="font-mono text-xs text-heritage-brown">
                Madhya Pradesh as the Model
              </span>
            </div>
          </div>

          <p className="font-ui text-xs text-charcoal/80 leading-relaxed">
            Madhya Pradesh holds the geographic and agrarian heart of India. With diverse river basins (Narmada, Chambal, Betwa), rich soybean and durum wheat cultivation, vibrant tribal communities, and 50,000+ villages, solving coordination here creates a replicable blueprint for every state in India.
          </p>

          <div className="p-4 rounded-xl bg-[#525266]/5 space-y-2 border border-[#525266]/10">
            <span className="font-mono text-[10px] uppercase font-bold tracking-widest text-[#D4AF37] block">
              The Guiding Principle
            </span>
            <p className="font-ui text-xs font-medium text-government-blue leading-relaxed">
              &quot;Empowering regional ecosystems by connecting national-scale public infrastructure with hyper-local delivery: supporting one farm, one village, and one community at a time.&quot;
            </p>
          </div>
        </Card>
      </div>

      <div className="p-8 rounded-3xl bg-government-blue text-cream flex flex-wrap items-center justify-between gap-6 border border-[#D4AF37]/50">
        <div className="space-y-1">
          <h3 className="font-heading text-2xl font-bold">
            Explore the Two Connected Products
          </h3>
          <p className="font-ui text-xs text-cream/80">
            Experience how the farmer-facing assistant connects directly with the institutional operating system.
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-3">
          <Link href="/farmer-app">
            <Button variant="gold" size="sm" className="font-mono text-xs">
              Farmer Mobile App
            </Button>
          </Link>
          <Link href="/admin">
            <Button variant="outline" size="sm" className="font-mono text-xs text-cream border-white/30 hover:bg-white/10">
              Institutional Console
              <ArrowRight className="w-3.5 h-3.5 ml-1" />
            </Button>
          </Link>
        </div>
      </div>
    </div>
  );
}
