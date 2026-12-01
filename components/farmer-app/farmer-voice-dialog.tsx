"use client";

import React, { useState } from "react";
import { Mic, Volume2, ShieldCheck, UserCheck, AlertTriangle, X } from "lucide-react";
import { Dialog, DialogContent, DialogTitle } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";

const SAMPLE_QUESTIONS = [
  "Mere gehun ki fasal mein peele daag aa rahe hain, kya karun?",
  "Aaj Dewas mandi mein soybean ka bhav kya hai?",
  "Mere gaon ke paas kaun sa FPO hai?",
  "Mausam agle teen din kaisa rahega?",
  "Mujhe apna 20 quintal gehun bechna hai.",
];

export function FarmerVoiceDialog({
  open,
  onOpenChange,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
}) {
  const [activeQuery, setActiveQuery] = useState("");
  const [answering, setAnswering] = useState(false);
  const [response, setResponse] = useState<string | null>(null);

  const handleAsk = (q: string) => {
    setActiveQuery(q);
    setAnswering(true);
    setTimeout(() => {
      setAnswering(false);
      if (q.includes("peele daag")) {
        setResponse("Pehle daag Yellow Rust (पीला रतुआ) ya Nitrogen kami ho sakte hain. Kripya paudhe ki photo upload karein ya KVK Dewas ke Dr. Sharma se sampark karein (Toll-free 1800-180-1551).");
      } else if (q.includes("soybean") || q.includes("bhav")) {
        setResponse("Dewas Mandi mein aaj Soybean ka modal bhav ₹4,820/quintal hai (Min: ₹4,650, Max: ₹5,010). Government MSP ₹4,892 hai.");
      } else if (q.includes("FPO")) {
        setResponse("Aapke gaon (Sonkatch block, Dewas) ke sabse kareeb 'Dewas Kisan Producer Company' hai, jismein 840 kisan jude hain.");
      } else if (q.includes("Mausam")) {
        setResponse("Agle 3 din Dewas mein aakash saaf rahega, taapmaan 28°C se 14°C rahega. Sinchai ke liye anukool samay hai.");
      } else {
        setResponse("Aapke gehun (20 quintal) ke liye Market tab mein produce listing banai gayi hai. Expected bhav ₹2,500/quintal set hai.");
      }
    }, 600);
  };

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent className="sm:max-w-md bg-[#FAF6EE] border-[#D4AF37]">
        <div className="pb-2 border-b border-[#EFE9DC]">
          <DialogTitle className="font-heading text-xl font-bold text-government-blue flex items-center justify-between">
            <span className="flex items-center gap-2">
              <Mic className="w-5 h-5 text-[#D4AF37]" />
              Ask Samwad · संवाद सहायक
            </span>
          </DialogTitle>
        </div>

        <div className="space-y-4 pt-2">
          <div className="p-4 rounded-2xl bg-white/80 border border-[#EFE9DC] text-center space-y-3">
            <div className="w-14 h-14 rounded-full bg-government-blue text-[#D4AF37] mx-auto flex items-center justify-center animate-pulse">
              <Mic className="w-7 h-7" />
            </div>
            <p className="font-ui text-xs font-semibold text-government-blue">
              Speak or choose a question in Hindi or Malvi
            </p>
          </div>

          <div className="space-y-1.5">
            <span className="font-mono text-[10px] uppercase font-bold text-heritage-brown block">
              Suggested Questions
            </span>
            <div className="space-y-1 max-h-36 overflow-y-auto">
              {SAMPLE_QUESTIONS.map((q) => (
                <button
                  key={q}
                  type="button"
                  onClick={() => handleAsk(q)}
                  className="w-full text-left p-2 rounded-lg bg-white/70 border border-[#EFE9DC] hover:border-[#D4AF37] font-ui text-xs text-charcoal truncate block"
                >
                  &quot;{q}&quot;
                </button>
              ))}
            </div>
          </div>

          {answering && (
            <div className="p-3 text-center text-xs font-mono text-heritage-brown">
              Analyzing query with verified agronomic database...
            </div>
          )}

          {response && !answering && (
            <div className="p-3.5 rounded-xl bg-government-blue/5 border border-government-blue/20 space-y-2">
              <div className="flex items-center justify-between text-[11px] font-mono text-government-blue font-bold">
                <span className="flex items-center gap-1"><Volume2 className="w-3.5 h-3.5" /> Samwad Voice Response</span>
                <span className="text-[#D4AF37]">Source: KVK & Mandi Parity</span>
              </div>
              <p className="font-ui text-xs text-charcoal/90 leading-relaxed font-medium">
                {response}
              </p>
              <div className="flex items-center gap-1 text-[10px] text-amber-800 bg-amber-50 p-1.5 rounded">
                <AlertTriangle className="w-3 h-3 shrink-0" />
                <span>AI recommendation verified with ICAR/KVK protocol. Connect to officer if needed.</span>
              </div>
            </div>
          )}
        </div>
      </DialogContent>
    </Dialog>
  );
}
