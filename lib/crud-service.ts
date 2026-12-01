import { query } from "@/lib/db";
import { getTableMeta, quoteIdent } from "@/lib/schema-meta";
import {
  coerceValue,
  deleteRow,
  getRowById,
  updateRow,
} from "@/lib/crud-item-service";

export interface ListOptions {
  page?: number;
  limit?: number;
  search?: string;
  sortBy?: string;
  sortOrder?: "asc" | "desc";
}

/** List paginated rows with optional search across text columns. */
export async function listRows(
  schema: string,
  table: string,
  opts: ListOptions = {}
) {
  const meta = await getTableMeta(schema, table);
  if (!meta) return null;

  const limit = Math.min(Math.max(opts.limit ?? 25, 1), 100);
  const page = Math.max(opts.page ?? 1, 1);
  const offset = (page - 1) * limit;
  const fqTable = `${quoteIdent(schema)}.${quoteIdent(table)}`;

  const hasDeletedAt = meta.columns.some((c) => c.name === "deleted_at");
  const conditions: string[] = hasDeletedAt ? [`"deleted_at" IS NULL`] : [];
  const params: unknown[] = [];

  if (opts.search && opts.search.trim().length > 0) {
    const textCols = meta.columns.filter(
      (c) =>
        c.dataType === "text" ||
        c.dataType === "character varying" ||
        c.udtName === "uuid"
    );
    if (textCols.length > 0) {
      params.push(`%${opts.search.trim()}%`);
      const idx = params.length;
      const orParts = textCols.map(
        (c) => `CAST(${quoteIdent(c.name)} AS TEXT) ILIKE $${idx}`
      );
      conditions.push(`(${orParts.join(" OR ")})`);
    }
  }

  const whereSql =
    conditions.length > 0 ? `WHERE ${conditions.join(" AND ")}` : "";

  const validSort = meta.columns.find((c) => c.name === opts.sortBy)?.name;
  const defaultSort =
    meta.columns.find((c) => c.name === "created_at")?.name ??
    meta.primaryKey ??
    meta.columns[0]?.name;
  const orderCol = validSort ?? defaultSort;
  const dir = opts.sortOrder === "asc" ? "ASC" : "DESC";
  const orderSql = orderCol ? `ORDER BY ${quoteIdent(orderCol)} ${dir}` : "";

  const countRes = await query<{ count: string }>(
    `SELECT COUNT(*)::text AS count FROM ${fqTable} ${whereSql}`,
    params
  );
  const total = Number(countRes.rows[0]?.count ?? 0);

  const dataRes = await query(
    `SELECT * FROM ${fqTable} ${whereSql} ${orderSql} LIMIT $${
      params.length + 1
    } OFFSET $${params.length + 2}`,
    [...params, limit, offset]
  );

  return { meta, rows: dataRes.rows, total, page, limit };
}

/** Insert a new row into a whitelisted table. */
export async function insertRow(
  schema: string,
  table: string,
  payload: Record<string, unknown>
) {
  const meta = await getTableMeta(schema, table);
  if (!meta) return null;

  const colMap = new Map(meta.columns.map((c) => [c.name, c]));
  const keys: string[] = [];
  const values: unknown[] = [];

  const data: Record<string, unknown> = { ...payload };
  if (colMap.has("created_by") && !data.created_by) {
    data.created_by = "01900000-0000-7000-8000-000000000001";
  }
  if (colMap.has("slug") && !data.slug) {
    const raw = String(data.name || data.title || "item");
    const base = raw.toLowerCase().replace(/[^a-z0-9]+/g, "-").slice(0, 36);
    data.slug = `${base}-${Date.now().toString().slice(-4)}`;
  }

  for (const [key, rawVal] of Object.entries(data)) {
    const col = colMap.get(key);
    if (!col || rawVal === undefined) continue;
    if (col.isPrimaryKey && (rawVal === "" || rawVal === null)) continue;
    keys.push(quoteIdent(key));
    values.push(coerceValue(rawVal, col.dataType));
  }

  const fqTable = `${quoteIdent(schema)}.${quoteIdent(table)}`;
  if (keys.length === 0) {
    const res = await query(`INSERT INTO ${fqTable} DEFAULT VALUES RETURNING *`);
    return res.rows[0];
  }

  const placeholders = keys.map((_, i) => `$${i + 1}`).join(", ");
  const res = await query(
    `INSERT INTO ${fqTable} (${keys.join(", ")}) VALUES (${placeholders}) RETURNING *`,
    values
  );
  return res.rows[0];
}

export { deleteRow, getRowById, updateRow };
