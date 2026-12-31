# Issue #9 — Profile và Onboarding cố định

- URL Issue: https://github.com/duyaivy/FINZ/issues/9
- Agent / ngày thực hiện: Codex, 2026-12-31 UTC; người dùng xác nhận bàn giao branch/worktree/lock từ phiên trước.
- Nhánh: `ai/issue-9-be-06-p0-sprint-1-profile-v-onboarding-c-nh`; worktree riêng cùng tên trong `.ai/worktrees/`.
- Kết quả tổng thể: BLOCKED — phần onboarding được kiểm chứng; P31 chưa được định nghĩa và các module học tập phụ thuộc/CI còn được nêu riêng. Không coi nội dung này là duyệt public rollout.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Nháp Q01–Q06, xác nhận đủ, validate Q04 không trùng/tối đa hai/theo thứ tự, lỗi 422 | PASS | `OnboardingIntegrationTests` kiểm tra partial restore, confirm và các payload thiếu/sai/duplicate/third/unknown/wrong type, không ghi khi lỗi |
| Mapping gốc/ngữ cảnh/goals/topicQueue/Q05/Q06, M null, không A6 | PASS | Kiểm tra literal đủ mã A–F/ A–E, pace/mapping, M null; raw answers giữ nguyên |
| GET profileRevision/tiến độ/XP/flags, fallback thiếu Q04; sửa goals giữ nháp/lịch sử | PASS | Legacy fallback T01, preserve42 giây video/quiz draft37XP, completed_at giữ nguyên, revision tăng |
| Idempotent và concurrency/revision | PASS | Retry cùng nội dung không tăng revision; hai cập nhật khác cùng revision trả 200/409; stale khác nội dung 409 |
| Ownership, UTC/timezone, reject dữ liệu tài chính/property lạ, no-store | PASS | HTTP bearer thật trên PostgreSQL; account/admin khác không thấy answers; anonymous401; timezone sai422; unknown field400; thời điểm UTC |
| TC01/TC02/P04/P09 tại phạm vi API | PASS | Validation giới hạn goals, null mastery khi self-level/pace, fallback/ordered topic queue và đổi mục tiêu; UI mobile kiểm tra riêng #52 |
| P31 | NOT RUN | Issue nhắc P31 nhưng bảng đặc tả nhúng không định nghĩa ca này; không tự tạo kết quả kỳ vọng |
| M/evidence families/badge mới, XP ledger0.4 và gợi ý đã lọc kho thực | BLOCKED | Baseline chưa có schema/runtime đã được duyệt; #81 audit. API công bố null/0/[] và legacy XP chỉ đọc; preferences không là nội dung có thể phát |
| Review code/security độc lập, không commit secret | PASS | Fresh reviewer và root không finding Critical/Important còn lại; input coercion được tái hiện và sửa; CI ghi riêng |

## Phân tích kiến trúc ban đầu

Baseline `d5b4995465fe868cc58b3fb6dcb8e23d8a92ad95`, PostgreSQL V1–V4, 24 bảng nghiệp vụ. Identity có bearer session/auth_version và users chứa goals/topics/timezone nhưng chưa có raw answers/profile revision. Learning chỉ có health, bảng lesson_progress/quiz_attempts/user_bees đã có từ schema gốc. Admin chỉ gọi health; mobile baseline là shell, #52 làm adapter/flow riêng. Thay đổi dùng API công khai `learning::overview`, không import repository/entity nội bộ xuyên module.

## Truy vấn Graphify và kết quả

