"use client";

import React, { useEffect, useState } from "react";
import Link from "next/link";
import { Compass, ShieldCheck } from "lucide-react";
import { useAppContext } from "@/components/providers/app-context";
import { Button } from "@/components/ui/button";
import { Separator } from "@/components/ui/separator";
import { KpiStrip, type DashboardStats } from "@/components/home/kpi-strip";
import { ModuleGrid } from "@/components/home/module-grid";
import { MODULES_CATALOG, type ModuleInfo } from "@/lib/modules-catalog";

interface ModuleWithCount extends ModuleInfo {
  tableCount: number;
}

export function HomeClient({
  initialStats,
  initialModules,
}: {
  initialStats: DashboardStats;
  initialModules: ModuleWithCount[];
}) {
  const { locale, session } = useAppContext();
  const [stats, setStats] = useState<DashboardStats>(initialStats);
  const [modules, setModules] = useState<ModuleWithCount[]>(initialModules);

  useEffect(() => {
    fetch("/api/dashboard")
      .then((r) => (r.ok ? r.json() : null))
      .then((d) => d?.stats && setStats(d.stats))
      .catch(() => null);

    fetch("/api/schemas")
      .then((r) => (r.ok ? r.json() : null))
      .then((d) => d?.modules && setModules(d.modules))
      .catch(() => null);
  }, []);

  return (
    <div className="space-y-10">
      <section className="space-y-4">
        <span className="font-mono text-[10px] sm:text-xs text-[#D4AF37] tracking-[0.25em] uppercase font-bold block">
          00 · SamwadTech Regional Operating System
        </span>
        <h1 className="font-heading text-4xl sm:text-5xl lg:text-6xl font-bold text-government-blue tracking-tight">
          {locale === "hi"
            ? "संवादटेक · क्षेत्रीय विकास तंत्र"
            : "One Relational Core · Fifteen Living Modules"}
        </h1>
        <p className="font-body text-xl sm:text-2xl text-government-blue/85 max-w-2xl leading-relaxed">
          {locale === "hi"
            ? "समुदाय, संस्थाएँ, मिशन, शिक्षा, उद्यम और शासन एक साझा मंच पर।"
            : "Where citizens, villages, institutions, missions, and civic stewardship converge."}
        </p>
        <div className="flex flex-wrap items-center gap-3 pt-2">
          <Link href="/admin/missions">
            <Button variant="gold" size="lg">
              <Compass className="w-4 h-4" />
              Open Mission Engine
            </Button>
          </Link>
          <Link href="/admin/roles">
            <Button variant="outline" size="lg">
              <ShieldCheck className="w-4 h-4" />
              Role Matrix ({session?.roleName ?? "Super Administrator"})
            </Button>
          </Link>
        </div>
      </section>

      <KpiStrip stats={stats} />
      <Separator />

      <section className="space-y-5">
        <div>
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-heritage-brown block mb-1">
            01 · Database Schemas & Functional Workbenches
          </span>
          <h2 className="font-heading text-3xl font-bold text-government-blue">
            All Fifteen Domain Modules
          </h2>
        </div>
        <ModuleGrid
          modules={
            modules.length > 0
              ? modules
              : MODULES_CATALOG.map((m) => ({ ...m, tableCount: 0 }))
          }
        />
      </section>
    </div>
  );
}
