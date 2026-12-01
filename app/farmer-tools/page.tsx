"use client";

import React, { useState } from "react";
import Link from "next/link";
import {
  ArrowLeft, Sprout, Activity, ShieldAlert, Calculator, Plus,
  CheckCircle2, Clock, MapPin, Droplets, Sparkles, AlertTriangle,
  TrendingUp, BarChart3, Check, RefreshCw, ArrowRight, Save
} from "lucide-react";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Stepper, type StepItem } from "@/components/ui/stepper";

const SYMPTOMS_LIST = [
  { id: "yellow_leaves", label: "पत्तियां पीली पड़ना (Yellow Leaves)" },
  { id: "yellow_stripes", label: "पीली धारियां (Yellow Rust Stripes)" },
  { id: "rust_powder", label: "फफूंद या पाउडर (Rust Spores)" },
  { id: "drying_stem", label: "पौधों का सूखना / दीमक (Drying / Termites)" },
  { id: "stunted", label: "बढ़वार रुकना (Stunted Growth)" },
  { id: "leaf_curling", label: "पत्तियों का मुड़ना (Leaf Curling)" },
];

const ACTIVITY_STEPS: StepItem[] = [
  { id: 1, label: "कार्य विवरण" },
  { id: 2, label: "लागत व विवरण" },
  { id: 3, label: "समीक्षा व पुष्टि" },
];

