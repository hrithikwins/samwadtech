"use client";

import Link from "next/link";
import { ArrowUpRight } from "lucide-react";
import type { ModuleInfo } from "@/lib/modules-catalog";
import { useAppContext } from "@/components/providers/app-context";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";
import { ModuleIcon } from "@/components/ui/module-icon";

interface ModuleWithCount extends ModuleInfo {
  tableCount: number;
}

export function ModuleGrid({ modules }: { modules: ModuleWithCount[] }) {
  const { locale } = useAppContext();

  return (
    <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-5">
      {modules.map((mod) => (
        <Link key={mod.schema} href={mod.href} className="group">
          <Card className="p-6 h-full hover:shadow-md hover:border-[#D4AF37]/60 relative overflow-hidden">
            <div className="absolute top-0 right-0 w-24 h-24 bg-[#D4AF37]/5 rounded-full blur-2xl pointer-events-none group-hover:bg-[#D4AF37]/15 transition-all duration-500" />
            <div className="flex items-start justify-between gap-3 mb-4">
              <div className="w-10 h-10 rounded-xl bg-government-blue/5 border border-government-blue/10 flex items-center justify-center">
                <ModuleIcon name={mod.icon} className="w-5 h-5 text-government-blue" />
              </div>
              <Badge variant="gold">{mod.tableCount} Tables</Badge>
            </div>
            <span className="font-mono text-[10px] uppercase tracking-[0.22em] text-heritage-brown block mb-1">
              {mod.folio} · {mod.schema}
            </span>
            <h3 className="font-heading text-2xl font-bold text-government-blue mb-2 flex items-center justify-between">
              <span>{locale === "hi" ? mod.titleHi : mod.title}</span>
              <ArrowUpRight className="w-4 h-4 opacity-40 group-hover:opacity-100 transition-opacity" />
            </h3>
            <p className="font-ui text-xs text-charcoal/80 leading-relaxed">
              {mod.description}
            </p>
          </Card>
        </Link>
      ))}
    </div>
  );
}
