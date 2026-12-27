# Issue #74 — Docker, CI, Semantic Release and Coolify

- Issue: https://github.com/duyaivy/FINZ/issues/74
- Agent/date: Codex, 2026-12-27
- Branch: ai/issue-74-infra-01-p1-docker-compose-ci-cd-semantic-release-v-coo (isolated worktree)
- Overall: PASS for scoped implementation and code CI; production setup/rollout and main release NOT RUN. No production deployment or merge.

## Acceptance criteria

| Criterion | Status | Evidence |
| --- | --- | --- |
| Compose valid; API/PostgreSQL health and persistence | PASS | Actual Docker build and smoke check exit 0; JDBC connection established; HTTP UP; row survived restart |
| PR open/synchronize CI for API/Admin/Mobile/Docker | PASS | PR creation triggered run 52103574921; fix push retriggered run 52103819026, all five jobs + aggregate checks PASS |
| Failed CI prevents release; only successful main commits | PASS | Release needs aggregate checks; aggregate rejects failures/skips/cancellation; main push only; local publication guard rejects PRs; hosted main release NOT RUN |
| SemVer/no overwrite/traceable notes | PASS | 9 release tests, including real local Git fixture with existing tag/rerun/patch/minor/major and commit-linked notes; no remote tags created |
| Coolify secrets/config/approval; no automatic production deployment | PASS | Manual-only main workflow, environment reviewer preflight, exact-SHA CI/pin checks and auto-deploy rejection; live setup/rollout NOT RUN |
| PR template with review/evidence sections | PASS | .github/PULL_REQUEST_TEMPLATE.md reviewed; actual PR will use its sections |
| Documentation and honest evidence | PASS | docs/development-and-release.md; this report and plan |
| No secrets/business changes/merge/production deploy | PASS | Explicit-path diff review; only runtime/build/tooling/docs and widget-test formatting; production never contacted |

## Initial architecture and Graphify

Java21/Spring Boot4.2.1 modular monolith has actuator and Modulith JPA; H2 direct-local/test datasource. React/Vite Admin has npm lint/build but no test/typecheck scripts. Flutter3.50.4/Dart3.14.4 has a widget test. No existing Docker/Compose/workflows/release/PR template. No business logic or module boundary changes. Linked #69 is broader MVP QA and stays open.

Queries executed in the active worktree:
- `graphify query "Docker Compose CI release Coolify architecture modules" --graph graphify-out/graph.json --depth 1 --budget 2000`: architecture doc and Admin module overview; configuration semantics limited, cross-checked actual manifests/source.
- `graphify query "FinzApp main.dart" --graph graphify-out/graph.json --depth 1 --budget 800`: existing Flutter scaffold; format failure located in widget test.
- Before initial source exploration: `graphify query "issue.py inspect run_gh GitHub workflow" --graph graphify-out/graph.json`.

Actual sources inspected: docs/architecture.md, docs/modules.md, apps/api/pom.xml and application.yml, JUnit context/Modulith tests, apps/admin/package.json, apps/mobile/pubspec.yaml and widget test, existing runner/policies. Graph rebuilt locally using deterministic extraction only; integrity, source hashes and all FINZ scopes validated (79 files, 522 nodes/600 edges on the initial rebuild; final snapshot: 529 nodes / 609 edges).

## Plan and implementation

[Plan](../plans/issue-74.md). Three dependent phases completed in one isolated branch: Docker/template; CI/release; Coolify/docs. Production database profile validates an already provisioned schema; local Compose alone enables Hibernate update for Modulith bootstrap. Health uses actuator JDBC aggregation, not the static /api/health endpoint. Container runs nonroot; local API binds localhost and DB has no published port.

Release uses locked official @semantic-release/core1.0.0 with explicit analyzer/notes/GitHub plugins and Node26.13.0. Chose core to omit unused npm-publishing dependency: initial semantic-release25 audit had 26 advisories; final core lock audit reports zero. Actual dry run loads all production plugins and skips feature-branch publication. No release/tag pushed. Manual Coolify GET verifies pinned commit/disabled auto-deploy then authenticated POST deploy; approval checked before and after environment approval. No credentials or production requests were used during implementation.

