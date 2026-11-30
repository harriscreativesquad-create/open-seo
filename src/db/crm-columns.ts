import { integer, text } from "drizzle-orm/sqlite-core";
import { sql } from "drizzle-orm";
import { organization } from "./better-auth-schema";

// Column helpers shared by the crm-*.schema.ts files.
// Money is integer micros beside an ISO-4217 currency code; never sum micros
// across currencies. See specs/0011-lead-intelligence-crm.md.
export const createdAt = () =>
  text("created_at")
    .notNull()
    .default(sql`(current_timestamp)`);
export const updatedAt = () =>
  text("updated_at")
    .notNull()
    .default(sql`(current_timestamp)`);
export const orgId = () =>
  text("organization_id")
    .notNull()
    .references(() => organization.id, { onDelete: "cascade" });
export const micros = (name: string) => integer(name);
export const bool = (name: string) => integer(name, { mode: "boolean" });
