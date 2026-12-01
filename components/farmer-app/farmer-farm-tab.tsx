"use client";

import React, { useState } from "react";
import {
  Sprout, Plus, CheckCircle2, Clock, MapPin, Droplets, Sparkles,
  Layers, ShieldAlert, Cpu, Calculator, Check, ArrowRight, DollarSign, Activity
} from "lucide-react";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";

const TIMELINE = [
  { stage: "Preparation", title: "Land preparation & Soil testing", date: "Oct 12", done: true, desc: "Deep ploughing done. Organic manure applied." },
  { stage: "Sowing", title: "Sharbati Wheat C-306 Sown", date: "Nov 02", done: true, desc: "Certified seed treatment with Trichoderma." },
  { stage: "Growing", title: "First Irrigation (CRI stage)", date: "Nov 24", done: true, desc: "21 days after sowing. Good root elongation observed." },
  { stage: "Advisory", title: "Second Top Dressing & Weed Check", date: "Dec 05", done: false, desc: "Recommended: 30kg Urea/acre after second watering." },
  { stage: "Harvest", title: "Expected Maturity & Cutting", date: "Late March", done: false, desc: "Target moisture 12% before threshing." },
  { stage: "Sale", title: "Dewas Mandi / FPO Bulk Aggregation", date: "Early April", done: false, desc: "Target price: ₹2,500/Qtl." },
];

const SYMPTOMS = [
  { id: "yellow_leaves", label: "पत्तियां पीली पड़ना (Yellow Leaves)" },
  { id: "yellow_stripes", label: "पीली धारियां (Yellow Rust Stripes)" },
  { id: "rust_powder", label: "फफूंद या पाउडर (Rust Spores)" },
  { id: "drying_stem", label: "पौधों का सूखना / दीमक (Drying / Termites)" },
  { id: "stunted", label: "बढ़वार रुकना (Stunted Growth)" },
];