## Validation

All commands below use the isolated repository root unless cwd specified. Raw logs are local; excerpts are preserved here and hosted CI artifacts will provide persistent evidence.

| Check | Status | Command / cwd | Exit | Actual evidence |
| --- | --- | --- | --- | --- |
| Baseline API | PASS | bash .ai/scripts/check.sh api | 0 | test and verify PASS; 2 JUnit tests, including Spring Modulith boundaries |
| Baseline Admin | PASS | bash .ai/scripts/check.sh admin | 0 | npm ci, oxlint, Vite build PASS |
| Baseline Mobile | FAIL | bash .ai/scripts/check.sh mobile | 1 | format: Changed test/widget_test.dart; analyze/widget test/APK build passed |
| Final API | PASS | bash .ai/scripts/check.sh api | 0 | test and verify PASS after PostgreSQL driver/profile |
| Final Mobile | PASS | bash .ai/scripts/check.sh mobile | 0 | dependencies/analyze/format/test/build PASS; widget test formatting only |
| Docker RED | FAIL | POSTGRES_PASSWORD=<local> COMPOSE_PROJECT_NAME=finz74 API_PORT=18074 bash scripts/compose-smoke.sh | 1 | JDBC connected to PostgreSQL17.11; startup failed missing event_publication table under validate |
| Docker GREEN | PASS | same smoke command after local-only schema bootstrap | 0 | PASS: API/database healthy; PostgreSQL data survives restart |
| Release RED | FAIL | node --test tools/release/release.test.mjs | 1 | ERR_MODULE_NOT_FOUND release.config.mjs before implementation |
| Release commit/config tests | PASS | Node26.13 node --test release.test.mjs / tools/release | 0 | 6 cases: fix patch, feat minor, breaking major, docs/chore none, explicit main/plugins/tag config |
| Release executable initial dry run | FAIL | node release.mjs --dry-run / tools/release | 1 | core context.options required; corrected runner to public context/config API |
| Release executable final dry run | PASS | Node26.13 node release.mjs --dry-run / tools/release | 0 | feature branch differs from configured main, therefore a new version will not be published; all GitHub plugins loaded |
| Release notes/local Git idempotence tests | PASS | Node26.13 node --test release.test.mjs / tools/release | 0 | 9/9 PASS: commit links, PR guard, local bare-remote dry runs/rerun and unchanged existing tag |
| Release dependency audit | PASS | npm audit --audit-level=moderate / tools/release | 0 | found 0 vulnerabilities (180 packages) |
| Deployment RED | FAIL | python3 -m unittest discover -s .ai/tests -p test_deploy.py -v | 1 | preflight module absent before implementation |
| Workflow/guard/deploy GREEN | PASS | bash .ai/scripts/check.sh workflow | 0 | 14 Python tests OK; shell syntax and whitespace PASS |
| Actions syntax | PASS | /tmp/finz74-actionlint/actionlint -shellcheck= .github/workflows/*.yml | 0 | No errors; shellcheck integration not installed, bash syntax checked separately |
| Admin unit/typecheck | NOT RUN | No configured scripts | — | npm package has lint/build only; unchanged app behavior |
| Separate API lint/integration suite | NOT RUN | No configured separate suites | — | JUnit/H2 suite plus real Docker PostgreSQL smoke ran |
| Hosted code CI | PASS | gh run view 52103819026 / PR75 | 0 | All five checks and aggregate success at c22d951; release skipped as designed |
| Production configuration/approval/rollout | NOT RUN | Manual operator setup | — | No Coolify secrets/access provided or production trigger invoked |
| Hosted main release | NOT RUN | main-only workflow | — | Never merge or publish main during Issue execution |
| Graph regenerate/coverage | PASS | bash .ai/scripts/graph.sh | 0 | Initial 79 files/522 nodes/600 edges; integrity/current hashes/all scopes PASS; 5 upstream field repairs, zero dropped nodes/edges |
| Fresh full diff review | PASS | Independent Superpowers reviewer plus author diff/security/module/API pass | 0 | 2 Important approval findings reproduced RED then GREEN: disallow admin bypass and bind approval to preflight SHA; authenticated main lookup handles private repositories |

## Changed files

- apps/api/Dockerfile, .dockerignore, pom.xml, application-postgres.yml: container/runtime database support.
- compose.yaml, .env.example, scripts/compose-smoke.sh: local database and actual smoke/persistence check.
- .github/PULL_REQUEST_TEMPLATE.md and workflows/ci.yml, deploy-production.yml: review, validation, gated release and manual approval deployment.
- scripts/verify-deploy.py, .ai/tests/test_deploy.py: fail-closed preflight and tests.
- tools/release/package.json, package-lock.json, release.config.mjs, release.mjs, release.test.mjs: locked SemVer engine, executable and tests.
- apps/mobile/test/widget_test.dart: formatting required by existing check only.
- README.md, docs/architecture.md, docs/development-and-release.md, .ai/plans/issue-74.md, this report: operating/review evidence.
- graphify-out/graph.json, GRAPH_REPORT.md, coverage.json: deterministic local snapshot (reviewed snapshot).

## Review

Independent reviewer inspected all tracked/untracked changes. Two Important findings: administrator approval bypass was accepted, and release tags could resolve to a different commit across approval. Both reproduced with failing tests and fixed; full 14-test Python suite passes. Preflight now exports the SHA, approval job displays it, and deployment requires that exact SHA. Missing/true can_admins_bypass is rejected. Conditional private-repository lookup issue fixed using authenticated GitHub API with a scoped token. Author reviewed API/module boundaries, credentials, dependencies, config and full diff. No business logic changed. Production environment settings and database migrations must be configured by a human; workflow fails closed when protection/read access is absent. No claim of production deployment success.

## Publication

- Tested code commit SHA: c22d951f0f4cba3fafe0c0d64f833e9612e06027 (supersedes a3c2ab0; post-commit workflow/Python tests, release tests under master default, hosted full CI PASS).
- Evidence commit: separate follow-up; recorded in PR history.
- Pull Request URL: https://github.com/duyaivy/FINZ/pull/75
- Hosted code CI: [run 52103819026](https://github.com/duyaivy/FINZ/actions/runs/52103819026), c22d951f0f4cba3fafe0c0d64f833e9612e06027: PASS. API, Admin, Mobile, Docker, tooling and aggregate checks succeeded; release was skipped by PR event guard.
- Original run [52103574921](https://github.com/duyaivy/FINZ/actions/runs/52103574921), a3c2ab0: tooling FAIL, API/Admin/Docker PASS, Mobile cancelled when fix was pushed; overall cancelled. Tooling log: `fatal: couldn't find remote ref HEAD`. Temporary bare Git remote inherited runner master default. Reproduced RED with GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=init.defaultBranch GIT_CONFIG_VALUE_0=master; explicit --initial-branch=main fixed it, 9/9 tests GREEN under that same override. No test was skipped or relaxed.
- Evidence-head CI will be observed after this separate evidence commit and recorded in the PR body (avoids a self-referential report SHA).


## Limitations

No remote release/deploy/production verification in this task. Branch protection and environment reviewer settings require administrator setup and an appropriate GitHub plan; files cannot enforce server-side settings. Production schema migrations must precede startup; profile intentionally validates. Admin tests/typecheck and separate API lint/integration/mobile integration suites remain unconfigured. Coolify administrators must freeze pin/config changes during approval/rollout; no dashboard-level lock is provided. Local Docker project finz74 retains its volume; no data deletion performed. Image base tags are versioned but not digest-pinned; builds can receive upstream security patches. Action major tags are not SHA-pinned.