- `graphify query "onboarding learner profile identity security Flyway migration OpenAPI mobile" --graph graphify-out/graph.json --depth 1 --budget 2400`: tìm IdentityStore/Security và PostgreSQL tests, 1069 nodes baseline; output có giới hạn budget nên đọc actual source được xác định.
- `graphify query "openapi.json schemas paths" --graph graphify-out/graph.json --depth 1 --budget 1200`: graph không chứng minh HTTP contract; đối chiếu OpenAPI và contract.md thực tế.
- Một thử `--depth 0` bị CLI từ chối; không dùng đầu ra đó làm bằng chứng kiến trúc.
- `graphify explain apps_api_src_main_java_com_finz_identity_internal_onboardingservice_onboardingservice --graph graphify-out/graph.json` xác nhận service nối controller và public learning projection; tên ngắn bị ambiguous nên dùng full node ID.
- `graphify path apps_api_src_main_java_com_finz_identity_api_onboardingcontroller_onboardingcontroller apps_api_src_main_java_com_finz_learning_api_learningoverview_learningoverview --graph graphify-out/graph.json`: đối chiếu dependency chain bằng source.
- Rebuild/validate PASS: 1148 nodes/2042 edges; graph1,206,926 bytes so với1,051,867 baseline (~14.7% tăng); failed_sources=[]; paths tương đối, không có .env/.aws/local; cache/browser artifacts ignored.

## Kế hoạch và triển khai

[Kế hoạch](../plans/issue-9.md), [hợp đồng](../../docs/api/onboarding.md). V5 chỉ thêm cột users, không sửa V1–V4 hoặc thêm bảng learning chưa review. PUT thay snapshot answers, khóa row user, kiểm tra revision và so cùng nội dung chuẩn hóa. Không downgrade completed thành nháp thiếu câu. Mỗi thay đổi hợp lệ tăng revision độc lập auth_version; sửa Q06 reset reserved pace history. Auto pace/review/simulation/legacyQuiz tắt. Chỉ subject phiên được đọc/sửa profile. Learning projection giữ nullable score, legacy XP chỉ đọc; không cấp reward hoặc suy diễn M.

## Các tệp thay đổi

- Identity: OnboardingController, OnboardingDtos, OnboardingService; API và validation/locking/mapping.
- LearningOverview và learning/api/package-info.java: projection công khai, export Modulith rõ ràng.
- V5__learner_onboarding.sql: additive profile columns/checks, giữ lịch sử.
- OnboardingIntegrationTests: HTTP/auth/PostgreSQL thật, race/retry/ownership/mapping và upgrade V4→V5.
- docs/api/onboarding.md, openapi.json, contract.md; docs/database/README.md; plan/report và graph artifacts được review.

## Kiểm chứng

DB disposable PostgreSQL17.11, port127.0.0.1:55438, database riêng `finz_issue9`; không truy cập DB thật. Env kiểm thử: `TEST_DATABASE_URL=jdbc:postgresql://127.0.0.1:55438/finz_issue9 TEST_DATABASE_USERNAME=finz_test TEST_DATABASE_PASSWORD=test-only`, Java21 Homebrew. Logs raw giữ local; trích đoạn dưới là bằng chứng chia sẻ.

