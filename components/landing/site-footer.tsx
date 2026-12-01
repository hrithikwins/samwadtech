import React from "react";
import Link from "next/link";
import { Compass, ShieldCheck, MapPin } from "lucide-react";

export function SiteFooter() {
  return (
    <footer className="border-t border-[#dfd2be] bg-[#ede3d4] text-charcoal py-16 px-4 sm:px-6 lg:px-8">
      <div className="max-w-7xl mx-auto grid grid-cols-1 md:grid-cols-4 gap-10">
        <div className="space-y-4 md:col-span-2">
          <div className="flex items-center gap-3">
            <div className="w-8 h-8 rounded-lg bg-government-blue text-cream flex items-center justify-center">
              <Compass className="w-4 h-4 text-[#D4AF37]" />
            </div>
            <span className="font-heading text-xl font-bold text-government-blue">
              SamwadTech
            </span>
          </div>
          <p className="font-body text-base text-charcoal/80 max-w-md leading-relaxed">
            Connecting people. Empowering regions. Building progress. A digital
            public infrastructure and regional development operating system starting in Madhya Pradesh.
          </p>
          <div className="flex items-center gap-2 text-xs font-mono text-heritage-brown">
            <MapPin className="w-3.5 h-3.5 text-government-blue" />
            <span>Pilot Region: Malwa & Nimar, Madhya Pradesh, India</span>
          </div>
        </div>

        <div className="space-y-3 font-mono text-xs uppercase tracking-wider">
          <span className="font-bold text-government-blue block">Platform</span>
          <ul className="space-y-2 text-charcoal/80">
            <li><Link href="/platform" className="hover:text-government-blue">5 Technology Layers</Link></li>
            <li><Link href="/solutions" className="hover:text-government-blue">Dual Product Model</Link></li>
            <li><Link href="/impact" className="hover:text-government-blue">Regional Impact Metrics</Link></li>
            <li><Link href="/farmer-app" className="hover:text-government-blue">Farmer-First Assistant</Link></li>
            <li><Link href="/admin" className="hover:text-government-blue">Institutional Console</Link></li>
          </ul>
        </div>

        <div className="space-y-3 font-mono text-xs uppercase tracking-wider">
          <span className="font-bold text-government-blue block">Collaborate</span>
          <ul className="space-y-2 text-charcoal/80">
            <li><Link href="/partnerships" className="hover:text-government-blue">State Administrations</Link></li>
            <li><Link href="/partnerships" className="hover:text-government-blue">CSR & Foundations</Link></li>
            <li><Link href="/partnerships" className="hover:text-government-blue">FPO Networks</Link></li>
            <li><Link href="/partnerships" className="hover:text-government-blue">Academic & KVK Partners</Link></li>
            <li><Link href="/about" className="hover:text-government-blue">About SamwadTech</Link></li>
          </ul>
        </div>
      </div>

      <div className="max-w-7xl mx-auto mt-12 pt-6 border-t border-[#E5DECD] flex flex-wrap items-center justify-between gap-4 font-mono text-[11px] text-charcoal/60">
        <span>© {new Date().getFullYear()} SamwadTech Regional Systems. All rights reserved.</span>
        <div className="flex items-center gap-4">
          <span className="flex items-center gap-1.5 text-government-blue">
            <ShieldCheck className="w-3.5 h-3.5 text-[#D4AF37]" />
            DPI-Compliant Sovereign Data Architecture
          </span>
        </div>
      </div>
    </footer>
  );
}
