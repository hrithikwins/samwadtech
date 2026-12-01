import { NextRequest, NextResponse } from "next/server";
import { insertRow, listRows } from "@/lib/crud-service";

type Params = { params: Promise<{ schema: string; table: string }> };

export async function GET(req: NextRequest, context: Params) {
  try {
    const { schema, table } = await context.params;
    const sp = req.nextUrl.searchParams;
    const page = Number(sp.get("page") ?? 1);
    const limit = Number(sp.get("limit") ?? 25);
    const search = sp.get("search") ?? undefined;
    const sortBy = sp.get("sortBy") ?? undefined;
    const sortOrder = sp.get("sortOrder") === "asc" ? "asc" : "desc";

    const result = await listRows(schema, table, {
      page,
      limit,
      search,
      sortBy,
      sortOrder,
    });
    if (!result) {
      return NextResponse.json(
        { error: `Table ${schema}.${table} not found` },
        { status: 404 }
      );
    }
    return NextResponse.json(result);
  } catch (error) {
    const message = error instanceof Error ? error.message : "Query failed";
    return NextResponse.json({ error: message }, { status: 500 });
  }
}

export async function POST(req: NextRequest, context: Params) {
  try {
    const { schema, table } = await context.params;
    const body = (await req.json()) as Record<string, unknown>;
    const created = await insertRow(schema, table, body);
    if (!created) {
      return NextResponse.json(
        { error: `Table ${schema}.${table} not found` },
        { status: 404 }
      );
    }
    return NextResponse.json({ row: created }, { status: 201 });
  } catch (error) {
    const message = error instanceof Error ? error.message : "Insert failed";
    return NextResponse.json({ error: message }, { status: 400 });
  }
}
