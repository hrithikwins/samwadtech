"use client";

import React, { useState } from "react";
import Link from "next/link";
import {
  ArrowLeft,
  ArrowRight,
  Award,
  Database,
  FileCheck,
  Megaphone,
  Newspaper,
  Plus,
  Save,
  Video,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Stepper, type StepItem } from "@/components/ui/stepper";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { DataExplorer } from "@/components/crud/data-explorer";
import { useAppContext } from "@/components/providers/app-context";

const MEDIA_TABS = [
  { id: "stories", label: "Stories", icon: Newspaper },
  { id: "campaigns", label: "Campaigns", icon: Megaphone },
  { id: "creator_profiles", label: "Creators", icon: Video },
  { id: "ambassador_profiles", label: "Ambassadors", icon: Award },
  { id: "media_releases", label: "Media Consent", icon: FileCheck },
];

const STORY_STEPS: StepItem[] = [
  { id: 1, label: "Narrative & Scope" },
  { id: 2, label: "Content & Summary" },
  { id: 3, label: "Review & Publish" },
];

export function MediaWorkspace() {
  const { session } = useAppContext();
  const [tab, setTab] = useState("stories");
  const [step, setStep] = useState(1);
  const [title, setTitle] = useState("");
  const [visibility, setVisibility] = useState("public");
  const [summary, setSummary] = useState("");
  const [body, setBody] = useState("");
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<string | null>(null);
  const [refreshKey, setRefreshKey] = useState(0);

  const handleNext = () => {
    setMessage(null);
    if (step === 1 && !title.trim()) {
      setMessage("Please enter the story headline / title.");
      return;
    }
    setStep((s) => Math.min(s + 1, 3));
  };

  const handleCreateStory = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    setMessage(null);
    try {
      const slug = title.trim().toLowerCase().replace(/[^a-z0-9]+/g, "-");
      const res = await fetch("/api/crud/media/stories", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          title: title.trim(),
          slug: `${slug}-${Date.now().toString().slice(-4)}`,
          summary: summary.trim() || title.trim(),
          body: body.trim() || summary.trim() || title.trim(),
          status: "published",
          visibility,
          published_at: new Date().toISOString(),
          author_user_id: session?.userId || "01900000-0000-7000-8000-000000000001",
        }),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error ?? "Failed to publish story");
      }
      setTitle("");
      setSummary("");
      setBody("");
      setStep(1);
      setMessage("Story successfully published.");
      setRefreshKey((k) => k + 1);
    } catch (err) {
      setMessage(err instanceof Error ? err.message : "Error publishing story");
    } finally {
      setSaving(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="space-y-2">
          <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">
            11 · SamwadTech Media Storytelling & Ambassadors
          </span>
          <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">
            Stories · Campaigns · Creators · Consent
          </h1>
          <p className="font-ui text-sm text-charcoal/80 max-w-2xl">
            Publish verified regional stories, coordinate awareness campaigns,
            onboard creators and ambassadors, and track media consent releases.
          </p>
        </div>
        <Link href="/admin/modules/media">
          <Button variant="outline" size="sm">
            <Database className="w-3.5 h-3.5" />
            All Media Tables
          </Button>
        </Link>
      </div>

      {/* Multi-Step Story Publishing Stepper */}
      <Card className="p-5 space-y-4 bg-white/90 border-[#ebdcd9]">
        <div className="flex items-center justify-between border-b border-[#ebdcd9] pb-3">
          <h2 className="font-heading text-lg font-bold text-government-blue flex items-center gap-2">
            <Plus className="w-4 h-4 text-[#D4AF37]" />
            Publish New Regional Story
          </h2>
          <span className="font-mono text-[11px] text-[#5a4632]">
            Step {step} of 3
          </span>
        </div>

        <Stepper steps={STORY_STEPS} currentStep={step} />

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

        <form onSubmit={handleCreateStory} className="space-y-4">
          {step === 1 && (
            <div className="space-y-4">
              <div>
                <Label htmlFor="story-title" className="text-xs font-bold text-[#1f4e5b]">
                  Story Headline / Title *
                </Label>
                <Input
                  id="story-title"
                  placeholder="e.g. Nimar Valley Precision Irrigation: Transforming Gram Panchayat Yields"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  className="mt-1"
                  required
                />
              </div>
              <div>
                <Label htmlFor="story-vis" className="text-xs font-bold text-[#1f4e5b]">
                  Audience Visibility
                </Label>
                <select
                  id="story-vis"
                  value={visibility}
                  onChange={(e) => setVisibility(e.target.value)}
                  className="w-full mt-1 h-10 px-3 rounded-xl border border-[#d6c7b2] bg-white text-xs font-ui text-[#2c221e] focus:outline-none focus:ring-2 focus:ring-[#1f4e5b]"
                >
                  <option value="public">Public (Open Web & Mobile App)</option>
                  <option value="platform">Platform Registered Users</option>
                  <option value="community">Local Community Members Only</option>
                  <option value="private">Internal Review Only</option>
                </select>
              </div>
            </div>
          )}

          {step === 2 && (
            <div className="space-y-4">
              <div>
                <Label htmlFor="story-sum" className="text-xs font-bold text-[#1f4e5b]">
                  Narrative Synopsis / Lead
                </Label>
                <Input
                  id="story-sum"
                  placeholder="Concise 1-2 sentence lead for cards and preview strips"
                  value={summary}
                  onChange={(e) => setSummary(e.target.value)}
                  className="mt-1"
                />
              </div>
              <div>
                <Label htmlFor="story-body" className="text-xs font-bold text-[#1f4e5b]">
                  Full Narrative Body
                </Label>
                <textarea
                  id="story-body"
                  rows={4}
                  placeholder="Detailed storytelling, field quotes, data points, or impact observations."
                  value={body}
                  onChange={(e) => setBody(e.target.value)}
                  className="w-full mt-1 p-2.5 rounded-xl border border-[#d6c7b2] bg-white text-xs font-ui text-[#2c221e] focus:outline-none focus:ring-2 focus:ring-[#1f4e5b]"
                />
              </div>
            </div>
          )}

          {step === 3 && (
            <div className="space-y-3 bg-[#fbf7f6] p-4 rounded-xl border border-[#ebdcd9] text-xs">
              <h3 className="font-heading font-bold text-sm text-[#1f4e5b]">
                Review Story Details Before Publishing
              </h3>
              <div className="grid grid-cols-2 gap-2 text-charcoal/80">
                <div className="col-span-2">
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    Headline
                  </span>
                  <span className="font-medium text-[#1f4e5b]">{title || "—"}</span>
                </div>
                <div>
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    Visibility
                  </span>
                  <span className="capitalize">{visibility}</span>
                </div>
                <div>
                  <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                    Status
                  </span>
                  <span className="text-emerald-700 font-semibold">Published Immediately</span>
                </div>
                {summary && (
                  <div className="col-span-2">
                    <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                      Lead Synopsis
                    </span>
                    <span>{summary}</span>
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
                {saving ? "Publishing..." : "Confirm & Publish Story"}
              </Button>
            )}
          </div>
        </form>
      </Card>

      <Tabs value={tab} onValueChange={setTab}>
        <TabsList className="flex-wrap h-auto">
          {MEDIA_TABS.map((item) => {
            const Icon = item.icon;
            return (
              <TabsTrigger key={item.id} value={item.id} className="gap-1.5">
                <Icon className="w-3.5 h-3.5" />
                {item.label}
              </TabsTrigger>
            );
          })}
        </TabsList>

        {MEDIA_TABS.map((item) => (
          <TabsContent key={item.id} value={item.id} className="mt-5">
            <Card className="p-5 sm:p-6">
              <DataExplorer
                key={`${item.id}-${refreshKey}`}
                schema="media"
                table={item.id}
              />
            </Card>
          </TabsContent>
        ))}
      </Tabs>
    </div>
  );
}
