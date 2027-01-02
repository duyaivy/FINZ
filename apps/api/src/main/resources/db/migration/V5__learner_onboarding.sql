-- Profile-only, additive change. Learning v0.5 tables remain subject to #81 review.
ALTER TABLE users
    ADD COLUMN profile_revision bigint NOT NULL DEFAULT 0 CHECK (profile_revision >= 0),
    ADD COLUMN onboarding_version varchar(16) NOT NULL DEFAULT '0.5',
    ADD COLUMN learning_rule_version varchar(16) NOT NULL DEFAULT '0.4',
    ADD COLUMN onboarding_answers jsonb NOT NULL DEFAULT '{}' CHECK (jsonb_typeof(onboarding_answers) = 'object'),
    ADD COLUMN daily_time_code varchar(1) CHECK (daily_time_code IN ('A','B','C','D','E')),
    ADD COLUMN effective_pace varchar(16) CHECK (effective_pace IN ('light','regular','flex')),
    ADD COLUMN pace_week_history jsonb NOT NULL DEFAULT '[]' CHECK (jsonb_typeof(pace_week_history) = 'array');

COMMENT ON COLUMN users.onboarding_answers IS 'Raw Q01-Q06 codes only; Q04 ordered array. No diagnostic or private financial data.';
COMMENT ON COLUMN users.profile_revision IS 'Monotonic profile revision, changed under user row lock; distinct from auth_version.';
COMMENT ON COLUMN users.daily_time_code IS 'Declared Q06 code retained separately from effective pace.';
COMMENT ON COLUMN users.pace_week_history IS 'Reserved for approved auto pace; reset on Q06 change. Auto pace currently disabled.';
