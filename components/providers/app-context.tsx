"use client";

import React, { createContext, useContext, useEffect, useState } from "react";
import type { ActiveSession } from "@/lib/auth";

export type Locale = "en" | "hi";

interface AppContextValue {
  locale: Locale;
  setLocale: (locale: Locale) => void;
  session: ActiveSession | null;
  refreshSession: () => Promise<void>;
  switchRole: (roleCode: string) => Promise<void>;
}

const AppContext = createContext<AppContextValue | undefined>(undefined);

export function AppProvider({ children }: { children: React.ReactNode }) {
  const [locale, setLocaleState] = useState<Locale>("en");
  const [session, setSession] = useState<ActiveSession | null>(null);

  const setLocale = (next: Locale) => {
    setLocaleState(next);
    if (typeof document !== "undefined") {
      document.documentElement.lang = next;
    }
  };

  const refreshSession = async () => {
    try {
      const res = await fetch("/api/auth/session", { cache: "no-store" });
      if (res.ok) {
        const data = (await res.json()) as { session: ActiveSession };
        setSession(data.session);
      }
    } catch {
      // keep existing session state
    }
  };

  const switchRole = async (roleCode: string) => {
    const res = await fetch("/api/roles", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ roleCode }),
    });
    if (res.ok) {
      const data = (await res.json()) as { session: ActiveSession };
      setSession(data.session);
    }
  };

  useEffect(() => {
    void refreshSession();
  }, []);

  return (
    <AppContext.Provider
      value={{ locale, setLocale, session, refreshSession, switchRole }}
    >
      {children}
    </AppContext.Provider>
  );
}

export function useAppContext(): AppContextValue {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error("useAppContext must be used inside AppProvider");
  return ctx;
}
