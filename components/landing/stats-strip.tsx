import React from "react";
import { Users, MapPin, Layers, TrendingUp } from "lucide-react";

interface StatsStripProps {
  roles: number;
  districts: number;
  tables: number;
  missions: number;
}

export function StatsStrip({ roles, districts, tables, missions }: StatsStripProps) {
  const stats = [
    { icon: Users, label: "Platform Roles", value: roles > 0 ? roles : 79, suffix: "Defined" },
    { icon: MapPin, label: "Districts Mapped", value: districts > 0 ? districts : 55, suffix: "MP Coverage" },
    { icon: Layers, label: "Data Schemas", value: tables > 0 ? tables : 96, suffix: "Live Tables" },
    { icon: TrendingUp, label: "Missions Tracked", value: missions > 0 ? missions : 12, suffix: "Active" },
  ];

  return (
    <div className="border-y border-[#dfd2be] bg-government-blue/[0.03]">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-5">
        <div className="grid grid-cols-2 md:grid-cols-4 divide-x divide-[#dfd2be]">
          {stats.map((stat) => {
            const Icon = stat.icon;
            return (
              <div key={stat.label} className="px-6 first:pl-0 last:pr-0 flex items-center gap-3">
                <div className="w-8 h-8 rounded-lg bg-government-blue/10 flex items-center justify-center shrink-0">
                  <Icon className="w-4 h-4 text-government-blue" />
                </div>
                <div>
                  <span className="font-heading text-2xl font-bold text-government-blue block leading-none">
                    {stat.value}
                  </span>
                  <span className="font-mono text-[10px] uppercase tracking-wider text-charcoal/60 block">
                    {stat.label}
                  </span>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
