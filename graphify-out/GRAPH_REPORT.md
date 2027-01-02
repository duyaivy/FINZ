# Graph Report - ai-issue-9-be-06-p0-sprint-1-profile-v-onboarding-c-nh  (2027-01-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 1279 nodes · 2378 edges · 102 communities (59 shown, 43 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 88 edges (avg confidence: 0.86)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `176a0d49`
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
- Community 15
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
- Community 32
- Community 33
- Community 34
- Community 35
- Community 36
- Community 38
- Community 39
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
- Community 67
- Community 68
- Community 69
- Community 70
- Community 71
- Community 72
- Community 73
- Community 74
- Community 75
- Community 76
- Community 77
- Community 78
- Community 79
- Community 80
- Community 81
- Community 82
- Community 83
- Community 85
- Community 101

## God Nodes (most connected - your core abstractions)
1. `AuthIntegrationTests` - 71 edges
2. `OnboardingIntegrationTests` - 29 edges
3. `IdentityStore` - 27 edges
4. `IdentityService` - 24 edges
5. `OnboardingService` - 23 edges
6. `AdminUsersIntegrationTests` - 22 edges
7. `AuthProperties` - 19 edges
8. `AuthController` - 17 edges
9. `ApiError` - 17 edges
10. `with` - 17 edges

## Surprising Connections (you probably didn't know these)
- `PR #78 conflict repair — 2026-12-30` --references--> `ApiErrors`  [INFERRED]
  .ai/plans/issue-10.md → apps/api/src/main/java/com/finz/shared/api/ApiErrors.java
- `Validation` --references--> `AdminUsersIntegrationTests`  [INFERRED]
  docs/api/admin-users.md → apps/api/src/test/java/com/finz/admin/AdminUsersIntegrationTests.java
- `Validation` --references--> `ModularityTests`  [INFERRED]
  docs/api/admin-users.md → apps/api/src/test/java/com/finz/ModularityTests.java
- `Hợp đồng REST API` --references--> `correlationId()`  [INFERRED]
  docs/api/contract.md → apps/admin/src/api/client.js
- `Hợp đồng REST API` --references--> `PageRequest`  [INFERRED]
  docs/api/contract.md → apps/api/src/main/java/com/finz/shared/api/PageRequest.java

## Import Cycles
- None detected.

## Communities (102 total, 43 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.13
Nodes (4): AuthIntegrationTests, AuthorizationProbe, MailConfig, Reply

### Community 1 - "Community 1"
Cohesion: 0.07
Nodes (36): correlationId(), createApiClient(), request(), joinUrl(), ApiClientError, errorKind(), KIND_BY_STATUS, userMessage() (+28 more)

### Community 2 - "Community 2"
Cohesion: 0.08
Nodes (10): BE-05 — Role và ownership, Global Constraints, PR #78 conflict repair — 2026-12-30, Review Focus, Task 1: Method/ownership authorization, Task 2: CORS và regression, ApiError, FieldError (+2 more)

### Community 3 - "Community 3"
Cohesion: 0.05
Nodes (39): FINZ agent entry point, graphify, graphify, Language conventions, Authenticate locally, Daily use, FINZ local AI workflow onboarding, Generate and validate (+31 more)

### Community 4 - "Community 4"
Cohesion: 0.09
Nodes (12): AdminHealthController, CatalogHealthController, IdentityHealthController, LearningHealthController, PersonalizationHealthController, ApiHealthController, ModuleHealthResponse, SimulationHealthController (+4 more)

### Community 5 - "Community 5"
Cohesion: 0.05
Nodes (42): concurrency, cancel-in-progress, group, environment, name, needs, runs-on, steps (+34 more)

### Community 6 - "Community 6"
Cohesion: 0.05
Nodes (38): build, depends_on, environment, ports, postgres, ADMIN_BOOTSTRAP_ENABLED, ADMIN_EMAIL, ADMIN_PASSWORD (+30 more)

### Community 7 - "Community 7"
Cohesion: 0.06
Nodes (31): Shared local knowledge graph, dependencies, react@^19.3.1, react-dom@^19.3.1, devDependencies, oxlint@^1.98.0, @types/react@^19.3.4, @types/react-dom@^19.3.0 (+23 more)

### Community 8 - "Community 8"
Cohesion: 0.10
Nodes (11): OnboardingController, OnboardingDtos, FeatureFlags, Save, Snapshot, OnboardingService, Profile, Progress (+3 more)

### Community 9 - "Community 9"
Cohesion: 0.08
Nodes (19): @semantic-release/commit-analyzer, @semantic-release/core, @semantic-release/github, @semantic-release/release-notes-generator, devDependencies, @semantic-release/commit-analyzer@14.0.0, @semantic-release/core@1.0.0, @semantic-release/github@13.0.2 (+11 more)

### Community 10 - "Community 10"
Cohesion: 0.12
Nodes (7): AdminUsersController, ChangeStatus, AdminUsersService, AdminAccounts, Account, StatusChange, PageResponse

