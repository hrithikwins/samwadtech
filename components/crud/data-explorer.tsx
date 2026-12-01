"use client";

import React, { useCallback, useEffect, useState } from "react";
import type { TableMeta } from "@/lib/schema-meta";
import { ExplorerPagination, ExplorerToolbar } from "@/components/crud/explorer-toolbar";
import { RecordDetailDialog } from "@/components/crud/record-detail-dialog";
import { RecordFormDialog } from "@/components/crud/record-form-dialog";
import { RecordTable } from "@/components/crud/record-table";

export function DataExplorer({ schema, table }: { schema: string; table: string }) {
  const [meta, setMeta] = useState<TableMeta | null>(null);
  const [rows, setRows] = useState<Record<string, unknown>[]>([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState("");
  const [loading, setLoading] = useState(true);
  const [formOpen, setFormOpen] = useState(false);
  const [editing, setEditing] = useState<Record<string, unknown> | null>(null);
  const [viewing, setViewing] = useState<Record<string, unknown> | null>(null);

  const loadData = useCallback(async () => {
    setLoading(true);
    try {
      const qs = new URLSearchParams({ page: String(page), limit: "15", search });
      const res = await fetch(`/api/crud/${schema}/${table}?${qs.toString()}`);
      if (res.ok) {
        const data = await res.json();
        setMeta(data.meta);
        setRows(data.rows);
        setTotal(data.total);
      }
    } finally {
      setLoading(false);
    }
  }, [schema, table, page, search]);

  useEffect(() => {
    setPage(1);
  }, [schema, table]);

  useEffect(() => {
    void loadData();
  }, [loadData]);

  const handleSave = async (values: Record<string, unknown>) => {
    const pk = meta?.primaryKey;
    const isEdit = Boolean(editing && pk && editing[pk]);
    const url = isEdit
      ? `/api/crud/${schema}/${table}/${String(editing![pk!])}`
      : `/api/crud/${schema}/${table}`;
    const res = await fetch(url, {
      method: isEdit ? "PATCH" : "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(values),
    });
    if (!res.ok) {
      const err = await res.json();
      throw new Error(err.error ?? "Operation failed");
    }
    await loadData();
  };

  const handleDelete = async (id: string) => {
    const res = await fetch(`/api/crud/${schema}/${table}/${id}`, {
      method: "DELETE",
    });
    if (res.ok) await loadData();
  };

  const totalPages = Math.max(1, Math.ceil(total / 15));

  return (
    <div className="space-y-4">
      <ExplorerToolbar
        schema={schema}
        table={table}
        search={search}
        loading={loading}
        onSearchChange={(val) => {
          setSearch(val);
          setPage(1);
        }}
        onRefresh={() => void loadData()}
        onCreate={() => {
          setEditing(null);
          setFormOpen(true);
        }}
      />

      {meta && (
        <RecordTable
          columns={meta.columns}
          rows={rows}
          primaryKey={meta.primaryKey}
          onView={(r) => setViewing(r)}
          onEdit={(r) => {
            setEditing(r);
            setFormOpen(true);
          }}
          onDelete={(id) => void handleDelete(id)}
        />
      )}

      <ExplorerPagination
        total={total}
        page={page}
        totalPages={totalPages}
        onPageChange={setPage}
      />

      {meta && (
        <>
          <RecordFormDialog
            open={formOpen}
            onOpenChange={setFormOpen}
            columns={meta.columns}
            initialData={editing}
            onSubmit={handleSave}
          />
          <RecordDetailDialog
            open={Boolean(viewing)}
            onOpenChange={(o) => !o && setViewing(null)}
            columns={meta.columns}
            record={viewing}
          />
        </>
      )}
    </div>
  );
}
