"use client";

import type { ColumnMeta } from "@/lib/schema-meta";
import { Dialog, DialogContent, DialogTitle } from "@/components/ui/dialog";

interface RecordDetailDialogProps {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  columns: ColumnMeta[];
  record: Record<string, unknown> | null;
}

export function RecordDetailDialog({
  open,
  onOpenChange,
  columns,
  record,
}: RecordDetailDialogProps) {
  if (!record) return null;

  return (
    <Dialog open={open} onOpenChange={onOpenChange}>
      <DialogContent>
        <DialogTitle className="mb-4">Record Ledger Inspection</DialogTitle>
        <div className="divide-y divide-[#EFE9DC] rounded-2xl border border-[#EFE9DC] bg-white/80">
          {columns.map((col) => {
            const val = record[col.name];
            const display =
              val === null || val === undefined
                ? "null"
                : typeof val === "object"
                ? JSON.stringify(val, null, 2)
                : String(val);

            return (
              <div
                key={col.name}
                className="grid grid-cols-1 sm:grid-cols-3 gap-2 px-4 py-3"
              >
                <span className="font-mono text-[11px] font-bold uppercase tracking-wider text-government-blue">
                  {col.name}
                </span>
                <pre className="sm:col-span-2 font-mono text-xs text-charcoal whitespace-pre-wrap break-all">
                  {display}
                </pre>
              </div>
            );
          })}
        </div>
      </DialogContent>
    </Dialog>
  );
}
