# PostgreSQL and Identity implementation plan — issues 2, 5, 6

> Use superpowers:executing-plans, TDD, requesting-code-review and verification-before-completion.

Goal: reproducible PostgreSQL schema plus registration/email verification and secure sessions.
Spec: GitHub issues #2, #5, #6 and docs/database/finz_v2.0.0.sql, supplied by developer.
Authorization: developer explicitly requests one shared branch and delegates remaining Auth decisions.
Coordinator: issue #2 branch/worktree; companion locks #5/#6 reference the same branch.

## Design and approaches
Use the provided SQL verbatim as the baseline (24 tables), followed by additive integrity/index migration.
Use Spring JDBC inside identity, avoiding new cross-module entity dependencies. JPA stays validate-only.
Spring Mail SMTP fits the existing Java stack; no Node mail service is needed.
Use Spring Security Nimbus JWT support rather than handwritten JWT cryptography.
Email is trimmed/lowercased; display name 1–100, password 12–72 UTF-8 bytes, role always user.
Verification is mandatory; opaque 256-bit tokens expire after 30 minutes and are hashed at rest.
PR #76 review correction: verify-email requires token + owner-chosen password; verification replaces the provisional hash and activates the account atomically. Verified credentials cannot be overwritten by registration/resend/replay.
Resend minimum interval 60 seconds, maximum 5/hour, tracked by existing challenge history.
Verification failures disclose no account data; high-entropy tokens avoid guessable OTPs.
Login returns the same 401 for absent, invalid, unverified, suspended or disabled accounts.
Access JWT TTL 10 minutes; refresh family absolute TTL 30 days. Tokens sent in JSON for both clients.
Clients keep refresh secrets in native secure storage or web memory (never localStorage); serialize refresh.
Refresh transactions lock the user then session, rotate once; reuse revokes the entire family.
Logout revokes the family; access validation checks DB session/account/auth_version on every request.
Concurrent refresh intentionally allows at most one successful response; replay revokes the winner too.
SMTP errors roll back changes and public registration/resend still return generic 202. A fixed diagnostic contains no recipient/token/error details. Retry registration or resend after SMTP recovery. No tokens in logs/responses.
Optional admin bootstrap requires explicit env enable/email/password and refuses to elevate existing users.
Seed public demo content only under explicit demo profile; no default admin credentials.

## Global constraints
Java 21 / Spring Boot 4.2.1; module boundaries preserved; no merge/deploy.
Only user/admin roles. No new business tables. Never claim H2 proves PostgreSQL behavior.
Keep the user's original untracked SQL unchanged. Store the supplied reference under docs.
Graphify deterministic local-only rebuild after changes.

## Task 1: PostgreSQL baseline
- [x] Add PostgreSQL integration test for clean migration/repeat validation, 24 tables, FK/unique/JSONB/timezone.
- [x] Run RED against existing H2 skeleton; add Flyway dependencies and V1/V2 migrations; run GREEN.
- [x] Configure env datasource and test profile; add optional safe bootstrap/demo seed; update Compose/CI.

## Task 2: Registration and verification
- [x] Add HTTP tests for normalized registration, password hashing, duplicate/race safety, role injection, invalid input.
- [x] Run RED; implement DTO validation, JDBC identity repository, SMTP, hashed one-use challenge and resend limits.
- [x] Test expired/consumed tokens, send failure rollback and generic non-enumerating responses; run GREEN.

## Task 3: Sessions
- [x] Add HTTP tests for login success/fail/blocked/unverified, JWT expiry/tampering, refresh expiry/rotation/reuse.
- [x] Run RED; implement Spring Security JWT, transaction locking and DB-checked bearer authentication.
- [x] Test concurrent refresh, logout, account suspension/auth version, admin/user authorization; run GREEN.

## Review focus
Concurrent registration/resend/refresh; transaction rollback vs family revocation persistence;
SMTP failure and enumeration; cookie/CSRF assumptions and client storage; secret-safe exceptions and logging.

## Closing checks
- [x] Full API test + verify via .ai/scripts/check.sh api; admin lint/build and mobile checks as available.
- [x] Deterministic graph rebuild/validation and diff review; fresh reviewer; fix material findings with tests.
- [x] Reports per issue with exact evidence; reviewed commits; verify coordinator ownership before push.
- [x] One PR closes #2/#5/#6; inspect code-head and evidence-head CI; no merge/deploy.
