"use client";

import React, { useState } from "react";
import Link from "next/link";
import {
  ShieldCheck,
  QrCode,
  Copy,
  Check,
  Printer,
  Smartphone,
  Compass,
  ArrowRight,
  ExternalLink,
  MapPin,
  Calendar,
  UserCheck,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { type OnboardingResult } from "@/lib/services/onboarding-service";

interface DigitalPassportCardProps {
  data: OnboardingResult;
  onReset?: () => void;
  inclusionInfo?: {
    isDivyangjan?: boolean;
    udidNumber?: string;
    disabilityCategory?: string;
    sahayakName?: string;
    communicationPreference?: string;
  };
}

export function DigitalPassportCard({ data, onReset, inclusionInfo }: DigitalPassportCardProps) {
  const [copied, setCopied] = useState(false);

  const handleCopyCode = () => {
    navigator.clipboard.writeText(data.publicCode);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  const handlePrint = () => {
    window.print();
  };

  const formattedDate = new Date(data.verifiedAt).toLocaleDateString("en-IN", {
    day: "numeric",
    month: "short",
    year: "numeric",
  });

  return (
    <div className="space-y-6">
      {/* Printable ID Card Container */}
      <div className="relative mx-auto max-w-xl overflow-hidden rounded-3xl border-2 border-[#1f4e5b]/20 bg-white shadow-xl">
        {/* Card Header Strip */}
        <div className="bg-[#1f4e5b] px-6 py-5 text-white">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-white/10 border border-[#D4AF37]/50 text-[#D4AF37]">
                <Compass className="h-5 w-5" />
              </div>
              <div>
                <span className="block font-mono text-[9px] uppercase tracking-[0.25em] text-[#D4AF37] font-bold">
                  Digital Public Infrastructure · Madhya Pradesh
                </span>
                <span className="block font-heading text-xl font-bold tracking-tight">
                  SamwadTech Unified Identity Passport
                </span>
              </div>
            </div>
            <Badge variant="gold" className="font-mono text-[10px] uppercase tracking-wider">
              <ShieldCheck className="h-3 w-3 mr-1 text-[#1f4e5b]" />
              सत्यापित / Verified
            </Badge>
          </div>
        </div>

        {/* Card Body */}
        <div className="p-6 sm:p-8 space-y-6 bg-gradient-to-b from-[#fbf7f6] to-white">
          <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-6 pb-6 border-b border-[#ebdcd9]">
            {/* Identity Info */}
            <div className="space-y-2">
              <span className="font-mono text-[10px] uppercase tracking-widest text-[#5a4632]">
                Member Name / सदस्य नाम
              </span>
              <h2 className="font-heading text-2xl sm:text-3xl font-bold text-[#1f4e5b]">
                {data.fullName}
              </h2>
              <div className="flex flex-wrap items-center gap-2 pt-1">
                <Badge variant="outline" className="font-mono text-xs border-[#1f4e5b]/30 text-[#1f4e5b] bg-white">
                  <UserCheck className="h-3.5 w-3.5 mr-1" />
                  {data.roleName}
                </Badge>
                <span className="text-[#D4AF37]">·</span>
                <span className="inline-flex items-center text-xs font-mono text-[#5a4632]">
                  <MapPin className="h-3 w-3 mr-1 text-[#1f4e5b]" />
                  {data.districtName}
                </span>
              </div>
            </div>

            {/* QR Code Matrix Placeholder */}
            <div className="flex flex-col items-center justify-center rounded-2xl border-2 border-dashed border-[#1f4e5b]/30 bg-white p-3 shadow-inner shrink-0">
              <QrCode className="h-20 w-20 text-[#1f4e5b]" />
              <span className="font-mono text-[9px] uppercase tracking-wider text-[#5a4632] mt-1">
                Scan to Verify
              </span>
            </div>
          </div>

          {/* Metadata Grid */}
          <div className="grid grid-cols-2 sm:grid-cols-3 gap-4 font-mono text-xs">
            <div className="space-y-1">
              <span className="text-[10px] uppercase text-[#5a4632] block">Identity Code</span>
              <div className="flex items-center gap-1 font-bold text-[#1f4e5b]">
                <span>{data.publicCode}</span>
                <button
                  type="button"
                  onClick={handleCopyCode}
                  className="p-1 hover:text-[#D4AF37] transition-colors"
                  title="Copy Code"
                >
                  {copied ? <Check className="h-3 w-3 text-green-600" /> : <Copy className="h-3 w-3" />}
                </button>
              </div>
            </div>

            <div className="space-y-1">
              <span className="text-[10px] uppercase text-[#5a4632] block">Role Family</span>
              <span className="font-semibold text-charcoal capitalize">
                {data.roleFamily.replace(/_/g, " ")}
              </span>
            </div>

            <div className="space-y-1">
              <span className="text-[10px] uppercase text-[#5a4632] block">Issued On</span>
              <span className="font-semibold text-charcoal flex items-center gap-1">
                <Calendar className="h-3 w-3 text-[#1f4e5b]" />
                {formattedDate}
              </span>
            </div>

            {data.pincode && (
              <div className="space-y-1">
                <span className="text-[10px] uppercase text-[#5a4632] block">Postal PIN & Block</span>
                <span className="font-semibold text-[#1f4e5b]">
                  {data.pincode} {data.blockName ? `(${data.blockName})` : ""}
                </span>
              </div>
            )}

            {data.latitude !== undefined && data.longitude !== undefined && (
              <div className="space-y-1">
                <span className="text-[10px] uppercase text-[#5a4632] block">Geo Coordinates</span>
                <span className="font-semibold text-charcoal text-[11px]">
                  {data.latitude.toFixed(4)}°N, {data.longitude.toFixed(4)}°E
                </span>
              </div>
            )}

            {data.deviceName && (
              <div className="space-y-1">
                <span className="text-[10px] uppercase text-[#5a4632] block">Registered Device</span>
                <span className="font-semibold text-charcoal truncate block text-[11px]" title={data.deviceName}>
                  {data.deviceName}
                </span>
              </div>
            )}
          </div>

          {inclusionInfo?.isDivyangjan && (
            <div className="rounded-xl border border-[#D4AF37]/50 bg-[#D4AF37]/10 p-3.5 flex flex-col sm:flex-row sm:items-center justify-between gap-2 text-xs font-mono">
              <div className="space-y-0.5">
                <div className="flex items-center gap-1.5 font-bold text-[#1f4e5b]">
                  <span className="inline-block w-2 h-2 rounded-full bg-[#198754]"></span>
                  <span>दिव्यांगजन सुगम्य पहचान / Divyangjan Verified Facilitation</span>
                </div>
                <p className="text-[11px] text-[#5a4632]">
                  {inclusionInfo.udidNumber ? `UDID: ${inclusionInfo.udidNumber} · ` : ""}
                  {inclusionInfo.disabilityCategory ? `Category: ${inclusionInfo.disabilityCategory} · ` : ""}
                  Doorstep Sahayak & Audio Services Priority Active
                </p>
              </div>
              <Badge variant="gold" className="text-[10px] uppercase font-bold shrink-0 self-start sm:self-center">
                सुगम्य भारत / PwD Verified
              </Badge>
            </div>
          )}

          {/* Micro Security Banner */}
          <div className="rounded-xl border border-[#ebdcd9] bg-white p-3 flex flex-col sm:flex-row sm:items-center justify-between gap-1 text-[11px] font-mono text-[#5a4632]">
            <span className="flex items-center gap-1.5">
              <ShieldCheck className="h-4 w-4 text-[#198754] shrink-0" />
              Cryptographically Secured & Geographically Anchored
            </span>
            <span className="text-[#1f4e5b] font-bold">Samwad Unified Trust</span>
          </div>
        </div>
      </div>

      {/* Action Gateway Controls */}
      <div className="max-w-xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-3 pt-2">
        <div className="flex items-center gap-2 w-full sm:w-auto">
          <Button
            variant="outline"
            onClick={handlePrint}
            className="w-full sm:w-auto font-mono text-xs border-[#1f4e5b]/30 text-[#1f4e5b]"
          >
            <Printer className="h-3.5 w-3.5" />
            Print ID Card
          </Button>
          {onReset && (
            <Button
              variant="ghost"
              onClick={onReset}
              className="w-full sm:w-auto font-mono text-xs text-[#5a4632]"
            >
              Onboard Another Member
            </Button>
          )}
        </div>

        <div className="flex items-center gap-2 w-full sm:w-auto">
          {data.roleCode === "farmer" || data.roleCode === "tribal_producer" ? (
            <Link href="/farmer-app" className="w-full sm:w-auto">
              <Button variant="gold" className="w-full font-mono text-xs">
                <Smartphone className="h-3.5 w-3.5" />
                Launch Farmer App
                <ArrowRight className="h-3.5 w-3.5 ml-1" />
              </Button>
            </Link>
          ) : (
            <Link href="/admin" className="w-full sm:w-auto">
              <Button variant="gold" className="w-full font-mono text-xs">
                <ShieldCheck className="h-3.5 w-3.5" />
                Open Web Console
                <ExternalLink className="h-3.5 w-3.5 ml-1" />
              </Button>
            </Link>
          )}
        </div>
      </div>
    </div>
  );
}
