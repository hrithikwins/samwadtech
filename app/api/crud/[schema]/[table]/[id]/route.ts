import { NextRequest, NextResponse } from "next/server";
import { deleteRow, getRowById, updateRow } from "@/lib/crud-service";
import { getTableMeta } from "@/lib/schema-meta";

type Params = {
  params: Promise<{ schema: string; table: string; id: string }>;
};

export async function GET(_req: NextRequest, context: Params) {
  try {
    const { schema, table, id } = await context.params;
    const meta = await getTableMeta(schema, table);
    if (!meta || !meta.primaryKey) {
      return NextResponse.json({ error: "Table not found" }, { status: 404 });
    }
    const row = await getRowById(meta, id);
    if (!row) {
      return NextResponse.json({ error: "Record not found" }, { status: 404 });
    }
    return NextResponse.json({ row, meta });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Fetch failed";
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function PATCH(req: NextRequest, context: Params) {
  try {
    const { schema, table, id } = await context.params;
    const meta = await getTableMeta(schema, table);
    if (!meta || !meta.primaryKey) {
      return NextResponse.json({ error: "Table not found" }, { status: 404 });
    }
    const body = (await req.json()) as Record<string, unknown>;
    const updated = await updateRow(meta, id, body);
    if (!updated) {
      return NextResponse.json({ error: "Record not found" }, { status: 404 });
    }
    return NextResponse.json({ row: updated });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Update failed";
    return NextResponse.json({ error: message }, { status: 400 });
  }
}

export async function DELETE(req: NextRequest, context: Params) {
  try {
    const { schema, table, id } = await context.params;
    const meta = await getTableMeta(schema, table);
    if (!meta || !meta.primaryKey) {
      return NextResponse.json({ error: "Table not found" }, { status: 404 });
    }
    const hard = req.nextUrl.searchParams.get("hard") === "true";
    const deleted = await deleteRow(meta, id, hard);
    if (!deleted) {
      return NextResponse.json({ error: "Record not found" }, { status: 404 });
    }
    return NextResponse.json({ deleted });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Delete failed";
    return NextResponse.json({ error: message }, { status: 400 });
  }
}
