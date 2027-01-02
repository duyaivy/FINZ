# Issue #27 — Admin users and audit

> Execution: superpowers:executing-plans; coordinator root publishes after independent review.

**Goal:** ADMIN search/filter/page users, suspend/reactivate accounts, revoke sessions, retain minimal audit.
**Spec:** https://github.com/duyaivy/FINZ/issues/27 and docs/api/authorization.md.
**Architecture:** admin HTTP/service owns audit; identity exposes narrow named interface account-management and owns users/sessions. A shared transaction commits status, auth-version increment, all-family revocation and audit together.
**Approaches:** Direct cross-module repository access violates boundaries. Identity HTTP-only implementation obscures admin ownership. Choose admin orchestration using identity public API and existing JdbcTemplate/TransactionTemplate patterns, no new dependencies.

## Global Constraints
- Never implement on main, publish/merge/deploy, expose auth secrets/financial data, or mutate other worktrees/databases.
- Actor comes from authenticated server context, never client adminId/role. ADMIN role required at HTTP and method boundaries.
- GET /api/v1/admin/users supports page=0,size=20 (1..100), q (literal, trimmed, <=100 chars), role user/admin and status active/suspended/disabled; stable created_at,id order; minimal id/email/displayName/role/status DTO.
- PATCH /api/v1/admin/users/{userId}/status accepts only status active/suspended. disabled is terminal, same-status is 409; missing user 404; invalid body/query 400.
- Serialize admin status mutations via PostgreSQL transaction advisory lock; recheck actor active/admin/verified after lock; reject final verified active admin suspension. Increment auth_version and revoke all session families on every transition. Prevent old tokens reactivating after unlock.
- Audit contains actor/target IDs, action user.status.changed and before/after status only. No audit for rejected/no-op transition; audit failure rolls back state/session changes.
- Latest user language rule: English Conventional Commit and PR title; Vietnamese evidence.

## Review Focus
- Concurrent admin updates cannot disable all verified active admins; invalidated waiting actor cannot execute after being suspended.
- API arguments cannot impersonate actor or change role; USER cannot manage self or others.
- All-session invalidation survives reactivation, SQL search treats wildcards literally, page bounds and DTO privacy.
- Audit insertion failure rolls back account and revocation in same transaction; no module internal imports.

### Task 1: HTTP integration RED
Files: apps/api/src/test/java/com/finz/admin/AdminUsersIntegrationTests.java.
Interfaces: actual bearer login, PostgreSQL users/auth_sessions/admin_audit_logs; HTTP routes above.
- Add tests for ADMIN list/search/filter/stable pages/minimal DTO, USER/anonymous denial, valid status audit/revoke, invalid state/missing/extra fields, final admin and concurrent transitions, audit rollback.
- Run focused Maven test; Expected: assertions fail at missing endpoint (404), not setup.

### Task 2: Implement and GREEN
Files: identity/api/AdminAccounts.java, identity/internal/AdminAccountService.java, admin/api/AdminUsersController.java, admin/internal/AdminUsersService.java; ModularityTests.java.
Interfaces: identity::account-management exported account DTO/status change receipt; admin::service records audit within shared transaction.
- Implement minimal public API, actor validation, pagination/search, locking/revocation/last-admin rules, transactional audit, no-store responses.
- Run focused tests then full check.sh api. Expected: tests and verify exit 0.

### Task 3: Contract, docs and final validation
Files: docs/api/admin-users.md, docs/api/openapi.json, .ai/reports/issue-27.md, graphify-out tracked graph artifacts.
- Document runtime contract, atomicity, error codes, tests; update OpenAPI implemented endpoints.
- Inspect current clients for compatibility, validate JSON and graph; self-review full diff then request root independent review.
- Expected: full API runner, graph validation, diff --check all exit 0. Report separate lint NOT RUN; CI NOT RUN until root publication.
