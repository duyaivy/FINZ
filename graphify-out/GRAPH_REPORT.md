# Graph Report - ai-issue-94-mb-ui-04-p0-mock-th-nh-t-ch-xp-huy-hi-u-v-x-p-h-ng  (2027-01-02)

## Corpus Check
- cluster-only mode — file stats not available

## Summary
- 2268 nodes · 3764 edges · 165 communities (124 shown, 41 thin omitted)
- Extraction: 97% EXTRACTED · 3% INFERRED · 0% AMBIGUOUS · INFERRED: 96 edges (avg confidence: 0.86)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `b1289bb0`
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
- Community 132
- Community 133
- Community 134
- Community 135
- Community 136
- Community 137
- Community 138
- Community 139
- Community 140
- Community 141
- Community 142
- Community 143
- Community 144
- Community 145
- Community 147
- Community 148
- Community 164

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
10. `environment` - 17 edges

## Surprising Connections (you probably didn't know these)
- `PostgreSQL schema` --references--> `LearningMigrationSafetyTests`  [INFERRED]
  docs/database/README.md → apps/api/src/test/java/com/finz/identity/LearningMigrationSafetyTests.java
- `PR #78 conflict repair — 2026-12-30` --references--> `ApiErrors`  [INFERRED]
  .ai/plans/issue-10.md → apps/api/src/main/java/com/finz/shared/api/ApiErrors.java
- `Validation` --references--> `AdminUsersIntegrationTests`  [INFERRED]
  docs/api/admin-users.md → apps/api/src/test/java/com/finz/admin/AdminUsersIntegrationTests.java
- `Validation` --references--> `ModularityTests`  [INFERRED]
  docs/api/admin-users.md → apps/api/src/test/java/com/finz/ModularityTests.java
- `Hợp đồng REST API` --references--> `PageRequest`  [INFERRED]
  docs/api/contract.md → apps/api/src/main/java/com/finz/shared/api/PageRequest.java

## Import Cycles
- None detected.

## Communities (165 total, 41 thin omitted)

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
Cohesion: 0.12
Nodes (5): AdminUsersIntegrationTests, Account, Reply, OnboardingIntegrationTests, Reply

### Community 5 - "Community 5"
Cohesion: 0.04
Nodes (45): accessToken, accountId, answers, busy, choose, _client, close, code (+37 more)

### Community 6 - "Community 6"
Cohesion: 0.10
Nodes (13): AdminHealthController, CatalogHealthController, IdentityHealthController, LearningHealthController, PersonalizationHealthController, ApiHealthController, ModuleHealthResponse, SimulationHealthController (+5 more)

### Community 7 - "Community 7"
Cohesion: 0.05
Nodes (37): HiveLobby, assets, autofocus, background, build, canvas, child, colors (+29 more)

### Community 8 - "Community 8"
Cohesion: 0.05
Nodes (38): _badgeDetailKey, _bodyInk, build, _buildBadgesCard, _buildBadgeTile, _buildContinueButton, _buildHeader, _buildHero (+30 more)

### Community 9 - "Community 9"
Cohesion: 0.07
Nodes (14): Acceptance checklist, FE-01 — Kế hoạch admin shell và shared API client, Global Constraints, Review Focus, Tasks, AdminUsersController, ChangeStatus, AdminUsersService (+6 more)

### Community 10 - "Community 10"
Cohesion: 0.08
Nodes (19): ApiException, ApiFailure, main, main, main, clear, client, failAfterWrite (+11 more)

### Community 11 - "Community 11"
Cohesion: 0.05
Nodes (38): build, depends_on, environment, ports, postgres, ADMIN_BOOTSTRAP_ENABLED, ADMIN_EMAIL, ADMIN_PASSWORD (+30 more)

### Community 12 - "Community 12"
Cohesion: 0.08
Nodes (17): binding, main, binding, main, main, binding, main, build (+9 more)

### Community 13 - "Community 13"
Cohesion: 0.12
Nodes (6): AccessTokens, AdminBootstrap, AuthProperties, PasswordResetService, VerificationMail, AdminBootstrapTests

### Community 14 - "Community 14"
Cohesion: 0.08
Nodes (24): binding, main, HiveStore, key, MemoryHiveStore, PreferencesHiveStore, read, value (+16 more)

### Community 15 - "Community 15"
Cohesion: 0.06
Nodes (31): amount, amounts, bag, bill, book, build, button, c (+23 more)

