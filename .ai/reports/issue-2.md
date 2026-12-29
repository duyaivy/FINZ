# Issue #2 — PostgreSQL, Flyway và schema MVP

- URL Issue: https://github.com/duyaivy/FINZ/issues/2
- Agent / ngày: Codex / 2026-12-29
- Nhánh: `ai/issue-2-be-01-p0-sprint-1-postgresql-flyway-v-schema-mvp`
- Worktree: `.ai/worktrees/ai-issue-2-be-01-p0-sprint-1-postgresql-flyway-v-schema-mvp`
- Kết quả tổng thể: PASS — implementation, local checks và CI của code commit đã hoàn tất. Quan sát CI của evidence-head cuối cùng được ghi trong PR body theo REPORTING.md.
- Developer đã yêu cầu một nhánh cho cả #2/#5/#6; coordinator lock #2 và companion locks #5/#6 cùng worktree, không phát sinh nhánh riêng.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Đối chiếu schema chuẩn và tài liệu | PASS | SQL do developer cung cấp thay cho DBML còn thiếu; V1 khớp byte-for-byte, đủ 24 bảng nghiệp vụ. |
| Datasource env, PostgreSQL/Flyway/test profile, không ddl-auto update | PASS | application.yml/postgres profile + CI PostgreSQL 17; Hibernate validate. |
| Migration khởi tạo DB mới và chạy lại; kiểm tra PostgreSQL thực | PASS | 3 schema tests; Docker smoke tạo DB mới rồi restart. UUID/unique/FK/JSONB/timestamptz được test. |
| Seed mẫu và admin qua cấu hình an toàn | PASS | Demo profile có topic/lesson/quiz/question; bootstrap admin off mặc định, không nâng quyền user sẵn có; integration tests. |
| Không secret; tài liệu local/migration, review/test | PASS | docs/database/README.md, docs/api/auth.md; reviewer độc lập + secret-safe diff review. |

## Phân tích kiến trúc ban đầu

Java 21/Spring Boot 4.2.1 modular monolith; identity chỉ có health API, default H2, chưa có Auth UI/client. React chỉ fetch `/api/health`; Flutter là scaffold tĩnh. Đã đọc POM, manifests, application.yml, docs/architecture.md, docs/modules.md, hai client và test hiện hữu sau Graphify query. Giữ health và module boundaries, không thêm cross-module entity/repository import.

## Truy vấn Graphify và kết quả

- `graphify query "pom.xml application.properties ApiApplicationTests ModularityTests App.jsx main.dart" --graph graphify-out/graph.json --depth 1 --budget 1800` tìm manifest, application.yml, boundary test và clients trong worktree.
- `graphify query "IdentityService auth_sessions users" --graph graphify-out/graph.json --depth 1 --budget 900` sau rebuild thấy service, controller và SQL users/index; output có cảnh báo truncated, không dùng nó làm bằng chứng đầy đủ cho cạnh runtime.
- `graphify query "development-and-release H2 database migration" --graph graphify-out/graph.json --depth 1 --budget 1000` xác định hướng dẫn startup cũ cần cập nhật.
- Rebuild đầu FAIL vì thiếu `tree_sitter_sql`; bổ sung **tree-sitter-sql 0.3.13** vào đúng uv Python Graphify hiện có rồi rebuild PASS. Không thay pipeline local bằng semantic/model backend. Kiểm tra source paths tương đối, không machine paths/tokens và graph khoảng 0.8 MB; schema/identity/clients/docs có coverage. Cache/HTML/GraphML giữ local/ignored.

## Kế hoạch và triển khai

[Kế hoạch chung](../plans/issue-2.md), [Auth contract](../../docs/api/auth.md), [database setup](../../docs/database/README.md).

SQL reference do developer cung cấp là chuẩn thay DBML chưa có. V1 giữ nguyên 24 bảng, V2 thêm identity constraints/index, V3 thêm bảng hạ tầng Modulith đã có dependency từ skeleton. Datasource/env + Flyway và Hibernate validate thay H2. Demo seed được bật chủ động, không có credential. Bootstrap admin qua env, không promote user hiện hữu hoặc reset password admin.

Identity dùng JDBC/transaction nội bộ, Spring Security/Nimbus JWT và Spring Mail SMTP. Chọn mandatory email verification; password 12–72 chars, tối đa 72 UTF-8 bytes; access PT10M, family refresh P30D; token một lần ngẫu nhiên và hash at rest. Refresh khóa user rồi session, reuse revoke cả family. Bearer validation kiểm tra account/role/auth_version/session trong DB. API/stateless JSON contract, không cookie auth; Web serialize refresh và giữ token trong memory, Mobile dùng secure storage.

## Các tệp thay đổi

