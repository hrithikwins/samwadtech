"use client";

import React, { useState } from "react";
import Link from "next/link";
import { Compass, Globe, Menu, Shield, UserCheck, X } from "lucide-react";
import { useAppContext } from "@/components/providers/app-context";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";

export function AppHeader() {
  const { locale, setLocale, session } = useAppContext();
  const [mobileOpen, setMobileOpen] = useState(false);

  return (
    <header className="sticky top-0 z-40 border-b border-[#EFE9DC] bg-cream/90 backdrop-blur-md">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-10 h-16 flex items-center justify-between gap-4">
        <Link href="/admin" className="flex items-center gap-3 shrink-0">
          <div className="w-9 h-9 rounded-xl bg-government-blue text-cream flex items-center justify-center border border-[#D4AF37]/40">
            <Compass className="w-5 h-5 text-[#D4AF37]" />
          </div>
          <div>
            <span className="font-heading text-xl font-bold text-government-blue block leading-none">
              {locale === "hi" ? "संवादटेक" : "SamwadTech"}
            </span>
            <span className="font-mono text-[9px] uppercase tracking-[0.22em] text-heritage-brown">
              Regional OS · 15 Schemas
            </span>
          </div>
        </Link>

        <nav className="hidden md:flex items-center gap-4 font-mono text-[11px] uppercase tracking-[0.16em] text-charcoal">
          <Link href="/admin" className="hover:text-government-blue transition-colors">
            Overview
          </Link>
          <span className="text-[#D4AF37]">·</span>
          <Link href="/admin/missions" className="hover:text-government-blue transition-colors">
            Missions
          </Link>
          <span className="text-[#D4AF37]">·</span>
          <Link href="/admin/domains" className="hover:text-government-blue transition-colors">
            Domains
          </Link>
          <span className="text-[#D4AF37]">·</span>
          <Link href="/admin/geography" className="hover:text-government-blue transition-colors">
            Geography
          </Link>
          <span className="text-[#D4AF37]">·</span>
          <Link href="/admin/roles" className="hover:text-government-blue transition-colors">
            Roles
          </Link>
          <span className="text-[#D4AF37]">·</span>
          <Link href="/admin/governance" className="hover:text-government-blue transition-colors">
            Governance
          </Link>
        </nav>

        <div className="flex items-center gap-2.5">
          <Link href="/admin/roles" className="hidden sm:inline-flex">
            <Badge variant="gold" className="cursor-pointer hover:bg-[#D4AF37]/25">
              <Shield className="w-3 h-3" />
              {session?.roleName ?? "Super Administrator"}
            </Badge>
          </Link>

          <Button
            variant="outline"
            size="sm"
            onClick={() => setLocale(locale === "en" ? "hi" : "en")}
            aria-label="Toggle language"
          >
            <Globe className="w-3.5 h-3.5" />
            {locale === "en" ? "HI" : "EN"}
          </Button>

          <Link href="/admin/auth" className="hidden sm:inline-flex">
            <Button variant="default" size="sm">
              <UserCheck className="w-3.5 h-3.5" />
              {session?.displayName?.split(" ")[0] ?? "Steward"}
            </Button>
          </Link>

          <button
            type="button"
            onClick={() => setMobileOpen(!mobileOpen)}
            className="md:hidden p-2 rounded-xl border border-[#EFECE6] text-government-blue"
            aria-label="Toggle menu"
          >
            {mobileOpen ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
          </button>
        </div>
      </div>

      {mobileOpen && (
        <div className="md:hidden border-t border-[#EFE9DC] bg-cream px-4 py-4 flex flex-col gap-3 font-mono text-xs uppercase tracking-widest">
          <Link href="/admin" onClick={() => setMobileOpen(false)}>Overview</Link>
          <Link href="/admin/missions" onClick={() => setMobileOpen(false)}>Missions</Link>
          <Link href="/admin/roles" onClick={() => setMobileOpen(false)}>Roles & Access</Link>
          <Link href="/admin/modules/platform" onClick={() => setMobileOpen(false)}>All 15 Schemas</Link>
          <Link href="/admin/auth" onClick={() => setMobileOpen(false)}>Identity & Session</Link>
        </div>
      )}
    </header>
  );
}
