# Graph Report - ai-issue-92-mb-ui-02-p0-mock-t-ong-lobby-v-gameplay-native  (2027-01-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 2069 nodes · 3506 edges · 151 communities (109 shown, 42 thin omitted)
- Extraction: 97% EXTRACTED · 3% INFERRED · 0% AMBIGUOUS · INFERRED: 96 edges (avg confidence: 0.86)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `96c38fd5`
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
- Community 67
- Community 68
- Community 69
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
- Community 84
- Community 85
- Community 86
- Community 87
- Community 88
- Community 89
- Community 90
- Community 91
- Community 92
- Community 93
- Community 94
- Community 95
- Community 96
- Community 97
- Community 98
- Community 99
- Community 100
- Community 101
- Community 102
- Community 103
- Community 104
- Community 105
- Community 106
- Community 107
- Community 108
- Community 109
- Community 110
- Community 111
- Community 112
- Community 113
- Community 114
- Community 115
- Community 116
- Community 117
- Community 118
- Community 119
- Community 120
- Community 121
- Community 122
- Community 123
- Community 124
- Community 125
- Community 126
- Community 127
- Community 128
- Community 129
- Community 130
- Community 131
- Community 133
- Community 134
- Community 150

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
- `Nguồn thực tế và giới hạn` --references--> `LearningHealthController`  [INFERRED]
  docs/database/learning-v0.5-audit.md → apps/api/src/main/java/com/finz/learning/api/LearningHealthController.java
- `PostgreSQL schema` --references--> `LearningMigrationSafetyTests`  [INFERRED]
  docs/database/README.md → apps/api/src/test/java/com/finz/identity/LearningMigrationSafetyTests.java
- `PR #78 conflict repair — 2026-12-30` --references--> `ApiErrors`  [INFERRED]
  .ai/plans/issue-10.md → apps/api/src/main/java/com/finz/shared/api/ApiErrors.java
- `Validation` --references--> `AdminUsersIntegrationTests`  [INFERRED]
  docs/api/admin-users.md → apps/api/src/test/java/com/finz/admin/AdminUsersIntegrationTests.java
- `Validation` --references--> `ModularityTests`  [INFERRED]
  docs/api/admin-users.md → apps/api/src/test/java/com/finz/ModularityTests.java

## Import Cycles
- None detected.

## Communities (151 total, 42 thin omitted)

### Community 0 - "Community 0"
Cohesion: 0.10
Nodes (5): AuthIntegrationTests, AuthorizationProbe, CapturingMail, MailConfig, Reply

### Community 1 - "Community 1"
Cohesion: 0.08
Nodes (10): BE-05 — Role và ownership, Global Constraints, PR #78 conflict repair — 2026-12-30, Review Focus, Task 1: Method/ownership authorization, Task 2: CORS và regression, ApiError, FieldError (+2 more)

### Community 2 - "Community 2"
Cohesion: 0.07
Nodes (6): CorrelationConfig, CorsConfig, WebMvcConfigurer, LearningMigrationSafetyTests, ModularityTests, CorsConfigTests

### Community 3 - "Community 3"
Cohesion: 0.04
Nodes (46): addMilk, _changed, chooseGender, cost, day, debt, _dirtyJson, dispose (+38 more)

### Community 4 - "Community 4"
Cohesion: 0.04
Nodes (48): accessToken, accountId, answers, busy, choose, _client, close, code (+40 more)

### Community 5 - "Community 5"
Cohesion: 0.07
Nodes (14): Acceptance checklist, FE-01 — Kế hoạch admin shell và shared API client, Global Constraints, Review Focus, Tasks, AdminUsersController, ChangeStatus, AdminUsersService (+6 more)

### Community 6 - "Community 6"
Cohesion: 0.12
Nodes (11): AdminHealthController, CatalogHealthController, IdentityHealthController, LearningHealthController, PersonalizationHealthController, ApiHealthController, ModuleHealthResponse, SimulationHealthController (+3 more)

### Community 7 - "Community 7"
Cohesion: 0.10
Nodes (12): binding, main, main, main, main, open, main, main (+4 more)

