import { bigint, boolean, text } from "drizzle-orm/pg-core";
import { sql } from "drizzle-orm";
import { organization } from "./better-auth-schema";

// Column helpers shared by the crm-*.schema.ts files.
// Money is integer micros beside an ISO-4217 currency code; never sum micros
// across currencies. See specs/0011-lead-intelligence-crm.md.

// See src/db/pg/app.schema.ts for why timestamps are ISO-8601 UTC text.
const isoNow = sql`to_char(now() AT TIME ZONE 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"')`;
export const createdAt = () => text("created_at").notNull().default(isoNow);
export const updatedAt = () => text("updated_at").notNull().default(isoNow);
export const orgId = () =>
  text("organization_id")
    .notNull()
    .references(() => organization.id, { onDelete: "cascade" });
export const micros = (name: string) => bigint(name, { mode: "number" });
export const bool = (name: string) => boolean(name);