### Community 16 - "Community 16"
Cohesion: 0.12
Nodes (8): AuthController, AuthDtos, EmailRequest, Login, Refresh, Register, Reset, Verify

### Community 17 - "Community 17"
Cohesion: 0.06
Nodes (28): active, animation, atlas, build, child, color, controller, createState (+20 more)

### Community 18 - "Community 18"
Cohesion: 0.08
Nodes (19): @semantic-release/commit-analyzer, @semantic-release/core, @semantic-release/github, @semantic-release/release-notes-generator, devDependencies, @semantic-release/commit-analyzer@14.0.0, @semantic-release/core@1.0.0, @semantic-release/github@13.0.2 (+11 more)

### Community 20 - "Community 20"
Cohesion: 0.07
Nodes (28): build, controller, createState, data, didUpdateWidget, dispose, HiveMap, _hotspot (+20 more)

### Community 21 - "Community 21"
Cohesion: 0.07
Nodes (27): _answerLabel, authController, build, _changed, _completed, connection, connectionError, controller (+19 more)

### Community 22 - "Community 22"
Cohesion: 0.07
Nodes (28): AchievementBadge, AchievementsData, AchievementsRepository, badges, calculateXp, detail, firstCorrect, firstXp (+20 more)

### Community 23 - "Community 23"
Cohesion: 0.07
Nodes (28): dependencies, cupertino_icons, flutter, flutter_secure_storage, http, image_picker, material_ui, shared_preferences (+20 more)

### Community 24 - "Community 24"
Cohesion: 0.07
Nodes (25): api, busy, _clear, dispose, _disposed, _epoch, error, initialized (+17 more)

### Community 25 - "Community 25"
Cohesion: 0.08
Nodes (15): build, createState, DemoShell, _DemoShellState, dispose, hive, hiveController, homeRevision (+7 more)

### Community 26 - "Community 26"
Cohesion: 0.21
Nodes (24): "admin_audit_logs", "auth_challenges", "auth_sessions", "budget_periods", "device_tokens", "lesson_progress", "lessons", "notifications" (+16 more)

### Community 27 - "Community 27"
Cohesion: 0.08
Nodes (21): build, c, clearFields, createState, dispose, error, explanation, field (+13 more)

### Community 28 - "Community 28"
Cohesion: 0.21
Nodes (24): "admin_audit_logs", "auth_challenges", "auth_sessions", "budget_periods", "device_tokens", "lesson_progress", "lessons", "notifications" (+16 more)

### Community 29 - "Community 29"
Cohesion: 0.09
Nodes (16): ApiClient, close, code, config, correlationId, fields, _http, message (+8 more)

### Community 30 - "Community 30"
Cohesion: 0.09
Nodes (19): _after, chooseImage, consent, dispose, _errors, _generation, _image, imageAllowed (+11 more)

### Community 31 - "Community 31"
Cohesion: 0.09
Nodes (14): completeOnboarding, ensureVisible, pumpAndSettle, tap, tapOnboarding, calls, main, next (+6 more)

### Community 32 - "Community 32"
Cohesion: 0.13
Nodes (20): dependencies, react-dom@^19.3.1, devDependencies, jsdom@31.3.0, oxlint@^1.98.0, @types/react@^19.3.4, @types/react-dom@^19.3.0, vite@^8.4.5 (+12 more)

### Community 33 - "Community 33"
Cohesion: 0.10
Nodes (11): Shared local knowledge graph, build, createSession, createState, demo, dispose, initialRoute, initState (+3 more)

### Community 34 - "Community 34"
Cohesion: 0.18
Nodes (14): react@^19.3.1, App(), currentPath(), navigate(), PAGES, subscribeLocation(), AppShell(), loginMessage() (+6 more)

### Community 35 - "Community 35"
Cohesion: 0.14
Nodes (5): AdminAccountService, IdentityStore, Challenge, ResetChallenge, Session

### Community 36 - "Community 36"
Cohesion: 0.10
Nodes (18): build, close, _coin, createState, dispose, initState, LearningHome, _LearningHomeState (+10 more)

### Community 37 - "Community 37"
Cohesion: 0.26
Nodes (3): Tokens, IdentityService, User

### Community 38 - "Community 38"
Cohesion: 0.12
Nodes (6): AppDelegate, SceneDelegate, RunnerTests, Flutter, Testing, UIKit

### Community 39 - "Community 39"
Cohesion: 0.19
Nodes (12): correlationId(), createApiClient(), request(), assertCurrentSession(), joinUrl(), ApiClientError, errorKind(), KIND_BY_STATUS (+4 more)

