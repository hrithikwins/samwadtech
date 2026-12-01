import type { ColumnMeta } from "@/lib/schema-meta";

export const SKIP_FIELDS = new Set(["created_at", "updated_at", "deleted_at"]);

export function getEditableColumns(columns: ColumnMeta[]): ColumnMeta[] {
  return columns.filter((col) => {
    if (SKIP_FIELDS.has(col.name)) return false;
    if (col.isPrimaryKey && col.hasDefault) return false;
    return true;
  });
}

export function splitColumnsIntoSteps(columns: ColumnMeta[]): {
  step1: ColumnMeta[];
  step2: ColumnMeta[];
} {
  const editable = getEditableColumns(columns);
  if (editable.length <= 2) {
    return { step1: editable, step2: [] };
  }
  const mid = Math.ceil(editable.length / 2);
  return {
    step1: editable.slice(0, mid),
    step2: editable.slice(mid),
  };
}

export function buildPayload(
  columns: ColumnMeta[],
  formState: Record<string, string>
): Record<string, unknown> {
  const payload: Record<string, unknown> = {};
  for (const col of columns) {
    const val = formState[col.name];
    if (val === "" && (col.isNullable || col.hasDefault)) continue;
    if (col.dataType === "boolean") {
      payload[col.name] = val === "true";
    } else if (
      col.dataType === "integer" ||
      col.dataType === "bigint" ||
      col.dataType === "numeric" ||
      col.dataType === "smallint"
    ) {
      payload[col.name] = val === "" ? null : Number(val);
    } else if (col.dataType === "jsonb" || col.dataType === "json") {
      try {
        payload[col.name] = val ? JSON.parse(val) : {};
      } catch {
        payload[col.name] = val;
      }
    } else if (col.dataType.includes("[]") || col.udtName.startsWith("_")) {
      payload[col.name] = val ? val.split(",").map((s) => s.trim()).filter(Boolean) : [];
    } else {
      payload[col.name] = val;
    }
  }
  return payload;
}
