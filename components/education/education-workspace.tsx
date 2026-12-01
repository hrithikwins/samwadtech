"use client";

import React, { useState } from "react";
import Link from "next/link";
import { ArrowLeft, ArrowRight, Award, BookOpen, Briefcase, Database, GraduationCap, Plus, Save, Users } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { DataExplorer } from "@/components/crud/data-explorer";

const EDU_TABS = [
  { id: "student_projects", label: "Student Projects", icon: BookOpen },
  { id: "rural_credit_projects", label: "Rural Credits", icon: Award },
  { id: "internships", label: "Internships", icon: Briefcase },
  { id: "institution_details", label: "Institutions", icon: GraduationCap },
  { id: "student_profiles", label: "Students", icon: Users },
];

const EDU_STEPS: StepItem[] = [
  { id: 1, label: "Project & Classification" },
  { id: 2, label: "Field Objectives & Abstract" },
  { id: 3, label: "Review & Enrol" },
];

export function EducationWorkspace() {
  const [tab, setTab] = useState("student_projects");
  const [step, setStep] = useState(1);
  const [title, setTitle] = useState("");
  const [abstract, setAbstract] = useState("");
  const [projectType, setProjectType] = useState("rural_credit");
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [refreshKey, setRefreshKey] = useState(0);

  const handleNext = () => {
    setMessage(null);
    if (step === 1 && !title.trim()) {
      setMessage("Please enter the student project title.");
      return;
    }
    setStep((s) => Math.min(s + 1, 3));
  };

  const handleCreateProject = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setMessage(null);
    try {
      const res = await fetch("/api/crud/education/student_projects", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          title: title.trim(),
          abstract: abstract.trim() || title.trim(),
          project_type: projectType,
          status: "in_progress",
          started_on: new Date().toISOString().split("T")[0],
        }),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error ?? "Failed to create project");
      }
      setTitle("");
      setAbstract("");
      setStep(1);
      setMessage("Project registered successfully.");
      setRefreshKey((k) => k + 1);
    } catch (err) {
      setMessage(err instanceof Error ? err.message : "Error creating project");
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">
            09 · Education Network & Rural Development Credits
          </span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">
            Academic Fieldwork & Rural Credits
          </h1>
          <p className="font-ui text-sm text-charcoal/80 max-w-2xl">
            Coordinate colleges, faculty mentors, student field projects,
            internships, and verified Rural Development Credit submissions.
          </p>
        </div>
        <Link href="/admin/modules/education">
          <Button variant="outline" size="sm">
            <Database className="w-3.5 h-3.5" />
            All Education Tables
          </Button>
        </Link>
      </div>

      {/* Multi-Step Student Project Onboarding Stepper */}
      <Card className="p-5 space-y-4 bg-white/90 border-[#ebdcd9]">
        <div className="flex items-center justify-between border-b border-[#ebdcd9] pb-3">
          <h2 className="font-heading text-lg font-bold text-government-blue flex items-center gap-2">
            <Plus className="w-4 h-4 text-[#D4AF37]" />
            Register Student Project & Rural Credit
          </h2>
          <span className="font-mono text-[11px] text-[#5a4632]">
            Step {step} of 3
          </span>
        </div>

        <Stepper steps={EDU_STEPS} currentStep={step} />

        {message && (
          <div className="p-3 rounded-xl bg-gold/10 border border-gold/30 text-xs font-mono text-government-blue">
            {message}
          </div>
        )}

        <form onSubmit={handleCreateProject} className="space-y-4">
          {step === 1 && (
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div className="space-y-1 sm:col-span-2">
                <Label htmlFor="pTitle">Academic Field Project Title *</Label>
                <Input
                  id="pTitle"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  placeholder="e.g. Village Micro-Irrigation Adoption & Soil Health Assessment"
                  className="h-12 text-sm bg-[#fbf7f6]"
                  required
                />
              </div>

              <div className="space-y-1">
                <Label htmlFor="pType">Project Curriculum Classification</Label>
                <select
                  id="pType"
                  value={projectType}
                  onChange={(e) => setProjectType(e.target.value)}
                  className="w-full h-12 rounded-xl border border-[#ebdcd9] bg-[#fbf7f6] px-3 font-mono text-sm"
                >
                  <option value="rural_credit">Rural Development Credit (NEP)</option>
                  <option value="internship">Field Internship Practicum</option>
                  <option value="research_dissertation">Academic Research Dissertation</option>
                  <option value="social_work">Community Action Project</option>
                </select>
              </div>
            </div>
          )}

          {step === 2 && (
            <div className="space-y-3">
              <div className="space-y-1">
                <Label htmlFor="pAbs">Project Abstract & Field Methodology</Label>
                <Input
                  id="pAbs"
                  value={abstract}
                  onChange={(e) => setAbstract(e.target.value)}
                  placeholder="Surveying 60 farmers in Hatod block to test sensor calibration..."
                  className="h-12 text-sm bg-[#fbf7f6]"
                />
              </div>
            </div>
          )}

          {step === 3 && (
            <div className="p-4 bg-[#fbf7f6] rounded-xl border border-[#ebdcd9] text-xs font-mono space-y-2">
              <span className="font-bold text-government-blue uppercase block">
                Project Registration Summary
              </span>
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-2 text-[#5a4632]">
                <div><span className="text-[10px] uppercase block">Type</span><span className="font-semibold text-charcoal">{projectType}</span></div>
                <div><span className="text-[10px] uppercase block">Status</span><span className="font-semibold text-charcoal">in_progress</span></div>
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
                {saving ? "Registering..." : "Confirm & Register Project"}
              </Button>
            )}
          </div>
        </form>
      </Card>

      <Tabs value={tab} onValueChange={setTab}>
        <TabsList className="flex-wrap h-auto">
          {EDU_TABS.map((item) => {
            const Icon = item.icon;
            return (
              <TabsTrigger key={item.id} value={item.id} className="gap-1.5">
                <Icon className="w-3.5 h-3.5" />
                {item.label}
              </TabsTrigger>
            );
          })}
        </TabsList>

        {EDU_TABS.map((item) => (
          <TabsContent key={item.id} value={item.id} className="mt-5">
            <Card className="p-5 sm:p-6">
              <DataExplorer key={`${item.id}-${refreshKey}`} schema="education" table={item.id} />
            </Card>
          </TabsContent>
        ))}
      </Tabs>
    </div>
  );
}