- `apps/api/src/main/java/com/finz/identity/api/AuthController.java`, `AuthDtos.java`, `AuthErrors.java`: contract, validation, sanitized responses.
- `apps/api/src/main/java/com/finz/identity/internal/`: store/service, properties, JWT security/encoder, secret generation, mail, admin bootstrap.
- `apps/api/src/main/resources/db/migration/`, `db/demo/seed.sql`, `application.yml`, `application-postgres.yml`: schema, seed/config.
- `apps/api/src/test/java/com/finz/identity/`, existing context test, `application-test.yml`: PostgreSQL/HTTP/role/session/bootstrap/demo tests.
- POM, Compose, `.env.example`, CI PostgreSQL service, `.ai/TESTING.md`, check runner: reproducible runtime/testing.
- README, architecture/development docs, docs/api/auth.md, docs/database/: onboarding và contract.
- `.ai/plans/issue-2.md`, companion plans, reports và reviewed graph artifacts: evidence/navigation.

## Kiểm chứng

| Kiểm tra | Trạng thái | Lệnh / thư mục | Exit | Bằng chứng |
| --- | --- | --- | --- | --- |
| RED PostgreSQL | PASS | `JAVA_HOME=<Java21> bash mvnw -B -Dtest=PostgresSchemaTests test`, `apps/api` | 1, dự kiến | Expected PostgreSQL, actual H2; thiếu users |
| RED Auth | PASS | `bash mvnw -B -Dtest=PostgresSchemaTests,AuthIntegrationTests test`, `apps/api` | 1, dự kiến | 14 HTTP tests thất bại trước triển khai |
| RED demo | PASS | `bash mvnw -o -B -Dtest=DemoSeedTests test`, `apps/api` | 1, dự kiến | Expected 1 sample, actual 0 |
| RED review SMTP | PASS | `bash mvnw -o -B -Dtest=AuthIntegrationTests#smtpFailureRollsBackWithoutRevealingAccountEligibility+smtpFailureDuringResendKeepsPreviousChallengeUsable test`, `apps/api` | 1, dự kiến | 2 failures: expected 202, actual 503 |
| RED health | PASS | `bash .ai/scripts/check.sh api`, gốc worktree | 1, dự kiến | Thêm GET actuator health: expected 200, actual 503 do optional SMTP |
| GREEN / integration / regression API | PASS | `JAVA_HOME=<Java21> bash .ai/scripts/check.sh api`, gốc worktree | 0 | test + verify: **Tests run: 31, Failures: 0, Errors: 0, Skipped: 0**; **BUILD SUCCESS** |
| API build JAR | PASS | cùng runner, `bash mvnw -B verify` trong `apps/api` | 0 | BUILD SUCCESS; JAR được đóng gói |
| Modularity | PASS | `ModularityTests.verifiesModularStructure` trong full suite | 0 | Module boundaries qua kiểm tra |
| Unit suite riêng | NOT RUN | Không có suite unit độc lập mới | — | Các behavior tests là integration thực với HTTP/PostgreSQL/JWT/BCrypt |
| API lint riêng | NOT RUN | POM không có lint plugin | — | Không suy diễn build là lint |
| Admin | PASS | `bash .ai/scripts/check.sh admin`, gốc worktree | 0 | npm ci, oxlint, Vite build đều exit 0 |
| Admin tests / typecheck riêng | NOT RUN | package.json không có scripts tương ứng | — | Không coi build thay thế typecheck |
| Flutter | PASS | `bash .ai/scripts/check.sh mobile`, gốc worktree | 0 | pub get, analyze: No issues found; format 0 changed; 1 widget test passed; Built app-debug.apk |
| Workflow | PASS | `bash .ai/scripts/check.sh workflow`, gốc worktree | 0 | 14 Python tests OK; shell syntax; diff whitespace |
| Docker/PostgreSQL smoke | PASS | `COMPOSE_PROJECT_NAME=finz-auth-smoke API_PORT=18081 bash scripts/compose-smoke.sh`, gốc worktree, với env test riêng | 0 | **PASS: API/database healthy; PostgreSQL data survives restart** |
| Graphify | PASS | `bash .ai/scripts/graph.sh`, gốc worktree | 0 | AST + Markdown + SQL local; không model/upload; graph integrity/current hashes/all scopes passed |
| Local SMTP end-to-end | PASS | `python3 /tmp/finz-smtp-smoke.py`, worktree, API Compose project riêng | 0 | **PASS: real JavaMailSender -> local SMTP acceptance -> email verification -> login -> me -> refresh -> logout; no secrets printed** |
| External SMTP inbox | NOT RUN | Không có credential provider thật | — | Test thay transport mail bằng fake in-process; không suy diễn đã gửi đến inbox |

Raw logs chỉ giữ local trong `.ai/local/checks`; bảng này chứa trích đoạn đã review để không phụ thuộc vào file ignored của máy agent. Hosted CI links và đúng SHA đã quan sát được ghi bên dưới.

