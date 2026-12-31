# Issue #81 — Learning v0.5 schema audit plan

> Execution: inline; root coordinator owns the Issue lock, branch publication and independent review. FINZ workflow preauthorizes this audit; no second design gate is needed. BE/PO approval of new migration design remains a separate business blocker.

## Goal and acceptance checklist

- Map actual V1–V4 / supplied SQL to every v0.5 learning entity, including variants, pools, concepts, event deduplication, sequencing, version pins and indexes.
- Propose additive constraints and transaction boundaries; preserve accounts, content, quiz history, Quest and spending tables.
- Specify legacy 0.3 rewards/backfill without regrant, opt-in legacy_quiz, phased cutover and rollback.
- Compare illustrative ticket APIs with current OpenAPI and controller source; record review-required contract gaps.
- Run real PostgreSQL fresh and populated migration tests. Report exact PASS/FAIL/BLOCKED/NOT RUN without claiming unimplemented v0.5 behavior.
- Record unresolved BE/PO decisions; create no unreviewed v0.5 table or migration and never edit historical migration files.

## Design and approaches

Chosen: reviewable audit documentation plus independent Flyway safety tests against actual migrations. An immediate new schema would violate #81's review requirement. A documentation-only audit would leave the fresh/populated migration risk untested, so add meaningful baseline tests without changing production behavior.

Business input: complete embedded Excel v0.5 model/API/profile/parameters/test tables in #81; learning rule 0.4, W01.1 isolated. DBML v4 is not checked in; supplied `docs/database/finz_v2.0.0.sql` is the actual reference per README. Missing approved identifiers/assets/families must remain unknown.

## Tasks

1. Inspect graph-located SQL, tests, modules, controllers, OpenAPI and current conventions. Write `docs/database/learning-v0.5-audit.md` with full mapping, proposed keys/FKs/checks/indexes, pins, revisions, ordered event processing, atomic submit and review decisions.
2. Add `apps/api/src/test/java/com/finz/identity/LearningMigrationSafetyTests.java` to run isolated temporary PostgreSQL schemas. Test fresh V1–V4, staged V1→V4 with synthetic account/content/history/rewards/Quest/spending fixture, repeated migration/checksums, failed migration transaction rollback and refusal to baseline untracked nonempty schema. All cleanup is limited to uniquely named test schemas; do not clean the shared public schema.
3. Run tests on a new disposable `/tmp` PostgreSQL cluster if Docker is unavailable. Run affected API suite/build; preserve exact outcomes. These are tests of existing behavior, so production TDD RED/GREEN is NOT RUN unless an actual tool/production behavior changes.
4. Write Vietnamese `.ai/reports/issue-81.md` using the repository template; include blocked future v0.5 runtime cases separately from tested baseline safety.
5. Rebuild the local deterministic Graphify graph, run graph validation and review source coverage, relative paths/privacy and size. Inspect whole diff; hand root coordinator exact tests, blockers and changed files. No commits, pushes or lock changes from this agent.

## Review focus

- Preserve integer-second legacy progress without inventing exact watched intervals or granting new quiz access.
- Preserve aggregate bee XP without fabricating XP01–03 attribution or awarding rewards during migration.
- New stable lesson identity must survive version/URL changes; reward unique key excludes version.
- A failed migration must leave no partial DDL/data and no successful history entry.
- Populated baseline must retain account/auth/content/answers/reward/Quest/spending relationships across identity migrations.
- Temporary PostgreSQL schemas and database must be isolated from other concurrent Issue tests.

## Validation command plan

`JAVA_HOME=/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home TEST_DATABASE_URL=jdbc:postgresql://localhost:<isolated-port>/finz_issue81 bash mvnw -B -Dtest=LearningMigrationSafetyTests test` in `apps/api`, followed by `bash .ai/scripts/check.sh api` with the same environment. `bash .ai/scripts/graph.sh`, `python3 .ai/scripts/validate_graph.py`, `git diff --check` at worktree root. Tests may be BLOCKED by sandbox service launch, with evidence retained.