### Community 8 - "Community 8"
Cohesion: 0.05
Nodes (38): build, depends_on, environment, ports, postgres, ADMIN_BOOTSTRAP_ENABLED, ADMIN_EMAIL, ADMIN_PASSWORD (+30 more)

### Community 10 - "Community 10"
Cohesion: 0.07
Nodes (24): binding, main, HiveStore, key, MemoryHiveStore, PreferencesHiveStore, read, value (+16 more)

### Community 11 - "Community 11"
Cohesion: 0.10
Nodes (9): AuthController, AuthDtos, EmailRequest, Login, Me, Refresh, Register, Reset (+1 more)

### Community 12 - "Community 12"
Cohesion: 0.06
Nodes (30): assets, autofocus, background, build, canvas, child, colors, compact (+22 more)

### Community 13 - "Community 13"
Cohesion: 0.15
Nodes (21): userMessage(), App(), currentPath(), navigate(), PAGES, subscribeLocation(), auth, AppShell() (+13 more)

### Community 14 - "Community 14"
Cohesion: 0.06
Nodes (29): active, animation, atlas, BeeSprite, _BeeSpriteState, build, child, color (+21 more)

### Community 15 - "Community 15"
Cohesion: 0.06
Nodes (29): amount, amounts, bag, bill, book, build, button, c (+21 more)

### Community 16 - "Community 16"
Cohesion: 0.08
Nodes (28): Shared local knowledge graph, dependencies, react@^19.3.1, react-dom@^19.3.1, devDependencies, jsdom@31.3.0, oxlint@^1.98.0, @types/react@^19.3.4 (+20 more)

### Community 17 - "Community 17"
Cohesion: 0.06
Nodes (28): build, controller, createState, data, didUpdateWidget, dispose, HiveMap, _hotspot (+20 more)

### Community 18 - "Community 18"
Cohesion: 0.08
Nodes (19): @semantic-release/commit-analyzer, @semantic-release/core, @semantic-release/github, @semantic-release/release-notes-generator, devDependencies, @semantic-release/commit-analyzer@14.0.0, @semantic-release/core@1.0.0, @semantic-release/github@13.0.2 (+11 more)

### Community 19 - "Community 19"
Cohesion: 0.07
Nodes (30): name, driver-class-name, password, url, username, fail-on-unknown-properties, clean-disabled, enabled (+22 more)

### Community 20 - "Community 20"
Cohesion: 0.07
Nodes (27): _answerLabel, authController, build, _changed, _completed, connection, connectionError, controller (+19 more)

### Community 21 - "Community 21"
Cohesion: 0.07
Nodes (25): api, busy, _clear, dispose, _disposed, _epoch, error, initialized (+17 more)

### Community 22 - "Community 22"
Cohesion: 0.17
Nodes (3): FinzApplicationTests, DemoSeedTests, PostgresSchemaTests

### Community 24 - "Community 24"
Cohesion: 0.07
Nodes (27): dependencies, cupertino_icons, flutter, flutter_secure_storage, http, material_ui, shared_preferences, description (+19 more)

### Community 25 - "Community 25"
Cohesion: 0.12
Nodes (5): AccessTokens, AuthProperties, PasswordResetService, TokenSecrets, VerificationMail

### Community 27 - "Community 27"
Cohesion: 0.21
Nodes (24): "admin_audit_logs", "auth_challenges", "auth_sessions", "budget_periods", "device_tokens", "lesson_progress", "lessons", "notifications" (+16 more)

### Community 28 - "Community 28"
Cohesion: 0.09
Nodes (15): build, createState, DemoShell, _DemoShellState, dispose, hive, hiveController, homeRevision (+7 more)

### Community 29 - "Community 29"
Cohesion: 0.17
Nodes (11): DATA, listMock(), mockResources, normalizePageRequest(), pageCountLabel(), toPage(), Pagination(), admin (+3 more)

### Community 30 - "Community 30"
Cohesion: 0.24
Nodes (20): "admin_audit_logs", "auth_challenges", "auth_sessions", "device_tokens", "lesson_progress", "lessons", "notifications", "questions" (+12 more)

### Community 31 - "Community 31"
Cohesion: 0.10
Nodes (18): DemoRepository, MockDemoRepository, build, close, _coin, createState, dispose, initState (+10 more)

