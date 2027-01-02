# PostgreSQL schema

`finz_v2.0.0.sql` is the reference SQL supplied by the developer for issues #2, #5 and #6 on 2026-12-29. It supersedes the issue's missing DBML v4 input for this implementation. It contains 24 business tables. The original supplied file remains untouched in the developer's checkout.

Flyway applies `V1__supplied_finz_schema.sql` byte-for-byte from that reference. V2 adds identity integrity constraints and lookup indexes. V3 creates the infrastructure table required by the existing Spring Modulith JPA event registry. V4 adds failed_attempts (0–5) to auth_challenges for purpose-bound password reset attempt limits. There are still 24 business tables; `event_publication` and `flyway_schema_history` are infrastructure.

The normal application uses PostgreSQL and `ddl-auto: validate`. Hibernate never creates or updates the schema. Flyway validates checksums at startup and applies pending migrations. Restarting is safe. Never edit an applied migration: add a new version. Baseline-on-migrate and Flyway clean are not enabled. For an existing nonempty database without Flyway history, reconcile and back it up before a human plans migration; do not enable automatic baselining to bypass validation.

V5 adds profile-only columns to `users`: raw onboarding answers/version, independent profile revision, learning rule version, daily time code, effective pace and reserved pace history. It preserves all existing rows and the 24-table count; no learning v0.5 tables or reward backfill are introduced. Profile updates lock the user row and preserve quiz/progress/XP. See [onboarding contract](../api/onboarding.md). Roll application code back to V4-compatible code if needed while retaining the additive columns and their data; do not drop columns or edit applied migration history. The broader learning schema requires the separate #81 review.

For local Compose, copy `.env.example` to ignored `.env`, choose a database password and generate `JWT_SECRET` with `openssl rand -base64 48`. Start with `docker compose up --build --wait`. Configure SMTP separately as described in [Auth](../api/auth.md). Existing persistent Compose volumes from the H2/bootstrap era may contain incompatible tables: use a new isolated Compose project and fresh volume for this baseline. Never delete existing data automatically.

For direct Maven startup, set `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME`, `SPRING_DATASOURCE_PASSWORD`, `JWT_SECRET`, and SMTP settings, then run `JAVA_HOME=<Java-21-home> bash mvnw spring-boot:run` from `apps/api`. The test profile is separate; it uses only an explicitly designated PostgreSQL test database, never H2.

Optional public demo content is enabled with `SPRING_PROFILES_ACTIVE=postgres,demo`. The demo runner executes idempotent inserts in a transaction and never seeds credentials. Do not enable this profile in production. Optional admin provisioning is described in the Auth document.

Run tests with a dedicated disposable database:

```sh
docker run -d --name finz-auth-test \
  -e POSTGRES_DB=finz_test -e POSTGRES_USER=finz_test -e POSTGRES_PASSWORD=test-only \
  -p 127.0.0.1:55432:5432 postgres:17-alpine
bash .ai/scripts/check.sh api
```

Tests truncate users and cascade through dependent records. Use only disposable databases. To use a different test server, set `TEST_DATABASE_URL`, `TEST_DATABASE_USERNAME`, `TEST_DATABASE_PASSWORD`. CI supplies a PostgreSQL 17 service. Schema tests exercise PostgreSQL UUIDs, uniqueness, foreign keys, JSONB, timezone conversion and repeated Flyway validation/migration. They do not infer PostgreSQL constraints from an emulation.

[Learning v0.5 audit (#81)](learning-v0.5-audit.md) maps this baseline to the proposed
learning model, records API/legacy reward gaps and BE/PO approval blockers, and specifies
backfill/cutover/rollback checks. No v0.5 DDL is approved by that document.
`LearningMigrationSafetyTests` independently exercises fresh V1–V4, populated V1→V4,
failed-migration rollback and refusal to baseline untracked data. It creates and removes
only random `issue81_<uuid>` schemas in the designated disposable test database; it does
not execute Flyway clean or drop the public schema.
