import * as React from "react";
import type { ColumnMeta } from "@/lib/schema-meta";

interface RecordFormReviewProps {
  columns: ColumnMeta[];
  formState: Record<string, string>;
}

export function RecordFormReview({
  columns,
  formState,
}: RecordFormReviewProps) {
  const filledColumns = columns.filter((col) => {
    const val = formState[col.name];
    return val !== undefined && val !== "";
  });

  if (filledColumns.length === 0) {
    return (
      <div className="py-6 text-center font-mono text-xs text-charcoal/60">
        No modifications or fields populated. Default ledger values will be applied.
      </div>
    );
  }

  return (
    <div className="space-y-3">
      <div className="rounded-xl border border-[#EFE9DC] bg-white/70 divide-y divide-[#EFE9DC] max-h-64 overflow-y-auto">
        {filledColumns.map((col) => (
          <div
            key={col.name}
            className="grid grid-cols-1 sm:grid-cols-3 gap-2 px-3.5 py-2.5 text-xs font-mono"
          >
            <span className="text-government-blue font-bold uppercase tracking-wider">
              {col.name}
            </span>
            <span className="sm:col-span-2 text-charcoal break-all">
              {formState[col.name]}
            </span>
          </div>
        ))}
      </div>
    </div>
  );
}
