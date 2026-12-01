import { query } from "@/lib/db";
import { getTableMeta, quoteIdent, type TableMeta } from "@/lib/schema-meta";

export function coerceValue(val: unknown, dataType: string): unknown {
  if (val === "" && dataType !== "text" && !dataType.includes("char")) {
    return null;
  }
  if (dataType === "jsonb" || dataType === "json") {
    if (typeof val === "string") {
      try {
        return JSON.stringify(JSON.parse(val));
      } catch {
        return val;
      }
    }
    return JSON.stringify(val);
  }
  return val;
}

/** Fetch a single row by primary key. */
export async function getRowById(meta: TableMeta, id: string) {
  if (!meta.primaryKey) return null;
  const fqTable = `${quoteIdent(meta.schema)}.${quoteIdent(meta.table)}`;
  const res = await query(
    `SELECT * FROM ${fqTable} WHERE ${quoteIdent(meta.primaryKey)} = $1 LIMIT 1`,
    [id]
  );
  return res.rows[0] ?? null;
}

/** Update a single row by primary key. */
export async function updateRow(
  meta: TableMeta,
  id: string,
  payload: Record<string, unknown>
) {
  if (!meta.primaryKey) return null;
  const colMap = new Map(meta.columns.map((c) => [c.name, c]));
  const sets: string[] = [];
  const values: unknown[] = [];

  for (const [key, rawVal] of Object.entries(payload)) {
    const col = colMap.get(key);
    if (!col || col.isPrimaryKey || key === "created_at") continue;
    values.push(coerceValue(rawVal, col.dataType));
    sets.push(`${quoteIdent(key)} = $${values.length}`);
  }

  if (sets.length === 0) return getRowById(meta, id);
  values.push(id);
  const fqTable = `${quoteIdent(meta.schema)}.${quoteIdent(meta.table)}`;
  const res = await query(
    `UPDATE ${fqTable} SET ${sets.join(", ")} WHERE ${quoteIdent(
      meta.primaryKey
    )} = $${values.length} RETURNING *`,
    values
  );
  return res.rows[0] ?? null;
}

/** Soft-delete (if deleted_at exists) or hard-delete a single row. */
export async function deleteRow(meta: TableMeta, id: string, hard = false) {
  if (!meta.primaryKey) return null;
  const fqTable = `${quoteIdent(meta.schema)}.${quoteIdent(meta.table)}`;
  const hasDeletedAt = meta.columns.some((c) => c.name === "deleted_at");

  if (hasDeletedAt && !hard) {
    const res = await query(
      `UPDATE ${fqTable} SET "deleted_at" = NOW() WHERE ${quoteIdent(
        meta.primaryKey
      )} = $1 RETURNING *`,
      [id]
    );
    return res.rows[0] ?? null;
  }

  const res = await query(
    `DELETE FROM ${fqTable} WHERE ${quoteIdent(meta.primaryKey)} = $1 RETURNING *`,
    [id]
  );
  return res.rows[0] ?? null;
}

export { getTableMeta };
