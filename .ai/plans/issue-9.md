# Profile và onboarding cố định — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Lưu/khôi phục sáu câu onboarding theo tài khoản và trả hồ sơ học tập từ máy chủ.

**Architecture:** Giữ hồ sơ trong `users`, thêm cột bằng V5; không tạo bảng learning chưa được BE/PO review ở #81. Identity gọi API công khai của learning để đọc tiến độ và XP hiện có; không cập nhật lịch sử khi sửa hồ sơ. Khóa hàng user trong transaction, kiểm tra revision và nhận diện retry cùng nội dung.

**Tech Stack:** Java 21, Spring Boot, JdbcTemplate, PostgreSQL, Flyway, JUnit, HTTP thật.

**Spec:** https://github.com/duyaivy/FINZ/issues/9 — đặc tả nhúng 0.5, rule 0.4; bản đọc đầy đủ tại `/tmp/finz-issue-9.json` trong phiên làm việc. #52 dùng cùng hợp đồng được ghi trong `docs/api/onboarding.md`.

## Global Constraints

- Sáu câu Q01–Q06, Q04 mảng 1–2 mã A–F theo thứ tự; Q01/Q03 F hợp lệ. Nháp được thiếu câu, không được có mã sai.
- Không A6, không suy diễn M từ Q05/Q06; không thu số dư/giao dịch/link thật.
- API mới `/api/v1`, JSON camelCase, bearer subject, no-store, reject property lạ.
- UTC lưu, timezone mặc định Asia/Ho_Chi_Minh. Chấp nhận mã tuổi đã khai báo cho nội bộ; public rollout cần PO duyệt riêng.
- Bàn giao #9 được người dùng xác nhận; giữ branch/worktree/lock sẵn có, không sửa main.
- Các bảng evidence/xp_ledger/badge, auto pace và recommendations thuộc issue sau. Không giả lập dữ liệu chưa có; M null, số họ 0, badges rỗng và cờ tương ứng tắt.

## Approaches

Thêm bảng profile mới tạo ràng buộc thiết kế với #81; nhét mọi thứ vào goal_codes làm mất ý nghĩa cột cũ. Chọn thêm cột chuyên biệt vào users, giữ goal_codes/preferred_topic_codes như trường dẫn xuất tương thích, không thay V1–V4.

## Review Focus

- Retry sau mất phản hồi không tăng revision; hai thiết bị khác nội dung cùng revision chỉ một được ghi.
- Payload sai, Q04 trùng/quá hai/sai kiểu, timezone sai và property lạ không làm thay đổi hồ sơ.
- Account A/B và admin không đọc nhầm nháp; GET không có side effect.
- Sửa goals không thay nháp quiz, lesson_progress, XP hoặc completed_at ban đầu.
- Legacy thiếu Q04 dùng T01; không suy diễn mastery hoặc thưởng mới từ legacy XP.

### Task 1: API và lưu hồ sơ

**Files:** Create `identity/api/OnboardingDtos.java`, `identity/api/OnboardingController.java`, `identity/internal/OnboardingService.java`, `learning/api/LearningOverview.java`, `V5__learner_onboarding.sql`; test `identity/OnboardingIntegrationTests.java`.

**Interfaces:** PUT `/api/v1/me/onboarding` nhận answers,onboardingVersion,revision,timezone,confirm; GET `/api/v1/me/learning` và PUT trả cùng snapshot; learning public API `LearningOverview.read(UUID)` chỉ đọc dữ liệu.

- [x] Viết HTTP/PostgreSQL tests: nháp/restore, validation 422, mapping đủ mã, ordered goals, unknown/0 mastery, ownership, goal edits preservation, retry/concurrency/stale revision, UTC, legacy fallback và flags.
- [x] Chạy `JAVA_HOME=/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home bash mvnw -B -Dtest=OnboardingIntegrationTests test`; expected RED 404 trước khi endpoint tồn tại.
- [x] Thực hiện migration additive và API tối thiểu qua khóa row user. Hoàn thành không downgrade khi save nháp. Retry bằng nội dung chuẩn hóa, không có giá trị người dùng trong log/lỗi.
- [x] Chạy lại focused test; expected GREEN, sau đó `.ai/scripts/check.sh api` gồm ModularityTests và verify; mọi lỗi nền giữ trong evidence.

### Task 2: Hợp đồng, review và công bố

**Files:** `docs/api/onboarding.md`, `docs/api/openapi.json`, `docs/database/README.md`, `.ai/reports/issue-9.md`, graph artifacts.

**Interfaces:** Hợp đồng camelCase chia sẻ #52; #81 review schema tổng thể không ngăn V5 profile đã được yêu cầu rõ.

- [x] Cập nhật OpenAPI implemented cho hai endpoint, errors 422/409 và snapshot; ghi giới hạn v0.5 và approval public rollout.
- [x] Đọc client hiện tại, chạy kiểm tra liên quan; API admin cũ không đổi, mobile ở #52 test adapter riêng.
- [x] Review diff bằng fresh reviewer, sửa các lỗi quan trọng với RED/GREEN; tạo report trước commit.
- [x] `bash .ai/scripts/graph.sh`, `python3 .ai/scripts/validate_graph.py`, workflow checks, `git diff --check`; expected exit 0, kiểm tra privacy/size/coverage trước stage.
- [x] Commit code/report draft, xác minh ownership, push branch, PR tiếng Việt `Closes #9`, kiểm tra CI code SHA; commit evidence riêng rồi kiểm tra final-head CI. Không merge/deploy.

## Bổ sung đối chiếu dependency P31

- [x] Đọc Issue #1/#15/#16 body/comments: P31 được định nghĩa ở #15 (E8/E9). Nhận định ban đầu thiếu định nghĩa đã được sửa.
- [x] Characterization test `p31ProfilePrioritiesDoNotDependOnXpOrSyntheticShoppingData`: fixture chỉ synthetic, XP thành9001, thêm purchase_check; preferred codes vẫn T05-B01,T03-B01,T01-B01, revision1/Mnull. Không coi preference là recommendation runtime.
- [x] Chạy full API test/verify và Modularity, cập nhật graph/report, commit/push/tested SHA và CI đúng head mới; giữ #15 engine BLOCKED.
