"use client";

import React, { useState, useEffect, Suspense } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import {
  Home, Sprout, TrendingUp, Users, Mic, ArrowLeft,
  ExternalLink, Smartphone, Sparkles, CheckCircle2
} from "lucide-react";
import { FarmerHomeTab } from "@/components/farmer-app/farmer-home-tab";
import { FarmerFarmTab } from "@/components/farmer-app/farmer-farm-tab";
import { FarmerMarketTab } from "@/components/farmer-app/farmer-market-tab";
import { FarmerCommunityTab } from "@/components/farmer-app/farmer-community-tab";
import { FarmerVoiceDialog } from "@/components/farmer-app/farmer-voice-dialog";

function FarmerAppShellInner() {
  const searchParams = useSearchParams();
  const initialTab = searchParams.get("tab") || "home";
  const [tab, setTab] = useState(initialTab);
  const [voiceOpen, setVoiceOpen] = useState(false);

  useEffect(() => {
    const urlTab = searchParams.get("tab");
    if (urlTab && ["home", "farm", "market", "community"].includes(urlTab)) {
      setTab(urlTab);
    }
  }, [searchParams]);

  const toggleFullscreen = () => {
    if (typeof window === "undefined") return;
    if (!document.fullscreenElement) {
      document.documentElement.requestFullscreen?.().catch(() => {});
    } else {
      document.exitFullscreen?.().catch(() => {});
    }
  };

  return (
    <div className="min-h-screen bg-[#EDE7D8] flex flex-col items-center justify-start p-2 sm:p-6 lg:p-8">
      {/* Top Header & Toggles */}
      <div className="w-full max-w-md flex items-center justify-between mb-3 text-xs">
        <Link href="/" className="inline-flex items-center gap-1.5 font-mono text-government-blue hover:text-[#D4AF37]">
          <ArrowLeft className="w-3.5 h-3.5" /> Back to Home
        </Link>
        <div className="flex items-center gap-2">
          <span className="inline-flex items-center gap-1.5 h-7 px-2.5 text-[11px] font-mono rounded-md border border-government-blue/30 bg-white text-government-blue font-medium shadow-sm">
            <Sparkles className="w-3 h-3 text-[#D4AF37]" />
            Samwad Kisan Web
          </span>
          <button
            type="button"
            onClick={toggleFullscreen}
            className="inline-flex items-center gap-1 font-mono text-[11px] text-government-blue hover:underline bg-transparent border-0 cursor-pointer p-0"
          >
            <ExternalLink className="w-3 h-3" /> Fullscreen
          </button>
        </div>
      </div>

      {/* Verified App Indicator */}
      <div className="w-full max-w-md mb-2 px-3 py-1.5 bg-white/80 rounded-xl border border-[#EFE9DC] flex items-center justify-between text-[11px] text-charcoal/80">
        <span className="flex items-center gap-1.5 font-mono text-government-blue font-semibold">
          <Smartphone className="w-3.5 h-3.5" />
          Samwad Kisan · MP Edition
        </span>
        <span className="flex items-center gap-1 text-emerald-700 font-semibold">
          <CheckCircle2 className="w-3.5 h-3.5" />
          Verified Central Server
        </span>
      </div>

      {/* Mobile Device Frame */}
      <div className="w-full max-w-md bg-[#FAF6EE] rounded-[36px] border-[5px] border-government-blue shadow-2xl overflow-hidden flex flex-col relative min-h-[760px]">
          <>
            <header className="px-5 py-3.5 border-b border-[#EFE9DC] bg-white/70 flex items-center justify-between">
              <div className="flex items-center gap-2">
                <div className="w-7 h-7 rounded-lg bg-government-blue text-cream flex items-center justify-center font-bold text-xs">
                  सं
                </div>
                <span className="font-heading text-lg font-bold text-government-blue">
                  Samwad Kisan
                </span>
              </div>
            </header>

            <main className="flex-1 overflow-y-auto p-4 pb-20">
              {tab === "home" && <FarmerHomeTab onSwitchTab={setTab} onOpenVoice={() => setVoiceOpen(true)} />}
              {tab === "farm" && <FarmerFarmTab />}
              {tab === "market" && <FarmerMarketTab />}
              {tab === "community" && <FarmerCommunityTab />}
            </main>

            <nav className="absolute bottom-0 inset-x-0 bg-white/95 border-t border-[#EFE9DC] py-2 px-3 flex items-center justify-around z-20">
              <button
                type="button"
                onClick={() => setTab("home")}
                className={`flex flex-col items-center gap-0.5 text-[10px] font-ui ${tab === "home" ? "text-government-blue font-bold" : "text-charcoal/60"}`}
              >
                <Home className="w-4 h-4" />
                <span>Home</span>
              </button>
              <button
                type="button"
                onClick={() => setTab("farm")}
                className={`flex flex-col items-center gap-0.5 text-[10px] font-ui ${tab === "farm" ? "text-government-blue font-bold" : "text-charcoal/60"}`}
              >
                <Sprout className="w-4 h-4" />
                <span>My Farm</span>
              </button>
              <button
                type="button"
                onClick={() => setVoiceOpen(true)}
                className="w-11 h-11 rounded-full bg-government-blue text-[#D4AF37] flex items-center justify-center -mt-5 shadow-lg border-2 border-white"
                aria-label="Ask Samwad Voice Assistant"
              >
                <Mic className="w-5 h-5" />
              </button>
              <button
                type="button"
                onClick={() => setTab("market")}
                className={`flex flex-col items-center gap-0.5 text-[10px] font-ui ${tab === "market" ? "text-government-blue font-bold" : "text-charcoal/60"}`}
              >
                <TrendingUp className="w-4 h-4" />
                <span>Market</span>
              </button>
              <button
                type="button"
                onClick={() => setTab("community")}
                className={`flex flex-col items-center gap-0.5 text-[10px] font-ui ${tab === "community" ? "text-government-blue font-bold" : "text-charcoal/60"}`}
              >
                <Users className="w-4 h-4" />
                <span>Network</span>
              </button>
            </nav>
            <FarmerVoiceDialog open={voiceOpen} onOpenChange={setVoiceOpen} />
          </>
      </div>
    </div>
  );
}

export function FarmerAppShell() {
  return (
    <Suspense fallback={<div className="min-h-screen bg-[#EDE7D8]" />}>
      <FarmerAppShellInner />
    </Suspense>
  );
}
