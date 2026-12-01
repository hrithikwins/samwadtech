"use client";

import React, { useState } from "react";
import { Users, Building2, Tractor, GraduationCap, CheckCircle2, Phone, ArrowUpRight } from "lucide-react";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";

export function FarmerCommunityTab() {
  const [joined, setJoined] = useState(false);

  return (
    <div className="space-y-4 pb-20">
      <div>
        <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
          Community & FPOs · किसान नेटवर्क
        </span>
        <h2 className="font-heading text-xl font-bold text-government-blue">
          Local Farmer Ecosystem
        </h2>
      </div>

      <Card className="p-4 bg-white/95 border border-[#D4AF37]/50 space-y-3">
        <div className="flex items-start justify-between gap-2">
          <div>
            <span className="font-mono text-[9px] uppercase tracking-wider text-[#D4AF37] font-bold block">
              Featured Producer Org
            </span>
            <h3 className="font-heading text-lg font-bold text-government-blue">
              Dewas Kisan Producer Co. Ltd.
            </h3>
            <span className="font-ui text-xs text-charcoal/70 block">
              Registered FPC · Sonkatch Cluster, Dewas
            </span>
          </div>
          <Badge variant="gold" className="text-[10px]">840 Members</Badge>
        </div>

        <div className="grid grid-cols-2 gap-2 text-xs font-ui pt-1">
          <div className="p-2 rounded-lg bg-cream/40 border border-[#EFE9DC]">
            <span className="text-[10px] text-heritage-brown block uppercase font-mono">Collective Crops</span>
            <span className="font-semibold text-government-blue">Wheat, Soybean, Gram</span>
          </div>
          <div className="p-2 rounded-lg bg-cream/40 border border-[#EFE9DC]">
            <span className="text-[10px] text-heritage-brown block uppercase font-mono">Storage Capacity</span>
            <span className="font-semibold text-government-blue">1,200 MT Warehouse</span>
          </div>
        </div>

        <div className="pt-1">
          {joined ? (
            <div className="p-2.5 rounded-xl bg-liberty-green/10 border border-liberty-green/30 text-xs font-ui text-liberty-green flex items-center gap-1.5">
              <CheckCircle2 className="w-4 h-4" />
              <span>Membership Request Submitted. Secretary will contact Ramesh ji.</span>
            </div>
          ) : (
            <Button
              variant="gold"
              size="sm"
              onClick={() => setJoined(true)}
              className="w-full text-xs font-mono"
            >
              Request FPO Membership · सदस्य बनें
            </Button>
          )}
        </div>
      </Card>

      <div className="space-y-2">
        <span className="font-mono text-[11px] font-bold uppercase tracking-wider text-government-blue block">
          Local Agricultural Support & Services
        </span>
        <div className="space-y-2">
          <Card className="p-3 bg-white/90 border border-[#EFE9DC] flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="w-8 h-8 rounded-lg bg-government-blue/10 text-government-blue flex items-center justify-center">
                <GraduationCap className="w-4 h-4" />
              </div>
              <div>
                <span className="font-ui text-xs font-bold text-government-blue block">Krishi Vigyan Kendra (KVK)</span>
                <span className="text-[11px] text-charcoal/60">Agronomy & Pest Specialists</span>
              </div>
            </div>
            <Button variant="outline" size="sm" className="h-7 text-xs font-mono">
              <Phone className="w-3 h-3 mr-1" /> Call KVK
            </Button>
          </Card>

          <Card className="p-3 bg-white/90 border border-[#EFE9DC] flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="w-8 h-8 rounded-lg bg-amber-50 text-amber-800 flex items-center justify-center">
                <Tractor className="w-4 h-4" />
              </div>
              <div>
                <span className="font-ui text-xs font-bold text-government-blue block">Tractor & Harvester Pool</span>
                <span className="text-[11px] text-charcoal/60">Laser Leveller ₹650/hr</span>
              </div>
            </div>
            <Button variant="outline" size="sm" className="h-7 text-xs font-mono">
              Book Rent
            </Button>
          </Card>
        </div>
      </div>
    </div>
  );
}
