"use client";

import React, { useState } from "react";
import Link from "next/link";
import {
  ArrowLeft,
  ArrowRight,
  FileCheck2,
  Handshake,
  Landmark,
  Plus,
  Receipt,
  Save,
  Scale,
  Sparkles,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { DataExplorer } from "@/components/crud/data-explorer";
import { useAppContext } from "@/components/providers/app-context";

const GOV_TABS = [
  { id: "partnerships", schema: "partnerships", table: "partnerships", label: "Partnerships", icon: Handshake },
  { id: "csr_programmes", schema: "partnerships", table: "csr_programmes", label: "CSR Programmes", icon: Landmark },
  { id: "funding_programmes", schema: "finance", table: "funding_programmes", label: "Funding", icon: Landmark },
  { id: "expenses", schema: "finance", table: "expenses", label: "Expenses", icon: Receipt },
  { id: "verification_requests", schema: "trust", table: "verification_requests", label: "Verifications", icon: FileCheck2 },
  { id: "audit_logs", schema: "trust", table: "audit_logs", label: "Audit Logs", icon: Scale },
  { id: "impact_indicators", schema: "intelligence", table: "impact_indicators", label: "Impact", icon: Sparkles },
];

const GOV_STEPS: StepItem[] = [
  { id: 1, label: "MoU Title & Status" },
  { id: 2, label: "Objectives & Timeline" },
  { id: 3, label: "Review & Propose" },
];

export function GovernanceWorkspace() {
  const { session } = useAppContext();
  const [tab, setTab] = useState("partnerships");
  const [step, setStep] = useState(1);
  const [title, setTitle] = useState("");
  const [status, setStatus] = useState("proposed");
  const [summary, setSummary] = useState("");
  const [objectives, setObjectives] = useState("");
  const [endDate, setEndDate] = useState("2026-12-31");
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [refreshKey, setRefreshKey] = useState(0);

  const handleNext = () => {
    setMessage(null);
    if (step === 1 && !title.trim()) {
      setMessage("Please enter the partnership / MoU title.");
      return;
    }
    setStep((s) => Math.min(s + 1, 3));
  };

  const handleCreatePartnership = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setMessage(null);
    try {
      const slug = title.trim().toLowerCase().replace(/[^a-z0-9]+/g, "-");
      const res = await fetch("/api/crud/partnerships/partnerships", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          title: title.trim(),
          slug: `${slug}-${Date.now().toString().slice(-4)}`,
          summary: summary.trim() || null,
          objectives: objectives.trim() || null,
          status,
          start_date: new Date().toISOString().split("T")[0],
          end_date: endDate || null,
          created_by: session?.userId || "01900000-0000-7000-8000-000000000001",
        }),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error ?? "Failed to create partnership");
      }
      setTitle("");
      setSummary("");
      setObjectives("");
      setStep(1);
      setMessage("Partnership MoU successfully created.");
      setRefreshKey((k) => k + 1);
    } catch (err) {
      setMessage(err instanceof Error ? err.message : "Error creating partnership");
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">
            12 · 13 · 14 · 15 · Partnerships, Finance, Trust & Impact
          </span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">
            Stewardship, Ledger & Verification
          </h1>
          <p className="font-ui text-sm text-charcoal/80 max-w-2xl">
            Manage institutional MoUs, CSR allocations, funding corpuses,
            expenses, verification decisions, immutable audit logs, and impact indicators.
          </p>
        </div>
        <div className="flex flex-wrap gap-2">
          <Link href="/admin/modules/finance"><Button variant="outline" size="sm">Finance</Button></Link>
          <Link href="/admin/modules/trust"><Button variant="outline" size="sm">Trust</Button></Link>
          <Link href="/admin/modules/intelligence"><Button variant="outline" size="sm">Intelligence</Button></Link>
        </div>
      </div>

      {/* Multi-Step Partnership MoU Stepper */}
      <Card className="p-5 space-y-4 bg-white/90 border-[#ebdcd9]">
        <div className="flex items-center justify-between border-b border-[#ebdcd9] pb-3">
          <h2 className="font-heading text-lg font-bold text-government-blue flex items-center gap-2">
            <Plus className="w-4 h-4 text-[#D4AF37]" />
            New Institutional MoU & Partnership
          </h2>
          <span className="font-mono text-[11px] text-[#5a4632]">
            Step {step} of 3
          </span>
        </div>

        <Stepper steps={GOV_STEPS} currentStep={step} />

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

        <form onSubmit={handleCreatePartnership} className="space-y-4">
          {step === 1 && (
            <div className="space-y-4">
              <div>
                <Label htmlFor="gov-title" className="text-xs font-bold text-[#1f4e5b]">
                  Partnership / MoU Title *
                </Label>
                <Input
                  id="gov-title"
                  placeholder="e.g. M.P. Rural Technology Mission · IIT Indore Joint Field Lab"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  className="mt-1"
                  required
                />
              </div>
              <div>
                <Label htmlFor="gov-status" className="text-xs font-bold text-[#1f4e5b]">
                  Initial Status
                </Label>
                <select
                  id="gov-status"
                  value={status}
                  onChange={(e) => setStatus(e.target.value)}
                  className="w-full mt-1 h-10 px-3 rounded-xl border border-[#d6c7b2] bg-white text-xs font-ui text-[#2c221e] focus:outline-none focus:ring-2 focus:ring-[#1f4e5b]"
                >
                  <option value="proposed">Proposed (Under Discussion)</option>
                  <option value="negotiating">Negotiating / Drafting Terms</option>
                  <option value="active">Active & Ratified</option>
                  <option value="draft">Internal Draft</option>
                </select>
              </div>
            </div>
          )}

          {step === 2 && (
            <div className="space-y-4">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div>
                  <Label htmlFor="gov-summary" className="text-xs font-bold text-[#1f4e5b]">
                    Brief Summary
                  </Label>
                  <Input
                    id="gov-summary"
                    placeholder="e.g. Joint incubation of artisan cooperatives in Malwa"
                    value={summary}
                    onChange={(e) => setSummary(e.target.value)}
                    className="mt-1"
                  />
                </div>
                <div>
                  <Label htmlFor="gov-date" className="text-xs font-bold text-[#1f4e5b]">
                    Target End Date
                  </Label>
                  <Input
                    id="gov-date"
                    type="date"
                    value={endDate}
                    onChange={(e) => setEndDate(e.target.value)}
                    className="mt-1"
                  />
                </div>
              </div>

              <div>
                <Label htmlFor="gov-obj" className="text-xs font-bold text-[#1f4e5b]">
                  Core MoU Objectives & Milestones
                </Label>
                <textarea
                  id="gov-obj"
                  rows={3}
                  placeholder="Specific deliverables, joint commitments, financial or infrastructure contributions."
                  value={objectives}
                  onChange={(e) => setObjectives(e.target.value)}
                  className="w-full mt-1 p-2.5 rounded-xl border border-[#d6c7b2] bg-white text-xs font-ui text-[#2c221e] focus:outline-none focus:ring-2 focus:ring-[#1f4e5b]"
                />
              </div>
            </div>
          )}

          {step === 3 && (
            <div className="space-y-3 bg-[#fbf7f6] p-4 rounded-xl border border-[#ebdcd9] text-xs">
              <h3 className="font-heading font-bold text-sm text-[#1f4e5b]">
                Review Partnership MoU Before Submission
              </h3>
              <div className="grid grid-cols-2 gap-2 text-charcoal/80">
                <div className="col-span-2">
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    MoU Title
                  </span>
                  <span className="font-medium text-[#1f4e5b]">{title || "—"}</span>
                </div>
                <div>
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    Status
                  </span>
                  <span className="capitalize">{status}</span>
                </div>
                <div>
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    Target End Date
                  </span>
                  <span>{endDate || "Open-ended"}</span>
                </div>
                {summary && (
                  <div className="col-span-2">
                    <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                      Summary
                    </span>
                    <span>{summary}</span>
                  </div>
                )}
                {objectives && (
                  <div className="col-span-2">
                    <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                      Objectives
                    </span>
                    <span>{objectives}</span>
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
                {saving ? "Registering..." : "Confirm & Propose MoU"}
              </Button>
            )}
          </div>
        </form>
      </Card>

      <Tabs value={tab} onValueChange={setTab}>
        <TabsList className="flex-wrap h-auto">
          {GOV_TABS.map((item) => {
            const Icon = item.icon;
            return (
              <TabsTrigger key={item.id} value={item.id} className="gap-1.5">
                <Icon className="w-3.5 h-3.5" />
                {item.label}
              </TabsTrigger>
            );
          })}
        </TabsList>

        {GOV_TABS.map((item) => (
          <TabsContent key={item.id} value={item.id} className="mt-5">
            <Card className="p-5 sm:p-6">
              <DataExplorer
                key={`${item.id}-${refreshKey}`}
                schema={item.schema}
                table={item.table}
              />
            </Card>
          </TabsContent>
        ))}
      </Tabs>
    </div>
  );
}
