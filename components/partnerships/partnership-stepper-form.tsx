"use client";

import React, { useState } from "react";
import { CheckCircle2, ArrowRight, ArrowLeft, Send } from "lucide-react";
import { Stepper } from "@/components/ui/stepper";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { PartnershipStepFields, type PartnershipData } from "@/components/partnerships/partnership-step-fields";

const STEPS = [
  { id: 1, label: "Track", description: "Select partner category" },
  { id: 2, label: "Entity Info", description: "Organization & region" },
  { id: 3, label: "Objectives", description: "Collaboration scope" },
  { id: 4, label: "Review", description: "Confirm & dispatch" },
];

export function PartnershipStepperForm() {
  const [step, setStep] = useState(0);
  const [submitted, setSubmitted] = useState(false);
  const [data, setData] = useState<PartnershipData>({
    track: "Government & District Administration",
    orgName: "",
    contactPerson: "",
    email: "",
    district: "Dewas",
    state: "Madhya Pradesh",
    objective: "Pilot district-level agricultural aggregation and GIS data mapping",
  });

  const next = () => setStep((s) => Math.min(s + 1, STEPS.length - 1));
  const prev = () => setStep((s) => Math.max(s - 1, 0));

  if (submitted) {
    return (
      <Card className="p-8 text-center space-y-4 bg-white/80 border-[#D4AF37]">
        <div className="w-12 h-12 rounded-full bg-liberty-green/10 text-liberty-green mx-auto flex items-center justify-center">
          <CheckCircle2 className="w-6 h-6" />
        </div>
        <h3 className="font-heading text-2xl font-bold text-government-blue">
          Partnership Expression Received
        </h3>
        <p className="font-ui text-xs text-charcoal/80 max-w-md mx-auto">
          Thank you for initiating collaboration. Our regional coordinator for {data.district}, {data.state} will connect within 48 hours.
        </p>
        <Button variant="outline" size="sm" onClick={() => { setSubmitted(false); setStep(0); }}>
          Submit Another Expression
        </Button>
      </Card>
    );
  }

  return (
    <Card className="p-6 sm:p-8 bg-white/80 border border-[#EFE9DC] space-y-6">
      <Stepper steps={STEPS} currentStep={step + 1} />

      <PartnershipStepFields step={step} data={data} onChange={setData} />

      <div className="flex items-center justify-between pt-4 border-t border-[#EFE9DC]">
        <Button variant="outline" size="sm" onClick={prev} disabled={step === 0}>
          <ArrowLeft className="w-3.5 h-3.5 mr-1" /> Previous
        </Button>
        {step < STEPS.length - 1 ? (
          <Button variant="gold" size="sm" onClick={next}>
            Next Step <ArrowRight className="w-3.5 h-3.5 ml-1" />
          </Button>
        ) : (
          <Button variant="gold" size="sm" onClick={() => setSubmitted(true)}>
            <Send className="w-3.5 h-3.5 mr-1" /> Dispatch Expression
          </Button>
        )}
      </div>
    </Card>
  );
}
