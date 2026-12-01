"use client";

import React, { useState } from "react";
import { TrendingUp, Plus, CheckCircle2, Building, ShieldCheck, ArrowUpRight } from "lucide-react";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";

const MANDI_RATES = [
  { mandi: "Dewas Krishi Mandi", distance: "12 km", wheat: "₹2,450", soybean: "₹4,820", trend: "+₹30" },
  { mandi: "Indore Laxmibai Nagar", distance: "38 km", wheat: "₹2,490", soybean: "₹4,860", trend: "+₹50" },
  { mandi: "Ujjain Mandi", distance: "32 km", wheat: "₹2,425", soybean: "₹4,790", trend: "-₹15" },
];

export function FarmerMarketTab() {
  const [listed, setListed] = useState(false);
  const [quantity, setQuantity] = useState("20");
  const [expectedPrice, setExpectedPrice] = useState("2500");

  return (
    <div className="space-y-4 pb-20">
      <div>
        <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
          Market & Buyer Linkage · मंडी भाव एवं बिक्री
        </span>
        <h2 className="font-heading text-xl font-bold text-government-blue">
          Nearby Mandi Parity Prices
        </h2>
      </div>

      <div className="p-3 rounded-2xl bg-amber-50 border border-amber-200 text-xs font-ui space-y-1">
        <span className="font-mono text-[10px] uppercase font-bold text-amber-900 block flex items-center gap-1">
          <ShieldCheck className="w-3.5 h-3.5 text-amber-700" />
          Price Integrity Benchmark (Wheat / गेहूं)
        </span>
        <div className="grid grid-cols-3 text-center pt-1 divide-x divide-amber-200">
          <div>
            <span className="text-[10px] text-charcoal/70 block">Govt MSP</span>
            <span className="font-bold text-government-blue">₹2,275</span>
          </div>
          <div>
            <span className="text-[10px] text-charcoal/70 block">Dewas Mandi</span>
            <span className="font-bold text-government-blue">₹2,450</span>
          </div>
          <div>
            <span className="text-[10px] text-charcoal/70 block">Asking Target</span>
            <span className="font-bold text-[#D4AF37]">₹2,500</span>
          </div>
        </div>
      </div>

      <div className="space-y-2">
        <span className="font-mono text-[11px] font-bold uppercase tracking-wider text-government-blue block">
          Today&apos;s Mandi Quotations
        </span>
        <div className="space-y-2">
          {MANDI_RATES.map((m) => (
            <Card key={m.mandi} className="p-3 bg-white/90 border border-[#EFE9DC] space-y-2">
              <div className="flex items-center justify-between">
                <div>
                  <span className="font-ui text-xs font-bold text-government-blue block">
                    {m.mandi}
                  </span>
                  <span className="font-mono text-[10px] text-charcoal/60">
                    {m.distance} away
                  </span>
                </div>
                <Badge variant="gold" className="text-[10px]">{m.trend}</Badge>
              </div>
              <div className="flex items-center justify-between text-xs font-ui pt-1 border-t border-[#EFE9DC]">
                <span>Wheat (Sharbati): <strong>{m.wheat}</strong>/qtl</span>
                <span>Soybean (Yellow): <strong>{m.soybean}</strong>/qtl</span>
              </div>
            </Card>
          ))}
        </div>
      </div>

      <Card className="p-4 bg-white/95 border border-[#D4AF37]/60 space-y-3">
        <span className="font-mono text-[11px] font-bold uppercase tracking-wider text-government-blue flex items-center gap-1.5">
          <TrendingUp className="w-4 h-4 text-[#D4AF37]" />
          My Produce Listing · उपज बिक्री सूची
        </span>

        {listed ? (
          <div className="p-3.5 rounded-xl bg-liberty-green/10 border border-liberty-green/30 space-y-1 text-xs font-ui">
            <span className="font-bold text-liberty-green flex items-center gap-1">
              <CheckCircle2 className="w-4 h-4" /> Listing Active on Samwad Market!
            </span>
            <p className="text-charcoal/80">
              {quantity} Quintals Sharbati Wheat listed at ₹{expectedPrice}/Qtl from Dewas. 2 local flour mill buyers and Dewas Kisan FPC notified.
            </p>
          </div>
        ) : (
          <div className="space-y-2.5 text-xs font-ui">
            <div className="grid grid-cols-2 gap-2">
              <div>
                <label className="text-[11px] text-charcoal/70 block mb-1">Quantity (Quintals)</label>
                <input
                  type="number"
                  value={quantity}
                  onChange={(e) => setQuantity(e.target.value)}
                  className="w-full h-8 px-2.5 rounded-lg border border-[#EFE9DC] bg-cream/40 font-mono text-xs"
                />
              </div>
              <div>
                <label className="text-[11px] text-charcoal/70 block mb-1">Expected Price (₹/Qtl)</label>
                <input
                  type="number"
                  value={expectedPrice}
                  onChange={(e) => setExpectedPrice(e.target.value)}
                  className="w-full h-8 px-2.5 rounded-lg border border-[#EFE9DC] bg-cream/40 font-mono text-xs"
                />
              </div>
            </div>
            <Button
              variant="gold"
              size="sm"
              onClick={() => setListed(true)}
              className="w-full text-xs font-mono uppercase"
            >
              List Produce & Find Buyers
            </Button>
          </div>
        )}
      </Card>
    </div>
  );
}
