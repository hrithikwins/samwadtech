"use client";

import React, { useState } from "react";
import Link from "next/link";
import { ArrowLeft, ArrowRight, Database, Layers, MapPin, Plus } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import { DataExplorer } from "@/components/crud/data-explorer";

export interface GeoUnitRow {
  id: string;
  unit_type: string;
  name: string;
  local_name: string | null;
  hierarchy_path: string;
  lgd_code: string | null;
}

const GEO_STEPS: StepItem[] = [
  { id: 1, label: "Classification" },
  { id: 2, label: "Nomenclature" },
  { id: 3, label: "Spatial Hierarchy" },
];

export function GeographyWorkspace({ initialUnits }: { initialUnits: GeoUnitRow[] }) {
  const [units, setUnits] = useState<GeoUnitRow[]>(initialUnits);
  const [step, setStep] = useState(1);
  const [name, setName] = useState("");
  const [localName, setLocalName] = useState("");
  const [unitType, setUnitType] = useState("block");
  const [path, setPath] = useState("in.mp.indore.");
  const [saving, setSaving] = useState(false);

  const handleNext = () => {
    if (step === 1 && !unitType.trim()) return;
    if (step === 2 && !name.trim()) return;
    setStep((s) => Math.min(s + 1, 3));
  };

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    try {
      const slug = name.trim().toLowerCase().replace(/[^a-z0-9]+/g, "_");
      const fullPath = path.endsWith(".") ? `${path}${slug}` : `${path}.${slug}`;
      const res = await fetch("/api/crud/geography/administrative_units", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          unit_type: unitType,
          name: name.trim(),
          local_name: localName.trim() || null,
          hierarchy_path: fullPath,
          country_code: "IN",
          is_active: true,
        }),
      });
      if (res.ok) {
        const { row } = (await res.json()) as { row: GeoUnitRow };
        setUnits((prev) => [row, ...prev]);
        setName("");
        setLocalName("");
        setStep(1);
      }
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">04 · Civic & Regional Geography</span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">Regional Hierarchy & GIS Units</h1>
        </div>
        <Link href="/admin/modules/geography"><Button variant="outline" size="sm"><Database className="w-3.5 h-3.5" />All Geography Tables</Button></Link>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        <Card className="lg:col-span-5 p-5 space-y-4">
          <h2 className="font-heading text-lg font-bold text-government-blue flex items-center gap-2">
            <Plus className="w-4 h-4 text-[#D4AF37]" />Register New Administrative Unit
          </h2>
          <Stepper steps={GEO_STEPS} currentStep={step} />
          <form onSubmit={handleAdd} className="space-y-3">
            {step === 1 && (
              <div className="space-y-1">
                <Label htmlFor="unitType">Administrative Scope *</Label>
                <Input id="unitType" value={unitType} onChange={(e) => setUnitType(e.target.value)} placeholder="district / block / gram_panchayat / village" required />
              </div>
            )}
            {step === 2 && (
              <div className="space-y-3">
                <div className="space-y-1"><Label htmlFor="geoName">English Title *</Label><Input id="geoName" value={name} onChange={(e) => setName(e.target.value)} placeholder="Mhow" required /></div>
                <div className="space-y-1"><Label htmlFor="geoLocal">Local Hindi Name</Label><Input id="geoLocal" value={localName} onChange={(e) => setLocalName(e.target.value)} placeholder="महू" /></div>
              </div>
            )}
            {step === 3 && (
              <div className="space-y-3">
                <div className="space-y-1"><Label htmlFor="geoPath">Regional Hierarchy Path *</Label><Input id="geoPath" value={path} onChange={(e) => setPath(e.target.value)} required /></div>
                <div className="p-3 bg-white/70 rounded-xl border border-[#EFE9DC] text-xs font-mono space-y-1">
                  <div>Type: <span className="font-bold">{unitType}</span></div>
                  <div>Name: <span className="font-bold">{name} {localName ? `(${localName})` : ""}</span></div>
                </div>
              </div>
            )}
            <div className="flex items-center justify-between pt-2 border-t border-[#EFE9DC]">
              <Button type="button" variant="outline" size="sm" disabled={step === 1} onClick={() => setStep((s) => Math.max(s - 1, 1))}>
                <ArrowLeft className="w-3.5 h-3.5" /> Back
              </Button>
              {step < 3 ? (
                <Button type="button" variant="gold" size="sm" onClick={handleNext}>Next <ArrowRight className="w-3.5 h-3.5" /></Button>
              ) : (
                <Button type="submit" variant="gold" size="sm" disabled={saving}>{saving ? "Saving..." : "Commit Unit"}</Button>
              )}
            </div>
          </form>
        </Card>

        <div className="lg:col-span-7 grid grid-cols-1 sm:grid-cols-2 gap-3">
          {units.map((u) => (
            <Card key={u.id} className="p-3.5 space-y-1.5">
              <div className="flex items-center justify-between">
                <Badge variant="gold"><Layers className="w-3 h-3" />{u.unit_type}</Badge>
                <span className="font-mono text-[9px] text-heritage-brown truncate max-w-[140px]">{u.hierarchy_path}</span>
              </div>
              <h3 className="font-heading text-lg font-bold text-government-blue flex items-center gap-1.5 truncate">
                <MapPin className="w-3.5 h-3.5 text-[#D4AF37] shrink-0" />
                <span className="truncate">{u.name} {u.local_name ? `· ${u.local_name}` : ""}</span>
              </h3>
            </Card>
          ))}
        </div>
      </div>

      <Card className="p-5 sm:p-6"><DataExplorer schema="geography" table="administrative_units" /></Card>
    </div>
  );
}
