"use client";

import React, { useState } from "react";
import Link from "next/link";
import { Database, ArrowRight, ShieldCheck } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";
import { TECH_SPECS } from "@/components/platform/tech-specs-data";

export function PlatformView() {
  const [activeTab, setActiveTab] = useState(TECH_SPECS[0].id);
  const activeSpec = TECH_SPECS.find((s) => s.id === activeTab) ?? TECH_SPECS[0];
  const ActiveIcon = activeSpec.icon;

  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 space-y-12">
      <div className="max-w-3xl space-y-4">
        <Badge variant="gold" className="font-mono text-[10px] uppercase tracking-[0.25em]">
          DPI Architecture · 15 Schemas · Relational Core
        </Badge>
        <h1 className="font-heading text-4xl sm:text-6xl font-bold text-government-blue">
          The SamwadTech Platform Architecture
        </h1>
        <p className="font-body text-2xl text-charcoal/80 leading-relaxed">
          A modular digital public infrastructure engineered to bridge the divide between institutional resources and ground reality.
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
        <div className="lg:col-span-4 space-y-2">
          {TECH_SPECS.map((spec) => {
            const Icon = spec.icon;
            const selected = spec.id === activeTab;
            return (
              <button
                key={spec.id}
                type="button"
                onClick={() => setActiveTab(spec.id)}
                className={`w-full text-left p-4 rounded-xl transition-all border flex items-center gap-3 ${
                  selected
                    ? "bg-government-blue text-cream border-[#D4AF37] shadow-sm"
                    : "bg-white/60 text-charcoal border-[#EFE9DC] hover:bg-white"
                }`}
              >
                <Icon className={`w-4 h-4 shrink-0 ${selected ? "text-[#D4AF37]" : "text-government-blue"}`} />
                <span className="font-heading text-base font-bold truncate">
                  {spec.title}
                </span>
              </button>
            );
          })}

          <div className="pt-4">
            <Card className="p-4 bg-government-blue/5 border-dashed border-government-blue/30 space-y-3">
              <span className="font-mono text-[10px] uppercase tracking-wider font-bold text-government-blue flex items-center gap-1.5">
                <Database className="w-3.5 h-3.5 text-[#D4AF37]" />
                Underlying Database
              </span>
              <p className="font-ui text-xs text-charcoal/80">
                Backed by 15 segregated PostgreSQL schemas and 355 tables, accessible live via the Institutional Console.
              </p>
              <Link href="/admin">
                <Button variant="outline" size="sm" className="w-full text-xs font-mono">
                  Inspect Console Schemas
                  <ArrowRight className="w-3.5 h-3.5 ml-1" />
                </Button>
              </Link>
            </Card>
          </div>
        </div>

        <div className="lg:col-span-8">
          <Card className="p-6 sm:p-8 space-y-6 bg-white/80 border border-[#EFE9DC]">
            <div className="flex items-center gap-3 pb-4 border-b border-[#EFE9DC]">
              <div className="w-10 h-10 rounded-xl bg-government-blue text-cream flex items-center justify-center">
                <ActiveIcon className="w-5 h-5 text-[#D4AF37]" />
              </div>
              <div>
                <h2 className="font-heading text-2xl font-bold text-government-blue">
                  {activeSpec.title}
                </h2>
                <p className="font-mono text-xs text-heritage-brown">
                  {activeSpec.summary}
                </p>
              </div>
            </div>

            <div className="space-y-4">
              <span className="font-mono text-[11px] uppercase tracking-widest text-[#D4AF37] font-bold block">
                Core Architectural Capabilities
              </span>
              <ul className="space-y-3">
                {activeSpec.points.map((pt, i) => (
                  <li key={i} className="flex items-start gap-3 font-ui text-sm text-charcoal/85 leading-relaxed">
                    <ShieldCheck className="w-4 h-4 text-government-blue shrink-0 mt-0.5" />
                    <span>{pt}</span>
                  </li>
                ))}
              </ul>
            </div>
          </Card>
        </div>
      </div>
    </div>
  );
}
