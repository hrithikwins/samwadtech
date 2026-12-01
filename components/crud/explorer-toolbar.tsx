"use client";

import { ChevronLeft, ChevronRight, Plus, RefreshCw, Search } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";

interface ToolbarProps {
  schema: string;
  table: string;
  search: string;
  loading: boolean;
  onSearchChange: (val: string) => void;
  onRefresh: () => void;
  onCreate: () => void;
}

export function ExplorerToolbar({
  schema,
  table,
  search,
  loading,
  onSearchChange,
  onRefresh,
  onCreate,
}: ToolbarProps) {
  return (
    <div className="flex flex-wrap items-center justify-between gap-3">
      <div className="relative w-full sm:w-72">
        <Search className="w-4 h-4 text-government-blue/50 absolute left-3 top-3" />
        <Input
          value={search}
          onChange={(e) => onSearchChange(e.target.value)}
          placeholder={`Search ${schema}.${table}...`}
          className="pl-9"
        />
      </div>
      <div className="flex items-center gap-2">
        <Button variant="outline" size="sm" onClick={onRefresh}>
          <RefreshCw className={loading ? "w-3.5 h-3.5 animate-spin" : "w-3.5 h-3.5"} />
          Refresh
        </Button>
        <Button variant="gold" size="sm" onClick={onCreate}>
          <Plus className="w-3.5 h-3.5" />
          New Record
        </Button>
      </div>
    </div>
  );
}

export function ExplorerPagination({
  total,
  page,
  totalPages,
  onPageChange,
}: {
  total: number;
  page: number;
  totalPages: number;
  onPageChange: (next: number) => void;
}) {
  return (
    <div className="flex items-center justify-between font-mono text-xs text-charcoal/70">
      <span>
        Total: {total} · Page {page} of {totalPages}
      </span>
      <div className="flex items-center gap-2">
        <Button
          variant="outline"
          size="sm"
          disabled={page <= 1}
          onClick={() => onPageChange(page - 1)}
        >
          <ChevronLeft className="w-3.5 h-3.5" />
          Prev
        </Button>
        <Button
          variant="outline"
          size="sm"
          disabled={page >= totalPages}
          onClick={() => onPageChange(page + 1)}
        >
          Next
          <ChevronRight className="w-3.5 h-3.5" />
        </Button>
      </div>
    </div>
  );
}
