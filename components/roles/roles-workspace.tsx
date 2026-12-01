"use client";

import React, { useMemo, useState } from "react";
import { CheckCircle2, Search, Shield, Users } from "lucide-react";
import { useAppContext } from "@/components/providers/app-context";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";

export interface RoleFamilyItem {
  id: string;
  code: string;
  name: string;
  description: string | null;
}

export interface RoleItem {
  id: string;
  code: string;
  name: string;
  description: string | null;
  typical_scope_type: string | null;
  family_code: string | null;
  family_name: string | null;
}

export function RolesWorkspace({
  families,
  roles,
}: {
  families: RoleFamilyItem[];
  roles: RoleItem[];
}) {
  const { session, switchRole } = useAppContext();
  const [selectedFamily, setSelectedFamily] = useState("all");
  const [search, setSearch] = useState("");
  const [switching, setSwitching] = useState<string | null>(null);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return roles.filter((r) => {
      const matchFamily =
        selectedFamily === "all" || r.family_code === selectedFamily;
      const matchSearch =
        !q ||
        r.name.toLowerCase().includes(q) ||
        r.code.toLowerCase().includes(q);
      return matchFamily && matchSearch;
    });
  }, [roles, selectedFamily, search]);

  const handleActivate = async (code: string) => {
    setSwitching(code);
    try {
      await switchRole(code);
    } finally {
      setSwitching(null);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">
            03 · Hierarchical RBAC & Role Matrix
          </span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">
            Ten Role Families · Seventy-Nine Roles
          </h1>
          <p className="font-ui text-sm text-charcoal/80 max-w-2xl">
            Activate any institutional, community, domain, or regional role to
            inspect the platform under that role context.
          </p>
        </div>
        <Badge variant="gold">
          <Shield className="w-3.5 h-3.5" />
          Active: {session?.roleName ?? "Super Administrator"}
        </Badge>
      </div>

      <div className="flex flex-wrap items-center justify-between gap-4">
        <Tabs value={selectedFamily} onValueChange={setSelectedFamily}>
          <TabsList className="flex-wrap h-auto">
            <TabsTrigger value="all">All ({roles.length})</TabsTrigger>
            {families.map((fam) => (
              <TabsTrigger key={fam.code} value={fam.code}>
                {fam.name}
              </TabsTrigger>
            ))}
          </TabsList>
        </Tabs>

        <div className="relative w-full sm:w-64">
          <Search className="w-4 h-4 text-government-blue/50 absolute left-3 top-3" />
          <Input
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Filter roles..."
            className="pl-9"
          />
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
        {filtered.map((role) => {
          const isActive = session?.roleCode === role.code;
          return (
            <Card key={role.id} className="p-5 flex flex-col justify-between gap-4">
              <div className="space-y-2">
                <div className="flex items-center justify-between gap-2">
                  <Badge variant="outline">
                    <Users className="w-3 h-3" />
                    {role.typical_scope_type ?? "platform"}
                  </Badge>
                  <span className="font-mono text-[10px] uppercase tracking-wider text-heritage-brown">
                    {role.family_name ?? "General"}
                  </span>
                </div>
                <h3 className="font-heading text-xl font-bold text-government-blue">
                  {role.name}
                </h3>
                <p className="font-mono text-[11px] text-charcoal/70">
                  {role.code}
                </p>
              </div>
              <Button
                variant={isActive ? "gold" : "outline"}
                size="sm"
                disabled={isActive || switching === role.code}
                onClick={() => void handleActivate(role.code)}
              >
                <CheckCircle2 className="w-3.5 h-3.5" />
                {isActive
                  ? "Active Role"
                  : switching === role.code
                  ? "Switching..."
                  : "Assume Role"}
              </Button>
            </Card>
          );
        })}
      </div>
    </div>
  );
}
