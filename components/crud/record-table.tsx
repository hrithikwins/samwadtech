"use client";

import { Eye, Pencil, Trash2 } from "lucide-react";
import type { ColumnMeta } from "@/lib/schema-meta";
import { Button } from "@/components/ui/button";
import { Table, TableHeader } from "@/components/ui/table";
import { TableBody, TableRow } from "@/components/ui/table-body";
import { TableCell, TableHead } from "@/components/ui/table-cells";

interface RecordTableProps {
  columns: ColumnMeta[];
  rows: Record<string, unknown>[];
  primaryKey: string | null;
  onView: (row: Record<string, unknown>) => void;
  onEdit: (row: Record<string, unknown>) => void;
  onDelete: (id: string) => void;
}

function formatCellValue(val: unknown): string {
  if (val === null || val === undefined) return "—";
  if (typeof val === "object") return JSON.stringify(val);
  const str = String(val);
  return str.length > 48 ? `${str.slice(0, 45)}...` : str;
}

export function RecordTable({
  columns,
  rows,
  primaryKey,
  onView,
  onEdit,
  onDelete,
}: RecordTableProps) {
  const visibleCols = columns.slice(0, 6);

  return (
    <div className="rounded-2xl border border-[#EFE9DC] bg-white/80 overflow-hidden">
      <Table>
        <TableHeader>
          <TableRow>
            {visibleCols.map((col) => (
              <TableHead key={col.name}>{col.name}</TableHead>
            ))}
            <TableHead className="text-right">Actions</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {rows.length === 0 ? (
            <TableRow>
              <TableCell
                colSpan={visibleCols.length + 1}
                className="text-center py-10 font-mono text-xs text-charcoal/60"
              >
                No records found in this table.
              </TableCell>
            </TableRow>
          ) : (
            rows.map((row, idx) => {
              const rowId = primaryKey ? String(row[primaryKey] ?? idx) : String(idx);
              return (
                <TableRow key={rowId}>
                  {visibleCols.map((col) => (
                    <TableCell key={col.name} className="font-mono text-xs">
                      {formatCellValue(row[col.name])}
                    </TableCell>
                  ))}
                  <TableCell className="text-right whitespace-nowrap">
                    <div className="inline-flex items-center gap-1">
                      <Button
                        variant="ghost"
                        size="icon"
                        onClick={() => onView(row)}
                        aria-label="Inspect record"
                      >
                        <Eye className="w-3.5 h-3.5" />
                      </Button>
                      {primaryKey && (
                        <>
                          <Button
                            variant="ghost"
                            size="icon"
                            onClick={() => onEdit(row)}
                            aria-label="Edit record"
                          >
                            <Pencil className="w-3.5 h-3.5" />
                          </Button>
                          <Button
                            variant="ghost"
                            size="icon"
                            onClick={() => onDelete(rowId)}
                            aria-label="Delete record"
                            className="text-destructive hover:text-destructive"
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                          </Button>
                        </>
                      )}
                    </div>
                  </TableCell>
                </TableRow>
              );
            })
          )}
        </TableBody>
      </Table>
    </div>
  );
}