## Review và sửa lỗi

PASS — reviewer độc lập `review_auth` đọc toàn bộ diff/new files, schema và contract. V1 khớp SQL chuẩn; user-first locking và committed reuse revocation đúng. Important: SMTP lỗi 503 làm lộ eligibility; đã tái hiện 2 test RED và sửa thành generic 202, rollback giữ nguyên. Startup docs H2 được sửa vì chạy theo hướng dẫn cũ sẽ không khởi động được. Smoke bổ sung phát hiện mail health phụ thuộc SMTP optional; regression RED 503→GREEN 200, mail health opt-in, JDBC health vẫn bắt buộc. Full suite 26/26 và verify PASS sau fixes. Không còn phát hiện Critical/Important chưa xử lý.

Quyết định còn cần lưu ý: `auth_version` kiểm tra access; password reset #14 phải revoke refresh sessions. SMTP sync còn timing khác nhau và rủi ro mail được nhận trước DB commit; resend là đường phục hồi. Không thêm outbox/business table hay background worker không bền vững. SMTP health off mặc định; deployment muốn SMTP readiness phải bật `MAIL_HEALTH_ENABLED`.

## Commit, PR và CI

- SHA commit mã nguồn mới nhất đã kiểm thử: `31363b9dc57aa19accd25094995c264a73fc9a48`; `JAVA_HOME=<Java21> bash mvnw -o -B verify` trong `apps/api`, exit 0, Tests run: 31, Failures: 0, Errors: 0, Skipped: 0; BUILD SUCCESS. Bản fix thay thế code baseline `72255f3` về mặt triển khai; kết quả cũ giữ dưới dạng lịch sử.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/76
- CI code-head ban đầu (lịch sử): PASS — https://github.com/duyaivy/FINZ/actions/runs/52544082554, SHA `72255f3f10f7e32b42e9d48aac6d83a9e8f079de`, conclusion success; [admin](https://github.com/duyaivy/FINZ/actions/runs/52544082554/job/162569115563) PASS; [mobile](https://github.com/duyaivy/FINZ/actions/runs/52544082554/job/162569115961) PASS; [tooling](https://github.com/duyaivy/FINZ/actions/runs/52544082554/job/162569115971) PASS; [docker](https://github.com/duyaivy/FINZ/actions/runs/52544082554/job/162569116062) PASS; [api](https://github.com/duyaivy/FINZ/actions/runs/52544082554/job/162569116156) PASS; [checks](https://github.com/duyaivy/FINZ/actions/runs/52544082554/job/162571297677) PASS. Release NOT RUN (job skipped đúng điều kiện chỉ main push); không merge/deploy. CI evidence-head cuối ghi trong PR body, không tự chèn SHA của enclosing evidence commit.
- Evidence commit: xem lịch sử PR; không ghi SHA của chính commit chứa báo cáo.

## Rủi ro và giới hạn còn lại

Local SMTP end-to-end PASS: test listener chỉ bind loopback, API container dùng JavaMailSender thực, nhận thư, lấy verification token trong memory rồi verify/login/me/refresh/logout và xác nhận bearer sau logout trả 401; không in credential/token. External SMTP inbox delivery NOT RUN; cần provider/auth/TLS thật. Synchronous SMTP còn timing/outbox limitation như trên. Gateway IP/global rate limits và retention cleanup ngoài phạm vi; resend account limits đã có. Web/Mobile Auth screens, broader Learning/Quiz OpenAPI #7, password reset #14, production provisioning và deployment ngoài phạm vi. Không merge/deploy; file SQL gốc untracked tại checkout chính được giữ nguyên. Báo cáo không coi absent checks là PASS.

Cảnh báo CI không chặn: các action v4 hiện hữu báo Node runtime/setup-java deprecation; không nâng action/dependency ngoài phạm vi ba issue.

## Cập nhật ngôn ngữ PR theo yêu cầu developer

PASS — tiêu đề và toàn bộ phần trình bày PR #76 đã đổi sang tiếng Việt, giữ nguyên Conventional Commits prefix, Closes, SHA, lệnh và log. Đồng bộ `.ai/WORKFLOW.md`, `.ai/GIT_POLICY.md`, `.ai/REPORTING.md`, `.ai/templates/issue-report.md` và `.github/PULL_REQUEST_TEMPLATE.md`: PR dùng tiếng Việt; commit message tiếp tục dùng tiếng Anh. Không đổi code/API hoặc viết lại lịch sử commit.

PASS — `bash .ai/scripts/check.sh workflow`, gốc worktree, exit 0: 14 Python tests, shell syntax, diff check. PASS — `bash .ai/scripts/graph.sh`, exit 0, graph integrity/current hashes/all scopes. Các suite ứng dụng không chạy lại local vì chỉ sửa tài liệu/mẫu PR; CI của SHA mới được ghi trong PR body sau khi push.

