-- Purpose-bound high-entropy reset challenges still limit wrong-secret attempts.
ALTER TABLE auth_challenges ADD COLUMN failed_attempts integer NOT NULL DEFAULT 0;
ALTER TABLE auth_challenges ADD CONSTRAINT auth_challenge_failed_attempts CHECK (failed_attempts BETWEEN 0 AND 5);