export function FarmerFarmTab() {
  const [subTab, setSubTab] = useState<"overview" | "management" | "monitoring" | "synthesis">("overview");
  const [logged, setLogged] = useState(false);
  const [newActivityTitle, setNewActivityTitle] = useState("");
  const [showAddModal, setShowAddModal] = useState(false);

  // Crop Monitoring state
  const [selectedSymptoms, setSelectedSymptoms] = useState<string[]>(["yellow_leaves"]);

  // Crop Synthesis state
  const [synthesisCrop, setSynthesisCrop] = useState<"wheat" | "soybean" | "chana">("wheat");
  const [targetYield, setTargetYield] = useState<number>(20);
  const [soilFertility, setSoilFertility] = useState<"low" | "medium" | "high">("medium");

  const toggleSymptom = (id: string) => {
    setSelectedSymptoms((prev) =>
      prev.includes(id) ? prev.filter((s) => s !== id) : [...prev, id]
    );
  };

  // Calculations for Crop Synthesis
  const acres = 3.8;
  const fertilityFactor = soilFertility === "low" ? 1.25 : soilFertility === "high" ? 0.8 : 1.0;
  const nReq = targetYield * 2.5 * fertilityFactor;
  const pReq = targetYield * 0.85 * fertilityFactor;
  const kReq = targetYield * 1.6 * fertilityFactor;

  const dapBags = Math.round((pReq / 0.46 / 50) * acres * 10) / 10;
  const remainingN = Math.max(0, nReq - (dapBags * 50 * 0.18 / acres));
  const ureaBags = Math.round((remainingN / 0.46 / 50) * acres * 10) / 10;
  const mopBags = Math.round((kReq / 0.60 / 50) * acres * 10) / 10;
  const zincKg = Math.round(10 * acres);
  const sulphurKg = Math.round(15 * acres);

  const pricePerQtl = synthesisCrop === "wheat" ? 2850 : synthesisCrop === "soybean" ? 4620 : 5850;
  const estCost = Math.round(ureaBags * 266 + dapBags * 1350 + mopBags * 1700 + zincKg * 65 + sulphurKg * 35 + acres * 3500);
  const totalHarvestQtl = Math.round(targetYield * acres);
  const grossRev = totalHarvestQtl * pricePerQtl;
  const netProfit = grossRev - estCost;

  return (
    <div className="space-y-3.5 pb-20 font-ui">
      {/* Sub-tab Navigation */}
      <div className="grid grid-cols-4 gap-1 p-1 bg-white/80 rounded-xl border border-[#EFE9DC] text-center text-[10px] font-mono">
        <button
          onClick={() => setSubTab("overview")}
          className={`py-1.5 rounded-lg font-bold transition-all ${subTab === "overview" ? "bg-government-blue text-white" : "text-charcoal/70 hover:bg-cream"}`}
        >
          मेरा खेत
        </button>
        <button
          onClick={() => setSubTab("management")}
          className={`py-1.5 rounded-lg font-bold transition-all ${subTab === "management" ? "bg-government-blue text-white" : "text-charcoal/70 hover:bg-cream"}`}
        >
          प्रबंधन
        </button>
        <button
          onClick={() => setSubTab("monitoring")}
          className={`py-1.5 rounded-lg font-bold transition-all ${subTab === "monitoring" ? "bg-government-blue text-white" : "text-charcoal/70 hover:bg-cream"}`}
        >
          निगरानी
        </button>
        <button
          onClick={() => setSubTab("synthesis")}
          className={`py-1.5 rounded-lg font-bold transition-all ${subTab === "synthesis" ? "bg-government-blue text-white" : "text-charcoal/70 hover:bg-cream"}`}
        >
          संश्लेषण
        </button>
      </div>

      {/* OVERVIEW SUBTAB */}
      {subTab === "overview" && (
        <div className="space-y-3.5">
          <div className="flex items-center justify-between">
            <div>
              <span className="font-mono text-[10px] uppercase tracking-widest text-[#D4AF37] font-bold block">
                Digital Farm Profile · मेरा खेत
              </span>
              <h2 className="font-heading text-xl font-bold text-government-blue">
                Plot 01 · Khasra 142/2
              </h2>
            </div>
            <Badge variant="gold" className="text-xs">3.8 Acres</Badge>
          </div>

          <div className="grid grid-cols-2 gap-2.5 text-xs font-ui">
            <Card className="p-3 bg-white/90 border border-[#EFE9DC] space-y-1">
              <span className="font-mono text-[10px] uppercase text-heritage-brown font-bold flex items-center gap-1">
                <MapPin className="w-3 h-3 text-government-blue" /> Soil Health
              </span>
              <span className="font-bold text-government-blue block">Black Cotton Soil</span>
              <span className="text-[11px] text-charcoal/70 block">pH 7.4 · Medium Organic C</span>
            </Card>

            <Card className="p-3 bg-white/90 border border-[#EFE9DC] space-y-1">
              <span className="font-mono text-[10px] uppercase text-heritage-brown font-bold flex items-center gap-1">
                <Droplets className="w-3 h-3 text-blue-600" /> Water Source
              </span>
              <span className="font-bold text-government-blue block">Tube Well + Canal</span>
              <span className="text-[11px] text-charcoal/70 block">Drip & Flood Compatible</span>
            </Card>
          </div>

          {/* Quick Tools Access Bar */}
          <div className="p-3 bg-gradient-to-r from-government-blue/5 to-government-blue/10 rounded-2xl border border-government-blue/20">
            <div className="flex items-center justify-between mb-2">
              <span className="font-mono text-[11px] font-bold text-government-blue flex items-center gap-1">
                <Sparkles className="w-3.5 h-3.5 text-[#D4AF37]" /> स्मार्ट किसान टूल्स (Smart Tools)
              </span>
              <span className="text-[10px] text-charcoal/60">3 Tools Active</span>
            </div>
            <div className="grid grid-cols-3 gap-1.5 text-center">
              <button
                onClick={() => setSubTab("management")}
                className="p-2 bg-white rounded-xl border border-government-blue/20 text-government-blue text-[10px] font-bold shadow-sm"
              >
                खेत प्रबंधन
              </button>
              <button
                onClick={() => setSubTab("monitoring")}
                className="p-2 bg-white rounded-xl border border-government-blue/20 text-government-blue text-[10px] font-bold shadow-sm"
              >
                फसल निगरानी
              </button>
              <button
                onClick={() => setSubTab("synthesis")}
                className="p-2 bg-white rounded-xl border border-government-blue/20 text-government-blue text-[10px] font-bold shadow-sm"
              >
                फसल संश्लेषण
              </button>
            </div>
          </div>

          <div className="space-y-2.5">
            <div className="flex items-center justify-between">
              <span className="font-mono text-[11px] font-bold uppercase tracking-wider text-government-blue block">
                Crop Activity Timeline · गतिविधि समयरेखा
              </span>
              <Button
                variant="outline"
                size="sm"
                onClick={() => setShowAddModal(true)}
                className="h-7 text-xs font-mono border-government-blue/30 text-government-blue"
              >
                <Plus className="w-3 h-3 mr-1" /> Add Record
              </Button>
            </div>

            {logged && (
              <div className="p-3 rounded-xl bg-emerald-50 border border-emerald-200 text-xs text-emerald-800 flex items-center justify-between">
                <span>Activity &quot;{newActivityTitle || "Foliar spray"}&quot; logged to Khasra 142/2!</span>
                <button onClick={() => setLogged(false)} className="text-xs font-bold underline">Dismiss</button>
              </div>
            )}

            <div className="space-y-2">
              {TIMELINE.map((step) => (
                <div
                  key={step.stage}
                  className={`p-3 rounded-2xl border transition-all flex items-start gap-2.5 ${
                    step.done ? "bg-white/90 border-emerald-200" : "bg-cream/40 border-[#EFE9DC]"
                  }`}
                >
                  <div className="mt-0.5">
                    {step.done ? (
                      <CheckCircle2 className="w-4 h-4 text-emerald-600" />
                    ) : (
                      <Clock className="w-4 h-4 text-charcoal/40" />
                    )}
                  </div>
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-2 mb-0.5">
                      <span className="text-xs font-bold text-government-blue">{step.title}</span>
                      <span className="font-mono text-[10px] text-heritage-brown font-semibold shrink-0">{step.date}</span>
                    </div>
                    <p className="text-[11px] text-charcoal/70">{step.desc}</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      )}

      {/* FARM MANAGEMENT SUBTAB */}
      {subTab === "management" && (
        <div className="space-y-3.5">
          <div className="p-4 bg-government-blue text-white rounded-2xl shadow-md">
            <span className="font-mono text-[10px] tracking-widest text-[#D4AF37] font-bold block mb-1">
              FARM FINANCIAL LEDGER · खेत बहीखाता
            </span>
            <div className="grid grid-cols-2 gap-3 mt-2">
              <div>
                <span className="text-[11px] text-white/70 block">कुल व्यय (Total Spent)</span>
                <span className="text-lg font-bold">₹8,950</span>
              </div>
              <div>
                <span className="text-[11px] text-white/70 block">अनुमानित शुद्ध लाभ (Net)</span>
                <span className="text-lg font-bold text-emerald-300">₹1,15,850</span>
              </div>
            </div>
          </div>

          {/* Soil Nutrient Health */}
          <Card className="p-3.5 bg-white border-[#EFE9DC] space-y-2">
            <span className="font-mono text-[11px] font-bold text-government-blue flex items-center justify-between">
              <span>मृदा स्वास्थ्य (Soil Health Status)</span>
              <Badge variant="outline" className="text-[10px]">KVK Indore Verified</Badge>
            </span>
            <div className="grid grid-cols-3 gap-2 text-center text-xs">
              <div className="p-2 bg-amber-50 rounded-xl border border-amber-200">
                <span className="text-[10px] text-amber-800 font-bold block">नाइट्रोजन (N)</span>
                <span className="text-xs font-bold text-charcoal">210 kg/ha</span>
                <span className="text-[9px] text-amber-700 block">मध्यम (Medium)</span>
              </div>
              <div className="p-2 bg-emerald-50 rounded-xl border border-emerald-200">
                <span className="text-[10px] text-emerald-800 font-bold block">फास्फोरस (P)</span>
                <span className="text-xs font-bold text-charcoal">18.5 kg/ha</span>
                <span className="text-[9px] text-emerald-700 block">संतोषजनक</span>
              </div>
              <div className="p-2 bg-blue-50 rounded-xl border border-blue-200">
                <span className="text-[10px] text-blue-800 font-bold block">पोटाश (K)</span>
                <span className="text-xs font-bold text-charcoal">340 kg/ha</span>
                <span className="text-[9px] text-blue-700 block">उत्तम (High)</span>
              </div>
            </div>
          </Card>

          {/* Activity Operations List */}
          <div className="space-y-2">
            <div className="flex items-center justify-between">
              <span className="font-mono text-[11px] font-bold text-government-blue">
                गतिविधि लॉग (Activity Log)
              </span>
              <Button
                size="sm"
                variant="outline"
                onClick={() => setShowAddModal(true)}
                className="h-6 text-[10px] font-mono border-government-blue/30 text-government-blue"
              >
                + नया कार्य
              </Button>
            </div>

            <div className="space-y-2">
              <div className="p-3 bg-white rounded-xl border border-emerald-200 flex items-center justify-between text-xs">
                <div>
                  <span className="font-bold text-government-blue block">Sharbati Wheat C-306 Sowing</span>
                  <span className="text-[10px] text-charcoal/70">Seed drill + Trichoderma treatment</span>
                </div>
                <span className="font-bold text-government-blue">₹4,200</span>
              </div>
              <div className="p-3 bg-white rounded-xl border border-emerald-200 flex items-center justify-between text-xs">
                <div>
                  <span className="font-bold text-government-blue block">Basal Dose (DAP + MOP)</span>
                  <span className="text-[10px] text-charcoal/70">1.5 Bags DAP + 0.5 Bag MOP applied</span>
                </div>
                <span className="font-bold text-government-blue">₹3,900</span>
              </div>
              <div className="p-3 bg-white rounded-xl border border-emerald-200 flex items-center justify-between text-xs">
                <div>
                  <span className="font-bold text-government-blue block">First Irrigation (CRI)</span>
                  <span className="text-[10px] text-charcoal/70">Canal rotation + Tube well</span>
                </div>
                <span className="font-bold text-government-blue">₹850</span>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* CROP MONITORING SUBTAB */}
      {subTab === "monitoring" && (
        <div className="space-y-3.5">
          {/* Canopy Telemetry Hero */}
          <Card className="p-4 bg-white border-government-blue/20 space-y-3">
            <div className="flex items-center justify-between">
              <div>
                <span className="text-xs font-bold text-government-blue block">Sharbati Wheat C-306</span>
                <span className="text-[11px] text-emerald-700 font-semibold">अवस्था: Crown Root Initiation (Day 28)</span>
              </div>
              <Badge className="bg-emerald-600 text-white font-mono text-xs">NDVI 0.72</Badge>
            </div>
            <div className="w-full bg-cream rounded-full h-2 overflow-hidden border border-[#EFE9DC]">
              <div className="bg-government-blue h-full w-[35%] rounded-full" />
            </div>
            <div className="grid grid-cols-2 gap-2 text-xs pt-1 border-t border-[#EFE9DC]">
              <div>
                <span className="text-[10px] text-charcoal/60 block">कैनोपी स्वास्थ्य (Canopy)</span>
                <span className="font-bold text-emerald-700">उत्तम बढ़वार (Optimal)</span>
              </div>
              <div>
                <span className="text-[10px] text-charcoal/60 block">नमी स्थिति (Soil Moisture)</span>
                <span className="font-bold text-government-blue">पर्याप्त (Field Capacity 68%)</span>
              </div>
            </div>
          </Card>

          {/* Symptom Checker */}
          <div className="space-y-2">
            <span className="font-mono text-[11px] font-bold text-government-blue block">
              लक्षण चयन करें (Tap observed symptoms)
            </span>
            <div className="flex flex-wrap gap-1.5">
              {SYMPTOMS.map((s) => {
                const active = selectedSymptoms.includes(s.id);
                return (
                  <button
                    key={s.id}
                    onClick={() => toggleSymptom(s.id)}
                    className={`px-2.5 py-1.5 rounded-full text-[11px] font-medium transition-all ${
                      active
                        ? "bg-government-blue text-white shadow-sm font-bold"
                        : "bg-white text-charcoal/80 border border-[#EFE9DC]"
                    }`}
                  >
                    {s.label}
                  </button>
                );
              })}
            </div>
          </div>

          {/* Diagnosis & Remedies */}
          <div className="space-y-2">
            <span className="font-mono text-[11px] font-bold text-government-blue block">
              वैज्ञानिक समाधान (ICAR Diagnoses)
            </span>
            <div className="p-3.5 bg-white rounded-2xl border border-government-blue/20 space-y-2 text-xs">
              <div className="flex items-center justify-between">
                <span className="font-bold text-government-blue">पीला रतुआ / Yellow Rust (Stripe Rust)</span>
                <Badge variant="outline" className="text-amber-700 border-amber-300 text-[10px]">सावधानी</Badge>
              </div>
              <div className="p-2.5 bg-slate-50 rounded-xl space-y-1">
                <span className="text-[10px] font-bold text-government-blue block">रासायनिक उपचार (Chemical):</span>
                <p className="text-[11px] text-charcoal/80">Propiconazole 25% EC @ 1ml/L पानी (200ml प्रति एकड़)। शांत मौसम में सुबह छिड़काव करें।</p>
              </div>
              <div className="p-2.5 bg-emerald-50 rounded-xl space-y-1">
                <span className="text-[10px] font-bold text-emerald-800 block">जैविक उपचार (Organic):</span>
                <p className="text-[11px] text-charcoal/80">खट्टी छाछ (5 लीटर लस्सी + 100g हींग 150 लीटर पानी में) या ट्राइकोडर्मा विरिडी 2kg/एकड़ का छिड़काव।</p>
              </div>
              <span className="text-[9px] text-charcoal/50 block font-mono">ICAR-IIWBR Advisory Code YR-2026/04</span>
            </div>
          </div>
        </div>
      )}

      {/* CROP SYNTHESIS SUBTAB */}
      {subTab === "synthesis" && (
        <div className="space-y-3.5">
          {/* Crop Selector */}
          <div className="grid grid-cols-3 gap-1.5 text-center text-xs">
            <button
              onClick={() => setSynthesisCrop("wheat")}
              className={`p-2 rounded-xl border font-bold transition-all ${
                synthesisCrop === "wheat"
                  ? "bg-government-blue text-white border-government-blue"
                  : "bg-white text-charcoal border-[#EFE9DC]"
              }`}
            >
              गेहूं (Wheat)
            </button>
            <button
              onClick={() => setSynthesisCrop("soybean")}
              className={`p-2 rounded-xl border font-bold transition-all ${
                synthesisCrop === "soybean"
                  ? "bg-government-blue text-white border-government-blue"
                  : "bg-white text-charcoal border-[#EFE9DC]"
              }`}
            >
              सोयाबीन
            </button>
            <button
              onClick={() => setSynthesisCrop("chana")}
              className={`p-2 rounded-xl border font-bold transition-all ${
                synthesisCrop === "chana"
                  ? "bg-government-blue text-white border-government-blue"
                  : "bg-white text-charcoal border-[#EFE9DC]"
              }`}
            >
              चना (Chana)
            </button>
          </div>

          {/* Interactive Yield Slider */}
          <Card className="p-3.5 bg-white border-[#EFE9DC] space-y-2">
            <div className="flex items-center justify-between text-xs font-bold text-government-blue">
              <span>लक्ष्य पैदावार (Target Yield)</span>
              <Badge variant="gold">{targetYield} क्विंटल/एकड़</Badge>
            </div>
            <input
              type="range"
              min="10"
              max="35"
              step="1"
              value={targetYield}
              onChange={(e) => setTargetYield(Number(e.target.value))}
              className="w-full accent-government-blue cursor-pointer"
            />
            <div className="flex items-center justify-between text-[10px] text-charcoal/60">
              <span>कम पैदावार (10 Qtl)</span>
              <span>अधिकतम पैदावार (35 Qtl)</span>
            </div>
          </Card>

          {/* Synthesized Bags Output */}
          <div className="p-3.5 bg-white rounded-2xl border border-government-blue/20 space-y-2">
            <div className="flex items-center justify-between">
              <span className="font-mono text-[11px] font-bold text-government-blue">
                खाद की आवश्यकता (3.8 एकड़ हेतु)
              </span>
              <span className="text-[10px] font-mono text-[#D4AF37] font-bold">Scientific Stoichiometry</span>
            </div>
            <div className="grid grid-cols-3 gap-2 text-center text-xs">
              <div className="p-2 bg-slate-50 rounded-xl border border-slate-200">
                <span className="text-[10px] text-government-blue font-bold block">यूरिया (Urea)</span>
                <span className="text-base font-bold text-government-blue">{ureaBags}</span>
                <span className="text-[9px] text-charcoal/60 block">बोरी (50kg)</span>
              </div>
              <div className="p-2 bg-amber-50 rounded-xl border border-amber-200">
                <span className="text-[10px] text-amber-800 font-bold block">डीएपी (DAP)</span>
                <span className="text-base font-bold text-amber-800">{dapBags}</span>
                <span className="text-[9px] text-charcoal/60 block">बोरी (50kg)</span>
              </div>
              <div className="p-2 bg-emerald-50 rounded-xl border border-emerald-200">
                <span className="text-[10px] text-emerald-800 font-bold block">पोटाश (MOP)</span>
                <span className="text-base font-bold text-emerald-800">{mopBags}</span>
                <span className="text-[9px] text-charcoal/60 block">बोरी (50kg)</span>
              </div>
            </div>
            <div className="grid grid-cols-2 gap-2 text-center text-xs">
              <div className="p-1.5 bg-blue-50 rounded-lg text-[10px]">
                जिंक सल्फेट 21%: <strong>{zincKg} kg</strong>
              </div>
              <div className="p-1.5 bg-purple-50 rounded-lg text-[10px]">
                सल्फर बेंटोनाइट: <strong>{sulphurKg} kg</strong>
              </div>
            </div>
          </div>

          {/* Financial ROI Simulator */}
          <div className="p-4 bg-government-blue text-white rounded-2xl shadow-md space-y-2">
            <span className="font-mono text-[10px] tracking-widest text-[#D4AF37] font-bold block">
              FINANCIAL SYNTHESIS · संभावित आय व लाभ
            </span>
            <div className="grid grid-cols-3 gap-2 text-center">
              <div>
                <span className="text-[10px] text-white/70 block">कुल लागत</span>
                <span className="text-sm font-bold">₹{estCost.toLocaleString()}</span>
              </div>
              <div>
                <span className="text-[10px] text-white/70 block">कुल उपज</span>
                <span className="text-sm font-bold">{totalHarvestQtl} Qtl</span>
              </div>
              <div>
                <span className="text-[10px] text-white/70 block">शुद्ध लाभ</span>
                <span className="text-sm font-bold text-emerald-300">₹{netProfit.toLocaleString()}</span>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Add Record Modal Dialog */}
      {showAddModal && (
        <div className="fixed inset-0 bg-black/50 z-50 flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl p-5 w-full max-w-sm space-y-3 shadow-2xl">
            <h3 className="font-heading text-lg font-bold text-government-blue">
              नई गतिविधि दर्ज करें (Log Record)
            </h3>
            <input
              type="text"
              placeholder="उदा. दूसरा यूरिया छिड़काव या खरपतवार नियंत्रण"
              value={newActivityTitle}
              onChange={(e) => setNewActivityTitle(e.target.value)}
              className="w-full p-2.5 text-xs rounded-xl border border-[#EFE9DC] focus:outline-none focus:border-government-blue"
            />
            <div className="flex gap-2">
              <Button
                variant="outline"
                onClick={() => setShowAddModal(false)}
                className="flex-1 text-xs"
              >
                रद्द करें
              </Button>
              <Button
                onClick={() => {
                  setLogged(true);
                  setShowAddModal(false);
                }}
                className="flex-1 bg-government-blue text-white text-xs"
              >
                सुरक्षित करें
              </Button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
