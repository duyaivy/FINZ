# Graph Report - ai-issue-10-be-05-p0-sprint-1-role-user-admin-v-ki-m-tra-ownership  (2026-12-29)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 969 nodes · 1541 edges · 83 communities (46 shown, 37 thin omitted)
- Extraction: 97% EXTRACTED · 3% INFERRED · 0% AMBIGUOUS · INFERRED: 45 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `bf95209b`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Community 0
- Community 1
- Community 2
- Community 3
- Community 4
- Community 5
- Community 6
- Community 7
- Community 8
- Community 9
- Community 10
- Community 11
- Community 12
- Community 13
- Community 14
- Community 16
- Community 17
- Community 18
- Community 19
- Community 20
- Community 21
- Community 22
- Community 23
- Community 24
- Community 25
- Community 26
- Community 27
- Community 28
- Community 29
- Community 30
- Community 31
- Community 33
- Community 34
- Community 35
- Community 36
- Community 37
- Community 38
- Community 39
- Community 40
- Community 41
- Community 42
- Community 43
- Community 44
- Community 45
- Community 46
- Community 47
- Community 48
- Community 49
- Community 50
- Community 51
- Community 52
- Community 53
- Community 54
- Community 55
- Community 56
- Community 57
- Community 58
- Community 59
- Community 60
- Community 61
- Community 62
- Community 63
- Community 64
- Community 65
- Community 66
- Community 68
- Community 69
- Community 81

## God Nodes (most connected - your core abstractions)
1. `AuthIntegrationTests` - 53 edges
2. `IdentityService` - 24 edges
3. `IdentityStore` - 22 edges
4. `AuthProperties` - 17 edges
5. `with` - 17 edges
6. `environment` - 17 edges
7. `AuthController` - 14 edges
8. `IdentitySecurity` - 14 edges
9. `"users"` - 14 edges
10. `"users"` - 14 edges

## Surprising Connections (you probably didn't know these)
- `Role và ownership` --references--> `Ownership`  [INFERRED]
  docs/api/authorization.md → apps/api/src/main/java/com/finz/identity/api/Ownership.java
- `AdminBootstrap` --references--> `AuthProperties`  [EXTRACTED]
  apps/api/src/main/java/com/finz/identity/internal/AdminBootstrap.java → apps/api/src/main/java/com/finz/identity/internal/AuthProperties.java
- `AdminBootstrap` --references--> `IdentityStore`  [EXTRACTED]
  apps/api/src/main/java/com/finz/identity/internal/AdminBootstrap.java → apps/api/src/main/java/com/finz/identity/internal/IdentityStore.java
- `AuthController` --references--> `IdentityService`  [EXTRACTED]
  apps/api/src/main/java/com/finz/identity/api/AuthController.java → apps/api/src/main/java/com/finz/identity/internal/IdentityService.java
- `IdentityService` --references--> `AccessTokens`  [EXTRACTED]
  apps/api/src/main/java/com/finz/identity/internal/IdentityService.java → apps/api/src/main/java/com/finz/identity/internal/AccessTokens.java

## Import Cycles
- None detected.

## Communities (83 total, 37 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.07
Nodes (7): CorsConfig, WebMvcConfigurer, FinzApplicationTests, DemoSeedTests, PostgresSchemaTests, ModularityTests, CorsConfigTests

### Community 1 - "Community 1"
Cohesion: 0.15
Nodes (4): AuthIntegrationTests, AuthorizationProbe, MailConfig, Reply

### Community 2 - "Community 2"
Cohesion: 0.09
Nodes (11): AdminHealthController, CatalogHealthController, IdentityHealthController, LearningHealthController, PersonalizationHealthController, ApiHealthController, ModuleHealthResponse, SimulationHealthController (+3 more)

### Community 3 - "Community 3"
Cohesion: 0.06
Nodes (33): Shared local knowledge graph, dependencies, react@^19.3.1, react-dom@^19.3.1, devDependencies, oxlint@^1.98.0, @types/react@^19.3.4, @types/react-dom@^19.3.0 (+25 more)

### Community 4 - "Community 4"
Cohesion: 0.06
Nodes (32): FINZ agent entry point, graphify, graphify, Language conventions, Authenticate locally, Daily use, FINZ local AI workflow onboarding, Generate and validate (+24 more)