### Community 40 - "Community 40"
Cohesion: 0.23
Nodes (3): OnboardingService, Profile, ApiFailure

### Community 41 - "Community 41"
Cohesion: 0.11
Nodes (14): SessionController, HiveController, SpendingController, OnboardingController, AuthPage, _AuthPageState, build, createState (+6 more)

### Community 43 - "Community 43"
Cohesion: 0.11
Nodes (17): driver-class-name, password, url, username, health, web, include, show-details (+9 more)

### Community 44 - "Community 44"
Cohesion: 0.12
Nodes (14): amount, caution, check, hasImage, message, MockSpendingRepository, _moneyPattern, parseMoney (+6 more)

### Community 45 - "Community 45"
Cohesion: 0.12
Nodes (14): build, _checkHealth, _checking, content, createState, featureFlags, _health, HomePage (+6 more)

### Community 46 - "Community 46"
Cohesion: 0.18
Nodes (18): runs-on, steps, timeout-minutes, steps, steps, steps, GH_TOKEN, GITHUB_TOKEN (+10 more)

### Community 47 - "Community 47"
Cohesion: 0.12
Nodes (13): accessToken, clear, expiresIn, fromJson, _key, read, refreshToken, _storage (+5 more)

### Community 48 - "Community 48"
Cohesion: 0.12
Nodes (13): action, caption, DemoLesson, DemoRepository, description, displayName, lessons, MockDemoRepository (+5 more)

### Community 49 - "Community 49"
Cohesion: 0.21
Nodes (8): coolify(), gh(), main(), verify_application(), verify_ci(), verify_environment(), verify_release_sha(), verify_url()

### Community 50 - "Community 50"
Cohesion: 0.13
Nodes (14): LearningSnapshot, completeAnswers, data, DelayedSaveApi, failure, load, main, MemoryApi (+6 more)

### Community 51 - "Community 51"
Cohesion: 0.16
Nodes (6): OnboardingController, OnboardingDtos, FeatureFlags, Save, Snapshot, Module backend

### Community 52 - "Community 52"
Cohesion: 0.12
Nodes (13): AuthenticatedSession, build, DraftConfirmApi, ensureVisible, finder, main, pump, pumpAndSettle (+5 more)

### Community 53 - "Community 53"
Cohesion: 0.14
Nodes (14): concurrency, cancel-in-progress, group, release, name, permissions, contents, concurrency (+6 more)

### Community 55 - "Community 55"
Cohesion: 0.25
Nodes (7): DATA, listMock(), mockResources, normalizePageRequest(), pageCountLabel(), toPage(), Pagination()

### Community 56 - "Community 56"
Cohesion: 0.13
Nodes (12): _access, _answers, _completed, _familyTokens, _generation, _learning, MockApiClient, _refresh (+4 more)

### Community 57 - "Community 57"
Cohesion: 0.13
Nodes (11): _HexPainter, _SpritePainter, _LearningTrail, build, color, FinzDesignInk, index, _NavigationPainter (+3 more)

### Community 58 - "Community 58"
Cohesion: 0.14
Nodes (11): auth, AuthenticatedLearnerHome, _AuthenticatedLearnerHomeState, boundary, build, createState, load, repository (+3 more)

### Community 59 - "Community 59"
Cohesion: 0.16
Nodes (15): steps, APPROVED_SHA, COOLIFY_APPLICATION_UUID, COOLIFY_TOKEN, COOLIFY_URL, GH_TOKEN, RELEASE_TAG, steps (+7 more)

### Community 60 - "Community 60"
Cohesion: 0.24
Nodes (3): LearningOverview, Progress, State

### Community 61 - "Community 61"
Cohesion: 0.15
Nodes (10): Closing checks, Design and approaches, Global constraints, PostgreSQL and Identity implementation plan — issues 2, 5, 6, Review focus, Task 1: PostgreSQL baseline, Task 2: Registration and verification, Task 3: Sessions (+2 more)

### Community 62 - "Community 62"
Cohesion: 0.35
Nodes (8): userMessage(), auth, StatusPanel(), apiBaseUrl, useMock, DashboardPage(), LIVE_PATH, ResourceListPage()

### Community 63 - "Community 63"
Cohesion: 0.24
Nodes (3): FinzApplicationTests, DemoSeedTests, PostgresSchemaTests