### Community 32 - "Community 32"
Cohesion: 0.26
Nodes (3): AdminUsersIntegrationTests, Account, Reply

### Community 33 - "Community 33"
Cohesion: 0.12
Nodes (6): AppDelegate, SceneDelegate, RunnerTests, Flutter, Testing, UIKit

### Community 35 - "Community 35"
Cohesion: 0.11
Nodes (10): build, createSession, createState, demo, dispose, initialRoute, initState, main (+2 more)

### Community 36 - "Community 36"
Cohesion: 0.21
Nodes (11): correlationId(), createApiClient(), request(), assertCurrentSession(), joinUrl(), ApiClientError, errorKind(), KIND_BY_STATUS (+3 more)

### Community 37 - "Community 37"
Cohesion: 0.26
Nodes (5): OnboardingDtos, FeatureFlags, Snapshot, OnboardingService, Profile

### Community 38 - "Community 38"
Cohesion: 0.16
Nodes (6): AdminAccountService, IdentityStore, Challenge, ResetChallenge, Session, User

### Community 39 - "Community 39"
Cohesion: 0.11
Nodes (17): driver-class-name, password, url, username, health, web, include, show-details (+9 more)

### Community 40 - "Community 40"
Cohesion: 0.12
Nodes (13): SessionController, HiveController, OnboardingController, AuthPage, _AuthPageState, build, createState, dispose (+5 more)

### Community 41 - "Community 41"
Cohesion: 0.12
Nodes (14): build, _checkHealth, _checking, content, createState, featureFlags, _health, HomePage (+6 more)

### Community 42 - "Community 42"
Cohesion: 0.18
Nodes (18): runs-on, steps, timeout-minutes, steps, steps, steps, GH_TOKEN, GITHUB_TOKEN (+10 more)

### Community 43 - "Community 43"
Cohesion: 0.12
Nodes (13): accessToken, clear, expiresIn, fromJson, _key, read, refreshToken, _storage (+5 more)

### Community 44 - "Community 44"
Cohesion: 0.24
Nodes (13): createAuthController(), accept(), clear(), login(), post(), publish(), refresh(), revoke() (+5 more)

### Community 45 - "Community 45"
Cohesion: 0.21
Nodes (8): coolify(), gh(), main(), verify_application(), verify_ci(), verify_environment(), verify_release_sha(), verify_url()

### Community 47 - "Community 47"
Cohesion: 0.13
Nodes (14): LearningSnapshot, completeAnswers, data, DelayedSaveApi, failure, load, main, MemoryApi (+6 more)

### Community 48 - "Community 48"
Cohesion: 0.12
Nodes (13): Audit API mẫu so với OpenAPI/source hiện tại, Bằng chứng và ma trận kiểm thử, Dedup, thứ tự và ranh giới giao dịch, Khóa, FK, check, revision và index đề xuất, Kế hoạch migration/backfill tương thích, Learner Profile và phân phase, Mapping schema hiện có sang mô hình 0.5, Nguồn thực tế và giới hạn (+5 more)

### Community 49 - "Community 49"
Cohesion: 0.12
Nodes (13): AuthenticatedSession, build, DraftConfirmApi, ensureVisible, finder, main, pump, pumpAndSettle (+5 more)

### Community 50 - "Community 50"
Cohesion: 0.14
Nodes (14): concurrency, cancel-in-progress, group, release, name, permissions, contents, concurrency (+6 more)

### Community 51 - "Community 51"
Cohesion: 0.13
Nodes (11): ApiClient, close, code, config, correlationId, fields, _http, message (+3 more)

### Community 52 - "Community 52"
Cohesion: 0.13
Nodes (12): ApiException, ApiFailure, clear, client, failAfterWrite, failClear, jsonResponse, main (+4 more)

### Community 53 - "Community 53"
Cohesion: 0.13
Nodes (12): _access, _answers, _completed, _familyTokens, _generation, _learning, MockApiClient, _refresh (+4 more)

### Community 54 - "Community 54"
Cohesion: 0.14
Nodes (11): auth, AuthenticatedLearnerHome, _AuthenticatedLearnerHomeState, boundary, build, createState, load, repository (+3 more)

