"use client";

import React, { useState } from "react";
import Link from "next/link";
import { ArrowLeft, ArrowRight, Building2, Database, HeartHandshake, Plus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { DataExplorer } from "@/components/crud/data-explorer";

const ORG_STEPS: StepItem[] = [
  { id: 1, label: "Identity" },
  { id: 2, label: "Mission & Scope" },
  { id: 3, label: "Review & Commit" },
];

export function OrganisationsWorkspace() {
  const [tab, setTab] = useState("organisations");
  const [step, setStep] = useState(1);
  const [orgName, setOrgName] = useState("");
  const [legalName, setLegalName] = useState("");
  const [orgDesc, setOrgDesc] = useState("");
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<string | null>(null);

  const handleNext = () => {
    setMessage(null);
    if (step === 1 && !orgName.trim()) {
      setMessage("Please enter the organisation name.");
      return;
    }
    setStep((s) => Math.min(s + 1, 3));
  };

  const handleQuickCreateOrg = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setMessage(null);
    try {
      const slug = orgName.trim().toLowerCase().replace(/[^a-z0-9]+/g, "-");
      const res = await fetch("/api/crud/organisations/organisations", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          name: orgName.trim(),
          legal_name: (legalName.trim() || orgName.trim()),
          slug: `${slug}-${Date.now().toString().slice(-4)}`,
          description: orgDesc.trim() || null,
          organisation_status: "active",
        }),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error ?? "Failed to create organisation");
      }
      setOrgName("");
      setLegalName("");
      setOrgDesc("");
      setStep(1);
      setMessage("Organisation registered successfully.");
    } catch (err) {
      setMessage(err instanceof Error ? err.message : "Error");
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">05 · 06 · Institutions & Communities</span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">Organisations & Community Networks</h1>
        </div>
        <div className="flex gap-2">
          <Link href="/admin/modules/organisations"><Button variant="outline" size="sm"><Database className="w-3.5 h-3.5" />Org Schema</Button></Link>
          <Link href="/admin/modules/communities"><Button variant="outline" size="sm"><HeartHandshake className="w-3.5 h-3.5" />Community Schema</Button></Link>
        </div>
      </div>

      <Card className="p-5 space-y-4">
        <h2 className="font-heading text-lg font-bold text-government-blue flex items-center gap-2">
          <Plus className="w-4 h-4 text-[#D4AF37]" />New Organisation Registration
        </h2>
        <Stepper steps={ORG_STEPS} currentStep={step} />
        <form onSubmit={handleQuickCreateOrg} className="space-y-3">
          {step === 1 && (
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div className="space-y-1"><Label htmlFor="orgName">Organisation Name *</Label><Input id="orgName" value={orgName} onChange={(e) => setOrgName(e.target.value)} placeholder="Malwa Stewardship Collective" required /></div>
              <div className="space-y-1"><Label htmlFor="legalName">Legal / Registered Name</Label><Input id="legalName" value={legalName} onChange={(e) => setLegalName(e.target.value)} placeholder="Malwa Trust Society" /></div>
            </div>
          )}
          {step === 2 && (
            <div className="space-y-1"><Label htmlFor="orgDesc">Mission & Sector Focus</Label><Input id="orgDesc" value={orgDesc} onChange={(e) => setOrgDesc(e.target.value)} placeholder="Watershed restoration and village livelihood collective" /></div>
          )}
          {step === 3 && (
            <div className="p-3 bg-white/70 rounded-xl border border-[#EFE9DC] text-xs font-mono space-y-1">
              <div>Name: <span className="font-bold">{orgName}</span></div>
              <div>Legal: <span className="font-bold">{legalName || orgName}</span></div>
              <div>Focus: <span className="font-bold">{orgDesc || "None specified"}</span></div>
            </div>
          )}
          {message && <p className="font-mono text-xs text-heritage-brown">{message}</p>}
          <div className="flex items-center justify-between pt-2 border-t border-[#EFE9DC]">
            <Button type="button" variant="outline" size="sm" disabled={step === 1} onClick={() => setStep((s) => Math.max(s - 1, 1))}>
              <ArrowLeft className="w-3.5 h-3.5" /> Back
            </Button>
            {step < 3 ? (
              <Button type="button" variant="gold" size="sm" onClick={handleNext}>Next <ArrowRight className="w-3.5 h-3.5" /></Button>
            ) : (
              <Button type="submit" variant="gold" size="sm" disabled={saving}>{saving ? "Registering..." : "Complete Registration"}</Button>
            )}
          </div>
        </form>
      </Card>

      <Tabs value={tab} onValueChange={setTab}>
        <TabsList className="flex-wrap h-auto">
          <TabsTrigger value="organisations"><Building2 className="w-3.5 h-3.5 mr-1.5" />Organisations</TabsTrigger>
          <TabsTrigger value="communities"><HeartHandshake className="w-3.5 h-3.5 mr-1.5" />Communities</TabsTrigger>
          <TabsTrigger value="ngo_profiles">NGO Profiles</TabsTrigger>
          <TabsTrigger value="fpo_profiles">FPO Profiles</TabsTrigger>
        </TabsList>
        <TabsContent value="organisations" className="mt-4"><Card className="p-5"><DataExplorer schema="organisations" table="organisations" /></Card></TabsContent>
        <TabsContent value="communities" className="mt-4"><Card className="p-5"><DataExplorer schema="communities" table="communities" /></Card></TabsContent>
        <TabsContent value="ngo_profiles" className="mt-4"><Card className="p-5"><DataExplorer schema="organisations" table="ngo_profiles" /></Card></TabsContent>
        <TabsContent value="fpo_profiles" className="mt-4"><Card className="p-5"><DataExplorer schema="organisations" table="fpo_profiles" /></Card></TabsContent>
      </Tabs>
    </div>
  );
}