### Community 64 - "Community 64"
Cohesion: 0.22
Nodes (10): AchievementsScreen, _AchievementsScreenState, BeeSprite, _BeeSpriteState, _FloatArt, _FloatArtState, HiveScene, _HiveSceneState (+2 more)

### Community 65 - "Community 65"
Cohesion: 0.15
Nodes (13): with, cache, cache-dependency-path, channel, distribution, fetch-depth, flutter-version, include-hidden-files (+5 more)

### Community 67 - "Community 67"
Cohesion: 0.17
Nodes (12): access-ttl, admin-bootstrap-enabled, admin-email, admin-password, issuer, jwt-secret, mail-from, refresh-ttl (+4 more)

### Community 69 - "Community 69"
Cohesion: 0.18
Nodes (11): health, web, include, mail, show-details, enabled, management, endpoint (+3 more)

### Community 70 - "Community 70"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 71 - "Community 71"
Cohesion: 0.18
Nodes (11): Audit API mẫu so với OpenAPI/source hiện tại, Bằng chứng và ma trận kiểm thử, Dedup, thứ tự và ranh giới giao dịch, Khóa, FK, check, revision và index đề xuất, Kế hoạch migration/backfill tương thích, Learner Profile và phân phase, Mapping schema hiện có sang mô hình 0.5, Quyết định BE/PO còn mở (+3 more)

### Community 72 - "Community 72"
Cohesion: 0.20
Nodes (9): Acceptance checklist, Admin authentication implementation plan — Issue #17, Global Constraints, Nhật ký, Review Focus, Task 1: Session/controller và shared client, Task 2: Login UI và guard, Task 3: Evidence, kiểm chứng và graph (+1 more)

### Community 73 - "Community 73"
Cohesion: 0.20
Nodes (9): Checklist nghiệm thu, Issue #52 — onboarding và hồ sơ người học, Kết quả thực thi, Phạm vi và quyết định, Rủi ro/review focus, Task 1: Model, session, HTTP và bộ điều khiển, Task 2: Flow có thể mở từ shell, Task 3: Kiểm chứng và bàn giao (+1 more)

### Community 74 - "Community 74"
Cohesion: 0.20
Nodes (9): Acceptance checklist, Design and constraints, Execution ledger, Graphify and source evidence, Issue 74 implementation plan, Risks and verification, Task 1: Docker and template, Task 2: CI and release (+1 more)

### Community 75 - "Community 75"
Cohesion: 0.53
Nodes (10): createAuthController(), accept(), clear(), login(), post(), publish(), refresh(), revoke() (+2 more)

### Community 77 - "Community 77"
Cohesion: 0.22
Nodes (8): name, NativeReceiptPicker, path, pick, ReceiptImage, ReceiptPicker, PendingPicker, WidgetReceiptPicker

### Community 78 - "Community 78"
Cohesion: 0.20
Nodes (4): integrationDriver, main, main, maps

### Community 79 - "Community 79"
Cohesion: 0.20
Nodes (10): env, runs-on, timeout-minutes, COMPOSE_PROJECT_NAME, JWT_SECRET, POSTGRES_DB, POSTGRES_PASSWORD, POSTGRES_USER (+2 more)

### Community 80 - "Community 80"
Cohesion: 0.22
Nodes (8): Issue #21 — Flutter shell, networking và secure session, Rủi ro và regression, Task 1: Baseline và RED, Task 2: GREEN networking/session, Task 3: Shell và platform, Task 4: Validation và review, Tiến độ bàn giao, Yêu cầu và thiết kế

### Community 83 - "Community 83"
Cohesion: 0.22
Nodes (9): name, fail-on-unknown-properties, clean-disabled, enabled, deserialization, spring, application, flyway (+1 more)

### Community 84 - "Community 84"
Cohesion: 0.22
Nodes (8): jwt-secret, password, url, username, finz, auth, spring, datasource

### Community 85 - "Community 85"
Cohesion: 0.22
Nodes (8): Bằng chứng kiểm thử, Danh sách kiểm tra dành cho người review, Issue liên quan, Migration và cấu hình, Phạm vi, Rủi ro và phương án khôi phục, Tóm tắt, Ảnh chụp màn hình

### Community 86 - "Community 86"
Cohesion: 0.22
Nodes (9): if, needs, runs-on, timeout-minutes, jobs, checks, tooling, runs-on (+1 more)

### Community 87 - "Community 87"
Cohesion: 0.22
Nodes (8): concurrency, cancel-in-progress, group, jobs, name, permissions, actions, contents