| Kiểm tra | Trạng thái | Lệnh / thư mục làm việc | Mã thoát | Kết quả thực tế / trích đoạn |
| --- | --- | --- | --- | --- |
| RED API | PASS | `bash mvnw -B -Dtest=OnboardingIntegrationTests test`, apps/api | 1 (expected RED) | `Tests run: 10, Failures: 10, Errors: 0, Skipped: 0`; expected200/422 but404 khi endpoint chưa có |
| GREEN API ban đầu | PASS | Cùng focused command | 0 | `Tests run: 10, Failures: 0, Errors: 0, Skipped: 0`; `BUILD SUCCESS` |
| Phát hiện regression module | FAIL | `bash .ai/scripts/check.sh api`, worktree root, lần đầu | 1 | 61 tests; ModularityTests báo identity phụ thuộc non-exposed LearningOverview. test và verify cùng lỗi, đã sửa export thay vì bỏ test |
| GREEN module + focused | PASS | `bash mvnw -B -Dtest=ModularityTests,OnboardingIntegrationTests test`, apps/api | 0 | `Tests run: 12, Failures: 0, Errors: 0, Skipped: 0`; `BUILD SUCCESS` |
| Hồi quy đầy đủ sau sửa | PASS | `bash .ai/scripts/check.sh api` phần test, root | 0 | `Tests run: 63, Failures: 0, Errors: 0, Skipped: 0`; bao gồm 12 onboarding/migration và ModularityTests |
| Maven verify/JAR cuối | PASS | Cùng runner phần verify | 0 | `Tests run: 63, Failures: 0, Errors: 0, Skipped: 0`; `BUILD SUCCESS`, JAR tạo thành công |
| PostgreSQL populatedV4→V5/retry | PASS | OnboardingIntegrationTests.additiveV5MigratesPopulatedV4WithoutChangingLegacyRecordsAndRepeatsSafely | 0 | Giữ account fields/legacy goals/completed/auth_version và17XP; cột mới default, migrate lại0; schema random chỉ dùng test |
| Unit riêng | NOT RUN | — | — | Tính năng được kiểm tra qua HTTP/PostgreSQL tích hợp; không thêm test giả cho getter/forwarder |
| API lint/typecheck riêng | NOT RUN | — | — | Không có plugin/check riêng; Java compile nằm trong Maven |
| Admin kiểm tra | NOT RUN | — | — | Không đổi app/admin hoặc API health đang dùng; đã đọc call site |
| Mobile adapter/backend thật | PASS | Flutter smoke của #52 gọi JAR #9/PostgreSQL17.11 qua loopback | 0 | `+1: All tests passed!`; nháp/restore/confirm, retry không tăng revision/XP, stale409/invalid422, A/B isolation, chỉnh goals giữ37XP. Không phải emulator/device end-to-end |
| Workflow / whitespace / graph / OpenAPI refs | PASS | `bash .ai/scripts/check.sh workflow`; `bash .ai/scripts/graph.sh`; `python3 .ai/scripts/validate_graph.py`; Python resolve mọi `$ref` local trong OpenAPI | 0 | Guards/shell syntax/whitespace PASS; graph integrity+current source hashes+all FINZ scopes PASS1148/2042; tất cả refs tồn tại |
| Fresh reviewer / bảo mật / toàn diff | PASS | Reviewer độc lập đọc toàn feature + root kiểm chứng finding | — | Không finding Critical/Important còn lại; malformed revision/confirm đã RED→GREEN, không thay guard/bỏ test |
| RED→GREEN binding revision/confirm | PASS | Focused HTTP regression rồi full API63 test+verify | 1→0 | RED `expected422 but200`; strict integral-number/boolean validation GREEN, không ghi payload sai |

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: `b85933b161837aa3331de0301b2fc204dcd894f8`; focused OnboardingIntegrationTests+ModularityTests chạy lại trên commit này exit0 (14 tests), full63 tests+verify đã PASS cùng nội dung code trước commit.
- Commit evidence: thực hiện riêng sau code commit, không ghi SHA của chính commit chứa report.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/86 — draft, chờ dependency/tiêu chí thiếu.
- GitHub CI code SHA `b85933b161837aa3331de0301b2fc204dcd894f8`: **PASS** — api/admin/mobile/docker/tooling/checks SUCCESS; [run53002979911](https://github.com/duyaivy/FINZ/actions/runs/53002979911). Release SKIPPED đúng pull_request. Final-head CI của evidence commit ghi trong PR body.

## Rủi ro và giới hạn còn lại

- PO chưa duyệt public policy tuổi ngoài16–25; mã hợp lệ vẫn được chấp nhận trong nội bộ.
- P31 chưa có định nghĩa; bảng evidence/badge/ledger và recommendation runtime chờ các issue phụ thuộc/#81 review; không thể xác nhận toàn bộ hệ học tập chỉ từ onboarding PR.
- preferredLessonCodes chỉ là ưu tiên kho A, không tạo lesson/video/URL hoặc bỏ qua điều kiện phát. Kho B và auto pace chưa triển khai.
- Không có ngân hàng/giao dịch/số dư thật, không log raw answers; tests dùng dữ liệu tổng hợp và credentials test-only.
- Cảnh báo JVM Mockito/ByteBuddy dynamic agent là từ dependency test, không được che hoặc coi là failure của test.

Smoke adapter/backend thật dùng hai tài khoản synthetic và secret runtime chỉ giữ local; đã dừng JAR, xóa credentials tạm và container PostgreSQL do tác vụ tạo sau kiểm thử. Lock #9 được giữ vì P31/dependency đang BLOCKED; không merge/deploy.
