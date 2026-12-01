import React from "react";
import Link from "next/link";
import { ArrowRight, Users, MapPin, TrendingUp, Sparkles, Building2, CheckCircle2, ShieldCheck } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";

export function HeroSection() {
  return (
    <section className="relative overflow-hidden pt-12 pb-20 sm:pt-20 sm:pb-24">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 space-y-12">
        <div className="max-w-4xl space-y-5">
          <Badge variant="gold" className="font-mono text-[10px] sm:text-xs py-1.5 px-3 uppercase tracking-[0.25em]">
            <Sparkles className="w-3.5 h-3.5 mr-1.5 text-government-blue" />
            Regional Development Technology · Madhya Pradesh
          </Badge>
          <h1 className="font-heading text-4xl sm:text-6xl lg:text-7xl font-bold text-government-blue leading-[1.08] tracking-tight">
            Building technology for a more connected and capable India.
          </h1>
          <div className="flex flex-wrap items-center gap-2 pt-1 font-mono text-xs sm:text-sm text-government-blue font-semibold uppercase tracking-wider">
            <span className="flex items-center gap-1.5 bg-white/70 px-3 py-1.5 rounded-lg border border-[#dfd2be]">
              <CheckCircle2 className="w-3.5 h-3.5 text-liberty-green" /> Connect People
            </span>
            <span className="text-[#D4AF37]">·</span>
            <span className="flex items-center gap-1.5 bg-white/70 px-3 py-1.5 rounded-lg border border-[#dfd2be]">
              <CheckCircle2 className="w-3.5 h-3.5 text-liberty-green" /> Empower Regions
            </span>
            <span className="text-[#D4AF37]">·</span>
            <span className="flex items-center gap-1.5 bg-white/70 px-3 py-1.5 rounded-lg border border-[#dfd2be]">
              <CheckCircle2 className="w-3.5 h-3.5 text-liberty-green" /> Build Progress
            </span>
          </div>
          <div className="flex flex-wrap items-center gap-4 pt-4">
            <Link href="/onboard">
              <Button variant="gold" size="lg" className="font-mono text-xs uppercase tracking-wider">
                <ShieldCheck className="w-4 h-4 mr-1.5" />
                Join the Network · Onboard
                <ArrowRight className="w-4 h-4 ml-1.5" />
              </Button>
            </Link>
            <Link href="/platform">
              <Button variant="outline" size="lg" className="font-mono text-xs uppercase tracking-wider border-government-blue/40 text-government-blue">
                Explore platform
              </Button>
            </Link>
            <Link href="/farmer-app">
              <Button variant="outline" size="lg" className="font-mono text-xs uppercase tracking-wider border-government-blue/40 text-government-blue">
                Farmer Mobile App
              </Button>
            </Link>
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 pt-6 border-t border-[#dfd2be]">
          <div className="p-6 rounded-2xl bg-white/70 border border-[#dfd2be] hover:border-[#D4AF37]/80 transition-all space-y-3">
            <div className="w-10 h-10 rounded-xl bg-government-blue/10 text-government-blue flex items-center justify-center">
              <Users className="w-5 h-5 text-government-blue" />
            </div>
            <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
              Pillar 01
            </span>
            <h3 className="font-heading text-2xl font-bold text-government-blue">
              People
            </h3>
            <div className="space-y-1.5 font-mono text-xs text-charcoal/80 pt-1">
              <span className="block font-semibold text-government-blue">Connect capabilities</span>
              <span className="block text-[11px] text-charcoal/70">Farmers · Grassroots Leaders · Artisans</span>
              <span className="block text-[11px] text-charcoal/70">Researchers · Public Officers · Stewards</span>
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-white/70 border border-[#dfd2be] hover:border-[#D4AF37]/80 transition-all space-y-3">
            <div className="w-10 h-10 rounded-xl bg-government-blue/10 text-government-blue flex items-center justify-center">
              <MapPin className="w-5 h-5 text-government-blue" />
            </div>
            <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
              Pillar 02
            </span>
            <h3 className="font-heading text-2xl font-bold text-government-blue">
              Places
            </h3>
            <div className="space-y-1.5 font-mono text-xs text-charcoal/80 pt-1">
              <span className="block font-semibold text-government-blue">Understand regions</span>
              <span className="block text-[11px] text-charcoal/70">Spatial GIS · Watershed Hydrology · Soil Maps</span>
              <span className="block text-[11px] text-charcoal/70">55 Districts · 313 Blocks · 50,000+ Villages</span>
            </div>
          </div>

          <div className="p-6 rounded-2xl bg-white/70 border border-[#dfd2be] hover:border-[#D4AF37]/80 transition-all space-y-3">
            <div className="w-10 h-10 rounded-xl bg-government-blue/10 text-government-blue flex items-center justify-center">
              <TrendingUp className="w-5 h-5 text-government-blue" />
            </div>
            <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
              Pillar 03
            </span>
            <h3 className="font-heading text-2xl font-bold text-government-blue">
              Progress
            </h3>
            <div className="space-y-1.5 font-mono text-xs text-charcoal/80 pt-1">
              <span className="block font-semibold text-government-blue">Coordinate action</span>
              <span className="block text-[11px] text-charcoal/70">Multi-Party Missions · Verifiable Evidence</span>
              <span className="block text-[11px] text-charcoal/70">Transparent Ledgers · Direct Impact Outcomes</span>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