### Community 88 - "Community 88"
Cohesion: 0.25
Nodes (7): Approaches, Bổ sung đối chiếu dependency P31, Global Constraints, Profile và onboarding cố định — Implementation Plan, Review Focus, Task 1: API và lưu hồ sơ, Task 2: Hợp đồng, review và công bố

### Community 89 - "Community 89"
Cohesion: 0.25
Nodes (7): Authenticate locally, Daily use, FINZ local AI workflow onboarding, Generate and validate, Install and discover skills, Prerequisites, Validate each agent independently

### Community 91 - "Community 91"
Cohesion: 0.25
Nodes (8): runs-on, services, timeout-minutes, api, image, options, ports, postgres

### Community 92 - "Community 92"
Cohesion: 0.25
Nodes (8): AI engineering workflow, Chạy local, Cấu trúc, Docker, CI, release và Coolify, FINZ, Git, Kiểm tra nhanh, Yêu cầu máy

### Community 93 - "Community 93"
Cohesion: 0.29
Nodes (6): BE-13 — Khôi phục mật khẩu, Global Constraints, PR #79 conflict repair — 2026-12-30, Review Focus, Task 1: Reset flow, Task 2: Abuse/concurrency/regressions + docs

### Community 94 - "Community 94"
Cohesion: 0.29
Nodes (6): Global Constraints, Issue #27 — Admin users and audit, Review Focus, Task 1: HTTP integration RED, Task 2: Implement and GREEN, Task 3: Contract, docs and final validation

### Community 95 - "Community 95"
Cohesion: 0.29
Nodes (6): BE-02 — Kế hoạch hợp đồng API, Completion, Global Constraints, Review Focus, Task 1: Lỗi HTTP và correlation, Task 2: Phân trang và hợp đồng OpenAPI

### Community 96 - "Community 96"
Cohesion: 0.29
Nodes (6): Design and approaches, Goal and acceptance checklist, Issue #81 — Learning v0.5 schema audit plan, Review focus, Tasks, Validation command plan

### Community 97 - "Community 97"
Cohesion: 0.29
Nodes (6): 1. Read and claim, 2. Inspect architecture and plan, 3. Implement, validate, review, 4. Publish and follow CI, Authorization and method, FINZ shared engineering workflow

### Community 98 - "Community 98"
Cohesion: 0.33
Nodes (3): dom, json(), render()

### Community 99 - "Community 99"
Cohesion: 0.29
Nodes (7): properties, [mail.smtp.auth], [mail.smtp.connectiontimeout], [mail.smtp.starttls.enable], [mail.smtp.starttls.required], [mail.smtp.timeout], [mail.smtp.writetimeout]

### Community 100 - "Community 100"
Cohesion: 0.29
Nodes (7): release_tag, on, workflow_dispatch, description, required, type, inputs

### Community 101 - "Community 101"
Cohesion: 0.33
Nodes (5): Graphify và baseline, Issue #91 — Native demo shell and Home/Learning, Review focus, Thực hiện, Tiêu chí nghiệm thu

### Community 102 - "Community 102"
Cohesion: 0.33
Nodes (5): plugins, rules, react/only-export-components, react/rules-of-hooks, $schema

### Community 103 - "Community 103"
Cohesion: 0.33
Nodes (6): scripts, build, dev, lint, preview, test

### Community 104 - "Community 104"
Cohesion: 0.67
Nodes (4): FilterForm(), handleSubmit(), fieldMessage(), validateFilter()

### Community 105 - "Community 105"
Cohesion: 0.47
Nodes (4): admin, json(), pair(), server()

### Community 106 - "Community 106"
Cohesion: 0.33
Nodes (5): allowed-origins, finz, cors, server, port

### Community 107 - "Community 107"
Cohesion: 0.33
Nodes (5): analyzer, exclude, include, linter, rules

