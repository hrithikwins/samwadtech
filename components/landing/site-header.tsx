"use client";

import React, { useState } from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { Compass, Menu, X, ArrowUpRight, Smartphone, ShieldCheck, Sprout } from "lucide-react";
import { Button } from "@/components/ui/button";

export function SiteHeader() {
  const [open, setOpen] = useState(false);
  const pathname = usePathname();

  const navLinks = [
    { href: "/platform", label: "Platform" },
    { href: "/solutions", label: "Solutions" },
    { href: "/impact", label: "Impact" },
    { href: "/partnerships", label: "Partnerships" },
  ];

  return (
    <header className="sticky top-0 z-50 border-b border-[#dfd2be] bg-cream/90 backdrop-blur-md">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-20 flex items-center justify-between gap-6">
        <Link href="/" className="flex items-center gap-3 shrink-0">
          <div className="w-10 h-10 rounded-xl bg-government-blue text-cream flex items-center justify-center border border-[#D4AF37]/50 shadow-sm">
            <Compass className="w-5 h-5 text-[#D4AF37]" />
          </div>
          <div>
            <span className="font-heading text-2xl font-bold text-government-blue tracking-tight block leading-none">
              SamwadTech
            </span>
            <span className="font-mono text-[9px] uppercase tracking-[0.25em] text-heritage-brown">
              Regional Development Technology
            </span>
          </div>
        </Link>

        <nav className="hidden lg:flex items-center gap-7 font-mono text-[11px] uppercase tracking-[0.2em]">
          {navLinks.map((link) => (
            <Link
              key={link.href}
              href={link.href}
              className={`transition-colors hover:text-government-blue ${
                pathname?.startsWith(link.href)
                  ? "text-government-blue font-bold border-b-2 border-[#D4AF37] pb-0.5"
                  : "text-charcoal/80"
              }`}
            >
              {link.label}
            </Link>
          ))}
        </nav>

        <div className="hidden sm:flex items-center gap-2.5">
          <Link href="/farmer-tools">
            <Button variant="outline" size="sm" className="font-mono text-xs border-[#1F4E5B]/40 text-[#1F4E5B] bg-white">
              <Sprout className="w-3.5 h-3.5 mr-1 text-[#1F4E5B]" />
              Farmer Tools
            </Button>
          </Link>
          <Link href="/farmer-app">
            <Button variant="outline" size="sm" className="font-mono text-xs border-government-blue/30 text-government-blue">
              <Smartphone className="w-3.5 h-3.5" />
              Farmer App
            </Button>
          </Link>
          <Link href="/admin">
            <Button variant="gold" size="sm" className="font-mono text-xs">
              <ShieldCheck className="w-3.5 h-3.5" />
              Console
              <ArrowUpRight className="w-3.5 h-3.5 ml-0.5" />
            </Button>
          </Link>
        </div>

        <button
          type="button"
          onClick={() => setOpen(!open)}
          className="lg:hidden p-2 rounded-xl border border-[#EFECE6] text-government-blue"
          aria-label="Toggle navigation menu"
        >
          {open ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
        </button>
      </div>

      {open && (
        <div className="lg:hidden border-t border-[#dfd2be] bg-cream px-6 py-6 space-y-4 font-mono text-xs uppercase tracking-widest">
          <Link href="/platform" onClick={() => setOpen(false)} className="block py-1 hover:text-government-blue">
            Platform
          </Link>
          <Link href="/solutions" onClick={() => setOpen(false)} className="block py-1 hover:text-government-blue">
            Solutions
          </Link>
          <Link href="/impact" onClick={() => setOpen(false)} className="block py-1 hover:text-government-blue">
            Impact
          </Link>
          <Link href="/partnerships" onClick={() => setOpen(false)} className="block py-1 hover:text-government-blue">
            Partnerships
          </Link>
          <div className="pt-3 border-t border-[#dfd2be] flex flex-col gap-2">
            <Link href="/onboard" onClick={() => setOpen(false)}>
              <Button size="sm" className="w-full justify-center bg-[#1f4e5b] text-white">
                <ShieldCheck className="w-3.5 h-3.5" />
                Join the Network · Onboard
              </Button>
            </Link>
            <Link href="/farmer-app" onClick={() => setOpen(false)}>
              <Button variant="outline" size="sm" className="w-full justify-center">
                <Smartphone className="w-3.5 h-3.5" />
                Farmer Mobile App
              </Button>
            </Link>
            <Link href="/admin" onClick={() => setOpen(false)}>
              <Button variant="gold" size="sm" className="w-full justify-center">
                <ShieldCheck className="w-3.5 h-3.5" />
                Open Institutional Console
              </Button>
            </Link>
          </div>
        </div>
      )}
    </header>
  );
}
