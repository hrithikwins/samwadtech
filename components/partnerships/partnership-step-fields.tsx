import React from "react";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";

export interface PartnershipData {
  track: string;
  orgName: string;
  contactPerson: string;
  email: string;
  district: string;
  state: string;
  objective: string;
}

export function PartnershipStepFields({
  step,
  data,
  onChange,
}: {
  step: number;
  data: PartnershipData;
  onChange: (d: PartnershipData) => void;
}) {
  if (step === 0) {
    return (
      <div className="space-y-4">
        <Label className="font-mono text-xs uppercase tracking-wider text-government-blue">
          Select Collaboration Track
        </Label>
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          {[
            "Government & District Administration",
            "CSR & Philanthropic Foundation",
            "Technology & Academic Research",
            "FPO & Grassroots Implementer",
          ].map((t) => (
            <button
              key={t}
              type="button"
              onClick={() => onChange({ ...data, track: t })}
              className={`p-3.5 rounded-xl border text-left text-xs font-ui transition-all ${
                data.track === t
                  ? "border-government-blue bg-government-blue text-cream font-semibold shadow-sm"
                  : "border-[#EFE9DC] bg-cream/30 hover:bg-white text-charcoal"
              }`}
            >
              {t}
            </button>
          ))}
        </div>
      </div>
    );
  }

  if (step === 1) {
    return (
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
        <div className="space-y-1 sm:col-span-2">
          <Label className="text-xs">Organization Name</Label>
          <Input
            value={data.orgName}
            onChange={(e) => onChange({ ...data, orgName: e.target.value })}
            placeholder="e.g. Malwa Kisan Vikas Sansthan"
          />
        </div>
        <div className="space-y-1">
          <Label className="text-xs">Contact Person</Label>
          <Input
            value={data.contactPerson}
            onChange={(e) => onChange({ ...data, contactPerson: e.target.value })}
            placeholder="e.g. Dr. Rajesh Patidar"
          />
        </div>
        <div className="space-y-1">
          <Label className="text-xs">Email / Mobile</Label>
          <Input
            value={data.email}
            onChange={(e) => onChange({ ...data, email: e.target.value })}
            placeholder="e.g. contact@malwafarmer.org"
          />
        </div>
        <div className="space-y-1">
          <Label className="text-xs">District</Label>
          <Input
            value={data.district}
            onChange={(e) => onChange({ ...data, district: e.target.value })}
            placeholder="e.g. Dewas"
          />
        </div>
        <div className="space-y-1">
          <Label className="text-xs">State</Label>
          <Input
            value={data.state}
            onChange={(e) => onChange({ ...data, state: e.target.value })}
            placeholder="e.g. Madhya Pradesh"
          />
        </div>
      </div>
    );
  }

  if (step === 2) {
    return (
      <div className="space-y-3">
        <Label className="text-xs">Collaboration Objectives & Scope</Label>
        <textarea
          rows={4}
          value={data.objective}
          onChange={(e) => onChange({ ...data, objective: e.target.value })}
          className="w-full rounded-xl border border-[#deda72] bg-cream/40 p-3 text-xs font-ui text-charcoal focus:outline-none focus:ring-1 focus:ring-government-blue"
          placeholder="Describe your programme, target beneficiaries, or technical requirements..."
        />
      </div>
    );
  }

  return (
    <div className="space-y-3 p-4 rounded-xl bg-cream/40 border border-[#EFE9DC] text-xs font-ui">
      <span className="font-mono text-[10px] uppercase font-bold text-[#D4AF37] block">
        Summary of Institutional Expression
      </span>
      <p><strong>Track:</strong> {data.track}</p>
      <p><strong>Organization:</strong> {data.orgName || "Not specified"}</p>
      <p><strong>Contact:</strong> {data.contactPerson} ({data.email})</p>
      <p><strong>Region:</strong> {data.district}, {data.state}</p>
      <p><strong>Objective:</strong> {data.objective}</p>
    </div>
  );
}
