CREATE TYPE "user_role" AS ENUM (
  'user',
  'admin'
);

CREATE TYPE "spending_category" AS ENUM (
  'food',
  'shopping',
  'transport',
  'education',
  'entertainment',
  'other'
);

CREATE TYPE "bee_type" AS ENUM (
  'spending',
  'saving',
  'debt',
  'insurance',
  'investment'
);

CREATE TYPE "user_quest_status" AS ENUM (
  'assigned',
  'in_progress',
  'pending_review',
  'needs_revision',
  'completed',
  'cancelled'
);

CREATE TYPE "simulation_session_status" AS ENUM (
  'active',
  'completed',
  'abandoned'
);

CREATE TYPE "simulation_decision_status" AS ENUM (
  'pending',
  'resolved',
  'cancelled'
);

CREATE TYPE "notification_status" AS ENUM (
  'pending',
  'processing',
  'sent',
  'failed',
  'cancelled'
);

CREATE TYPE "user_status" AS ENUM (
  'active',
  'suspended',
  'disabled'
);

CREATE TYPE "auth_challenge_type" AS ENUM (
  'email_verification',
  'password_reset'
);

CREATE TYPE "rule_engine_type" AS ENUM (
  'learning',
  'smart_spending',
  'real_quest',
  'simulation'
);

CREATE TYPE "rule_config_status" AS ENUM (
  'draft',
  'active',
  'archived'
);

CREATE TYPE "content_type" AS ENUM (
  'video',
  'exercise',
  'review'
);

CREATE TYPE "content_status" AS ENUM (
  'draft',
  'published',
  'archived'
);

CREATE TYPE "quiz_type" AS ENUM (
  'diagnostic',
  'lesson',
  'review'
);

CREATE TYPE "quiz_attempt_status" AS ENUM (
  'in_progress',
  'submitted',
  'evaluated'
);

CREATE TYPE "lesson_status" AS ENUM (
  'not_started',
  'in_progress',
  'completed'
);

CREATE TYPE "ledger_coverage" AS ENUM (
  'unknown',
  'partial',
  'user_confirmed'
);

CREATE TYPE "purchase_source" AS ENUM (
  'shared_link',
  'pasted_link',
  'manual'
);

CREATE TYPE "extraction_status" AS ENUM (
  'pending',
  'needs_confirmation',
  'confirmed',
  'failed'
);

CREATE TYPE "price_confidence" AS ENUM (
  'unknown',
  'estimated',
  'confirmed'
);

CREATE TYPE "need_level" AS ENUM (
  'unknown',
  'essential',
  'useful',
  'optional'
);

CREATE TYPE "purchase_action" AS ENUM (
  'undecided',
  'deferred',
  'skipped',
  'purchased'
);

CREATE TYPE "assessment_outcome" AS ENUM (
  'need_more_data',
  'within_budget',
  'consider',
  'wait',
  'over_budget'
);

CREATE TYPE "spending_entry_type" AS ENUM (
  'expense',
  'refund'
);

CREATE TYPE "spending_entry_status" AS ENUM (
  'posted',
  'voided'
);

CREATE TYPE "notification_channel" AS ENUM (
  'in_app',
  'push'
);

CREATE TYPE "simulation_age_band" AS ENUM (
  'age_16_20',
  'age_21_25',
  'other'
);

CREATE TYPE "simulation_problem_type" AS ENUM (
  'emotional',
  'practical',
  'risk'
);

CREATE TYPE "simulation_pressure_type" AS ENUM (
  'social',
  'time',
  'financial',
  'none'
);

CREATE TABLE "users" (
  "id" uuid PRIMARY KEY,
  "email" varchar(254) UNIQUE NOT NULL,
  "password_hash" varchar(255) NOT NULL,
  "display_name" varchar(100) NOT NULL,
  "role" user_role NOT NULL DEFAULT 'user',
  "status" user_status NOT NULL DEFAULT 'active',
  "email_verified_at" timestamptz,
  "last_login_at" timestamptz,
  "auth_version" int NOT NULL DEFAULT 0,
  "timezone" varchar(64) NOT NULL DEFAULT 'Asia/Ho_Chi_Minh',
  "age_band" simulation_age_band,
  "learner_stage" varchar(32),
  "goal_codes" jsonb NOT NULL DEFAULT '[]',
  "preferred_topic_codes" jsonb NOT NULL DEFAULT '[]',
  "daily_target_minutes" smallint NOT NULL DEFAULT 5,
  "onboarding_completed_at" timestamptz,
  "spending_enabled_at" timestamptz,
  "default_monthly_budget" bigint,
  "budget_scope" varchar(100),
  "default_cooldown_hours" smallint NOT NULL DEFAULT 24,
  "notification_opt_in" boolean NOT NULL DEFAULT false,
  "quiet_start_local" time,
  "quiet_end_local" time,
  "share_learning_signals" boolean NOT NULL DEFAULT false,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "auth_sessions" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "family_id" uuid NOT NULL,
  "rotated_from_id" uuid UNIQUE,
  "refresh_token_hash" varchar(128) UNIQUE NOT NULL,
  "device_label" varchar(120),
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "expires_at" timestamptz NOT NULL,
  "last_used_at" timestamptz,
  "revoked_at" timestamptz,
  "revocation_reason" varchar(50)
);