### Community 11 - "Community 11"
Cohesion: 0.14
Nodes (5): AccessTokens, AdminBootstrap, AuthProperties, PasswordResetService, VerificationMail

### Community 13 - "Community 13"
Cohesion: 0.16
Nodes (4): Tokens, IdentityService, User, TokenSecrets

### Community 15 - "Community 15"
Cohesion: 0.21
Nodes (24): "admin_audit_logs", "auth_challenges", "auth_sessions", "budget_periods", "device_tokens", "lesson_progress", "lessons", "notifications" (+16 more)

### Community 17 - "Community 17"
Cohesion: 0.21
Nodes (24): "admin_audit_logs", "auth_challenges", "auth_sessions", "budget_periods", "device_tokens", "lesson_progress", "lessons", "notifications" (+16 more)

### Community 18 - "Community 18"
Cohesion: 0.23
Nodes (3): AdminUsersIntegrationTests, Account, Reply

### Community 20 - "Community 20"
Cohesion: 0.16
Nodes (4): CorrelationConfig, CorsConfig, WebMvcConfigurer, CorsConfigTests

### Community 21 - "Community 21"
Cohesion: 0.17
Nodes (9): coolify(), gh(), main(), NoRedirect, verify_application(), verify_ci(), verify_environment(), verify_release_sha() (+1 more)

### Community 22 - "Community 22"
Cohesion: 0.12
Nodes (6): AppDelegate, SceneDelegate, RunnerTests, Flutter, Testing, UIKit

### Community 23 - "Community 23"
Cohesion: 0.11
Nodes (17): driver-class-name, password, url, username, health, web, include, show-details (+9 more)

### Community 24 - "Community 24"
Cohesion: 0.11
Nodes (17): dependencies, cupertino_icons, flutter, material_ui, description, dev_dependencies, flutter_lints, flutter_test (+9 more)

### Community 25 - "Community 25"
Cohesion: 0.18
Nodes (18): runs-on, steps, timeout-minutes, steps, steps, steps, GH_TOKEN, GITHUB_TOKEN (+10 more)

### Community 26 - "Community 26"
Cohesion: 0.26
Nodes (3): AuthController, EmailRequest, Refresh

### Community 27 - "Community 27"
Cohesion: 0.17
Nodes (3): FinzApplicationTests, PostgresSchemaTests, ModularityTests

### Community 28 - "Community 28"
Cohesion: 0.16
Nodes (5): AuthDtos, Login, Register, Reset, Verify

### Community 29 - "Community 29"
Cohesion: 0.14
Nodes (14): concurrency, cancel-in-progress, group, release, name, permissions, contents, concurrency (+6 more)

### Community 30 - "Community 30"
Cohesion: 0.15
Nodes (10): Closing checks, Design and approaches, Global constraints, PostgreSQL and Identity implementation plan — issues 2, 5, 6, Review focus, Task 1: PostgreSQL baseline, Task 2: Registration and verification, Task 3: Sessions (+2 more)

### Community 31 - "Community 31"
Cohesion: 0.15
Nodes (13): with, cache, cache-dependency-path, channel, distribution, fetch-depth, flutter-version, include-hidden-files (+5 more)

### Community 33 - "Community 33"
Cohesion: 0.17
Nodes (12): access-ttl, admin-bootstrap-enabled, admin-email, admin-password, issuer, jwt-secret, mail-from, refresh-ttl (+4 more)

### Community 34 - "Community 34"
Cohesion: 0.18
Nodes (11): health, web, include, mail, show-details, enabled, management, endpoint (+3 more)

### Community 35 - "Community 35"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 36 - "Community 36"
Cohesion: 0.20
Nodes (9): Acceptance checklist, Design and constraints, Execution ledger, Graphify and source evidence, Issue 74 implementation plan, Risks and verification, Task 1: Docker and template, Task 2: CI and release (+1 more)

### Community 39 - "Community 39"
Cohesion: 0.20
Nodes (10): env, runs-on, timeout-minutes, COMPOSE_PROJECT_NAME, JWT_SECRET, POSTGRES_DB, POSTGRES_PASSWORD, POSTGRES_USER (+2 more)

### Community 43 - "Community 43"
Cohesion: 0.33
Nodes (4): IdentityStore, Challenge, ResetChallenge, Session

### Community 44 - "Community 44"
Cohesion: 0.22
Nodes (9): name, fail-on-unknown-properties, clean-disabled, enabled, deserialization, spring, application, flyway (+1 more)

### Community 45 - "Community 45"
Cohesion: 0.22
Nodes (8): jwt-secret, password, url, username, finz, auth, spring, datasource

### Community 46 - "Community 46"
Cohesion: 0.22
Nodes (8): Bằng chứng kiểm thử, Danh sách kiểm tra dành cho người review, Issue liên quan, Migration và cấu hình, Phạm vi, Rủi ro và phương án khôi phục, Tóm tắt, Ảnh chụp màn hình