### Community 55 - "Community 55"
Cohesion: 0.16
Nodes (15): steps, APPROVED_SHA, COOLIFY_APPLICATION_UUID, COOLIFY_TOKEN, COOLIFY_URL, GH_TOKEN, RELEASE_TAG, steps (+7 more)

### Community 56 - "Community 56"
Cohesion: 0.22
Nodes (3): LearningOverview, Progress, State

### Community 57 - "Community 57"
Cohesion: 0.15
Nodes (10): Closing checks, Design and approaches, Global constraints, PostgreSQL and Identity implementation plan — issues 2, 5, 6, Review focus, Task 1: PostgreSQL baseline, Task 2: Registration and verification, Task 3: Sessions (+2 more)

### Community 58 - "Community 58"
Cohesion: 0.15
Nodes (10): action, caption, DemoLesson, description, displayName, lessons, number, progress (+2 more)

### Community 59 - "Community 59"
Cohesion: 0.15
Nodes (13): with, cache, cache-dependency-path, channel, distribution, fetch-depth, flutter-version, include-hidden-files (+5 more)

### Community 60 - "Community 60"
Cohesion: 0.17
Nodes (12): access-ttl, admin-bootstrap-enabled, admin-email, admin-password, issuer, jwt-secret, mail-from, refresh-ttl (+4 more)

### Community 61 - "Community 61"
Cohesion: 0.23
Nodes (10): HiveGame, _HiveGameState, HiveScene, _HiveSceneState, LearningHome, _LearningHomeState, FinzApp, _FinzAppState (+2 more)

### Community 62 - "Community 62"
Cohesion: 0.17
Nodes (10): HiveLobby, FinzArt, FinzCard, FinzHeader, FinzNavigationIcon, build, finzTheme, message (+2 more)

### Community 63 - "Community 63"
Cohesion: 0.18
Nodes (11): health, web, include, mail, show-details, enabled, management, endpoint (+3 more)

### Community 64 - "Community 64"
Cohesion: 0.33
Nodes (3): Hợp đồng REST API, Hồ sơ và onboarding nội bộ 0.5, PostgreSQL schema

### Community 65 - "Community 65"
Cohesion: 0.18
Nodes (4): integrationDriver, main, main, maps

### Community 66 - "Community 66"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 67 - "Community 67"
Cohesion: 0.20
Nodes (9): Acceptance checklist, Admin authentication implementation plan — Issue #17, Global Constraints, Nhật ký, Review Focus, Task 1: Session/controller và shared client, Task 2: Login UI và guard, Task 3: Evidence, kiểm chứng và graph (+1 more)

### Community 68 - "Community 68"
Cohesion: 0.20
Nodes (9): Checklist nghiệm thu, Issue #52 — onboarding và hồ sơ người học, Kết quả thực thi, Phạm vi và quyết định, Rủi ro/review focus, Task 1: Model, session, HTTP và bộ điều khiển, Task 2: Flow có thể mở từ shell, Task 3: Kiểm chứng và bàn giao (+1 more)

### Community 69 - "Community 69"
Cohesion: 0.20
Nodes (9): Acceptance checklist, Design and constraints, Execution ledger, Graphify and source evidence, Issue 74 implementation plan, Risks and verification, Task 1: Docker and template, Task 2: CI and release (+1 more)

### Community 71 - "Community 71"
Cohesion: 0.20
Nodes (7): build, color, FinzDesignInk, index, paint, shouldRepaint, value

### Community 72 - "Community 72"
Cohesion: 0.20
Nodes (10): env, runs-on, timeout-minutes, COMPOSE_PROJECT_NAME, JWT_SECRET, POSTGRES_DB, POSTGRES_PASSWORD, POSTGRES_USER (+2 more)

### Community 73 - "Community 73"
Cohesion: 0.22
Nodes (8): Issue #21 — Flutter shell, networking và secure session, Rủi ro và regression, Task 1: Baseline và RED, Task 2: GREEN networking/session, Task 3: Shell và platform, Task 4: Validation và review, Tiến độ bàn giao, Yêu cầu và thiết kế

### Community 76 - "Community 76"
Cohesion: 0.22
Nodes (8): jwt-secret, password, url, username, finz, auth, spring, datasource