### Community 5 - "Community 5"
Cohesion: 0.05
Nodes (38): build, depends_on, environment, ports, postgres, ADMIN_BOOTSTRAP_ENABLED, ADMIN_EMAIL, ADMIN_PASSWORD (+30 more)

### Community 6 - "Community 6"
Cohesion: 0.07
Nodes (19): @semantic-release/commit-analyzer, @semantic-release/core, @semantic-release/github, @semantic-release/release-notes-generator, devDependencies, @semantic-release/commit-analyzer@14.0.0, @semantic-release/core@1.0.0, @semantic-release/github@13.0.2 (+11 more)

### Community 7 - "Community 7"
Cohesion: 0.07
Nodes (30): name, driver-class-name, password, url, username, fail-on-unknown-properties, clean-disabled, enabled (+22 more)

### Community 8 - "Community 8"
Cohesion: 0.13
Nodes (7): AuthController, AuthDtos, EmailRequest, Login, Refresh, Tokens, Verify

### Community 9 - "Community 9"
Cohesion: 0.07
Nodes (27): access-ttl, admin-bootstrap-enabled, admin-email, admin-password, issuer, jwt-secret, mail-from, refresh-ttl (+19 more)

### Community 10 - "Community 10"
Cohesion: 0.15
Nodes (4): Register, IdentityService, User, TokenSecrets

### Community 12 - "Community 12"
Cohesion: 0.21
Nodes (24): "admin_audit_logs", "auth_challenges", "auth_sessions", "budget_periods", "device_tokens", "lesson_progress", "lessons", "notifications" (+16 more)

### Community 13 - "Community 13"
Cohesion: 0.21
Nodes (24): "admin_audit_logs", "auth_challenges", "auth_sessions", "budget_periods", "device_tokens", "lesson_progress", "lessons", "notifications" (+16 more)

### Community 16 - "Community 16"
Cohesion: 0.12
Nodes (6): AppDelegate, SceneDelegate, RunnerTests, Flutter, Testing, UIKit

### Community 17 - "Community 17"
Cohesion: 0.18
Nodes (4): IdentityStore, Challenge, Session, AdminBootstrapTests

### Community 18 - "Community 18"
Cohesion: 0.11
Nodes (17): driver-class-name, password, url, username, health, web, include, show-details (+9 more)

### Community 19 - "Community 19"
Cohesion: 0.11
Nodes (17): dependencies, cupertino_icons, flutter, material_ui, description, dev_dependencies, flutter_lints, flutter_test (+9 more)

### Community 20 - "Community 20"
Cohesion: 0.18
Nodes (18): runs-on, steps, timeout-minutes, steps, steps, steps, GH_TOKEN, GITHUB_TOKEN (+10 more)

### Community 21 - "Community 21"
Cohesion: 0.21
Nodes (8): coolify(), gh(), main(), verify_application(), verify_ci(), verify_environment(), verify_release_sha(), verify_url()

### Community 22 - "Community 22"
Cohesion: 0.20
Nodes (3): Ownership, AdminBootstrap, Role và ownership

### Community 23 - "Community 23"
Cohesion: 0.14
Nodes (14): concurrency, cancel-in-progress, group, release, name, permissions, contents, concurrency (+6 more)

### Community 24 - "Community 24"
Cohesion: 0.16
Nodes (15): steps, APPROVED_SHA, COOLIFY_APPLICATION_UUID, COOLIFY_TOKEN, COOLIFY_URL, GH_TOKEN, RELEASE_TAG, steps (+7 more)

### Community 25 - "Community 25"
Cohesion: 0.22
Nodes (3): AccessTokens, AuthProperties, VerificationMail

### Community 26 - "Community 26"
Cohesion: 0.15
Nodes (10): Closing checks, Design and approaches, Global constraints, PostgreSQL and Identity implementation plan — issues 2, 5, 6, Review focus, Task 1: PostgreSQL baseline, Task 2: Registration and verification, Task 3: Sessions (+2 more)

### Community 27 - "Community 27"
Cohesion: 0.15
Nodes (13): with, cache, cache-dependency-path, channel, distribution, fetch-depth, flutter-version, include-hidden-files (+5 more)

### Community 29 - "Community 29"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 30 - "Community 30"
Cohesion: 0.20
Nodes (9): Acceptance checklist, Design and constraints, Execution ledger, Graphify and source evidence, Issue 74 implementation plan, Risks and verification, Task 1: Docker and template, Task 2: CI and release (+1 more)

