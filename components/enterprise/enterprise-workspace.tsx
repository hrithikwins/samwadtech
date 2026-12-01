"use client";

import React, { useState } from "react";
import Link from "next/link";
import {
  ArrowLeft,
  ArrowRight,
  Cpu,
  Database,
  Package,
  Plus,
  Save,
  ShoppingBag,
  Store,
  Wrench,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { DataExplorer } from "@/components/crud/data-explorer";
import { useAppContext } from "@/components/providers/app-context";

const ENTERPRISE_TABS = [
  { id: "enterprise_profiles", label: "Enterprises", icon: Store },
  { id: "business_products", label: "Products", icon: Package },
  { id: "business_services", label: "Services", icon: Wrench },
  { id: "business_orders", label: "Orders", icon: ShoppingBag },
  { id: "business_facilities", label: "Solar IT Labs", icon: Cpu },
];

const ENTERPRISE_STEPS: StepItem[] = [
  { id: 1, label: "Enterprise Identity" },
  { id: 2, label: "Sector & Model" },
  { id: 3, label: "Review & Register" },
];

const ENTERPRISE_KINDS = [
  { value: "artisan_enterprise", label: "Artisan & Handloom Collective" },
  { value: "msme", label: "Rural MSME / Small Industry" },
  { value: "producer_enterprise", label: "Farmer / Forest Producer Org (FPO)" },
  { value: "tribal_enterprise", label: "Tribal & Indigenous Produce Enterprise" },
  { value: "service_business", label: "Solar IT Lab / Equipment Services" },
  { value: "rural_tourism", label: "Rural & Cultural Tourism" },
  { value: "community_enterprise", label: "Community & SHG Collective" },
];

export function EnterpriseWorkspace() {
  const { session } = useAppContext();
  const [tab, setTab] = useState("enterprise_profiles");
  const [step, setStep] = useState(1);
  const [name, setName] = useState("");
  const [kind, setKind] = useState("artisan_enterprise");
  const [governanceModel, setGovernanceModel] = useState("FPO / Cooperative");
  const [isCommunityOwned, setIsCommunityOwned] = useState(true);
  const [description, setDescription] = useState("");
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [refreshKey, setRefreshKey] = useState(0);

  const handleNext = () => {
    setMessage(null);
    if (step === 1 && !name.trim()) {
      setMessage("Please enter the legal or operational enterprise name.");
      return;
    }
    setStep((s) => Math.min(s + 1, 3));
  };

  const handleCreateEnterprise = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setMessage(null);
    try {
      const slug = name.trim().toLowerCase().replace(/[^a-z0-9]+/g, "-");
      const res = await fetch("/api/crud/enterprise/enterprise_profiles", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          enterprise_name: name.trim(),
          slug: `${slug}-${Date.now().toString().slice(-4)}`,
          enterprise_kind: kind,
          governance_model: governanceModel,
          is_community_owned: isCommunityOwned,
          description: description.trim() || null,
          status: "active",
          owner_user_id: session?.userId || "01900000-0000-7000-8000-000000000001",
        }),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error ?? "Failed to create enterprise profile");
      }
      setName("");
      setDescription("");
      setStep(1);
      setMessage("Enterprise registered successfully.");
      setRefreshKey((k) => k + 1);
    } catch (err) {
      setMessage(err instanceof Error ? err.message : "Error creating enterprise");
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">
            10 · Rural Enterprise, Artisans & Solar IT Labs
          </span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">
            MSMEs · Artisans · Commerce · Labs
          </h1>
          <p className="font-ui text-sm text-charcoal/80 max-w-2xl">
            Manage rural MSMEs, artisan catalogues, service offerings,
            procurement orders, and community Solar IT Labs.
          </p>
        </div>
        <Link href="/admin/modules/enterprise">
          <Button variant="outline" size="sm">
            <Database className="w-3.5 h-3.5" />
            All Enterprise Tables
          </Button>
        </Link>
      </div>

      {/* Multi-Step Enterprise Quick-Onboarding Stepper */}
      <Card className="p-5 space-y-4 bg-white/90 border-[#ebdcd9]">
        <div className="flex items-center justify-between border-b border-[#ebdcd9] pb-3">
          <h2 className="font-heading text-lg font-bold text-government-blue flex items-center gap-2">
            <Plus className="w-4 h-4 text-[#D4AF37]" />
            New Rural Enterprise Registration
          </h2>
          <span className="font-mono text-[11px] text-[#5a4632]">
            Step {step} of 3
          </span>
        </div>

        <Stepper steps={ENTERPRISE_STEPS} currentStep={step} />

        {message && (
          <div
            className={`p-3 rounded-xl text-xs font-mono ${
              message.includes("Error") || message.includes("Please")
                ? "bg-red-50 text-red-700 border border-red-200"
                : "bg-emerald-50 text-emerald-800 border border-emerald-200"
            }`}
          >
            {message}
          </div>
        )}

        <form onSubmit={handleCreateEnterprise} className="space-y-4">
          {step === 1 && (
            <div className="space-y-4">
              <div>
                <Label htmlFor="ent-name" className="text-xs font-bold text-[#1f4e5b]">
                  Enterprise / Unit Name *
                </Label>
                <Input
                  id="ent-name"
                  placeholder="e.g. Nimar Handloom Weavers Producer Co-op"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  className="mt-1"
                  required
                />
              </div>
              <div>
                <Label htmlFor="ent-gov" className="text-xs font-bold text-[#1f4e5b]">
                  Governance Model
                </Label>
                <Input
                  id="ent-gov"
                  placeholder="e.g. FPO / Section 8 / Self Help Group (SHG) / Pvt Ltd"
                  value={governanceModel}
                  onChange={(e) => setGovernanceModel(e.target.value)}
                  className="mt-1"
                />
              </div>
            </div>
          )}

          {step === 2 && (
            <div className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <Label htmlFor="ent-kind" className="text-xs font-bold text-[#1f4e5b]">
                    Sector Classification *
                  </Label>
                  <select
                    id="ent-kind"
                    value={kind}
                    onChange={(e) => setKind(e.target.value)}
                    className="w-full mt-1 h-10 px-3 rounded-xl border border-[#d6c7b2] bg-white text-xs font-ui text-[#2c221e] focus:outline-none focus:ring-2 focus:ring-[#1f4e5b]"
                  >
                    {ENTERPRISE_KINDS.map((k) => (
                      <option key={k.value} value={k.value}>
                        {k.label}
                      </option>
                    ))}
                  </select>
                </div>
                <div>
                  <Label htmlFor="ent-ownership" className="text-xs font-bold text-[#1f4e5b]">
                    Ownership Structure
                  </Label>
                  <select
                    id="ent-ownership"
                    value={isCommunityOwned ? "yes" : "no"}
                    onChange={(e) => setIsCommunityOwned(e.target.value === "yes")}
                    className="w-full mt-1 h-10 px-3 rounded-xl border border-[#d6c7b2] bg-white text-xs font-ui text-[#2c221e] focus:outline-none focus:ring-2 focus:ring-[#1f4e5b]"
                  >
                    <option value="yes">Community / Cooperative Owned (Yes)</option>
                    <option value="no">Privately / Individual Owned (No)</option>
                  </select>
                </div>
              </div>

              <div>
                <Label htmlFor="ent-desc" className="text-xs font-bold text-[#1f4e5b]">
                  Description & Value Addition Scope
                </Label>
                <textarea
                  id="ent-desc"
                  rows={2}
                  placeholder="Brief summary of artisan crafts, processing capabilities, or community services."
                  value={description}
                  onChange={(e) => setDescription(e.target.value)}
                  className="w-full mt-1 p-2.5 rounded-xl border border-[#d6c7b2] bg-white text-xs font-ui text-[#2c221e] focus:outline-none focus:ring-2 focus:ring-[#1f4e5b]"
                />
              </div>
            </div>
          )}

          {step === 3 && (
            <div className="space-y-3 bg-[#fbf7f6] p-4 rounded-xl border border-[#ebdcd9] text-xs">
              <h3 className="font-heading font-bold text-sm text-[#1f4e5b]">
                Review Enterprise Profile Before Committing
              </h3>
              <div className="grid grid-cols-2 gap-2 text-charcoal/80">
                <div>
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    Enterprise Name
                  </span>
                  <span className="font-medium text-[#1f4e5b]">{name || "—"}</span>
                </div>
                <div>
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    Classification
                  </span>
                  <span>{ENTERPRISE_KINDS.find((k) => k.value === kind)?.label}</span>
                </div>
                <div>
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    Governance Model
                  </span>
                  <span>{governanceModel || "—"}</span>
                </div>
                <div>
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    Community Owned
                  </span>
                  <span>{isCommunityOwned ? "Yes (Cooperative)" : "No (Private)"}</span>
                </div>
                {description && (
                  <div className="col-span-2">
                    <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                      Description
                    </span>
                    <span>{description}</span>
                  </div>
                )}
              </div>
            </div>
          )}

          <div className="flex items-center justify-between border-t border-[#ebdcd9] pt-3">
            <Button
              type="button"
              variant="outline"
              size="sm"
              disabled={step === 1}
              onClick={() => setStep((s) => Math.max(s - 1, 1))}
            >
              <ArrowLeft className="w-3.5 h-3.5 mr-1" />
              Previous
            </Button>
            {step < 3 ? (
              <Button type="button" variant="gold" size="sm" onClick={handleNext}>
                Next Step
                <ArrowRight className="w-3.5 h-3.5 ml-1" />
              </Button>
            ) : (
              <Button type="submit" variant="gold" size="sm" disabled={saving}>
                <Save className="w-3.5 h-3.5 mr-1" />
                {saving ? "Registering..." : "Confirm & Register"}
              </Button>
            )}
          </div>
        </form>
      </Card>

      <Tabs value={tab} onValueChange={setTab}>
        <TabsList className="flex-wrap h-auto">
          {ENTERPRISE_TABS.map((item) => {
            const Icon = item.icon;
            return (
              <TabsTrigger key={item.id} value={item.id} className="gap-1.5">
                <Icon className="w-3.5 h-3.5" />
                {item.label}
              </TabsTrigger>
            );
          })}
        </TabsList>

        {ENTERPRISE_TABS.map((item) => (
          <TabsContent key={item.id} value={item.id} className="mt-5">
            <Card className="p-5 sm:p-6">
              <DataExplorer
                key={`${item.id}-${refreshKey}`}
                schema="enterprise"
                table={item.id}
              />
            </Card>
          </TabsContent>
        ))}
      </Tabs>
    </div>
  );
}
