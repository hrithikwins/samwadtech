import { Users, Building2, Compass, Shield, Database, MapPin } from "lucide-react";
import { Card } from "@/components/ui/card";

export interface DashboardStats {
  users: number;
  organisations: number;
  communities: number;
  missions: number;
  roles: number;
  states: number;
  districts: number;
  tables: number;
}

export function KpiStrip({ stats }: { stats: DashboardStats }) {
  const items = [
    { label: "Total Tables", value: stats.tables, icon: Database },
    { label: "Active Roles", value: stats.roles, icon: Shield },
    { label: "Missions", value: stats.missions, icon: Compass },
    { label: "Organisations", value: stats.organisations, icon: Building2 },
    { label: "Users", value: stats.users, icon: Users },
    { label: "States · Districts", value: `${stats.states} · ${stats.districts}`, icon: MapPin },
  ];

  return (
    <div className="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-6 gap-4">
      {items.map((item) => {
        const Icon = item.icon;
        return (
          <Card key={item.label} className="p-4 hover:shadow-md">
            <div className="flex items-center justify-between mb-2">
              <span className="font-mono text-[10px] uppercase tracking-wider text-heritage-brown">
                {item.label}
              </span>
              <Icon className="w-4 h-4 text-[#D4AF37]" />
            </div>
            <div className="font-heading text-2xl font-bold text-government-blue">
              {item.value}
            </div>
          </Card>
        );
      })}
    </div>
  );
}
