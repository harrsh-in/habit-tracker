CREATE TYPE "public"."purchase_plan" AS ENUM('monthly', 'yearly', 'lifetime');--> statement-breakpoint
CREATE TYPE "public"."purchase_status" AS ENUM('pending', 'active', 'grace', 'canceled', 'on_hold', 'paused', 'expired', 'revoked');--> statement-breakpoint
CREATE TYPE "public"."action_kind" AS ENUM('habit', 'recurring', 'oneOff');--> statement-breakpoint
CREATE TYPE "public"."action_reminder" AS ENUM('none', 'notification', 'alarm');--> statement-breakpoint
CREATE TYPE "public"."entry_status" AS ENUM('pending', 'done', 'failed', 'skipped');--> statement-breakpoint
CREATE TABLE "accounts" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"account_id" text NOT NULL,
	"provider_id" text NOT NULL,
	"access_token" text,
	"refresh_token" text,
	"id_token" text,
	"access_token_expires_at" timestamp with time zone,
	"refresh_token_expires_at" timestamp with time zone,
	"scope" text,
	"password" text,
	"is_password_checked" boolean DEFAULT false NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "sessions" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"user_id" uuid NOT NULL,
	"token" text NOT NULL,
	"expires_at" timestamp with time zone NOT NULL,
	"ip_address" text,
	"user_agent" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "sessions_token_unique" UNIQUE("token")
);
--> statement-breakpoint
CREATE TABLE "users" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"name" text NOT NULL,
	"email" text NOT NULL,
	"email_verified" boolean DEFAULT false NOT NULL,
	"image" text,
	"blocked_at" timestamp with time zone,
	"pro_granted_at" timestamp with time zone,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "users_email_unique" UNIQUE("email")
);
--> statement-breakpoint
CREATE TABLE "purchases" (
	"purchase_token" text PRIMARY KEY NOT NULL,
	"user_id" uuid NOT NULL,
	"plan" "purchase_plan" NOT NULL,
	"status" "purchase_status" NOT NULL,
	"paid_until" timestamp with time zone,
	"is_renewing" boolean NOT NULL
);
--> statement-breakpoint
CREATE TABLE "action_entries" (
	"user_id" uuid NOT NULL,
	"action_id" uuid NOT NULL,
	"date" date NOT NULL,
	"status" "entry_status" NOT NULL,
	"note" text,
	"amount" double precision,
	"target" double precision,
	"updated_at" timestamp (3) with time zone NOT NULL,
	"deleted_at" timestamp (3) with time zone,
	"change" bigint NOT NULL,
	CONSTRAINT "action_entries_user_id_action_id_date_pk" PRIMARY KEY("user_id","action_id","date"),
	CONSTRAINT "action_entries_amount_check" CHECK ("action_entries"."amount" >= 0),
	CONSTRAINT "action_entries_target_check" CHECK (num_nulls("action_entries"."amount", "action_entries"."target") <> 1)
);
--> statement-breakpoint
CREATE TABLE "actions" (
	"user_id" uuid NOT NULL,
	"action_id" uuid NOT NULL,
	"category_id" text NOT NULL,
	"title" text NOT NULL,
	"kind" "action_kind" NOT NULL,
	"priority" smallint NOT NULL,
	"start_date" date NOT NULL,
	"end_date" date,
	"scheduled_time" time(0),
	"reminder" "action_reminder" NOT NULL,
	"recurrence_rule" jsonb,
	"target" double precision,
	"unit" text,
	"updated_at" timestamp (3) with time zone NOT NULL,
	"deleted_at" timestamp (3) with time zone,
	"change" bigint NOT NULL,
	CONSTRAINT "actions_user_id_action_id_pk" PRIMARY KEY("user_id","action_id"),
	CONSTRAINT "actions_priority_check" CHECK ("actions"."priority" between 1 and 4),
	CONSTRAINT "actions_end_date_check" CHECK ("actions"."end_date" >= "actions"."start_date"),
	CONSTRAINT "actions_reminder_check" CHECK ("actions"."reminder" = 'none' or "actions"."scheduled_time" is not null),
	CONSTRAINT "actions_target_check" CHECK (num_nulls("actions"."target", "actions"."unit") <> 1 and "actions"."target" > 0)
);
--> statement-breakpoint
CREATE TABLE "activities" (
	"user_id" uuid NOT NULL,
	"action_id" uuid NOT NULL,
	"date" date NOT NULL,
	"status" "entry_status" NOT NULL,
	"activity_id" uuid NOT NULL,
	"amount" double precision NOT NULL,
	"changed_at" timestamp (3) with time zone NOT NULL,
	"change" bigint NOT NULL,
	CONSTRAINT "activities_user_id_activity_id_pk" PRIMARY KEY("user_id","activity_id"),
	CONSTRAINT "activities_amount_check" CHECK ("activities"."amount" >= 0)
);
--> statement-breakpoint
CREATE TABLE "categories" (
	"user_id" uuid NOT NULL,
	"category_id" text NOT NULL,
	"name" text NOT NULL,
	"icon" text NOT NULL,
	"color" bigint NOT NULL,
	"created_at" timestamp (3) with time zone NOT NULL,
	"updated_at" timestamp (3) with time zone NOT NULL,
	"deleted_at" timestamp (3) with time zone,
	"change" bigint NOT NULL,
	CONSTRAINT "categories_user_id_category_id_pk" PRIMARY KEY("user_id","category_id")
);
--> statement-breakpoint
CREATE TABLE "sync_counters" (
	"user_id" uuid PRIMARY KEY NOT NULL,
	"change" bigint NOT NULL
);
--> statement-breakpoint
ALTER TABLE "accounts" ADD CONSTRAINT "accounts_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "purchases" ADD CONSTRAINT "purchases_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "action_entries" ADD CONSTRAINT "action_entries_user_id_action_id_actions_user_id_action_id_fk" FOREIGN KEY ("user_id","action_id") REFERENCES "public"."actions"("user_id","action_id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "actions" ADD CONSTRAINT "actions_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "actions" ADD CONSTRAINT "actions_user_id_category_id_categories_user_id_category_id_fk" FOREIGN KEY ("user_id","category_id") REFERENCES "public"."categories"("user_id","category_id") ON DELETE no action ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "activities" ADD CONSTRAINT "activities_user_id_action_id_actions_user_id_action_id_fk" FOREIGN KEY ("user_id","action_id") REFERENCES "public"."actions"("user_id","action_id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "categories" ADD CONSTRAINT "categories_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "sync_counters" ADD CONSTRAINT "sync_counters_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "accounts_user_id_index" ON "accounts" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "sessions_user_id_index" ON "sessions" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "purchases_user_id_index" ON "purchases" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "action_entries_user_id_change_index" ON "action_entries" USING btree ("user_id","change");--> statement-breakpoint
CREATE INDEX "activities_user_id_action_id_index" ON "activities" USING btree ("user_id","action_id");--> statement-breakpoint
CREATE INDEX "activities_user_id_change_index" ON "activities" USING btree ("user_id","change");