CREATE TABLE "auth_challenges" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "challenge_type" auth_challenge_type NOT NULL,
  "token_hash" varchar(128) UNIQUE NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "expires_at" timestamptz NOT NULL,
  "consumed_at" timestamptz
);

CREATE TABLE "topics" (
  "id" uuid PRIMARY KEY,
  "code" varchar(48) UNIQUE NOT NULL,
  "bee_type" bee_type,
  "title" varchar(150) NOT NULL,
  "description" text,
  "sort_order" int NOT NULL DEFAULT 0,
  "is_active" boolean NOT NULL DEFAULT true
);

CREATE TABLE "lessons" (
  "id" uuid PRIMARY KEY,
  "topic_id" uuid NOT NULL,
  "code" varchar(72) NOT NULL,
  "version" int NOT NULL DEFAULT 1,
  "title" varchar(200) NOT NULL,
  "description" text,
  "content_type" content_type NOT NULL DEFAULT 'video',
  "status" content_status NOT NULL DEFAULT 'draft',
  "difficulty" smallint NOT NULL,
  "video_url" text,
  "duration_seconds" int,
  "content_body" text,
  "sort_order" int NOT NULL DEFAULT 0,
  "requires_prior_completion" boolean NOT NULL DEFAULT false,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "lesson_progress" (
  "user_id" uuid NOT NULL,
  "lesson_id" uuid NOT NULL,
  "status" lesson_status NOT NULL DEFAULT 'not_started',
  "last_position_seconds" int NOT NULL DEFAULT 0,
  "watched_seconds" int NOT NULL DEFAULT 0,
  "started_at" timestamptz,
  "last_activity_at" timestamptz,
  "completed_at" timestamptz,
  "completed_local_date" date,
  PRIMARY KEY ("user_id", "lesson_id")
);

CREATE TABLE "quizzes" (
  "id" uuid PRIMARY KEY,
  "lesson_id" uuid,
  "code" varchar(72) NOT NULL,
  "version" int NOT NULL DEFAULT 1,
  "title" varchar(180) NOT NULL,
  "quiz_type" quiz_type NOT NULL,
  "passing_score" decimal(5,2) NOT NULL DEFAULT 70,
  "required_for_progress" boolean NOT NULL DEFAULT false,
  "status" content_status NOT NULL DEFAULT 'draft',
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "questions" (
  "id" uuid PRIMARY KEY,
  "quiz_id" uuid NOT NULL,
  "topic_id" uuid NOT NULL,
  "prompt" text NOT NULL,
  "options" jsonb NOT NULL,
  "correct_option_id" varchar(48) NOT NULL,
  "explanation" text,
  "sort_order" int NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "quiz_attempts" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "quiz_id" uuid NOT NULL,
  "attempt_no" int NOT NULL,
  "status" quiz_attempt_status NOT NULL DEFAULT 'in_progress',
  "score" decimal(5,2),
  "passed" boolean,
  "started_at" timestamptz NOT NULL DEFAULT (now()),
  "submitted_at" timestamptz,
  "evaluated_at" timestamptz,
  "evaluated_local_date" date
);

CREATE TABLE "quiz_answers" (
  "attempt_id" uuid NOT NULL,
  "question_id" uuid NOT NULL,
  "selected_option_id" varchar(48),
  "is_correct" boolean,
  "answered_at" timestamptz,
  PRIMARY KEY ("attempt_id", "question_id")
);

CREATE TABLE "quests" (
  "id" uuid PRIMARY KEY,
  "lesson_id" uuid NOT NULL,
  "code" varchar(72) NOT NULL,
  "version" int NOT NULL DEFAULT 1,
  "title" varchar(180) NOT NULL,
  "instructions" text NOT NULL,
  "completion_criteria" jsonb NOT NULL,
  "required_for_progress" boolean NOT NULL DEFAULT true,
  "status" content_status NOT NULL DEFAULT 'draft',
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "user_quests" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "quest_id" uuid NOT NULL,
  "status" user_quest_status NOT NULL DEFAULT 'assigned',
  "submission_no" int NOT NULL DEFAULT 0,
  "response" jsonb,
  "reflection" text,
  "rubric_score" decimal(5,2),
  "feedback" text,
  "rule_config_version_id" uuid,
  "assigned_at" timestamptz NOT NULL DEFAULT (now()),
  "due_at" timestamptz,
  "submitted_at" timestamptz,
  "reviewed_at" timestamptz,
  "completed_at" timestamptz,
  "completed_local_date" date,
  "row_version" int NOT NULL DEFAULT 0,
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "user_bees" (
  "user_id" uuid NOT NULL,
  "bee_type" bee_type NOT NULL,
  "level_no" smallint NOT NULL DEFAULT 1,
  "xp" int NOT NULL DEFAULT 0,
  "rule_config_version_id" uuid,
  "last_level_up_at" timestamptz,
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  PRIMARY KEY ("user_id", "bee_type")
);

CREATE TABLE "simulation_scenarios" (
  "id" uuid PRIMARY KEY,
  "bee_type" bee_type NOT NULL,
  "lesson_id" uuid,
  "code" varchar(72) NOT NULL,
  "version" int NOT NULL DEFAULT 1,
  "title" varchar(180) NOT NULL,
  "story" text NOT NULL,
  "age_band" simulation_age_band,
  "problem_type" simulation_problem_type,
  "pressure_type" simulation_pressure_type,
  "difficulty" smallint NOT NULL,
  "min_bee_level" smallint NOT NULL DEFAULT 1,
  "required_for_progress" boolean NOT NULL DEFAULT false,
  "context" jsonb,
  "options" jsonb NOT NULL,
  "status" content_status NOT NULL DEFAULT 'draft',
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "simulation_sessions" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "status" simulation_session_status NOT NULL DEFAULT 'active',
  "age_band" simulation_age_band NOT NULL,
  "rule_config_version_id" uuid NOT NULL,
  "initial_state" jsonb NOT NULL,
  "current_state" jsonb NOT NULL,
  "health_score" decimal(5,2),
  "last_step_no" int NOT NULL DEFAULT 0,
  "row_version" int NOT NULL DEFAULT 0,
  "started_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now()),
  "ended_at" timestamptz
);

CREATE TABLE "simulation_decisions" (
  "id" uuid PRIMARY KEY,
  "session_id" uuid NOT NULL,
  "scenario_id" uuid NOT NULL,
  "step_no" int NOT NULL,
  "status" simulation_decision_status NOT NULL DEFAULT 'pending',
  "selected_option_id" varchar(48),
  "state_before" jsonb NOT NULL,
  "state_after" jsonb,
  "objective_met" boolean,
  "feedback" text,
  "result_details" jsonb,
  "idempotency_key" varchar(100) NOT NULL,
  "shown_at" timestamptz NOT NULL DEFAULT (now()),
  "decided_at" timestamptz,
  "decided_local_date" date
);

CREATE TABLE "budget_periods" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "period_start" date NOT NULL,
  "period_end" date NOT NULL,
  "timezone" varchar(64) NOT NULL,
  "currency" char(3) NOT NULL DEFAULT 'VND',
  "total_limit" bigint,
  "scope_label" varchar(100) NOT NULL,
  "coverage" ledger_coverage NOT NULL DEFAULT 'unknown',
  "coverage_confirmed_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "purchase_checks" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "source" purchase_source NOT NULL,
  "source_url" text,
  "merchant" varchar(120),
  "product_title" varchar(255),
  "variant" varchar(160),
  "product_image_url" text,
  "category" spending_category,
  "currency" char(3) NOT NULL DEFAULT 'VND',
  "unit_price" bigint,
  "estimated_price_min" bigint,
  "estimated_price_max" bigint,
  "quantity" int NOT NULL DEFAULT 1,
  "shipping_amount" bigint,
  "discount_amount" bigint,
  "confirmed_total" bigint,
  "price_confidence" price_confidence NOT NULL DEFAULT 'unknown',
  "extraction_status" extraction_status NOT NULL DEFAULT 'pending',
  "data_fetched_at" timestamptz,
  "confirmed_at" timestamptz,
  "need_level" need_level NOT NULL DEFAULT 'unknown',
  "planned" boolean,
  "similar_item_owned" boolean,
  "within_budget_scope" boolean,
  "action" purchase_action NOT NULL DEFAULT 'undecided',
  "defer_until" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "purchase_assessments" (
  "id" uuid PRIMARY KEY,
  "purchase_check_id" uuid NOT NULL,
  "budget_period_id" uuid,
  "outcome" assessment_outcome NOT NULL,
  "suitability_score" smallint,
  "currency" char(3) NOT NULL DEFAULT 'VND',
  "evaluated_cost" bigint,
  "month_limit_snapshot" bigint,
  "month_spent_snapshot" bigint,
  "month_projected_snapshot" bigint,
  "rule_config_version_id" uuid NOT NULL,
  "reasons" jsonb NOT NULL,
  "input_snapshot" jsonb NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "spending_entries" (
  "id" uuid PRIMARY KEY,
  "budget_period_id" uuid NOT NULL,
  "category" spending_category,
  "purchase_check_id" uuid UNIQUE,
  "related_expense_id" uuid,
  "entry_type" spending_entry_type NOT NULL,
  "status" spending_entry_status NOT NULL DEFAULT 'posted',
  "amount" bigint NOT NULL,
  "currency" char(3) NOT NULL DEFAULT 'VND',
  "source" varchar(32) NOT NULL,
  "idempotency_key" varchar(100) NOT NULL,
  "description" varchar(200),
  "occurred_at" timestamptz NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "device_tokens" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "token" varchar(512) UNIQUE NOT NULL,
  "platform" varchar(16) NOT NULL,
  "last_seen_at" timestamptz,
  "revoked_at" timestamptz
);

CREATE TABLE "notifications" (
  "id" uuid PRIMARY KEY,
  "user_id" uuid NOT NULL,
  "channel" notification_channel NOT NULL DEFAULT 'in_app',
  "notification_type" varchar(40) NOT NULL,
  "lesson_id" uuid,
  "purchase_check_id" uuid,
  "user_quest_id" uuid,
  "simulation_session_id" uuid,
  "title" varchar(160) NOT NULL,
  "body" text NOT NULL,
  "status" notification_status NOT NULL DEFAULT 'pending',
  "scheduled_at" timestamptz NOT NULL DEFAULT (now()),
  "attempt_count" int NOT NULL DEFAULT 0,
  "lease_until" timestamptz,
  "last_error_code" varchar(80),
  "sent_at" timestamptz,
  "read_at" timestamptz,
  "idempotency_key" varchar(160) UNIQUE NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "rule_config_versions" (
  "id" uuid PRIMARY KEY,
  "engine" rule_engine_type NOT NULL,
  "version" varchar(32) NOT NULL,
  "configuration" jsonb NOT NULL,
  "evaluator_version" varchar(40) NOT NULL,
  "status" rule_config_status NOT NULL DEFAULT 'draft',
  "created_by" uuid,
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "activated_at" timestamptz,
  "archived_at" timestamptz
);

CREATE TABLE "admin_audit_logs" (
  "id" uuid PRIMARY KEY,
  "admin_id" uuid NOT NULL,
  "action" varchar(80) NOT NULL,
  "entity_type" varchar(60) NOT NULL,
  "entity_id" uuid,
  "changes" jsonb,
  "created_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE INDEX ON "auth_sessions" ("user_id", "revoked_at");

CREATE INDEX ON "auth_sessions" ("family_id");

CREATE INDEX ON "auth_sessions" ("expires_at");

CREATE INDEX ON "auth_challenges" ("user_id", "challenge_type");

CREATE INDEX ON "auth_challenges" ("expires_at");

CREATE UNIQUE INDEX ON "lessons" ("code", "version");

CREATE INDEX ON "lessons" ("topic_id", "status", "sort_order");

CREATE INDEX ON "lesson_progress" ("user_id", "status");

CREATE INDEX ON "lesson_progress" ("user_id", "completed_local_date");

CREATE UNIQUE INDEX ON "quizzes" ("code", "version");

CREATE INDEX ON "quizzes" ("lesson_id", "status");

CREATE UNIQUE INDEX ON "questions" ("quiz_id", "sort_order");

CREATE INDEX ON "questions" ("topic_id");

CREATE UNIQUE INDEX ON "quiz_attempts" ("user_id", "quiz_id", "attempt_no");

CREATE INDEX ON "quiz_attempts" ("user_id", "evaluated_local_date");

CREATE INDEX ON "quiz_attempts" ("user_id", "quiz_id", "status");

CREATE UNIQUE INDEX ON "quests" ("code", "version");

CREATE INDEX ON "quests" ("lesson_id", "status");

CREATE UNIQUE INDEX ON "user_quests" ("user_id", "quest_id");

CREATE INDEX ON "user_quests" ("user_id", "status", "due_at");

CREATE INDEX ON "user_quests" ("user_id", "completed_local_date");

CREATE UNIQUE INDEX ON "simulation_scenarios" ("code", "version");

CREATE INDEX ON "simulation_scenarios" ("bee_type", "status", "difficulty");

CREATE INDEX ON "simulation_scenarios" ("lesson_id", "status");

CREATE INDEX ON "simulation_sessions" ("user_id", "status");

CREATE INDEX ON "simulation_sessions" ("user_id", "started_at");

CREATE UNIQUE INDEX ON "simulation_decisions" ("session_id", "step_no");

CREATE UNIQUE INDEX ON "simulation_decisions" ("session_id", "idempotency_key");

CREATE INDEX ON "simulation_decisions" ("session_id", "status");

CREATE INDEX ON "simulation_decisions" ("scenario_id", "objective_met");

CREATE UNIQUE INDEX ON "budget_periods" ("user_id", "period_start");

CREATE INDEX ON "purchase_checks" ("user_id", "created_at");

CREATE INDEX ON "purchase_checks" ("user_id", "action");

CREATE INDEX ON "purchase_assessments" ("purchase_check_id", "created_at");

CREATE INDEX ON "spending_entries" ("budget_period_id", "status");

CREATE UNIQUE INDEX ON "spending_entries" ("budget_period_id", "idempotency_key");

CREATE INDEX ON "notifications" ("status", "scheduled_at");

CREATE INDEX ON "notifications" ("user_id", "created_at");

CREATE UNIQUE INDEX ON "rule_config_versions" ("engine", "version");

CREATE INDEX ON "rule_config_versions" ("engine", "status");

CREATE INDEX ON "admin_audit_logs" ("admin_id", "created_at");

CREATE INDEX ON "admin_audit_logs" ("entity_type", "entity_id");

CREATE INDEX ON "admin_audit_logs" ("created_at");

COMMENT ON TABLE "users" IS 'Fixed onboarding fields and single USER/ADMIN role. Registration always assigns USER; never accept role/status from public DTOs. Admin authority is checked on server, not just by UI. Separate profile/financial fields in DTOs and enforce ownership even when stored together.';

COMMENT ON COLUMN "users"."spending_enabled_at" IS 'Null until explicit opt-in.';

COMMENT ON COLUMN "users"."share_learning_signals" IS 'Only opt-in derived topic hints, never raw amounts.';

COMMENT ON TABLE "auth_sessions" IS 'Access tokens are short-lived; rotate refresh tokens atomically, revoke previous token, validate account status and session expiry. Revoke sessions at logout/password reset or account suspension.';

COMMENT ON COLUMN "auth_sessions"."family_id" IS 'Stable identifier for refresh-token rotation chain; revoke family on detected reuse.';

COMMENT ON COLUMN "auth_sessions"."refresh_token_hash" IS 'Store only a hash of a high-entropy opaque refresh token, never plaintext.';

COMMENT ON COLUMN "auth_sessions"."device_label" IS 'Optional user-visible session label.';

COMMENT ON TABLE "auth_challenges" IS 'Consume challenges atomically; enforce rate limits and avoid account-enumeration responses. Revoke active refresh sessions after password reset.';

COMMENT ON COLUMN "auth_challenges"."token_hash" IS 'Store only token hash; purpose-bound, expiring, one-time use.';

COMMENT ON COLUMN "topics"."bee_type" IS 'Optional link to one of five fixed financial domains.';

COMMENT ON TABLE "lessons" IS 'Linear curriculum per topic. Optional gating uses previous published lesson and its required quiz, quest and simulation. No arbitrary prerequisite graph. Publish at most one active version per code and one published position per topic. Archive rather than delete historical content.';

COMMENT ON COLUMN "lessons"."video_url" IS 'Object storage key or CDN URL; required for video.';

COMMENT ON TABLE "lesson_progress" IS 'Completion refers to video/exercise itself; overall curriculum gate also checks required quiz/quest/simulation. Do not reset first completion time on rewatch. Clamp playback to duration.';

COMMENT ON COLUMN "lesson_progress"."watched_seconds" IS 'Server validates incremental watch progress; seeking alone is not completion.';

COMMENT ON COLUMN "lesson_progress"."completed_local_date" IS 'Immutable local date at first completion, for streak.';

COMMENT ON TABLE "quizzes" IS 'Diagnostic quizzes may cover multiple topics. Lesson quiz must reference its lesson. Published quiz/question content is immutable after use; clone the quiz and questions to a new version for edits.';

COMMENT ON COLUMN "quizzes"."lesson_id" IS 'Null for diagnostic or standalone review quiz.';

COMMENT ON TABLE "questions" IS 'One question belongs to one quiz. Single-choice only. Validate JSON structure and correct option ID on publish. Question topic for a lesson quiz must match lesson topic.';

COMMENT ON COLUMN "questions"."topic_id" IS 'Topic-level mastery; diagnostic can include different topics.';

COMMENT ON COLUMN "questions"."options" IS 'Array of objects with stable id and text, e.g. [{"id":"A","text":"Option"}]. Unique ids per question; validate at least 2.';

COMMENT ON COLUMN "questions"."correct_option_id" IS 'Must reference one options id. Never return before permitted review.';

COMMENT ON TABLE "quiz_attempts" IS 'Pin immutable quiz version. Submit and evaluate exactly once in a transaction under attempt lock. Retry new attempt; never modify evaluated attempts.';

COMMENT ON COLUMN "quiz_attempts"."evaluated_local_date" IS 'Local date at evaluation for streak.';

COMMENT ON TABLE "quiz_answers" IS 'Verify the question belongs to the same quiz as the attempt and selected option ID is present in question.options. Server computes is_correct. No cross-quiz answers.';

COMMENT ON COLUMN "quiz_answers"."selected_option_id" IS 'Null for unanswered question.';

COMMENT ON COLUMN "quiz_answers"."is_correct" IS 'Null until evaluated; immutable after evaluation.';

COMMENT ON TABLE "quests" IS 'Publish immutable quest versions; only one published version per stable code. Allow non-sensitive self-report; do not require bank details or personal receipts.';

COMMENT ON COLUMN "quests"."completion_criteria" IS 'Validated declarative rubric; no executable code or truthfulness score.';

COMMENT ON TABLE "user_quests" IS 'Assignment and current submission in one row. New revision allowed only before completed; reset current evaluation and atomically increment submission_no. Review the expected submission version to avoid stale results. Retains final outcome, not each historical submission.';

COMMENT ON COLUMN "user_quests"."submission_no" IS 'Counter only; previous submission text is not retained.';

COMMENT ON COLUMN "user_quests"."row_version" IS 'Optimistic locking.';

COMMENT ON TABLE "user_bees" IS 'Seed five rows per user (or lazily initialize); level 1-3. Requirements/config versioned in rule engine, not a bee level table. Compute XP and promotion from distinct stable lesson/quest/scenario evidence; retries never award twice. Updates serialized per user/bee.';

COMMENT ON TABLE "simulation_scenarios" IS 'Freeze content and option IDs once referenced. Required scenario must have lesson and matching topic bee; do not create circular level gates. Avoid exposing outcome/feedback before selection. No universal correct choice; evaluate contextual objectives.';

COMMENT ON COLUMN "simulation_scenarios"."lesson_id" IS 'Optional standalone scenario or required lesson practice.';

COMMENT ON COLUMN "simulation_scenarios"."options" IS 'Array with stable id, text, declared virtual effects, objective criteria/feedback. Validate at least 3 unique options, declarative operations only.';

COMMENT ON TABLE "simulation_sessions" IS 'One active session per user using partial unique index; initialize virtual budget once. Update current state only through resolved decisions in a transaction. For MVP, income/expense/allocation/period change is initial state or a declared scenario effect, not a separate ledger event.';

COMMENT ON COLUMN "simulation_sessions"."initial_state" IS 'Hypothetical initial income, allocations and balances; immutable.';

COMMENT ON COLUMN "simulation_sessions"."current_state" IS 'Virtual cash, envelopes, debts, goals and simulated month; no real balances.';

COMMENT ON COLUMN "simulation_sessions"."health_score" IS 'Optional educational score.';

COMMENT ON TABLE "simulation_decisions" IS 'At most one pending decision per session. Validate selected ID against immutable scenario options. Reserve monotonic step and lock session; resolve once, persist state before/after and update session atomically. Replay historical result; do not apply effect twice. Stale pending input must be cancelled before another step, never overwrite a resolved row.';

COMMENT ON COLUMN "simulation_decisions"."result_details" IS 'Objective evidence and applied effects.';

COMMENT ON TABLE "budget_periods" IS 'Snapshot monthly limit; changing defaults does not silently modify prior periods. Do not imply bank-verified spend.';

COMMENT ON COLUMN "budget_periods"."period_start" IS 'First local day of calendar month.';

COMMENT ON COLUMN "budget_periods"."period_end" IS 'Exclusive end, first local day of next month.';

COMMENT ON COLUMN "budget_periods"."timezone" IS 'Timezone snapshot for monthly boundary.';

COMMENT ON COLUMN "budget_periods"."total_limit" IS 'Nullable: no overall budget specified.';

COMMENT ON COLUMN "budget_periods"."scope_label" IS 'Snapshot of what the budget covers.';

COMMENT ON COLUMN "budget_periods"."coverage_confirmed_at" IS 'User confirms ledger/baseline includes relevant spending through this time.';

COMMENT ON TABLE "purchase_checks" IS 'One product per check in MVP; no cart scraping, checkout control, bank sync or purchase execution. Share links may expose only product information, not carts/orders.';

COMMENT ON COLUMN "purchase_checks"."source_url" IS 'Sanitized public product URL only; strip personal/session/tracking tokens. Null for manual entry.';

COMMENT ON COLUMN "purchase_checks"."variant" IS 'User-selected variant, e.g. size/color; link may expose range only.';

COMMENT ON COLUMN "purchase_checks"."unit_price" IS 'Price of confirmed variant; null when unavailable.';

COMMENT ON COLUMN "purchase_checks"."shipping_amount" IS 'Null = unknown; 0 = explicitly free.';

COMMENT ON COLUMN "purchase_checks"."discount_amount" IS 'Null = unknown; 0 = explicitly no discount.';

COMMENT ON COLUMN "purchase_checks"."confirmed_total" IS 'Only set after final user confirmation, including quantity, shipping and discounts.';

COMMENT ON COLUMN "purchase_checks"."planned" IS 'Null = not answered.';

COMMENT ON COLUMN "purchase_checks"."similar_item_owned" IS 'User-reported; null = unknown.';

COMMENT ON COLUMN "purchase_checks"."within_budget_scope" IS 'User confirms whether item belongs to selected budget. Null = unknown.';

COMMENT ON TABLE "purchase_assessments" IS 'Re-evaluate after price or budget changes. Do not update old snapshots. Hard budget warning takes precedence over soft suitability score.';

COMMENT ON COLUMN "purchase_assessments"."budget_period_id" IS 'Null when no known budget period applies.';

COMMENT ON COLUMN "purchase_assessments"."suitability_score" IS 'Optional 0–100 rule score; not a purchase probability. Null when key inputs missing.';

COMMENT ON COLUMN "purchase_assessments"."rule_config_version_id" IS 'Immutable configuration used for this decision.';

COMMENT ON COLUMN "purchase_assessments"."reasons" IS 'Array of rule codes, explanations and evidence; deterministic.';

COMMENT ON COLUMN "purchase_assessments"."input_snapshot" IS 'Minimal confirmed/estimated inputs and their confidence; immutable per assessment.';

COMMENT ON TABLE "spending_entries" IS 'Spend = posted expenses minus posted refunds in period. Opening-spend entry aggregates already-paid spending not itemized; reconcile to prevent double counting. Never create expense just because an item was shared. Validate check and budget owner/currency and commit purchase action/expense atomically.';

COMMENT ON COLUMN "spending_entries"."category" IS 'Optional, informational only; one overall budget.';

COMMENT ON COLUMN "spending_entries"."purchase_check_id" IS 'One confirmed expense per check; null for manual entries/refunds.';

COMMENT ON COLUMN "spending_entries"."related_expense_id" IS 'Optional link to original expense for a refund.';

COMMENT ON COLUMN "spending_entries"."amount" IS 'Positive integer amount. Refund direction is determined by entry_type.';

COMMENT ON COLUMN "spending_entries"."source" IS 'manual, confirmed_purchase, opening_spend, refund.';

COMMENT ON COLUMN "spending_entries"."idempotency_key" IS 'Stable key for a manual/confirmed/refund operation.';

COMMENT ON COLUMN "device_tokens"."token" IS 'Sensitive push token; encrypt/restrict access.';

COMMENT ON COLUMN "device_tokens"."platform" IS 'android or ios';

COMMENT ON TABLE "notifications" IS 'Use scheduled worker with atomic row claim, retry/backoff and lease recovery. One aggregate notification per channel; no per-device delivery log in MVP. Push retry may duplicate if provider accepted before local commit. Respect consent and quiet hours; never put sensitive amounts on lock screens.';

COMMENT ON COLUMN "notifications"."notification_type" IS 'learning_reminder, review_due, quest_due, bee_level_up, purchase_recheck, etc.';

COMMENT ON COLUMN "notifications"."lease_until" IS 'Recover abandoned claims; null if unclaimed.';

COMMENT ON TABLE "rule_config_versions" IS 'One active version per engine via partial unique index in SQL. Activate/archive transactionally; freeze configuration and evaluator_version after first activation. Keep history for quest, simulation, bee progression and assessment references. Recommendation is computed on demand. Rollback by reactivating a compatible earlier version.';

COMMENT ON COLUMN "rule_config_versions"."configuration" IS 'Validated allowlisted parameters, e.g. thresholds/weights. Never arbitrary executable code.';

COMMENT ON COLUMN "rule_config_versions"."evaluator_version" IS 'Version of application rule implementation accompanying the configuration.';

COMMENT ON COLUMN "rule_config_versions"."created_by" IS 'Null only for controlled seed/bootstrap.';

COMMENT ON TABLE "admin_audit_logs" IS 'Append-only audit records. Authorization to read does not imply authorization to change/delete. Include controlled role changes, account suspension, content publication and rule activation.';

COMMENT ON COLUMN "admin_audit_logs"."entity_id" IS 'Polymorphic reference for audit; may remain after entity archived.';

COMMENT ON COLUMN "admin_audit_logs"."changes" IS 'Redacted before/after fields or summary. Do not log credentials, tokens, or raw private spending details.';

ALTER TABLE "auth_sessions" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "auth_sessions" ADD FOREIGN KEY ("rotated_from_id") REFERENCES "auth_sessions" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "auth_challenges" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "lessons" ADD FOREIGN KEY ("topic_id") REFERENCES "topics" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "lesson_progress" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "lesson_progress" ADD FOREIGN KEY ("lesson_id") REFERENCES "lessons" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "quizzes" ADD FOREIGN KEY ("lesson_id") REFERENCES "lessons" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "questions" ADD FOREIGN KEY ("quiz_id") REFERENCES "quizzes" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "questions" ADD FOREIGN KEY ("topic_id") REFERENCES "topics" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "quiz_attempts" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "quiz_attempts" ADD FOREIGN KEY ("quiz_id") REFERENCES "quizzes" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "quiz_answers" ADD FOREIGN KEY ("attempt_id") REFERENCES "quiz_attempts" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "quiz_answers" ADD FOREIGN KEY ("question_id") REFERENCES "questions" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "quests" ADD FOREIGN KEY ("lesson_id") REFERENCES "lessons" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "user_quests" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "user_quests" ADD FOREIGN KEY ("quest_id") REFERENCES "quests" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "user_quests" ADD FOREIGN KEY ("rule_config_version_id") REFERENCES "rule_config_versions" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "user_bees" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "user_bees" ADD FOREIGN KEY ("rule_config_version_id") REFERENCES "rule_config_versions" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "simulation_scenarios" ADD FOREIGN KEY ("lesson_id") REFERENCES "lessons" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "simulation_sessions" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "simulation_sessions" ADD FOREIGN KEY ("rule_config_version_id") REFERENCES "rule_config_versions" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "simulation_decisions" ADD FOREIGN KEY ("session_id") REFERENCES "simulation_sessions" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "simulation_decisions" ADD FOREIGN KEY ("scenario_id") REFERENCES "simulation_scenarios" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "budget_periods" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "purchase_checks" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "purchase_assessments" ADD FOREIGN KEY ("purchase_check_id") REFERENCES "purchase_checks" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "purchase_assessments" ADD FOREIGN KEY ("budget_period_id") REFERENCES "budget_periods" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "purchase_assessments" ADD FOREIGN KEY ("rule_config_version_id") REFERENCES "rule_config_versions" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "spending_entries" ADD FOREIGN KEY ("budget_period_id") REFERENCES "budget_periods" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "spending_entries" ADD FOREIGN KEY ("purchase_check_id") REFERENCES "purchase_checks" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "spending_entries" ADD FOREIGN KEY ("related_expense_id") REFERENCES "spending_entries" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "device_tokens" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "notifications" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "notifications" ADD FOREIGN KEY ("lesson_id") REFERENCES "lessons" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "notifications" ADD FOREIGN KEY ("purchase_check_id") REFERENCES "purchase_checks" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "notifications" ADD FOREIGN KEY ("user_quest_id") REFERENCES "user_quests" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "notifications" ADD FOREIGN KEY ("simulation_session_id") REFERENCES "simulation_sessions" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "rule_config_versions" ADD FOREIGN KEY ("created_by") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "admin_audit_logs" ADD FOREIGN KEY ("admin_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;
