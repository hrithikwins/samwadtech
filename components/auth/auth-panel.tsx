"use client";

import React, { useState } from "react";
import { ArrowLeft, ArrowRight, LogOut, ShieldCheck, UserCheck } from "lucide-react";
import { useAppContext } from "@/components/providers/app-context";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Stepper, type StepItem } from "@/components/ui/stepper";

const ONBOARDING_STEPS: StepItem[] = [
  { id: 1, label: "Persona" },
  { id: 2, label: "Contact & Auth" },
  { id: 3, label: "Review & Activate" },
];

export function AuthPanel() {
  const { session, refreshSession } = useAppContext();
  const [step, setStep] = useState(1);
  const [displayName, setDisplayName] = useState("");
  const [email, setEmail] = useState("");
  const [status, setStatus] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const handleNext = () => {
    setStatus(null);
    if (step === 1 && !displayName.trim()) {
      setStatus("Please enter your full name.");
      return;
    }
    if (step === 2 && (!email.trim() || !email.includes("@"))) {
      setStatus("Please enter a valid email address.");
      return;
    }
    setStep((s) => Math.min(s + 1, 3));
  };

  const handleSubmit = async () => {
    setLoading(true);
    setStatus(null);
    try {
      const res = await fetch("/api/auth/session", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ displayName, email }),
      });
      if (!res.ok) {
        const err = await res.json();
        throw new Error(err.error ?? "Authentication failed");
      }
      await refreshSession();
      setStatus("Identity successfully registered and activated in the Unified Citizen Registry.");
    } catch (err) {
      setStatus(err instanceof Error ? err.message : "Failed");
    } finally {
      setLoading(false);
    }
  };

  const handleReset = async () => {
    await fetch("/api/auth/session", { method: "DELETE" });
    await refreshSession();
    setStep(1);
    setStatus("Session reset to default SamwadTech Steward.");
  };

  return (
    <div className="max-w-xl space-y-6">
      <div className="space-y-1">
        <span className="font-mono text-[10px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold block">
          02 · Unified Identity & Session
        </span>
        <h1 className="font-heading text-3xl sm:text-4xl font-bold text-government-blue">
          Member Onboarding Wizard
        </h1>
      </div>
      <Card className="p-6 space-y-4">
        <div className="flex items-center justify-between border-b border-[#EFE9DC] pb-4">
          <div>
            <span className="font-mono text-[9px] uppercase tracking-wider text-heritage-brown block">Active Session</span>
            <p className="font-heading text-lg font-bold text-government-blue">{session?.displayName ?? "Steward"}</p>
          </div>
          <Badge variant="gold"><ShieldCheck className="w-3.5 h-3.5" />{session?.roleName ?? "Admin"}</Badge>
        </div>
        <Stepper steps={ONBOARDING_STEPS} currentStep={step} />
        {status && <p className="font-mono text-xs text-heritage-brown bg-[#f9f2e0]/60 p-2 rounded-xl">{status}</p>}
        {step === 1 && (
          <div className="space-y-3">
            <Label htmlFor="displayName">Full Name *</Label>
            <Input id="displayName" value={displayName} onChange={(e) => setDisplayName(e.target.value)} placeholder="Aarav Sharma" required />
          </div>
        )}
        {step === 2 && (
          <div className="space-y-3">
            <Label htmlFor="email">Official Email Address *</Label>
            <Input id="email" type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="aarav@samwadtech.com" required />
          </div>
        )}
        {step === 3 && (
          <div className="rounded-xl border border-[#EFE9DC] bg-white/70 p-4 space-y-2 text-xs font-mono">
            <div className="flex justify-between"><span className="text-government-blue font-bold">Name:</span><span>{displayName}</span></div>
            <div className="flex justify-between"><span className="text-government-blue font-bold">Email:</span><span>{email}</span></div>
            <div className="flex justify-between"><span className="text-government-blue font-bold">Target Registry:</span><span>Unified Citizen Registry</span></div>
          </div>
        )}
        <div className="flex items-center justify-between pt-3 border-t border-[#EFE9DC]">
          <Button type="button" variant="outline" size="sm" disabled={step === 1} onClick={() => setStep((s) => Math.max(s - 1, 1))}>
            <ArrowLeft className="w-3.5 h-3.5" /> Prev
          </Button>
          <div className="flex gap-2">
            <Button type="button" variant="outline" size="sm" onClick={() => void handleReset()}><LogOut className="w-3.5 h-3.5" /> Reset</Button>
            {step < 3 ? (
              <Button type="button" variant="gold" size="sm" onClick={handleNext}>Next <ArrowRight className="w-3.5 h-3.5" /></Button>
            ) : (
              <Button type="button" variant="gold" size="sm" disabled={loading} onClick={() => void handleSubmit()}>
                <UserCheck className="w-3.5 h-3.5" /> {loading ? "Activating..." : "Complete Onboarding"}
              </Button>
            )}
          </div>
        </div>
      </Card>
    </div>
  );
}
