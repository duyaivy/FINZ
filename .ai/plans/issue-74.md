# Issue 74 implementation plan

Issue: https://github.com/duyaivy/FINZ/issues/74 (complete body and zero comments inspected). Linked #69 remains broader MVP QA; do not close it.

## Design and constraints
Use the existing Java 21 Maven wrapper, Admin npm lock and Flutter 3.50.4/Dart 3.14.4. No business logic changes. Baseline repository has H2 and actuator, no container/workflow/release/PR template. Keep direct local H2; add a PostgreSQL runtime profile and driver. Use a multistage nonroot runtime image and named Compose volume. Actuator database health, rather than static /api/health, verifies readiness.

Approaches: reuse established semantic-release with a locked private tooling package instead of maintaining a custom SemVer parser. Run release as a main-only job needing all CI jobs in the same workflow, avoiding privileged workflow_run processing of PR code. Deploy is manual-only, main-only, with a production environment and a runtime check that required reviewers are configured; no remote configuration/deployment in this Issue. Coolify builds the approved immutable tag; auto-deploy must be disabled. Production setup remains a human operation.

## Acceptance checklist
- [x] Valid Compose; API connects to PostgreSQL; database and API healthchecks; persistent volume.
- [x] PR open/synchronize and main push run API test/verify, Admin lint/build, Mobile analyze/format/test/build, Docker build/smoke, workflow tests.
- [x] Release depends on all checks, main push only; Conventional Commits/SemVer; no overwritten tags; notes trace commits.
- [x] Manual Coolify integration; secrets/environment instructions; approval preflight; no production invocation.
- [x] PR template with summary/Issue/scope/evidence/screenshots/config/risk/rollback/reviewer checklist.
- [x] Local/release/deploy docs and honest evidence; no secrets/business changes/merge/deploy.

## Task 1: Docker and template
Create apps/api/Dockerfile, .dockerignore, compose.yaml, .env.example, PostgreSQL profile/driver, .github/PULL_REQUEST_TEMPLATE.md and scripts/compose-smoke.sh. Validate config first; build/up --wait; assert actuator db UP and persistent data across restart. Tests/build baseline before edits. No destructive volume cleanup.

## Task 2: CI and release
Add .github/workflows/ci.yml with independent API/Admin/Mobile/Docker/tooling jobs and an aggregate required check. Add tools/release package/lock/config and commit-analyzer tests (RED missing config; GREEN features/fixes/breaking/no-release). Dry-run only locally; release credentials scoped solely to main release job. Check YAML/action syntax and failure gating. Record actual missing tests/typechecks separately.

## Task 3: Coolify and documentation
Add manual workflow and verification script. Tests cover failed CI/wrong ref/no approval/unsafe URL/no deployment during preflight. Document disabled auto-deploy and immutable Git tag, environment secrets, health check, database, rollback. Run all relevant checks, deterministic Graphify rebuild and validate size/privacy/coverage. Review full diff with a fresh reviewer; fix findings; create draft evidence before code commit. Commit using Conventional Commits, verify-publish, push feature branch, open template-based PR Closes #74. Follow code/head CI; publish separate evidence commit. Never merge/deploy.

## Graphify and source evidence
`graphify query "Docker Compose CI release Coolify architecture modules" --graph graphify-out/graph.json --depth 1 --budget 2000` located docs/architecture.md and existing Admin App. Actual inspection confirmed apps/api/pom.xml, application.yml, package.json, pubspec.yaml, existing JUnit/Modulith/widget tests and no existing infra. Graph has limited configuration semantics; actual files are authoritative.

## Risks and verification
Docker Desktop initially stopped; start locally if supported. No configured Admin tests/typecheck, no separate API lint/integration suite. Do not fabricate. Production environment enforcement depends on GitHub plan/settings and Coolify configuration; fail closed without reviewer protection and secrets. Verify action support against official docs. Baseline and final logs in .ai/local/checks plus sanitized report excerpts.

## Execution ledger
- Baseline: API test/verify and Admin ci/lint/build PASS; Mobile analyze/test/APK PASS; widget test format FAIL, fixed with dart format only.
- Docker RED: profile validation failed missing Modulith event_publication table. Root cause confirmed from startup log after JDBC connection succeeded. Local Compose alone enables existing Hibernate update; production profile keeps validate. Docker GREEN: HTTP/JDBC health and row persistence across PostgreSQL restart PASS.
- Release RED: missing config import. GREEN: 6 commit/config cases. Initial semantic-release 25 audit showed unused npm publishing dependencies with advisories. Ruling: use current official @semantic-release/core 1.0.0 and Node 26.13 with only needed plugins; audit now 0 vulnerabilities. Core executable dry run initially exposed API mismatch; adapted to exported resolveConfig/getLogger/resolveEnvCi rather than inventing a release algorithm.
- Deploy RED: missing preflight module. GREEN: environment/CI/pin/URL and orchestration rejection cases. Production never contacted.
- Ruling: production database initialization is an operator prerequisite using reviewed migrations; automatic update is local-only. Cost if unmet: deployment fails closed before service health.

- Final review: independent reviewer found admin approval bypass and tag re-resolution across approval. Both reproduced RED, then fixed with fail-closed bypass check and exported immutable preflight SHA shown in approval job name/rechecked after approval. Private-repo head lookup uses scoped authenticated gh API.
- Final: fixed both Important review findings — test_rejects_admin_approval_bypass and test_approved_sha_cannot_change_during_approval RED→GREEN; full Python suite 14 tests.
- Release expanded suite PASS 9/9: traceable notes, PR publication refusal and real temporary Git bare-remote dry runs verify initial/patch/minor/major versions, repeated existing tag head skips release and existing tag remains unchanged. No remote publication.

- Hosted CI at a3c2ab0: API/Admin/Docker PASS; tooling FAIL due bare remote HEAD defaulting to master on runner. Reproduced locally with Git init.defaultBranch=master; fixed fixture with explicit --initial-branch=main, then 9/9 GREEN under the same override. This is fixture portability, not a release gate relaxation. Mobile pending at observation.

- Task 1 complete: Docker/template; actual build/health/persistence PASS. Task 2 complete: all hosted app/Docker/tooling checks PASS at c22d951; main release intentionally NOT RUN. Task 3 complete: manual fail-closed Coolify config/docs/review; production rollout NOT RUN. Evidence follows separately; final-head CI observation belongs in PR body.