### Community 77 - "Community 77"
Cohesion: 0.22
Nodes (8): Bằng chứng kiểm thử, Danh sách kiểm tra dành cho người review, Issue liên quan, Migration và cấu hình, Phạm vi, Rủi ro và phương án khôi phục, Tóm tắt, Ảnh chụp màn hình

### Community 78 - "Community 78"
Cohesion: 0.22
Nodes (9): if, needs, runs-on, timeout-minutes, jobs, checks, tooling, runs-on (+1 more)

### Community 79 - "Community 79"
Cohesion: 0.22
Nodes (8): concurrency, cancel-in-progress, group, jobs, name, permissions, actions, contents

### Community 80 - "Community 80"
Cohesion: 0.25
Nodes (7): Approaches, Bổ sung đối chiếu dependency P31, Global Constraints, Profile và onboarding cố định — Implementation Plan, Review Focus, Task 1: API và lưu hồ sơ, Task 2: Hợp đồng, review và công bố

### Community 81 - "Community 81"
Cohesion: 0.25
Nodes (7): Authenticate locally, Daily use, FINZ local AI workflow onboarding, Generate and validate, Install and discover skills, Prerequisites, Validate each agent independently

### Community 82 - "Community 82"
Cohesion: 0.25
Nodes (5): ApiConfig, baseUri, fromEnvironment, mock, timeout

### Community 83 - "Community 83"
Cohesion: 0.25
Nodes (8): runs-on, services, timeout-minutes, api, image, options, ports, postgres

### Community 84 - "Community 84"
Cohesion: 0.25
Nodes (8): AI engineering workflow, Chạy local, Cấu trúc, Docker, CI, release và Coolify, FINZ, Git, Kiểm tra nhanh, Yêu cầu máy

### Community 85 - "Community 85"
Cohesion: 0.29
Nodes (6): BE-13 — Khôi phục mật khẩu, Global Constraints, PR #79 conflict repair — 2026-12-30, Review Focus, Task 1: Reset flow, Task 2: Abuse/concurrency/regressions + docs

### Community 86 - "Community 86"
Cohesion: 0.29
Nodes (6): Global Constraints, Issue #27 — Admin users and audit, Review Focus, Task 1: HTTP integration RED, Task 2: Implement and GREEN, Task 3: Contract, docs and final validation

### Community 87 - "Community 87"
Cohesion: 0.29
Nodes (6): BE-02 — Kế hoạch hợp đồng API, Completion, Global Constraints, Review Focus, Task 1: Lỗi HTTP và correlation, Task 2: Phân trang và hợp đồng OpenAPI

### Community 88 - "Community 88"
Cohesion: 0.29
Nodes (6): Design and approaches, Goal and acceptance checklist, Issue #81 — Learning v0.5 schema audit plan, Review focus, Tasks, Validation command plan

### Community 89 - "Community 89"
Cohesion: 0.29
Nodes (6): 1. Read and claim, 2. Inspect architecture and plan, 3. Implement, validate, review, 4. Publish and follow CI, Authorization and method, FINZ shared engineering workflow

### Community 91 - "Community 91"
Cohesion: 0.29
Nodes (5): completeOnboarding, ensureVisible, pumpAndSettle, tap, tapOnboarding

### Community 92 - "Community 92"
Cohesion: 0.29
Nodes (7): release_tag, on, workflow_dispatch, description, required, type, inputs

### Community 93 - "Community 93"
Cohesion: 0.33
Nodes (5): Graphify và baseline, Issue #91 — Native demo shell and Home/Learning, Review focus, Thực hiện, Tiêu chí nghiệm thu

### Community 94 - "Community 94"
Cohesion: 0.33
Nodes (5): plugins, rules, react/only-export-components, react/rules-of-hooks, $schema

### Community 95 - "Community 95"
Cohesion: 0.67
Nodes (4): FilterForm(), handleSubmit(), fieldMessage(), validateFilter()

### Community 96 - "Community 96"
Cohesion: 0.33
Nodes (5): allowed-origins, finz, cors, server, port

