ALTER TABLE "actions" DROP CONSTRAINT "actions_target_check";--> statement-breakpoint
ALTER TABLE "actions" DROP COLUMN "status";--> statement-breakpoint
ALTER TABLE "actions" DROP COLUMN "value_type";--> statement-breakpoint
ALTER TABLE "actions" ADD CONSTRAINT "actions_target_check" CHECK (num_nulls("actions"."target", "actions"."unit") <> 1 and "actions"."target" > 0);--> statement-breakpoint
DROP TYPE "public"."action_status";--> statement-breakpoint
DROP TYPE "public"."action_value_type";