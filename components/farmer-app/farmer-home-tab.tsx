"use client";

import React from "react";
import { CloudSun, Sprout, TrendingUp, Users, Mic, Bell, ChevronRight, Phone } from "lucide-react";
import { Card } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";

export function FarmerHomeTab({
  onSwitchTab,
  onOpenVoice,
}: {
  onSwitchTab: (tab: string) => void;
  onOpenVoice: () => void;
}) {
  return (
    <div className="space-y-4 pb-20">
      <div className="bg-government-blue text-cream p-5 rounded-3xl space-y-3 border border-[#D4AF37]/40 shadow-sm">
        <div className="flex items-center justify-between">
          <div>
            <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
              Namaste · नमस्ते
            </span>
            <h1 className="font-heading text-2xl font-bold">Ramesh ji</h1>
            <span className="font-ui text-xs text-cream/75 block">
              Barkheda · Dewas · Madhya Pradesh
            </span>
          </div>
          <div className="text-right">
            <span className="font-heading text-3xl font-bold text-[#D4AF37] block leading-none">
              28°C
            </span>
            <span className="font-mono text-[10px] text-cream/80 block mt-1">
              Clear Sky · Sunny
            </span>
          </div>
        </div>

        <div className="p-3 rounded-2xl bg-white/10 border border-white/10 flex items-center justify-between text-xs font-ui">
          <div>
            <span className="font-mono text-[10px] text-[#D4AF37] uppercase block">Active Plot</span>
            <span className="font-bold">Wheat (Sharbati)</span>
          </div>
          <div className="text-center">
            <span className="font-mono text-[10px] text-[#D4AF37] uppercase block">Area</span>
            <span className="font-bold">3 Acres</span>
          </div>
          <div className="text-right">
            <span className="font-mono text-[10px] text-[#D4AF37] uppercase block">Stage</span>
            <Badge variant="gold" className="text-[10px] py-0 px-2">Growing</Badge>
          </div>
        </div>
      </div>

      <div className="space-y-2">
        <span className="font-mono text-[11px] font-bold uppercase tracking-wider text-government-blue px-1 block">
          What do you need today? · आज क्या चाहिए?
        </span>
        <div className="grid grid-cols-2 gap-2.5">
          <button
            type="button"
            onClick={() => onSwitchTab("farm")}
            className="p-3.5 rounded-2xl bg-white border border-[#EFE9DC] hover:border-[#D4AF37] text-left space-y-1 transition-all"
          >
            <div className="w-8 h-8 rounded-xl bg-liberty-green/10 text-liberty-green flex items-center justify-center">
              <Sprout className="w-4 h-4" />
            </div>
            <span className="font-ui text-xs font-bold text-government-blue block">Crop Advice</span>
            <span className="font-ui text-[11px] text-charcoal/60 block">Get help with wheat</span>
          </button>

          <button
            type="button"
            onClick={() => onSwitchTab("market")}
            className="p-3.5 rounded-2xl bg-white border border-[#EFE9DC] hover:border-[#D4AF37] text-left space-y-1 transition-all"
          >
            <div className="w-8 h-8 rounded-xl bg-[#D4AF37]/20 text-government-blue flex items-center justify-center">
              <TrendingUp className="w-4 h-4 text-government-blue" />
            </div>
            <span className="font-ui text-xs font-bold text-government-blue block">Mandi Rates</span>
            <span className="font-ui text-[11px] text-charcoal/60 block">Dewas, Indore rates</span>
          </button>

          <button
            type="button"
            onClick={() => onSwitchTab("community")}
            className="p-3.5 rounded-2xl bg-white border border-[#EFE9DC] hover:border-[#D4AF37] text-left space-y-1 transition-all"
          >
            <div className="w-8 h-8 rounded-xl bg-government-blue/10 text-government-blue flex items-center justify-center">
              <Users className="w-4 h-4" />
            </div>
            <span className="font-ui text-xs font-bold text-government-blue block">Find Support</span>
            <span className="font-ui text-[11px] text-charcoal/60 block">KVK & Dewas FPO</span>
          </button>

          <button
            type="button"
            onClick={() => onOpenVoice()}
            className="p-3.5 rounded-2xl bg-white border border-[#EFE9DC] hover:border-[#D4AF37] text-left space-y-1 transition-all"
          >
            <div className="w-8 h-8 rounded-xl bg-blue-50 text-government-blue flex items-center justify-center">
              <CloudSun className="w-4 h-4" />
            </div>
            <span className="font-ui text-xs font-bold text-government-blue block">Weather Forecast</span>
            <span className="font-ui text-[11px] text-charcoal/60 block">3-day rain check</span>
          </button>
        </div>
      </div>

      <button
        type="button"
        onClick={onOpenVoice}
        className="w-full p-4 rounded-2xl bg-gradient-to-r from-government-blue to-[#3f3f50] text-cream flex items-center justify-between shadow-sm"
      >
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 rounded-full bg-[#D4AF37] text-government-blue flex items-center justify-center">
            <Mic className="w-5 h-5" />
          </div>
          <div className="text-left">
            <span className="font-mono text-[10px] text-[#D4AF37] uppercase font-bold block">Ask Samwad</span>
            <span className="font-ui text-xs font-semibold">Speak in Hindi or Malvi · अपनी भाषा में बोलें</span>
          </div>
        </div>
        <ChevronRight className="w-4 h-4 text-[#D4AF37]" />
      </button>

      <Card className="p-4 bg-white/80 border border-[#EFE9DC] space-y-3">
        <span className="font-mono text-[11px] font-bold uppercase tracking-wider text-heritage-brown flex items-center gap-1.5">
          <Bell className="w-3.5 h-3.5 text-government-blue" />
          Updates for Your Region · देवास क्षेत्रीय सूचनाएं
        </span>
        <div className="space-y-2 text-xs font-ui">
          <div className="p-2.5 rounded-xl bg-cream/50 border border-[#EFE9DC] space-y-0.5">
            <span className="font-semibold text-government-blue block">Dewas Kisan FPO Seed Subsidy</span>
            <span className="text-charcoal/70 text-[11px] block">Certified gram & wheat seeds available at 25% discount until Friday.</span>
          </div>
          <div className="p-2.5 rounded-xl bg-cream/50 border border-[#EFE9DC] space-y-0.5">
            <span className="font-semibold text-government-blue block">KVK Soil Testing Camp</span>
            <span className="text-charcoal/70 text-[11px] block">Free mobile soil lab visiting Barkheda Gram Panchayat on Dec 4.</span>
          </div>
        </div>
      </Card>
    </div>
  );
}
