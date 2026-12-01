"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { MODULES_CATALOG } from "@/lib/modules-catalog";
import { useAppContext } from "@/components/providers/app-context";
import { ModuleIcon } from "@/components/ui/module-icon";
import { cn } from "@/lib/utils";

export function AppSidebar() {
  const pathname = usePathname();
  const { locale } = useAppContext();

  return (
    <aside className="hidden lg:block w-64 shrink-0 border-r border-[#EFE9DC] bg-cream/60 py-6 px-3">
      <div className="px-3 mb-4">
        <span className="font-mono text-[10px] font-bold uppercase tracking-[0.25em] text-heritage-brown">
          15 Schema Modules
        </span>
      </div>
      <nav className="space-y-1">
        {MODULES_CATALOG.map((mod) => {
          const href = mod.href;
          const active =
            pathname === href || pathname === `/admin/modules/${mod.schema}`;
          return (
            <Link
              key={mod.schema}
              href={href}
              className={cn(
                "flex items-center gap-3 px-3 py-2.5 rounded-xl transition-all duration-200 group",
                active
                  ? "bg-government-blue text-white shadow-sm"
                  : "text-charcoal hover:bg-white/80 hover:text-government-blue"
              )}
            >
              <ModuleIcon
                name={mod.icon}
                className={cn(
                  "w-4 h-4 shrink-0",
                  active
                    ? "text-[#D4AF37]"
                    : "text-government-blue/70 group-hover:text-government-blue"
                )}
              />
              <div className="min-w-0 flex-1">
                <span className="font-mono text-[9px] uppercase tracking-widest opacity-65 block leading-none mb-0.5">
                  {mod.folio} · {mod.schema}
                </span>
                <span className="font-ui text-xs font-semibold truncate block">
                  {locale === "hi" ? mod.titleHi : mod.title}
                </span>
              </div>
            </Link>
          );
        })}
      </nav>
    </aside>
  );
}
