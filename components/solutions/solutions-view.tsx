import React from "react";
import Link from "next/link";
import { Smartphone, ShieldCheck, Database, ArrowRight, CheckCircle2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";

export function SolutionsView() {
  return (
    <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-16 space-y-16">
      <div className="max-w-3xl space-y-4">
        <Badge variant="gold" className="font-mono text-[10px] uppercase tracking-[0.25em]">
          Two Connected Products · One Relational Core
        </Badge>
        <h1 className="font-heading text-4xl sm:text-6xl font-bold text-government-blue">
          The SamwadTech Product Architecture
        </h1>
        <p className="font-body text-2xl text-charcoal/80 leading-relaxed">
          A unified digital architecture connecting grassroots field operations, community aggregation, and institutional governance.
        </p>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-8 items-stretch">
        <Card className="p-8 bg-white/80 border border-[#EFE9DC] flex flex-col justify-between space-y-6">
          <div className="space-y-4">
            <div className="w-12 h-12 rounded-2xl bg-[#D4AF37]/15 text-[#D4AF37] flex items-center justify-center">
              <Smartphone className="w-6 h-6 text-government-blue" />
            </div>
            <div>
              <span className="font-mono text-xs uppercase tracking-widest text-[#D4AF37] font-bold block">
                Ground Product 01
              </span>
              <h2 className="font-heading text-3xl font-bold text-government-blue">
                SamwadTech Mobile App
              </h2>
              <p className="font-mono text-xs text-heritage-brown">
                Farmer-First Agricultural Assistant & Local Network
              </p>
            </div>
            <p className="font-ui text-sm text-charcoal/80 leading-relaxed">
              Designed from the farmer&apos;s point of view. A voice-friendly, visual, vernacular digital assistant that helps with daily crop operations, mandi prices, FPO aggregation, and expert advice without cognitive overhead.
            </p>
            <ul className="space-y-2.5 pt-2 font-ui text-xs text-charcoal/85">
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-liberty-green" />Daily farm dashboard with weather, soil & crop stage</li>
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-liberty-green" />Digital farm profiles & multi-stage crop activity timelines</li>
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-liberty-green" />Mandi price parity & produce listing for direct buyer discovery</li>
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-liberty-green" />FPO collective workspaces & local expert directories</li>
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-liberty-green" />Voice-first vernacular AI assistant (&quot;Ask Samwad&quot;)</li>
            </ul>
          </div>
          <Link href="/farmer-app">
            <Button variant="gold" size="lg" className="w-full font-mono text-xs uppercase tracking-wider">
              Launch Farmer App Experience
              <ArrowRight className="w-4 h-4 ml-1.5" />
            </Button>
          </Link>
        </Card>

        <Card className="p-8 bg-white/80 border border-[#EFE9DC] flex flex-col justify-between space-y-6">
          <div className="space-y-4">
            <div className="w-12 h-12 rounded-2xl bg-government-blue/10 text-government-blue flex items-center justify-center">
              <ShieldCheck className="w-6 h-6 text-government-blue" />
            </div>
            <div>
              <span className="font-mono text-xs uppercase tracking-widest text-government-blue font-bold block">
                Institutional Product 02
              </span>
              <h2 className="font-heading text-3xl font-bold text-government-blue">
                SamwadTech Console
              </h2>
              <p className="font-mono text-xs text-heritage-brown">
                Regional Operating System & Multi-Stakeholder Workbenches
              </p>
            </div>
            <p className="font-ui text-sm text-charcoal/80 leading-relaxed">
              Equips district collectors, line departments, university researchers, CSR directors, and NGO coordinators with strategic tools to manage missions, ledgers, verification pipelines, and GIS hierarchies.
            </p>
            <ul className="space-y-2.5 pt-2 font-ui text-xs text-charcoal/85">
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-government-blue" />15 schema domain workbenches with live relational data</li>
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-government-blue" />79 RBAC roles matrix with jurisdictional access scopes</li>
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-government-blue" />Cross-departmental mission engine with verifiable tasks</li>
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-government-blue" />Double-entry financial ledger & CSR grant allocation</li>
              <li className="flex items-center gap-2"><CheckCircle2 className="w-4 h-4 text-government-blue" />Cadastral GIS viewer from State to Gram Panchayat</li>
            </ul>
          </div>
          <Link href="/admin">
            <Button variant="outline" size="lg" className="w-full font-mono text-xs uppercase tracking-wider border-government-blue/40 text-government-blue">
              Launch Institutional Console
              <ArrowRight className="w-4 h-4 ml-1.5" />
            </Button>
          </Link>
        </Card>
      </div>

      <div className="p-8 rounded-3xl bg-government-blue text-cream space-y-4 border border-[#D4AF37]/40">
        <div className="flex items-center gap-2 text-[#D4AF37] font-mono text-xs uppercase tracking-widest font-bold">
          <Database className="w-4 h-4" />
          The Connecting Core: Shared Relational Infrastructure
        </div>
        <p className="font-ui text-sm text-cream/90 leading-relaxed max-w-4xl">
          Both products run on the same sovereign database. When a farmer logs crop sowing in Dewas on the mobile app, the FPO receives aggregation data, the university agronomy team receives telemetry, and the district dashboard gains real-time regional acreage intelligence.
        </p>
      </div>
    </div>
  );
}