### Community 33 - "Community 33"
Cohesion: 0.20
Nodes (10): env, runs-on, timeout-minutes, COMPOSE_PROJECT_NAME, JWT_SECRET, POSTGRES_DB, POSTGRES_PASSWORD, POSTGRES_USER (+2 more)

### Community 34 - "Community 34"
Cohesion: 0.22
Nodes (8): jwt-secret, password, url, username, finz, auth, spring, datasource

### Community 35 - "Community 35"
Cohesion: 0.22
Nodes (8): Bằng chứng kiểm thử, Danh sách kiểm tra dành cho người review, Issue liên quan, Migration và cấu hình, Phạm vi, Rủi ro và phương án khôi phục, Tóm tắt, Ảnh chụp màn hình

### Community 36 - "Community 36"
Cohesion: 0.22
Nodes (9): if, needs, runs-on, timeout-minutes, jobs, checks, tooling, runs-on (+1 more)

### Community 37 - "Community 37"
Cohesion: 0.22
Nodes (8): concurrency, cancel-in-progress, group, jobs, name, permissions, actions, contents

### Community 38 - "Community 38"
Cohesion: 0.25
Nodes (8): runs-on, services, timeout-minutes, api, image, options, ports, postgres

### Community 39 - "Community 39"
Cohesion: 0.29
Nodes (6): 1. Read and claim, 2. Inspect architecture and plan, 3. Implement, validate, review, 4. Publish and follow CI, Authorization and method, FINZ shared engineering workflow

### Community 40 - "Community 40"
Cohesion: 0.29
Nodes (7): release_tag, on, workflow_dispatch, description, required, type, inputs

### Community 41 - "Community 41"
Cohesion: 0.33
Nodes (5): BE-05 — Role và ownership, Global Constraints, Review Focus, Task 1: Method/ownership authorization, Task 2: CORS và regression

### Community 42 - "Community 42"
Cohesion: 0.33
Nodes (5): plugins, rules, react/only-export-components, react/rules-of-hooks, $schema

### Community 43 - "Community 43"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 44 - "Community 44"
Cohesion: 0.33
Nodes (6): environment, name, needs, runs-on, timeout-minutes, deploy

### Community 45 - "Community 45"
Cohesion: 0.33
Nodes (6): preflight, sha, if, outputs, runs-on, timeout-minutes

### Community 48 - "Community 48"
Cohesion: 0.40
Nodes (4): App liên quan, Cách tái hiện, Hiện tượng, Kết quả mong đợi

### Community 49 - "Community 49"
Cohesion: 0.40
Nodes (4): Cách kiểm tra, Mục tiêu, Phạm vi, Việc cần làm

### Community 50 - "Community 50"
Cohesion: 0.40
Nodes (5): on, pull_request, push, branches, branches

### Community 51 - "Community 51"
Cohesion: 0.50
Nodes (3): Commit / PR sequencing without a circular SHA, Evidence conventions, Language

### Community 52 - "Community 52"
Cohesion: 0.50
Nodes (3): Chạy, FinZ API, Test

### Community 54 - "Community 54"
Cohesion: 0.50
Nodes (4): mobile, runs-on, steps, timeout-minutes

## Knowledge Gaps
- **278 isolated node(s):** `Testing`, `driver-class-name`, `password`, `url`, `username` (+273 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 418 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **37 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `IdentityService` connect `Community 10` to `Community 8`, `Community 17`, `Community 22`, `Community 25`, `Community 31`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **What connects `Testing`, `driver-class-name`, `password` to the rest of the system?**
  _278 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.06666666666666667 - nodes in this community are weakly interconnected._
- **Why does `IdentityStore` connect `Community 17` to `Community 10`, `Community 14`, `Community 15`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **Should `Community 2` be split into smaller, more focused modules?**
  _Cohesion score 0.09468599033816426 - nodes in this community are weakly interconnected._
- **Should `Community 3` be split into smaller, more focused modules?**
  _Cohesion score 0.05919661733615222 - nodes in this community are weakly interconnected._
- **Should `Community 4` be split into smaller, more focused modules?**
  _Cohesion score 0.058029689608636977 - nodes in this community are weakly interconnected._