### Community 108 - "Community 108"
Cohesion: 0.33
Nodes (5): Danh sách assets, FinZ prototype → Flutter native, Smart Spending (#93), Tổ Ong (#92), Đối chiếu giao diện

### Community 109 - "Community 109"
Cohesion: 0.33
Nodes (6): environment, name, needs, runs-on, timeout-minutes, deploy

### Community 110 - "Community 110"
Cohesion: 0.33
Nodes (6): preflight, sha, if, outputs, runs-on, timeout-minutes

### Community 111 - "Community 111"
Cohesion: 0.40
Nodes (4): FINZ agent entry point, graphify, graphify, Language conventions

### Community 112 - "Community 112"
Cohesion: 0.40
Nodes (4): Checklist nghiệm thu, Kế hoạch Issue #94 — MB-UI-04: Thành tích, XP, huy hiệu và xếp hạng, Nguồn chuẩn & nhánh nền, Thiết kế tối thiểu & tệp thay đổi

### Community 113 - "Community 113"
Cohesion: 0.40
Nodes (4): Chạy local, FinZ Admin, Kiểm tra, Đăng nhập quản trị

### Community 115 - "Community 115"
Cohesion: 0.40
Nodes (5): driver-class-name, password, url, username, datasource

### Community 116 - "Community 116"
Cohesion: 0.40
Nodes (5): host, password, port, username, mail

### Community 118 - "Community 118"
Cohesion: 0.40
Nodes (5): MemoryTokenStore, SecureTokenStore, TokenStore, AppliedWriteFailureStore, FailingClearStore

### Community 119 - "Community 119"
Cohesion: 0.40
Nodes (5): Chạy với API dev, FinZ Mobile, Kiểm tra, Onboarding và hồ sơ, Phiên và bảo mật

### Community 120 - "Community 120"
Cohesion: 0.40
Nodes (3): before, main, repo

### Community 121 - "Community 121"
Cohesion: 0.40
Nodes (4): Admin user management, List users, Suspend/reactivate, Validation

### Community 122 - "Community 122"
Cohesion: 0.40
Nodes (5): Admin bootstrap and configuration, Authentication API — issues #5 and #6, Khôi phục mật khẩu — issue #14, Manual API flow, SMTP configuration

### Community 124 - "Community 124"
Cohesion: 0.40
Nodes (4): App liên quan, Cách tái hiện, Hiện tượng, Kết quả mong đợi

### Community 125 - "Community 125"
Cohesion: 0.40
Nodes (4): Cách kiểm tra, Mục tiêu, Phạm vi, Việc cần làm

### Community 126 - "Community 126"
Cohesion: 0.40
Nodes (5): on, pull_request, push, branches, branches

### Community 127 - "Community 127"
Cohesion: 0.50
Nodes (3): Checklist và các bước, Issue #92 — Tổ Ong lobby và gameplay native, Review focus

### Community 128 - "Community 128"
Cohesion: 0.50
Nodes (3): Issue #93 — Smart Spending trước/sau chi, Review focus, Thực hiện và tiêu chí

### Community 129 - "Community 129"
Cohesion: 0.50
Nodes (3): Commit / PR sequencing without a circular SHA, Evidence conventions, Language

### Community 130 - "Community 130"
Cohesion: 0.50
Nodes (3): Chạy, FinZ API, Test

### Community 131 - "Community 131"
Cohesion: 0.50
Nodes (4): ddl-auto, hibernate, open-in-view, jpa

### Community 132 - "Community 132"
Cohesion: 0.50
Nodes (4): Cổng mặc định, Kiến trúc FinZ, Modular monolith, Tổng quan

### Community 133 - "Community 133"
Cohesion: 0.50
Nodes (4): CI and semantic releases, Coolify production setup (human administrator), Local containers, CI, releases and Coolify, Local development

### Community 134 - "Community 134"
Cohesion: 0.50
Nodes (4): mobile, runs-on, steps, timeout-minutes

### Community 137 - "Community 137"
Cohesion: 0.67
Nodes (3): HttpLearningRepository, LearningRepository, SessionLearningRepository

## Knowledge Gaps
- **960 isolated node(s):** `Global Constraints`, `Task 1: Method/ownership authorization`, `Task 2: CORS và regression`, `main`, `main` (+955 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 1201 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **41 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `ApiError` connect `Community 1` to `Community 42`?**
  _High betweenness centrality (0.000) - this node is a cross-community bridge._
- **What connects `Global Constraints`, `Task 1: Method/ownership authorization`, `Task 2: CORS và regression` to the rest of the system?**
  _960 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Community 0` be split into smaller, more focused modules?**
  _Cohesion score 0.10426179604261795 - nodes in this community are weakly interconnected._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.07756813417190776 - nodes in this community are weakly interconnected._
- **Should `Community 2` be split into smaller, more focused modules?**
  _Cohesion score 0.07315233785822021 - nodes in this community are weakly interconnected._
- **Should `Community 3` be split into smaller, more focused modules?**
  _Cohesion score 0.04081632653061224 - nodes in this community are weakly interconnected._
- **Should `Community 4` be split into smaller, more focused modules?**
  _Cohesion score 0.12303422756706753 - nodes in this community are weakly interconnected._