"use client";

import React, { useState } from "react";
import Link from "next/link";
import { ArrowLeft, ArrowRight, Compass, Database, Layers, ListChecks, Milestone, Plus, Save } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { DataExplorer } from "@/components/crud/data-explorer";
import { useAppContext } from "@/components/providers/app-context";

const MISSION_TABS = [
  { id: "missions", label: "Missions", icon: Compass },
  { id: "mission_tasks", label: "Tasks", icon: ListChecks },
  { id: "mission_milestones", label: "Milestones", icon: Milestone },
  { id: "mission_types", label: "Types", icon: Layers },
  { id: "mission_statuses", label: "Statuses", icon: Layers },
];

const MISSION_STEPS: StepItem[] = [
  { id: 1, label: "Objective & Scope" },
  { id: 2, label: "Parameters & Dates" },
  { id: 3, label: "Review & Launch" },
];

export function MissionsWorkspace() {
  const { session } = useAppContext();
  const [activeTab, setActiveTab] = useState("missions");
  const [step, setStep] = useState(1);
  const [title, setTitle] = useState("");
  const [description, setDescription] = useState("");
  const [objectives, setObjectives] = useState("");
  const [targetDate, setTargetDate] = useState("2026-12-31");
  const [visibility, setVisibility] = useState("platform");
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [refreshKey, setRefreshKey] = useState(0);

  const handleNext = () => {
    setMessage(null);
    if (step === 1 && !title.trim()) {
      setMessage("Please enter the mission title.");
      return;
    }
    setStep((s) => Math.min(s + 1, 3));
  };

  const handleCreateMission = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setMessage(null);
    try {
      const slug = title.trim().toLowerCase().replace(/[^a-z0-9]+/g, "-");
      const res = await fetch("/api/crud/missions/missions", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          title: title.trim(),
          slug: `${slug}-${Date.now().toString().slice(-4)}`,
          description: description.trim() || null,
          objectives: objectives.trim() || null,
          status: "active",
          visibility,
          target_end_date: targetDate || null,
          created_by: session?.userId || "01900000-0000-7000-8000-000000000001",
        }),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error ?? "Failed to create mission");
      }
      setTitle("");
      setDescription("");
      setObjectives("");
      setStep(1);
      setMessage("Mission registered successfully.");
      setRefreshKey((k) => k + 1);
    } catch (err) {
      setMessage(err instanceof Error ? err.message : "Error creating mission");
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">
            07 · Shared Collaboration Engine
          </span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">
            Mission Control & Execution Workbench
          </h1>
          <p className="font-ui text-sm text-charcoal/80 max-w-2xl">
            Create, assign, and track regional development missions, tasks,
            milestones, and verification evidence across communities and partners.
          </p>
        </div>
        <Link href="/admin/modules/missions">
          <Button variant="outline" size="sm">
            <Database className="w-3.5 h-3.5" />
            All Mission Tables
          </Button>
        </Link>
      </div>

      {/* Multi-Step Mission Quick-Launch Stepper */}
      <Card className="p-5 space-y-4 bg-white/90 border-[#ebdcd9]">
        <div className="flex items-center justify-between border-b border-[#ebdcd9] pb-3">
          <h2 className="font-heading text-lg font-bold text-government-blue flex items-center gap-2">
            <Plus className="w-4 h-4 text-[#D4AF37]" />
            New Mission Registration
          </h2>
          <span className="font-mono text-[11px] text-[#5a4632]">
            Step {step} of 3
          </span>
        </div>

        <Stepper steps={MISSION_STEPS} currentStep={step} />

        {message && (
          <div className="p-3 rounded-xl bg-gold/10 border border-gold/30 text-xs font-mono text-government-blue">
            {message}
          </div>
        )}

        <form onSubmit={handleCreateMission} className="space-y-4">
          {step === 1 && (
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div className="space-y-1 sm:col-span-2">
                <Label htmlFor="mTitle">Mission Title *</Label>
                <Input
                  id="mTitle"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  placeholder="e.g. Malwa Watershed & Smart Canal Automation"
                  className="h-12 text-sm bg-[#fbf7f6]"
                  required
                />
              </div>
              <div className="space-y-1 sm:col-span-2">
                <Label htmlFor="mDesc">Description & Abstract</Label>
                <Input
                  id="mDesc"
                  value={description}
                  onChange={(e) => setDescription(e.target.value)}
                  placeholder="Comprehensive pilot connecting 120 village water committees..."
                  className="h-12 text-sm bg-[#fbf7f6]"
                />
              </div>
            </div>
          )}

          {step === 2 && (
            <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
              <div className="space-y-1 sm:col-span-2">
                <Label htmlFor="mObj">Key Deliverables & Objectives</Label>
                <Input
                  id="mObj"
                  value={objectives}
                  onChange={(e) => setObjectives(e.target.value)}
                  placeholder="Deploy solar telemetry, reduce canal runoff by 30%..."
                  className="h-12 text-sm bg-[#fbf7f6]"
                />
              </div>
              <div className="space-y-1">
                <Label htmlFor="mTarget">Target Completion</Label>
                <Input
                  id="mTarget"
                  type="date"
                  value={targetDate}
                  onChange={(e) => setTargetDate(e.target.value)}
                  className="h-12 text-sm font-mono bg-[#fbf7f6]"
                />
              </div>
              <div className="space-y-1">
                <Label htmlFor="mVis">Visibility</Label>
                <select
                  id="mVis"
                  value={visibility}
                  onChange={(e) => setVisibility(e.target.value)}
                  className="w-full h-12 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-3 font-mono text-sm"
                >
                  <option value="platform">Platform Wide</option>
                  <option value="public">Public</option>
                  <option value="community">Community Only</option>
                  <option value="private">Private</option>
                </select>
              </div>
            </div>
          )}

          {step === 3 && (
            <div className="p-4 bg-[#fbf7f6] rounded-xl border border-[#ebdcd9] text-xs font-mono space-y-2">
              <span className="font-bold text-government-blue uppercase block">
                Mission Deployment Specification
              </span>
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-2 text-[#5a4632]">
                <div><span className="text-[10px] uppercase block">Title</span><span className="font-semibold text-charcoal">{title}</span></div>
                <div><span className="text-[10px] uppercase block">Target Date</span><span className="font-semibold text-charcoal">{targetDate}</span></div>
                <div><span className="text-[10px] uppercase block">Visibility</span><span className="font-semibold text-charcoal capitalize">{visibility}</span></div>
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
                {saving ? "Launching..." : "Confirm & Launch Mission"}
              </Button>
            )}
          </div>
        </form>
      </Card>

      {/* Domain Tables Tabs */}
      <Tabs value={activeTab} onValueChange={setActiveTab}>
        <TabsList className="flex-wrap h-auto">
          {MISSION_TABS.map((tab) => {
            const Icon = tab.icon;
            return (
              <TabsTrigger key={tab.id} value={tab.id} className="gap-1.5">
                <Icon className="w-3.5 h-3.5" />
                {tab.label}
              </TabsTrigger>
            );
          })}
        </TabsList>

        {MISSION_TABS.map((tab) => (
          <TabsContent key={tab.id} value={tab.id} className="mt-5">
            <Card className="p-5 sm:p-6">
              <DataExplorer key={`${tab.id}-${refreshKey}`} schema="missions" table={tab.id} />
            </Card>
          </TabsContent>
        ))}
      </Tabs>
    </div>
  );
}