### Community 97 - "Community 97"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 98 - "Community 98"
Cohesion: 0.33
Nodes (6): Chạy mock, Chạy với API dev, FinZ Mobile, Kiểm tra, Onboarding và hồ sơ, Phiên và bảo mật

### Community 99 - "Community 99"
Cohesion: 0.33
Nodes (6): environment, name, needs, runs-on, timeout-minutes, deploy

### Community 100 - "Community 100"
Cohesion: 0.33
Nodes (6): preflight, sha, if, outputs, runs-on, timeout-minutes

### Community 101 - "Community 101"
Cohesion: 0.40
Nodes (4): FINZ agent entry point, graphify, graphify, Language conventions

### Community 102 - "Community 102"
Cohesion: 0.40
Nodes (4): Chạy local, FinZ Admin, Kiểm tra, Đăng nhập quản trị

### Community 105 - "Community 105"
Cohesion: 0.40
Nodes (5): MemoryTokenStore, SecureTokenStore, TokenStore, AppliedWriteFailureStore, FailingClearStore

### Community 106 - "Community 106"
Cohesion: 0.40
Nodes (4): _HexPainter, _SpritePainter, _LearningTrail, _NavigationPainter

### Community 107 - "Community 107"
Cohesion: 0.40
Nodes (4): Admin user management, List users, Suspend/reactivate, Validation

### Community 108 - "Community 108"
Cohesion: 0.40
Nodes (5): Admin bootstrap and configuration, Authentication API — issues #5 and #6, Khôi phục mật khẩu — issue #14, Manual API flow, SMTP configuration

### Community 110 - "Community 110"
Cohesion: 0.40
Nodes (4): Danh sách assets, FinZ prototype → Flutter native, Tổ Ong (#92), Đối chiếu giao diện

### Community 111 - "Community 111"
Cohesion: 0.40
Nodes (4): App liên quan, Cách tái hiện, Hiện tượng, Kết quả mong đợi

### Community 112 - "Community 112"
Cohesion: 0.40
Nodes (4): Cách kiểm tra, Mục tiêu, Phạm vi, Việc cần làm

### Community 113 - "Community 113"
Cohesion: 0.40
Nodes (5): on, pull_request, push, branches, branches

### Community 114 - "Community 114"
Cohesion: 0.50
Nodes (3): Checklist và các bước, Issue #92 — Tổ Ong lobby và gameplay native, Review focus

### Community 115 - "Community 115"
Cohesion: 0.50
Nodes (3): Commit / PR sequencing without a circular SHA, Evidence conventions, Language

### Community 116 - "Community 116"
Cohesion: 0.50
Nodes (3): Chạy, FinZ API, Test

### Community 117 - "Community 117"
Cohesion: 0.67
Nodes (4): "budget_periods", "purchase_assessments", "purchase_checks", "spending_entries"

### Community 118 - "Community 118"
Cohesion: 0.50
Nodes (4): Cổng mặc định, Kiến trúc FinZ, Modular monolith, Tổng quan

### Community 119 - "Community 119"
Cohesion: 0.50
Nodes (4): CI and semantic releases, Coolify production setup (human administrator), Local containers, CI, releases and Coolify, Local development

### Community 120 - "Community 120"
Cohesion: 0.50
Nodes (4): mobile, runs-on, steps, timeout-minutes

## Knowledge Gaps
- **815 isolated node(s):** `Global Constraints`, `Task 1: Method/ownership authorization`, `Task 2: CORS và regression`, `binding`, `main` (+810 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1038 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **42 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `OnboardingService` connect `Community 37` to `Community 56`, `Community 22`, `Community 23`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **What connects `Global Constraints`, `Task 1: Method/ownership authorization`, `Task 2: CORS và regression` to the rest of the system?**
  _815 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.10426179604261795 - nodes in this community are weakly interconnected._
- **Why does `Module backend` connect `Community 48` to `Community 46`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.07542087542087542 - nodes in this community are weakly interconnected._
- **Should `Community 2` be split into smaller, more focused modules?**
  _Cohesion score 0.07111756168359942 - nodes in this community are weakly interconnected._
- **Should `Community 3` be split into smaller, more focused modules?**
  _Cohesion score 0.04081632653061224 - nodes in this community are weakly interconnected._