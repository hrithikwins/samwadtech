"use client";

import React, { useState } from "react";
import Link from "next/link";
import { ArrowLeft, ArrowRight, Database, Droplets, HeartPulse, Landmark, Plus, Save, Sprout, Trees } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { DataExplorer } from "@/components/crud/data-explorer";
import { useAppContext } from "@/components/providers/app-context";

const DOMAIN_TABS = [
  { id: "civic_service_requests", label: "Civic Requests", icon: Landmark },
  { id: "agriculture_programmes", label: "Agriculture", icon: Sprout },
  { id: "environment_projects", label: "Environment", icon: Trees },
  { id: "waterbodies", label: "Waterbodies", icon: Droplets },
  { id: "health_programmes", label: "Public Health", icon: HeartPulse },
];

const DOMAIN_STEPS: StepItem[] = [
  { id: 1, label: "Sector & Priority" },
  { id: 2, label: "Issue & Specification" },
  { id: 3, label: "Review & Dispatch" },
];

export function DomainsWorkspace() {
  const { session } = useAppContext();
  const [tab, setTab] = useState("civic_service_requests");
  const [step, setStep] = useState(1);
  const [category, setCategory] = useState("water_supply");
  const [priority, setPriority] = useState("high");
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [refreshKey, setRefreshKey] = useState(0);

  const handleNext = () => {
    setMessage(null);
    if (step === 2 && !title.trim()) {
      setMessage("Please enter the request / programme title.");
      return;
    }
    setStep((s) => Math.min(s + 1, 3));
  };

  const handleCreateRequest = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setMessage(null);
    try {
      const res = await fetch("/api/crud/domains/civic_service_requests", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          service_category: category,
          title: title.trim(),
          description: description.trim() || title.trim(),
          priority,
          status: "pending",
          requested_by: session?.userId || "01900000-0000-7000-8000-000000000001",
        }),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error ?? "Failed to lodge request");
      }
      setTitle("");
      setDescription("");
      setStep(1);
      setMessage("Service request registered successfully.");
      setRefreshKey((k) => k + 1);
    } catch (err) {
      setMessage(err instanceof Error ? err.message : "Error submitting request");
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">
            08 · Sector Domain Operations
          </span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">
            Agriculture · Civic · Environment · Health
          </h1>
          <p className="font-ui text-sm text-charcoal/80 max-w-2xl">
            Manage sector programmes, civic service requests, watershed &
            waterbody restoration, and public health initiatives.
          </p>
        </div>
        <Link href="/admin/modules/domains">
          <Button variant="outline" size="sm">
            <Database className="w-3.5 h-3.5" />
            All Domain Tables
          </Button>
        </Link>
      </div>

      {/* Multi-Step Civic & Domain Onboarding Stepper */}
      <Card className="p-5 space-y-4 bg-white/90 border-[#ebdcd9]">
        <div className="flex items-center justify-between border-b border-[#ebdcd9] pb-3">
          <h2 className="font-heading text-lg font-bold text-government-blue flex items-center gap-2">
            <Plus className="w-4 h-4 text-[#D4AF37]" />
            New Domain Request & Initiative
          </h2>
          <span className="font-mono text-[11px] text-[#5a4632]">
            Step {step} of 3
          </span>
        </div>

        <Stepper steps={DOMAIN_STEPS} currentStep={step} />

        {message && (
          <div className="p-3 rounded-xl bg-gold/10 border border-gold/30 text-xs font-mono text-government-blue">
            {message}
          </div>
        )}

        <form onSubmit={handleCreateRequest} className="space-y-4">
          {step === 1 && (
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div className="space-y-1">
                <Label htmlFor="reqCat">Sector Domain Category</Label>
                <select
                  id="reqCat"
                  value={category}
                  onChange={(e) => setCategory(e.target.value)}
                  className="w-full h-12 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-3 font-mono text-sm"
                >
                  <option value="water_supply">Water Supply & Canal Irrigation</option>
                  <option value="agriculture_extension">Agriculture & Organic Soil Mission</option>
                  <option value="clean_energy">Solar IT Lab & Clean Energy</option>
                  <option value="public_health">Primary Rural Health & Wellness</option>
                  <option value="civic_roads">Rural Road Access & Transport</option>
                </select>
              </div>

              <div className="space-y-1">
                <Label htmlFor="reqPri">Operational Priority</Label>
                <select
                  id="reqPri"
                  value={priority}
                  onChange={(e) => setPriority(e.target.value)}
                  className="w-full h-12 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-3 font-mono text-sm"
                >
                  <option value="critical">Critical (Immediate Escalation)</option>
                  <option value="high">High Priority</option>
                  <option value="normal">Normal</option>
                  <option value="low">Low</option>
                </select>
              </div>
            </div>
          )}

          {step === 2 && (
            <div className="space-y-3">
              <div className="space-y-1">
                <Label htmlFor="reqTitle">Request Title / समस्या शीर्षक *</Label>
                <Input
                  id="reqTitle"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  placeholder="e.g. Borewell desiltation and solar feeder inspection in Hatod"
                  className="h-12 text-sm bg-[#fbf7f6]"
                  required
                />
              </div>
              <div className="space-y-1">
                <Label htmlFor="reqDesc">Detailed Field Description</Label>
                <Input
                  id="reqDesc"
                  value={description}
                  onChange={(e) => setDescription(e.target.value)}
                  placeholder="Impacts 40 farm plots; requires 3-phase pump replacement..."
                  className="h-12 text-sm bg-[#fbf7f6]"
                />
              </div>
            </div>
          )}

          {step === 3 && (
            <div className="p-4 bg-[#fbf7f6] rounded-xl border border-[#ebdcd9] text-xs font-mono space-y-2">
              <span className="font-bold text-government-blue uppercase block">
                Lodgement Specification Summary
              </span>
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-2 text-[#5a4632]">
                <div><span className="text-[10px] uppercase block">Sector</span><span className="font-semibold text-charcoal">{category}</span></div>
                <div><span className="text-[10px] uppercase block">Priority</span><span className="font-semibold text-charcoal uppercase">{priority}</span></div>
                <div><span className="text-[10px] uppercase block">Title</span><span className="font-semibold text-charcoal">{title}</span></div>
              </div>
            </div>
          )}

          <div className="flex items-center justify-between pt-2 border-t border-[#ebdcd9]">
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
                {saving ? "Lodging..." : "Lodge & Dispatch Request"}
              </Button>
            )}
          </div>
        </form>
      </Card>

      <Tabs value={tab} onValueChange={setTab}>
        <TabsList className="flex-wrap h-auto">
          {DOMAIN_TABS.map((item) => {
            const Icon = item.icon;
            return (
              <TabsTrigger key={item.id} value={item.id} className="gap-1.5">
                <Icon className="w-3.5 h-3.5" />
                {item.label}
              </TabsTrigger>
            );
          })}
        </TabsList>

        {DOMAIN_TABS.map((item) => (
          <TabsContent key={item.id} value={item.id} className="mt-5">
            <Card className="p-5 sm:p-6">
              <DataExplorer key={`${item.id}-${refreshKey}`} schema="domains" table={item.id} />
            </Card>
          </TabsContent>
        ))}
      </Tabs>
    </div>
  );
}