## Sửa góp ý P2 về quyền sở hữu email — PR #76

Góp ý: https://github.com/duyaivy/FINZ/pull/76#discussion_r5087424864. Đã đọc toàn bộ review/comment; có một inline finding P2. Xác minh bằng code và test: đăng ký trước với mật khẩu A, chủ email đăng ký lại B/resend rồi verify token-only làm A đăng nhập được.

PASS — RED: 5 test chạy, 4 failures, 0 errors; đặc biệt `preregistrationCannotBeActivatedWithoutOwnersPassword`: expected 401, actual 200. Các test token+password mới bị 400 trước fix, verify thiếu password lại bị chấp nhận 204. Lệnh: `JAVA_HOME=<Java21> bash apps/api/mvnw -f apps/api/pom.xml -o -B -Dtest=AuthIntegrationTests#preregistrationCannotBeActivatedWithoutOwnersPassword+emailOwnerSetsFinalPasswordAfterPreregistrationAndResend+invalidVerificationPasswordDoesNotConsumeChallengeOrActivateAccount+concurrentVerificationCommitsOnlyOneOwnersPassword+verifiedAccountCredentialsCannotBeReplacedByRegistrationOrChallengeReplay test`, gốc worktree, exit 1 đúng kỳ vọng.

PASS — sửa DTO/controller/service: verify bắt buộc token + password; validate password trước khi thay trạng thái; khóa user rồi challenge, kiểm tra purpose/expiry/consumed/account state, hash password chủ email cung cấp và cập nhật password_hash/email_verified_at + consume challenge trong cùng transaction. Không đổi schema, không ghi đè account đã xác thực.

PASS — GREEN: `JAVA_HOME=<Java21> bash .ai/scripts/check.sh api`, gốc worktree, test và verify đều exit 0: **Tests run: 31, Failures: 0, Errors: 0, Skipped: 0**, **BUILD SUCCESS**. Năm regression mới kiểm tra chặn token-only, mật khẩu A không còn dùng được sau verify B, password lỗi không consume token, bảo vệ account đã verified và verify đồng thời chỉ chốt một password. Các test Auth cũ được cập nhật contract, không bỏ assertion.

PASS — review độc lập `review_email_ownership` không có actionable findings. Đã kiểm tra client: React chỉ fetch health, Flutter chưa có Auth call site. API contract thay đổi: client phải gửi `password` cùng `token` khi xác thực email; token-only nhận 400. Docs/api/auth.md và kế hoạch cập nhật tương ứng.

PASS — code commit `31363b9dc57aa19accd25094995c264a73fc9a48` được kiểm thử lại sau commit, 31/31 test + Maven verify/JAR. Đã push và phản hồi đúng thread: https://github.com/duyaivy/FINZ/pull/76#discussion_r5087798048. PASS — CI code-head bản fix: https://github.com/duyaivy/FINZ/actions/runs/52555299177, SHA `31363b9dc57aa19accd25094995c264a73fc9a48`, conclusion success; [docker](https://github.com/duyaivy/FINZ/actions/runs/52555299177/job/162608026954) PASS; [admin](https://github.com/duyaivy/FINZ/actions/runs/52555299177/job/162608027221) PASS; [mobile](https://github.com/duyaivy/FINZ/actions/runs/52555299177/job/162608027344) PASS; [tooling](https://github.com/duyaivy/FINZ/actions/runs/52555299177/job/162608027346) PASS; [api](https://github.com/duyaivy/FINZ/actions/runs/52555299177/job/162608027713) PASS; [checks](https://github.com/duyaivy/FINZ/actions/runs/52555299177/job/162610477558) PASS. Release NOT RUN (skipped đúng điều kiện PR). Các kết quả 26-test/SHA trước là lịch sử; bản fix dùng 31 tests. Quan sát CI evidence-head cuối ghi trong PR body theo REPORTING.md.

PASS — Compose của bản fix: `JWT_SECRET=<local-test-only> POSTGRES_PASSWORD=<local-test-only> COMPOSE_PROJECT_NAME=finz-auth-smoke API_PORT=18081 SMTP_PORT=11025 bash scripts/compose-smoke.sh`, gốc worktree, exit 0; **PASS: API/database healthy; PostgreSQL data survives restart**. PASS — `python3 /tmp/finz-smtp-review-smoke.py`, exit 0; **PASS: real SMTP -> verification with owner-chosen password -> provisional password rejected -> owner login -> refresh -> logout; no secrets printed**. Listener bind loopback, chỉ nhận thư test local; không gửi tới người khác hoặc dùng credential thật. External provider inbox vẫn NOT RUN.