export default function FarmerToolsPage() {
  const [activeTab, setActiveTab] = useState<"management" | "monitoring" | "synthesis">("management");

  // Farm Management State
  const [activities, setActivities] = useState([
    {
      id: "act-1",
      title: "Sharbati Wheat C-306 Sowing with Seed Drill",
      type: "sowing",
      date: "2026-11-02",
      cost: 4200,
      notes: "Treated with Trichoderma viride @ 5g/kg seed. Seed rate 40kg/acre.",
      status: "completed",
    },
    {
      id: "act-2",
      title: "Basal Dose Application (DAP + MOP)",
      type: "fertilizer",
      date: "2026-11-02",
      cost: 3900,
      notes: "Applied 1.5 bags DAP + 0.5 bag MOP at sowing.",
      status: "completed",
    },
    {
      id: "act-3",
      title: "First Irrigation (Crown Root Initiation - CRI)",
      type: "irrigation",
      date: "2026-11-24",
      cost: 850,
      notes: "Canal water release + tube well micro-drip. 21 days after sowing.",
      status: "completed",
    },
    {
      id: "act-4",
      title: "Foliar Zinc Sulphate & Weed Inspection",
      type: "spraying",
      date: "2026-12-05",
      cost: 1200,
      notes: "0.5% Zinc Sulphate + 0.25% Lime spray to prevent chlorosis.",
      status: "scheduled",
    },
  ]);
  const [newTitle, setNewTitle] = useState("");
  const [newCost, setNewCost] = useState("");
  const [newNotes, setNewNotes] = useState("");
  const [newType, setNewType] = useState("spraying");
  const [modalStep, setModalStep] = useState(1);
  const [modalError, setModalError] = useState<string | null>(null);
  const [showModal, setShowModal] = useState(false);

  // Crop Monitoring State
  const [selectedSymptoms, setSelectedSymptoms] = useState<string[]>(["yellow_leaves"]);

  // Crop Synthesis State
  const [crop, setCrop] = useState<"wheat" | "soybean" | "chana" | "garlic">("wheat");
  const [targetYield, setTargetYield] = useState<number>(20);
  const [soilFertility, setSoilFertility] = useState<"low" | "medium" | "high">("medium");

  const acres = 3.8;

  // Farm management financials
  const totalSpent = activities.filter((a) => a.status === "completed").reduce((sum, a) => sum + a.cost, 0);
  const projectedGross = 48 * 2850; // 48 quintals @ 2850
  const projectedNet = projectedGross - totalSpent - 12000;

  // Synthesis Calculations
  const fertilityFactor = soilFertility === "low" ? 1.25 : soilFertility === "high" ? 0.8 : 1.0;
  let nFactor = 2.5;
  let pFactor = 0.85;
  let kFactor = 1.6;
  let pricePerQtl = 2850;

  if (crop === "soybean") {
    nFactor = 1.2;
    pFactor = 1.1;
    kFactor = 1.8;
    pricePerQtl = 4620;
  } else if (crop === "chana") {
    nFactor = 0.9;
    pFactor = 1.0;
    kFactor = 1.5;
    pricePerQtl = 5850;
  } else if (crop === "garlic") {
    nFactor = 3.2;
    pFactor = 1.4;
    kFactor = 2.8;
    pricePerQtl = 12400;
  }

  const nReq = targetYield * nFactor * fertilityFactor;
  const pReq = targetYield * pFactor * fertilityFactor;
  const kReq = targetYield * kFactor * fertilityFactor;

  const dapBags = Math.round((pReq / 0.46 / 50) * acres * 10) / 10;
  const remainingN = Math.max(0, nReq - (dapBags * 50 * 0.18 / acres));
  const ureaBags = Math.round((remainingN / 0.46 / 50) * acres * 10) / 10;
  const mopBags = Math.round((kReq / 0.60 / 50) * acres * 10) / 10;
  const zincKg = Math.round(10 * acres);
  const sulphurKg = Math.round(15 * acres);

  const estInputCost = Math.round(ureaBags * 266 + dapBags * 1350 + mopBags * 1700 + zincKg * 65 + sulphurKg * 35 + acres * 3500);
  const totalHarvestQtl = Math.round(targetYield * acres * 10) / 10;
  const synthGross = Math.round(totalHarvestQtl * pricePerQtl);
  const synthNet = synthGross - estInputCost;

  const toggleSymptom = (id: string) => {
    setSelectedSymptoms((prev) =>
      prev.includes(id) ? prev.filter((s) => s !== id) : [...prev, id]
    );
  };

  const handleModalNext = () => {
    setModalError(null);
    if (modalStep === 1 && !newTitle.trim()) {
      setModalError("कृपया कार्य का नाम दर्ज करें (Please enter activity title)");
      return;
    }
    setModalStep((s) => Math.min(s + 1, 3));
  };

  const handleAddActivity = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newTitle.trim()) return;
    const newAct = {
      id: `act-${Date.now()}`,
      title: newTitle.trim(),
      type: newType,
      date: new Date().toISOString().split("T")[0],
      cost: Number(newCost) || 0,
      notes: newNotes.trim() || "खेत गतिविधि पूर्ण (Logged in SamwadTech OS)",
      status: "completed",
    };
    setActivities([newAct, ...activities]);
    setNewTitle("");
    setNewCost("");
    setNewNotes("");
    setModalStep(1);
    setModalError(null);
    setShowModal(false);
  };

  return (
    <div className="min-h-screen bg-[#FBF7F6] text-[#2C3E50]">
      {/* Top Navbar */}
      <header className="sticky top-0 z-30 bg-white/90 backdrop-blur-md border-b border-[#E8E2D9]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between">
          <div className="flex items-center gap-4">
            <Link
              href="/farmer-app"
              className="inline-flex items-center gap-1.5 font-mono text-xs text-[#1F4E5B] hover:text-[#D4AF37] transition-colors"
            >
              <ArrowLeft className="w-4 h-4" /> मोबाइल ऐप देखें (View App)
            </Link>
            <div className="h-4 w-px bg-[#E8E2D9]" />
            <div className="flex items-center gap-2">
              <span className="w-8 h-8 rounded-lg bg-[#1F4E5B] text-white flex items-center justify-center font-bold text-sm">
                सं
              </span>
              <div>
                <h1 className="font-heading text-lg font-bold text-[#1F4E5B] leading-none">
                  किसान स्मार्ट टूल्स (Farmer Smart Tools Suite)
                </h1>
                <span className="text-[11px] text-charcoal/60 font-mono">
                  SamwadTech Agronomy OS · Malwa Regional Protocol
                </span>
              </div>
            </div>
          </div>

          <div className="flex items-center gap-2">
            <Link href="/" className="text-xs font-mono text-charcoal/70 hover:text-[#1F4E5B] px-3 py-1.5 rounded-lg border border-[#E8E2D9]">
              मुखपृष्ठ (Home)
            </Link>
            <Badge className="bg-[#1F4E5B] text-white font-mono text-xs">
              ICAR & MP Krishi Verified
            </Badge>
          </div>
        </div>
      </header>

      {/* Main Content Container */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-6">
        {/* Tool Navigation Segments */}
        <div className="flex flex-col sm:flex-row items-center justify-between gap-4 bg-white p-2.5 rounded-2xl border border-[#E8E2D9] shadow-sm">
          <div className="flex items-center gap-2 w-full sm:w-auto">
            <button
              onClick={() => setActiveTab("management")}
              className={`flex-1 sm:flex-none inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl font-heading text-sm font-bold transition-all ${
                activeTab === "management"
                  ? "bg-[#1F4E5B] text-white shadow"
                  : "text-[#2C3E50]/70 hover:bg-[#FBF7F6]"
              }`}
            >
              <Sprout className="w-4 h-4" />
              1. खेत प्रबंधन (Farm Management)
            </button>
            <button
              onClick={() => setActiveTab("monitoring")}
              className={`flex-1 sm:flex-none inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl font-heading text-sm font-bold transition-all ${
                activeTab === "monitoring"
                  ? "bg-[#1F4E5B] text-white shadow"
                  : "text-[#2C3E50]/70 hover:bg-[#FBF7F6]"
              }`}
            >
              <Activity className="w-4 h-4" />
              2. फसल निगरानी (Crop Monitoring)
            </button>
            <button
              onClick={() => setActiveTab("synthesis")}
              className={`flex-1 sm:flex-none inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded-xl font-heading text-sm font-bold transition-all ${
                activeTab === "synthesis"
                  ? "bg-[#1F4E5B] text-white shadow"
                  : "text-[#2C3E50]/70 hover:bg-[#FBF7F6]"
              }`}
            >
              <Calculator className="w-4 h-4" />
              3. फसल संश्लेषण (Crop Synthesis)
            </button>
          </div>

          <div className="flex items-center gap-2 text-xs font-mono text-[#1F4E5B] bg-[#1F4E5B]/5 px-3 py-1.5 rounded-xl border border-[#1F4E5B]/10">
            <Sparkles className="w-3.5 h-3.5 text-[#D4AF37]" />
            Khasra 142/2 · Hatod, Indore (3.8 Acres)
          </div>
        </div>

        {/* TAB 1: FARM MANAGEMENT */}
        {activeTab === "management" && (
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            {/* Left Col: Plot Card & Financials */}
            <div className="space-y-6">
              {/* Plot Hero Card */}
              <Card className="p-6 bg-white border-[#E8E2D9] rounded-3xl space-y-4 shadow-sm">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <div className="p-3 bg-[#1F4E5B]/10 rounded-2xl text-[#1F4E5B]">
                      <MapPin className="w-6 h-6" />
                    </div>
                    <div>
                      <h2 className="font-heading text-lg font-bold text-[#1F4E5B]">
                        Khasra 142/2 (Nahar Wala Khet)
                      </h2>
                      <span className="text-xs text-charcoal/60 font-mono">Hatod Tehsil, Indore</span>
                    </div>
                  </div>
                  <Badge variant="outline" className="border-emerald-300 text-emerald-800 bg-emerald-50 text-xs">
                    MP Bhulekh Verified
                  </Badge>
                </div>

                <div className="grid grid-cols-2 gap-3 pt-3 border-t border-[#E8E2D9] text-xs">
                  <div>
                    <span className="text-charcoal/60 block">क्षेत्रफल / Land Area</span>
                    <span className="font-bold text-[#1F4E5B] text-base">3.80 Acres</span>
                  </div>
                  <div>
                    <span className="text-charcoal/60 block">मृदा प्रकार / Soil Type</span>
                    <span className="font-bold text-[#1F4E5B]">Deep Black Cotton Soil</span>
                  </div>
                  <div>
                    <span className="text-charcoal/60 block">सक्रिय फसल / Active Crop</span>
                    <span className="font-bold text-[#1F4E5B]">Sharbati Wheat C-306</span>
                  </div>
                  <div>
                    <span className="text-charcoal/60 block">सिंचाई सुविधा / Water Source</span>
                    <span className="font-bold text-[#1F4E5B]">Tube Well + Canal Drip</span>
                  </div>
                </div>
              </Card>

              {/* Financial Ledger */}
              <div className="p-6 bg-[#1F4E5B] text-white rounded-3xl shadow-lg space-y-4">
                <div className="flex items-center justify-between">
                  <span className="font-mono text-xs text-[#D4AF37] font-bold tracking-wider">
                    खेत बहीखाता (FINANCIAL LEDGER)
                  </span>
                  <Badge className="bg-white/20 text-white text-[11px]">Rabi Season 2026</Badge>
                </div>

                <div className="grid grid-cols-2 gap-4 pt-2">
                  <div className="p-4 bg-white/10 rounded-2xl">
                    <span className="text-xs text-white/70 block">कुल व्यय (Total Spent)</span>
                    <span className="text-2xl font-bold font-heading">₹{totalSpent.toLocaleString()}</span>
                    <span className="text-[10px] text-white/50 block mt-1">4 activities logged</span>
                  </div>
                  <div className="p-4 bg-emerald-500/20 rounded-2xl border border-emerald-400/30">
                    <span className="text-xs text-emerald-200 block">अनुमानित शुद्ध लाभ (Net Profit)</span>
                    <span className="text-2xl font-bold font-heading text-emerald-300">₹{projectedNet.toLocaleString()}</span>
                    <span className="text-[10px] text-emerald-200/60 block mt-1">Based on 48 Qtl @ ₹2,850</span>
                  </div>
                </div>

                {/* Soil Health Status */}
                <div className="p-4 bg-white/10 rounded-2xl space-y-2">
                  <div className="flex items-center justify-between text-xs">
                    <span className="text-white/80 font-bold">मृदा स्वास्थ्य (Soil Metrics)</span>
                    <span className="text-[#D4AF37] font-mono">pH 7.4 · Normal</span>
                  </div>
                  <div className="grid grid-cols-3 gap-2 text-center text-xs">
                    <div className="p-2 bg-black/20 rounded-xl">
                      <span className="text-[10px] text-white/70 block">Nitrogen</span>
                      <span className="font-bold">210 kg/ha</span>
                    </div>
                    <div className="p-2 bg-black/20 rounded-xl">
                      <span className="text-[10px] text-white/70 block">Phosphorus</span>
                      <span className="font-bold">18.5 kg/ha</span>
                    </div>
                    <div className="p-2 bg-black/20 rounded-xl">
                      <span className="text-[10px] text-white/70 block">Potassium</span>
                      <span className="font-bold">340 kg/ha</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            {/* Right 2 Cols: Activity Log & Operations Management */}
            <div className="lg:col-span-2 space-y-6">
              <Card className="p-6 bg-white border-[#E8E2D9] rounded-3xl shadow-sm space-y-4">
                <div className="flex items-center justify-between">
                  <div>
                    <h3 className="font-heading text-lg font-bold text-[#1F4E5B]">
                      खेत संचालन एवं गतिविधि रिकॉर्ड (Field Operations Log)
                    </h3>
                    <p className="text-xs text-charcoal/60">
                      सभी सिंचाई, उर्वरक, छिड़काव और कटाई गतिविधियों का संपूर्ण ब्यौरा
                    </p>
                  </div>
                  <Button
                    onClick={() => setShowModal(true)}
                    className="bg-[#1F4E5B] hover:bg-[#153740] text-white rounded-xl text-xs font-mono"
                  >
                    <Plus className="w-4 h-4 mr-1" /> नई गतिविधि दर्ज करें (Add Activity)
                  </Button>
                </div>

                <div className="space-y-3 pt-2">
                  {activities.map((act) => {
                    const isCompleted = act.status === "completed";
                    return (
                      <div
                        key={act.id}
                        className={`p-4 rounded-2xl border transition-all flex items-start gap-4 ${
                          isCompleted
                            ? "bg-white border-[#E8E2D9] hover:border-emerald-300"
                            : "bg-[#FBF7F6] border-amber-200"
                        }`}
                      >
                        <div className="mt-1">
                          {isCompleted ? (
                            <CheckCircle2 className="w-5 h-5 text-emerald-600" />
                          ) : (
                            <Clock className="w-5 h-5 text-amber-600" />
                          )}
                        </div>
                        <div className="flex-1">
                          <div className="flex items-center justify-between gap-2">
                            <h4 className="font-heading font-bold text-sm text-[#1F4E5B]">
                              {act.title}
                            </h4>
                            <div className="flex items-center gap-2">
                              <span className="font-mono text-xs text-charcoal/60">{act.date}</span>
                              <Badge variant={isCompleted ? "outline" : "gold"} className="text-[10px]">
                                {isCompleted ? "Completed" : "Scheduled"}
                              </Badge>
                            </div>
                          </div>
                          {act.notes && (
                            <p className="text-xs text-charcoal/70 mt-1">
                              {act.notes}
                            </p>
                          )}
                          <div className="flex items-center gap-4 mt-2 text-xs font-mono">
                            <span className="text-[#1F4E5B] font-bold">
                              लागत / Cost: ₹{act.cost.toLocaleString()}
                            </span>
                            <span className="text-charcoal/50">Khasra 142/2</span>
                          </div>
                        </div>
                      </div>
                    );
                  })}
                </div>
              </Card>
            </div>
          </div>
        )}

        {/* TAB 2: CROP MONITORING */}
        {activeTab === "monitoring" && (
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            {/* Left Col: Canopy Health Telemetry */}
            <div className="space-y-6">
              <Card className="p-6 bg-white border-[#E8E2D9] rounded-3xl shadow-sm space-y-4">
                <div className="flex items-center justify-between">
                  <div>
                    <span className="text-xs font-mono text-[#D4AF37] font-bold uppercase tracking-wider block">
                      Canopy Telemetry
                    </span>
                    <h3 className="font-heading text-lg font-bold text-[#1F4E5B]">
                      Sharbati Wheat C-306
                    </h3>
                  </div>
                  <Badge className="bg-emerald-600 text-white font-mono text-xs">
                    NDVI 0.72 · Optimal
                  </Badge>
                </div>

                <div className="space-y-2">
                  <div className="flex items-center justify-between text-xs">
                    <span className="text-charcoal/70">विकास अवस्था / Stage</span>
                    <span className="font-bold text-[#1F4E5B]">Crown Root Initiation (Day 28)</span>
                  </div>
                  <div className="w-full bg-[#FBF7F6] rounded-full h-2.5 overflow-hidden border border-[#E8E2D9]">
                    <div className="bg-[#1F4E5B] h-full w-[35%] rounded-full" />
                  </div>
                  <div className="flex items-center justify-between text-[11px] text-charcoal/50 font-mono">
                    <span>Sowing (Day 0)</span>
                    <span>Tillering (Day 45)</span>
                    <span>Harvest (Day 115)</span>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-3 pt-3 border-t border-[#E8E2D9] text-xs">
                  <div className="p-3 bg-emerald-50 rounded-2xl border border-emerald-200">
                    <span className="text-emerald-800 text-[10px] block font-bold">कैनोपी स्वास्थ्य (Canopy)</span>
                    <span className="text-sm font-bold text-emerald-900">उत्तम बढ़वार</span>
                    <span className="text-[10px] text-emerald-700 block mt-0.5">NDVI 0.72</span>
                  </div>
                  <div className="p-3 bg-blue-50 rounded-2xl border border-blue-200">
                    <span className="text-blue-800 text-[10px] block font-bold">मृदा नमी (Soil Moisture)</span>
                    <span className="text-sm font-bold text-blue-900">पर्याप्त (Sufficient)</span>
                    <span className="text-[10px] text-blue-700 block mt-0.5">Field Capacity 68%</span>
                  </div>
                  <div className="p-3 bg-slate-50 rounded-2xl border border-slate-200">
                    <span className="text-charcoal/70 text-[10px] block font-bold">कैनोपी तापमान (CTD)</span>
                    <span className="text-sm font-bold text-[#1F4E5B]">-2.8°C</span>
                    <span className="text-[10px] text-charcoal/50 block mt-0.5">Healthy Transpiration</span>
                  </div>
                  <div className="p-3 bg-amber-50 rounded-2xl border border-amber-200">
                    <span className="text-amber-800 text-[10px] block font-bold">तनाव सूचकांक (Stress)</span>
                    <span className="text-sm font-bold text-amber-900">निम्न (Low Risk)</span>
                    <span className="text-[10px] text-amber-700 block mt-0.5">No Heat Stress</span>
                  </div>
                </div>
              </Card>

              {/* Micro-climate Alert */}
              <div className="p-5 bg-amber-50 rounded-3xl border border-amber-200 text-amber-900 space-y-2">
                <div className="flex items-center gap-2 font-bold text-sm">
                  <AlertTriangle className="w-4 h-4 text-amber-700" />
                  मौसम एवं रोग पूर्व चेतावनी (Early Warning)
                </div>
                <p className="text-xs text-amber-800 leading-relaxed">
                  मालवा क्षेत्र में सुबह का कोहरा एवं 16-18°C तापमान पीला रतुआ (Yellow Rust) के फैलाव के अनुकूल है। पत्तियों पर पीली धारियों का नियमित निरीक्षण करें।
                </p>
              </div>
            </div>

            {/* Right 2 Cols: Symptom Solver & ICAR Remedies */}
            <div className="lg:col-span-2 space-y-6">
              <Card className="p-6 bg-white border-[#E8E2D9] rounded-3xl shadow-sm space-y-5">
                <div>
                  <h3 className="font-heading text-lg font-bold text-[#1F4E5B]">
                    लक्षण पहचान एवं वैज्ञानिक समाधान (ICAR Disease Solver)
                  </h3>
                  <p className="text-xs text-charcoal/60">
                    खेत में दिखाई दे रहे लक्षणों पर क्लिक करें और तुरंत प्रामाणिक उपचार प्राप्त करें
                  </p>
                </div>

                {/* Symptoms Filter Chips */}
                <div className="flex flex-wrap gap-2">
                  {SYMPTOMS_LIST.map((sym) => {
                    const isSelected = selectedSymptoms.includes(sym.id);
                    return (
                      <button
                        key={sym.id}
                        onClick={() => toggleSymptom(sym.id)}
                        className={`px-3.5 py-2 rounded-2xl text-xs font-heading font-medium transition-all ${
                          isSelected
                            ? "bg-[#1F4E5B] text-white shadow-sm font-bold"
                            : "bg-[#FBF7F6] text-[#2C3E50] border border-[#E8E2D9] hover:border-[#1F4E5B]"
                        }`}
                      >
                        {sym.label}
                      </button>
                    );
                  })}
                </div>

                {/* Diagnoses List */}
                <div className="space-y-4 pt-2">
                  {/* Yellow Rust Diagnosis */}
                  <div className="p-5 bg-white rounded-2xl border-2 border-[#1F4E5B]/20 space-y-3 shadow-sm">
                    <div className="flex items-center justify-between">
                      <div>
                        <h4 className="font-heading text-base font-bold text-[#1F4E5B]">
                          पीला रतुआ / पीली धारीदार फफूंद (Yellow Rust / Stripe Rust)
                        </h4>
                        <span className="text-xs text-charcoal/60 font-mono italic">Puccinia striiformis</span>
                      </div>
                      <Badge className="bg-red-100 text-red-800 border-red-200 text-xs font-bold">
                        गंभीर / Immediate Action
                      </Badge>
                    </div>

                    <div className="grid grid-cols-1 md:grid-cols-2 gap-3 pt-2 text-xs">
                      <div className="p-3.5 bg-slate-50 rounded-xl border border-slate-200 space-y-1">
                        <span className="font-bold text-[#1F4E5B] flex items-center gap-1 text-xs">
                          <Check className="w-3.5 h-3.5 text-[#1F4E5B]" /> रासायनिक उपचार (Chemical Remedy)
                        </span>
                        <p className="text-charcoal/80 leading-relaxed">
                          <strong>Propiconazole 25% EC</strong> @ 1ml प्रति लीटर पानी (200ml को 200 लीटर पानी में मिलाकर प्रति एकड़ छिड़काव करें)। हवा शांत होने पर सुबह करें।
                        </p>
                      </div>

                      <div className="p-3.5 bg-emerald-50 rounded-xl border border-emerald-200 space-y-1">
                        <span className="font-bold text-emerald-800 flex items-center gap-1 text-xs">
                          <Check className="w-3.5 h-3.5 text-emerald-600" /> जैविक / प्राकृतिक उपचार (Organic Protocol)
                        </span>
                        <p className="text-charcoal/80 leading-relaxed">
                          खट्टी छाछ (5 लीटर पुरानी लस्सी + 100g हींग 150 लीटर पानी में) या ट्राइकोडर्मा विरिडी 2kg प्रति एकड़ का पर्ण छिड़काव।
                        </p>
                      </div>
                    </div>

                    <div className="text-[11px] font-mono text-charcoal/60 pt-1">
                      मानक स्त्रोत: ICAR-IIWBR Karnal Advisory Code YR-2026/04 · KVK Indore Approved
                    </div>
                  </div>

                  {/* Zinc & Nitrogen Deficiency */}
                  <div className="p-5 bg-white rounded-2xl border border-[#E8E2D9] space-y-3">
                    <div className="flex items-center justify-between">
                      <div>
                        <h4 className="font-heading text-base font-bold text-[#1F4E5B]">
                          जिंक एवं नत्रजन की कमी / खैरा विकार (Zinc & Nitrogen Deficiency)
                        </h4>
                        <span className="text-xs text-charcoal/60 font-mono">Micronutrient Imbalance in Black Cotton Soil</span>
                      </div>
                      <Badge variant="outline" className="border-amber-300 text-amber-800 bg-amber-50 text-xs">
                        मध्यम / Moderate
                      </Badge>
                    </div>

                    <div className="p-3.5 bg-slate-50 rounded-xl border border-slate-200 text-xs space-y-1">
                      <span className="font-bold text-[#1F4E5B] block">अनुशंसित पर्ण छिड़काव (Foliar Spray Protocol):</span>
                      <p className="text-charcoal/80 leading-relaxed">
                        0.5% जिंक सल्फेट हेप्टाहाइड्रेट (5g/L) + 2% यूरिया (20g/L) और 0.25% बुझा हुआ चूना मिलाकर 150 लीटर पानी में प्रति एकड़ छिड़कें।
                      </p>
                    </div>
                  </div>
                </div>
              </Card>
            </div>
          </div>
        )}

        {/* TAB 3: CROP SYNTHESIS */}
        {activeTab === "synthesis" && (
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
            {/* Left Col: Crop & Target Yield Parameters */}
            <div className="space-y-6">
              <Card className="p-6 bg-white border-[#E8E2D9] rounded-3xl shadow-sm space-y-5">
                <span className="font-mono text-xs text-[#D4AF37] font-bold uppercase tracking-wider block">
                  Synthesis Parameters
                </span>

                {/* Crop Selector */}
                <div className="space-y-2">
                  <label className="text-xs font-bold text-[#1F4E5B] block">
                    फसल चयन (Select Crop)
                  </label>
                  <div className="grid grid-cols-2 gap-2 text-xs">
                    {[
                      { id: "wheat", name: "गेहूं (Wheat)" },
                      { id: "soybean", name: "सोयाबीन (Soybean)" },
                      { id: "chana", name: "चना (Chana)" },
                      { id: "garlic", name: "लहसुन (Garlic)" },
                    ].map((c) => (
                      <button
                        key={c.id}
                        onClick={() => setCrop(c.id as any)}
                        className={`p-2.5 rounded-xl border font-heading font-bold text-center transition-all ${
                          crop === c.id
                            ? "bg-[#1F4E5B] text-white border-[#1F4E5B] shadow-sm"
                            : "bg-[#FBF7F6] text-[#2C3E50] border-[#E8E2D9] hover:border-[#1F4E5B]"
                        }`}
                      >
                        {c.name}
                      </button>
                    ))}
                  </div>
                </div>

                {/* Target Yield Slider */}
                <div className="space-y-3 pt-2">
                  <div className="flex items-center justify-between">
                    <label className="text-xs font-bold text-[#1F4E5B]">
                      लक्ष्य पैदावार (Target Yield)
                    </label>
                    <Badge className="bg-[#1F4E5B] text-white font-mono text-xs">
                      {targetYield} क्विंटल/एकड़
                    </Badge>
                  </div>
                  <input
                    type="range"
                    min="10"
                    max="35"
                    step="1"
                    value={targetYield}
                    onChange={(e) => setTargetYield(Number(e.target.value))}
                    className="w-full accent-[#1F4E5B] cursor-pointer"
                  />
                  <div className="flex items-center justify-between text-[11px] text-charcoal/60 font-mono">
                    <span>न्यूनतम (10 Qtl)</span>
                    <span>औसत (20 Qtl)</span>
                    <span>अधिकतम (35 Qtl)</span>
                  </div>
                </div>

                {/* Soil Fertility Status */}
                <div className="space-y-2 pt-2 border-t border-[#E8E2D9]">
                  <label className="text-xs font-bold text-[#1F4E5B] block">
                    मृदा उर्वरता स्तर (Soil Status)
                  </label>
                  <div className="grid grid-cols-3 gap-2 text-xs">
                    {(["low", "medium", "high"] as const).map((status) => (
                      <button
                        key={status}
                        onClick={() => setSoilFertility(status)}
                        className={`p-2 rounded-xl border text-center font-bold capitalize transition-all ${
                          soilFertility === status
                            ? "bg-[#1F4E5B] text-white border-[#1F4E5B]"
                            : "bg-[#FBF7F6] text-charcoal border-[#E8E2D9]"
                        }`}
                      >
                        {status}
                      </button>
                    ))}
                  </div>
                </div>
              </Card>

              {/* Total Land Parcel info */}
              <div className="p-5 bg-white rounded-3xl border border-[#E8E2D9] text-xs space-y-2">
                <div className="flex items-center justify-between font-bold text-[#1F4E5B]">
                  <span>खेत का कुल रकबा</span>
                  <span>{acres} Acres (142/2)</span>
                </div>
                <p className="text-charcoal/60 leading-relaxed">
                  सभी उर्वरक मात्राओं और संभावित आय की गणना आपके पूरे {acres} एकड़ खेत के क्षेत्रफल के आधार पर स्वचालित रूप से की गई है।
                </p>
              </div>
            </div>

            {/* Right 2 Cols: Synthesized Fertilizer Bags & Split Schedule */}
            <div className="lg:col-span-2 space-y-6">
              {/* Synthesized Bags Grid */}
              <Card className="p-6 bg-white border-[#E8E2D9] rounded-3xl shadow-sm space-y-4">
                <div className="flex items-center justify-between">
                  <div>
                    <h3 className="font-heading text-lg font-bold text-[#1F4E5B]">
                      संश्लेषित खाद आवश्यकता (Synthesized Commercial Bags)
                    </h3>
                    <p className="text-xs text-charcoal/60">
                      वैज्ञानिक स्टॉइकियोमेट्री द्वारा निर्धारित शुद्ध N-P-K मांग एवं बोरियों की संख्या
                    </p>
                  </div>
                  <Badge variant="gold" className="text-xs font-mono">
                    {acres} Acres Total
                  </Badge>
                </div>

                <div className="grid grid-cols-3 sm:grid-cols-5 gap-3 pt-2 text-center">
                  <div className="p-4 bg-slate-50 rounded-2xl border border-slate-200">
                    <span className="text-xs text-[#1F4E5B] font-bold block">यूरिया (Urea)</span>
                    <span className="text-2xl font-bold font-heading text-[#1F4E5B] my-1 block">{ureaBags}</span>
                    <span className="text-[10px] text-charcoal/60 font-mono">बोरी (50kg)</span>
                  </div>

                  <div className="p-4 bg-amber-50 rounded-2xl border border-amber-200">
                    <span className="text-xs text-amber-800 font-bold block">डीएपी (DAP)</span>
                    <span className="text-2xl font-bold font-heading text-amber-900 my-1 block">{dapBags}</span>
                    <span className="text-[10px] text-charcoal/60 font-mono">बोरी (50kg)</span>
                  </div>

                  <div className="p-4 bg-emerald-50 rounded-2xl border border-emerald-200">
                    <span className="text-xs text-emerald-800 font-bold block">पोटाश (MOP)</span>
                    <span className="text-2xl font-bold font-heading text-emerald-900 my-1 block">{mopBags}</span>
                    <span className="text-[10px] text-charcoal/60 font-mono">बोरी (50kg)</span>
                  </div>

                  <div className="p-4 bg-blue-50 rounded-2xl border border-blue-200">
                    <span className="text-xs text-blue-800 font-bold block">जिंक सल्फेट 21%</span>
                    <span className="text-2xl font-bold font-heading text-blue-900 my-1 block">{zincKg}</span>
                    <span className="text-[10px] text-charcoal/60 font-mono">किलोग्राम (Kg)</span>
                  </div>

                  <div className="p-4 bg-purple-50 rounded-2xl border border-purple-200">
                    <span className="text-xs text-purple-800 font-bold block">सल्फर 90%</span>
                    <span className="text-2xl font-bold font-heading text-purple-900 my-1 block">{sulphurKg}</span>
                    <span className="text-[10px] text-charcoal/60 font-mono">किलोग्राम (Kg)</span>
                  </div>
                </div>
              </Card>

              {/* Split Application Schedule */}
              <Card className="p-6 bg-white border-[#E8E2D9] rounded-3xl shadow-sm space-y-4">
                <h3 className="font-heading text-lg font-bold text-[#1F4E5B]">
                  खाद डालने की अवस्था एवं समय (Split Application Schedule)
                </h3>

                <div className="space-y-3">
                  <div className="p-4 bg-[#FBF7F6] rounded-2xl border border-[#E8E2D9] space-y-1 text-xs">
                    <div className="flex items-center justify-between">
                      <span className="font-bold text-[#1F4E5B] text-sm">1. बुवाई के समय (Basal Dose at Sowing)</span>
                      <span className="font-mono text-charcoal/60">Day 0</span>
                    </div>
                    <p className="font-bold text-charcoal">
                      मात्रा: पूर्ण DAP ({dapBags} बोरी) + पूर्ण MOP ({mopBags} बोरी) + 1/3 यूरिया ({Math.round(ureaBags * 0.33 * 10) / 10} बोरी) + सल्फर ({sulphurKg} kg)
                    </p>
                    <p className="text-charcoal/70">
                      निर्देश: बीज से 5 सेमी नीचे ड्रिल करें। जिंक को डीएपी के साथ न मिलाएं (अघुलनशील जिंक फॉस्फेट बनने से रोकने हेतु)।
                    </p>
                  </div>

                  <div className="p-4 bg-[#FBF7F6] rounded-2xl border border-[#E8E2D9] space-y-1 text-xs">
                    <div className="flex items-center justify-between">
                      <span className="font-bold text-[#1F4E5B] text-sm">2. प्रथम सिंचाई (CRI Stage Top Dressing)</span>
                      <span className="font-mono text-charcoal/60">Day 20-25</span>
                    </div>
                    <p className="font-bold text-charcoal">
                      मात्रा: 1/3 यूरिया ({Math.round(ureaBags * 0.33 * 10) / 10} बोरी) + जिंक सल्फेट ({zincKg} kg)
                    </p>
                    <p className="text-charcoal/70">
                      निर्देश: पहली सिंचाई के बाद जब खेत में पैर टिकने लगे तब समान रूप से छिड़काव करें।
                    </p>
                  </div>

                  <div className="p-4 bg-[#FBF7F6] rounded-2xl border border-[#E8E2D9] space-y-1 text-xs">
                    <div className="flex items-center justify-between">
                      <span className="font-bold text-[#1F4E5B] text-sm">3. कल्ले फूटते समय (Active Tillering Stage)</span>
                      <span className="font-mono text-charcoal/60">Day 40-45</span>
                    </div>
                    <p className="font-bold text-charcoal">
                      मात्रा: शेष 1/3 यूरिया ({Math.round(ureaBags * 0.34 * 10) / 10} बोरी)
                    </p>
                    <p className="text-charcoal/70">
                      निर्देश: दोपहर बाद छिड़काव करें। यह बालियों की लंबाई और दानों की संख्या में वृद्धि करता है।
                    </p>
                  </div>
                </div>
              </Card>

              {/* Financial ROI Simulator */}
              <div className="p-6 bg-[#1F4E5B] text-white rounded-3xl shadow-lg space-y-4">
                <span className="font-mono text-xs text-[#D4AF37] font-bold tracking-wider block">
                  संश्लेषित आय व लाभ सिमुलेटर (FINANCIAL SYNTHESIS SIMULATOR)
                </span>

                <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
                  <div className="p-4 bg-white/10 rounded-2xl">
                    <span className="text-xs text-white/70 block">कुल अनुमानित लागत</span>
                    <span className="text-2xl font-bold font-heading">₹{estInputCost.toLocaleString()}</span>
                    <span className="text-[10px] text-white/50 block mt-1">खाद, बीज एवं श्रम</span>
                  </div>
                  <div className="p-4 bg-white/10 rounded-2xl">
                    <span className="text-xs text-white/70 block">कुल अपेक्षित पैदावार</span>
                    <span className="text-2xl font-bold font-heading">{totalHarvestQtl} क्विंटल</span>
                    <span className="text-[10px] text-white/50 block mt-1">₹{pricePerQtl}/Qtl मंडी दर</span>
                  </div>
                  <div className="p-4 bg-emerald-500/20 rounded-2xl border border-emerald-400/30">
                    <span className="text-xs text-emerald-200 block">शुद्ध अनुमानित लाभ (Net Profit)</span>
                    <span className="text-2xl font-bold font-heading text-emerald-300">₹{synthNet.toLocaleString()}</span>
                    <span className="text-[10px] text-emerald-200/60 block mt-1">ROI: {Math.round((synthNet / estInputCost) * 100)}%</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        )}
      </main>

      {/* Multi-Step Modal Dialog for Adding Activity */}
      {showModal && (
        <div className="fixed inset-0 bg-black/50 z-50 flex items-center justify-center p-4">
          <div className="bg-white rounded-3xl p-6 w-full max-w-lg space-y-4 shadow-2xl border border-[#E8E2D9]">
            <div className="flex items-center justify-between border-b border-[#E8E2D9] pb-3">
              <h3 className="font-heading text-lg font-bold text-[#1F4E5B]">
                नई खेत गतिविधि दर्ज करें (Log Farm Activity)
              </h3>
              <span className="font-mono text-xs text-[#5a4632]">
                चरण {modalStep} / 3
              </span>
            </div>

            <Stepper steps={ACTIVITY_STEPS} currentStep={modalStep} />

            {modalError && (
              <div className="p-3 rounded-xl text-xs font-mono bg-red-50 text-red-700 border border-red-200">
                {modalError}
              </div>
            )}

            <form onSubmit={handleAddActivity} className="space-y-4">
              {modalStep === 1 && (
                <div className="space-y-3">
                  <div>
                    <label className="text-xs font-bold text-charcoal/80 block mb-1">
                      कार्य का नाम (Activity Title) *
                    </label>
                    <input
                      type="text"
                      placeholder="उदा. दूसरा यूरिया छिड़काव या खरपतवार नियंत्रण"
                      value={newTitle}
                      onChange={(e) => setNewTitle(e.target.value)}
                      required
                      className="w-full p-3 text-xs rounded-xl border border-[#E8E2D9] focus:outline-none focus:border-[#1F4E5B]"
                    />
                  </div>
                  <div>
                    <label className="text-xs font-bold text-charcoal/80 block mb-1">
                      गतिविधि का प्रकार (Activity Type)
                    </label>
                    <select
                      value={newType}
                      onChange={(e) => setNewType(e.target.value)}
                      className="w-full p-3 text-xs rounded-xl border border-[#E8E2D9] focus:outline-none focus:border-[#1F4E5B] bg-white"
                    >
                      <option value="spraying">छिड़काव व पोषण (Spraying & Nutrition)</option>
                      <option value="fertilizer">उर्वरक अनुप्रयोग (Fertilizer Application)</option>
                      <option value="irrigation">सिंचाई प्रबंधन (Irrigation)</option>
                      <option value="weeding">खरपतवार नियंत्रण (Weeding)</option>
                      <option value="sowing">बुवाई / बीज उपचार (Sowing / Seed Treatment)</option>
                      <option value="harvesting">कटाई व गहाई (Harvesting / Threshing)</option>
                    </select>
                  </div>
                </div>
              )}

              {modalStep === 2 && (
                <div className="space-y-3">
                  <div>
                    <label className="text-xs font-bold text-charcoal/80 block mb-1">
                      लागत (रुपये में) / Cost (INR)
                    </label>
                    <input
                      type="number"
                      placeholder="उदा. 1200"
                      value={newCost}
                      onChange={(e) => setNewCost(e.target.value)}
                      className="w-full p-3 text-xs rounded-xl border border-[#E8E2D9] focus:outline-none focus:border-[#1F4E5B]"
                    />
                  </div>
                  <div>
                    <label className="text-xs font-bold text-charcoal/80 block mb-1">
                      टिप्पणी व तकनीकी विवरण (Field Notes)
                    </label>
                    <textarea
                      placeholder="उदा. 0.5% जिंक सल्फेट छिड़काव पूरा हुआ, नमी पर्याप्त है।"
                      value={newNotes}
                      onChange={(e) => setNewNotes(e.target.value)}
                      rows={3}
                      className="w-full p-3 text-xs rounded-xl border border-[#E8E2D9] focus:outline-none focus:border-[#1F4E5B]"
                    />
                  </div>
                </div>
              )}

              {modalStep === 3 && (
                <div className="space-y-3 bg-[#FBF7F6] p-4 rounded-xl border border-[#E8E2D9] text-xs">
                  <h4 className="font-heading font-bold text-[#1F4E5B]">
                    प्रविष्टि समीक्षा (Review Activity Entry)
                  </h4>
                  <div className="grid grid-cols-2 gap-2 text-charcoal/80">
                    <div className="col-span-2">
                      <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                        कार्य का नाम
                      </span>
                      <span className="font-medium text-[#1F4E5B]">{newTitle || "—"}</span>
                    </div>
                    <div>
                      <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                        प्रकार
                      </span>
                      <span className="capitalize">{newType}</span>
                    </div>
                    <div>
                      <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                        लागत
                      </span>
                      <span className="font-semibold text-emerald-700">₹{newCost || "0"}</span>
                    </div>
                    {newNotes && (
                      <div className="col-span-2">
                        <span className="text-[10px] uppercase font-bold text-[#5a4632] block">
                          टिप्पणी
                        </span>
                        <span>{newNotes}</span>
                      </div>
                    )}
                  </div>
                </div>
              )}

              <div className="flex items-center justify-between pt-3 border-t border-[#E8E2D9]">
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  onClick={() => {
                    if (modalStep > 1) {
                      setModalStep((s) => s - 1);
                    } else {
                      setShowModal(false);
                    }
                  }}
                  className="text-xs"
                >
                  {modalStep === 1 ? "रद्द करें (Cancel)" : "पिछला (Back)"}
                </Button>

                {modalStep < 3 ? (
                  <Button
                    type="button"
                    variant="gold"
                    size="sm"
                    onClick={handleModalNext}
                    className="text-xs"
                  >
                    आगे बढ़ें (Next) <ArrowRight className="w-3.5 h-3.5 ml-1" />
                  </Button>
                ) : (
                  <Button
                    type="submit"
                    className="bg-[#1F4E5B] text-white hover:bg-[#153740] text-xs"
                    size="sm"
                  >
                    <Save className="w-3.5 h-3.5 mr-1" /> सुरक्षित करें (Save Record)
                  </Button>
                )}
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
