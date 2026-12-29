-- Additive guards; no new business tables.
ALTER TABLE users ADD CONSTRAINT users_normalized_email CHECK (email = lower(btrim(email)));
ALTER TABLE users ADD CONSTRAINT users_display_name CHECK (length(btrim(display_name)) > 0);
ALTER TABLE users ADD CONSTRAINT users_auth_version CHECK (auth_version >= 0);
ALTER TABLE auth_sessions ADD CONSTRAINT sessions_expiry CHECK (expires_at > created_at);
ALTER TABLE auth_challenges ADD CONSTRAINT challenges_expiry CHECK (expires_at > created_at);
CREATE INDEX auth_sessions_family ON auth_sessions(family_id);
CREATE INDEX auth_challenges_user_purpose_created ON auth_challenges(user_id,challenge_type,created_at DESC);
