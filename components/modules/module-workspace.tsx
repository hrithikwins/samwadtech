"use client";

import React, { useMemo, useState } from "react";
import { Database, Search } from "lucide-react";
import type { ModuleInfo } from "@/lib/modules-catalog";
import { useAppContext } from "@/components/providers/app-context";
import { Badge } from "@/components/ui/badge";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { ModuleIcon } from "@/components/ui/module-icon";
import { DataExplorer } from "@/components/crud/data-explorer";
import { cn } from "@/lib/utils";

interface TableItem {
  name: string;
  rowEstimate: number;
}

export function ModuleWorkspace({
  moduleInfo,
  tables,
}: {
  moduleInfo: ModuleInfo;
  tables: TableItem[];
}) {
  const { locale } = useAppContext();
  const defaultTable =
    moduleInfo.featuredTables.find((t) => tables.some((x) => x.name === t)) ??
    tables[0]?.name ??
    "";

  const [selectedTable, setSelectedTable] = useState(defaultTable);
  const [tableFilter, setTableFilter] = useState("");

  const filteredTables = useMemo(() => {
    const q = tableFilter.trim().toLowerCase();
    return q ? tables.filter((t) => t.name.toLowerCase().includes(q)) : tables;
  }, [tables, tableFilter]);

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">
            {moduleInfo.folio} · Schema {moduleInfo.schema}
          </span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue flex items-center gap-3">
            <ModuleIcon name={moduleInfo.icon} className="w-7 h-7 text-government-blue" />
            <span>{locale === "hi" ? moduleInfo.titleHi : moduleInfo.title}</span>
          </h1>
          <p className="font-ui text-sm text-charcoal/80 max-w-2xl">
            {moduleInfo.description}
          </p>
        </div>
        <Badge variant="gold">
          <Database className="w-3 h-3" />
          {tables.length} Tables
        </Badge>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6 items-start">
        <Card className="lg:col-span-3 p-4 space-y-3">
          <div className="relative">
            <Search className="w-3.5 h-3.5 text-government-blue/50 absolute left-3 top-3" />
            <Input
              value={tableFilter}
              onChange={(e) => setTableFilter(e.target.value)}
              placeholder="Filter tables..."
              className="pl-8 h-9 text-xs"
            />
          </div>
          <div className="max-h-[520px] overflow-y-auto space-y-1 pr-1">
            {filteredTables.map((t) => (
              <button
                key={t.name}
                type="button"
                onClick={() => setSelectedTable(t.name)}
                className={cn(
                  "w-full text-left px-3 py-2 rounded-xl font-mono text-xs flex items-center justify-between gap-2 transition-colors",
                  selectedTable === t.name
                    ? "bg-government-blue text-white"
                    : "text-charcoal hover:bg-cream"
                )}
              >
                <span className="truncate">{t.name}</span>
                <span className="text-[10px] opacity-70 shrink-0">
                  {t.rowEstimate}
                </span>
              </button>
            ))}
          </div>
        </Card>

        <div className="lg:col-span-9 min-w-0">
          {selectedTable ? (
            <Card className="p-5 sm:p-6 space-y-4">
              <div className="flex items-center justify-between border-b border-[#EFE9DC] pb-3">
                <div>
                  <span className="font-mono text-[10px] uppercase tracking-widest text-heritage-brown block">
                    Active Table
                  </span>
                  <h2 className="font-heading text-2xl font-bold text-government-blue">
                    {moduleInfo.schema}.{selectedTable}
                  </h2>
                </div>
              </div>
              <DataExplorer schema={moduleInfo.schema} table={selectedTable} />
            </Card>
          ) : null}
        </div>
      </div>
    </div>
  );
}
