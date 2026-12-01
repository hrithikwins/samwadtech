import { Pool, type QueryResult, type QueryResultRow } from "pg";

const globalForPg = globalThis as unknown as {
  samwadtechPool?: Pool;
};

function createPool(): Pool {
  const connectionString =
    process.env.DATABASE_URL ??
    "postgresql://postgres@localhost:5432/samwadtechdb";

  return new Pool({
    connectionString,
    max: 15,
    idleTimeoutMillis: 30000,
    connectionTimeoutMillis: 5000,
  });
}

export const pool: Pool = globalForPg.samwadtechPool ?? createPool();

if (process.env.NODE_ENV !== "production") {
  globalForPg.samwadtechPool = pool;
}

/** Execute a parameterized SQL query against samwadtechdb. */
export async function query<T extends QueryResultRow = QueryResultRow>(
  text: string,
  params: unknown[] = []
): Promise<QueryResult<T>> {
  return pool.query<T>(text, params);
}
