CREATE TABLE "sync_counters" (
	"user_id" uuid PRIMARY KEY NOT NULL,
	"change" bigint NOT NULL
);
--> statement-breakpoint
DROP INDEX "action_entries_user_id_synced_at_index";--> statement-breakpoint
DROP INDEX "activities_user_id_synced_at_index";--> statement-breakpoint
ALTER TABLE "action_entries" ADD COLUMN "change" bigint NOT NULL;--> statement-breakpoint
ALTER TABLE "actions" ADD COLUMN "change" bigint NOT NULL;--> statement-breakpoint
ALTER TABLE "activities" ADD COLUMN "change" bigint NOT NULL;--> statement-breakpoint
ALTER TABLE "categories" ADD COLUMN "change" bigint NOT NULL;--> statement-breakpoint
ALTER TABLE "sync_counters" ADD CONSTRAINT "sync_counters_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "action_entries_user_id_change_index" ON "action_entries" USING btree ("user_id","change");--> statement-breakpoint
CREATE INDEX "activities_user_id_change_index" ON "activities" USING btree ("user_id","change");--> statement-breakpoint
ALTER TABLE "action_entries" DROP COLUMN "synced_at";--> statement-breakpoint
ALTER TABLE "actions" DROP COLUMN "synced_at";--> statement-breakpoint
ALTER TABLE "activities" DROP COLUMN "synced_at";--> statement-breakpoint
ALTER TABLE "categories" DROP COLUMN "synced_at";