### Community 47 - "Community 47"
Cohesion: 0.22
Nodes (9): if, needs, runs-on, timeout-minutes, jobs, checks, tooling, runs-on (+1 more)

### Community 48 - "Community 48"
Cohesion: 0.25
Nodes (7): Approaches, Bổ sung đối chiếu dependency P31, Global Constraints, Profile và onboarding cố định — Implementation Plan, Review Focus, Task 1: API và lưu hồ sơ, Task 2: Hợp đồng, review và công bố

### Community 50 - "Community 50"
Cohesion: 0.25
Nodes (8): runs-on, services, timeout-minutes, api, image, options, ports, postgres

### Community 51 - "Community 51"
Cohesion: 0.29
Nodes (6): BE-13 — Khôi phục mật khẩu, Global Constraints, PR #79 conflict repair — 2026-12-30, Review Focus, Task 1: Reset flow, Task 2: Abuse/concurrency/regressions + docs

### Community 52 - "Community 52"
Cohesion: 0.29
Nodes (6): Global Constraints, Issue #27 — Admin users and audit, Review Focus, Task 1: HTTP integration RED, Task 2: Implement and GREEN, Task 3: Contract, docs and final validation

### Community 53 - "Community 53"
Cohesion: 0.29
Nodes (6): BE-02 — Kế hoạch hợp đồng API, Completion, Global Constraints, Review Focus, Task 1: Lỗi HTTP và correlation, Task 2: Phân trang và hợp đồng OpenAPI

### Community 54 - "Community 54"
Cohesion: 0.29
Nodes (6): 1. Read and claim, 2. Inspect architecture and plan, 3. Implement, validate, review, 4. Publish and follow CI, Authorization and method, FINZ shared engineering workflow

### Community 55 - "Community 55"
Cohesion: 0.29
Nodes (7): properties, [mail.smtp.auth], [mail.smtp.connectiontimeout], [mail.smtp.starttls.enable], [mail.smtp.starttls.required], [mail.smtp.timeout], [mail.smtp.writetimeout]

### Community 56 - "Community 56"
Cohesion: 0.33
Nodes (5): Acceptance checklist, FE-01 — Kế hoạch admin shell và shared API client, Global Constraints, Review Focus, Tasks

### Community 57 - "Community 57"
Cohesion: 0.33
Nodes (5): plugins, rules, react/only-export-components, react/rules-of-hooks, $schema

### Community 58 - "Community 58"
Cohesion: 0.33
Nodes (5): allowed-origins, finz, cors, server, port

### Community 59 - "Community 59"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 62 - "Community 62"
Cohesion: 0.40
Nodes (5): driver-class-name, password, url, username, datasource

### Community 63 - "Community 63"
Cohesion: 0.40
Nodes (5): host, password, port, username, mail

### Community 65 - "Community 65"
Cohesion: 0.40
Nodes (4): App liên quan, Cách tái hiện, Hiện tượng, Kết quả mong đợi

### Community 66 - "Community 66"
Cohesion: 0.40
Nodes (4): Cách kiểm tra, Mục tiêu, Phạm vi, Việc cần làm

### Community 67 - "Community 67"
Cohesion: 0.40
Nodes (5): on, pull_request, push, branches, branches

### Community 68 - "Community 68"
Cohesion: 0.50
Nodes (3): Commit / PR sequencing without a circular SHA, Evidence conventions, Language

### Community 69 - "Community 69"
Cohesion: 0.50
Nodes (3): Chạy local, FinZ Admin, Kiểm tra

### Community 70 - "Community 70"
Cohesion: 0.50
Nodes (3): Chạy, FinZ API, Test

### Community 71 - "Community 71"
Cohesion: 0.50
Nodes (4): ddl-auto, hibernate, open-in-view, jpa

### Community 73 - "Community 73"
Cohesion: 0.50
Nodes (4): mobile, runs-on, steps, timeout-minutes

## Knowledge Gaps
- **311 isolated node(s):** `KIND_BY_STATUS`, `DATA`, `mockResources`, `PAGES`, `client` (+306 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 482 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **43 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `IdentityService` connect `Community 13` to `Community 11`, `Community 43`, `Community 14`, `Community 49`, `Community 28`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **What connects `KIND_BY_STATUS`, `DATA`, `mockResources` to the rest of the system?**
  _311 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.12692307692307692 - nodes in this community are weakly interconnected._
- **Why does `PasswordResetService` connect `Community 11` to `Community 43`, `Community 13`, `Community 14`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.07322068612391193 - nodes in this community are weakly interconnected._
- **Why does `IdentityStore` connect `Community 43` to `Community 42`, `Community 13`, `Community 14`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **Should `Community 2` be split into smaller, more focused modules?**
  _Cohesion score 0.07756813417190776 - nodes in this community are weakly interconnected._