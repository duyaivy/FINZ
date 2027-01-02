# Issue #9 — Profile và Onboarding cố định

- URL Issue: https://github.com/duyaivy/FINZ/issues/9
- Agent / ngày thực hiện: Codex, 2026-12-31 UTC; người dùng xác nhận bàn giao branch/worktree/lock từ phiên trước.
- Nhánh: `ai/issue-9-be-06-p0-sprint-1-profile-v-onboarding-c-nh`; worktree riêng cùng tên trong `.ai/worktrees/`.
- Kết quả tổng thể: BLOCKED — phần onboarding được kiểm chứng; P31 recommendation engine thuộc #15 và các module học tập phụ thuộc vẫn ghi rõ phạm vi; phần projection đã PASS P31 và64 tests; recommendation engine/full learning vẫn là dependency như bảng bên dưới. Không coi nội dung này là duyệt public rollout.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Nháp Q01–Q06, xác nhận đủ, validate Q04 không trùng/tối đa hai/theo thứ tự, lỗi 422 | PASS | `OnboardingIntegrationTests` kiểm tra partial restore, confirm và các payload thiếu/sai/duplicate/third/unknown/wrong type, không ghi khi lỗi |
| Mapping gốc/ngữ cảnh/goals/topicQueue/Q05/Q06, M null, không A6 | PASS | Kiểm tra literal đủ mã A–F/ A–E, pace/mapping, M null; raw answers giữ nguyên |
| GET profileRevision/tiến độ/XP/flags, fallback thiếu Q04; sửa goals giữ nháp/lịch sử | PASS | Legacy fallback T01, preserve42 giây video/quiz draft37XP, completed_at giữ nguyên, revision tăng |
| Idempotent và concurrency/revision | PASS | Retry cùng nội dung không tăng revision; hai cập nhật khác cùng revision trả 200/409; stale khác nội dung 409 |
| Ownership, UTC/timezone, reject dữ liệu tài chính/property lạ, no-store | PASS | HTTP bearer thật trên PostgreSQL; account/admin khác không thấy answers; anonymous401; timezone sai422; unknown field400; thời điểm UTC |
| TC01/TC02/P04/P09 tại phạm vi API | PASS | Validation giới hạn goals, null mastery khi self-level/pace, fallback/ordered topic queue và đổi mục tiêu; UI mobile kiểm tra riêng #52 |
| P31 — ưu tiên hồ sơ độc lập XP/mua sắm | PASS | Định nghĩa Issue #15 (E8/E9); test p31ProfilePrioritiesDoNotDependOnXpOrSyntheticShoppingData đổi XP thành9001, thêm purchase_check synthetic: ưu tiên vẫn T05-B01,T03-B01,T01-B01, revision1/Mnull. Production projection chỉ đọc hồ sơ/learning, không gọi AI/đọc purchase data |
| P31 — recommendation engine #15 | BLOCKED | Chưa có runtime gợi ý/lọc kho ở baseline; preference projection không thay thế recommendation engine |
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
- Rebuild/validate sau P31 PASS: 1150 nodes/2048 edges; graph1,211,485 bytes so với1,051,867 baseline (~15.2% tăng); source_sha256134, failed_sources=[]; paths tương đối, không có .env/.aws/local; cache/browser artifacts ignored.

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
| Hồi quy sau sửa binding, trước bổ sung P31 | PASS | `bash .ai/scripts/check.sh api` phần test, root | 0 | `Tests run: 63, Failures: 0, Errors: 0, Skipped: 0`; bao gồm 12 onboarding/migration và ModularityTests |
| Maven verify/JAR trước bổ sung P31 | PASS | Cùng runner phần verify | 0 | `Tests run: 63, Failures: 0, Errors: 0, Skipped: 0`; `BUILD SUCCESS`, JAR tạo thành công |
| Full API sau bổ sung P31 | PASS | `bash .ai/scripts/check.sh api`, root; test và verify | 0 / 0 | `Tests run: 64, Failures: 0, Errors: 0, Skipped: 0`; gồm13 onboarding/migration/P31, Modularity và toàn bộ regression; JAR build thành công |
| PostgreSQL populatedV4→V5/retry | PASS | OnboardingIntegrationTests.additiveV5MigratesPopulatedV4WithoutChangingLegacyRecordsAndRepeatsSafely | 0 | Giữ account fields/legacy goals/completed/auth_version và17XP; cột mới default, migrate lại0; schema random chỉ dùng test |
| Unit riêng | NOT RUN | — | — | Tính năng được kiểm tra qua HTTP/PostgreSQL tích hợp; không thêm test giả cho getter/forwarder |
| API lint/typecheck riêng | NOT RUN | — | — | Không có plugin/check riêng; Java compile nằm trong Maven |
| Admin kiểm tra | NOT RUN | — | — | Không đổi app/admin hoặc API health đang dùng; đã đọc call site |
| Mobile adapter/backend thật | PASS | Flutter smoke của #52 gọi JAR #9/PostgreSQL17.11 qua loopback | 0 | `+1: All tests passed!`; nháp/restore/confirm, retry không tăng revision/XP, stale409/invalid422, A/B isolation, chỉnh goals giữ37XP. Không phải emulator/device end-to-end |
| Workflow / whitespace / graph / OpenAPI refs | PASS | `bash .ai/scripts/check.sh workflow`; `bash .ai/scripts/graph.sh`; `python3 .ai/scripts/validate_graph.py`; Python resolve mọi `$ref` local trong OpenAPI | 0 | Guards/shell syntax/whitespace PASS; graph integrity+current source hashes+all FINZ scopes PASS1150/2048; tất cả refs tồn tại |
| Fresh reviewer / bảo mật / toàn diff | PASS | Reviewer độc lập đọc toàn feature + root kiểm chứng finding | — | Không finding Critical/Important còn lại; malformed revision/confirm đã RED→GREEN, không thay guard/bỏ test |
| RED→GREEN binding revision/confirm | PASS | Focused HTTP regression rồi full API63 test+verify | 1→0 | RED `expected422 but200`; strict integral-number/boolean validation GREEN, không ghi payload sai |

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử hiện hành: `3afc2389c6ad107130b87166d59fe922eb180559` (supersedes `b85933b161837aa3331de0301b2fc204dcd894f8`). Full64 test/verify PASS trên cùng nội dung trước commit; focused P31 chạy lại đúng commit3afc238 exit0, 1 test/0 failures/errors/skips. Production code không thay so với b85933b; thêm characterization test và đính chính tài liệu.
- Commit evidence: thực hiện riêng sau code commit, không ghi SHA của chính commit chứa report.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/86 — draft, chờ dependency/tiêu chí thiếu.
- GitHub CI SHA trước (lịch sử, đã được supersede bởi3afc238 bên dưới) `b85933b161837aa3331de0301b2fc204dcd894f8`: **PASS** — api/admin/mobile/docker/tooling/checks SUCCESS; [run53002979911](https://github.com/duyaivy/FINZ/actions/runs/53002979911). Release SKIPPED đúng pull_request. Final-head CI của evidence commit ghi trong PR body.

## Rủi ro và giới hạn còn lại

- PO chưa duyệt public policy tuổi ngoài16–25; mã hợp lệ vẫn được chấp nhận trong nội bộ. Đã đọc body/comments các dependency #1/#15/#16; tìm thấy P31 tại #15 và sửa nhận định thiếu định nghĩa trước đó.
- P31 recommendation runtime cùng bảng evidence/badge/ledger chờ các issue phụ thuộc/#81 review; test projection #9 chỉ chứng minh priority không phụ thuộc XP/mua sắm, không xác nhận toàn bộ hệ học tập.
- preferredLessonCodes chỉ là ưu tiên kho A, không tạo lesson/video/URL hoặc bỏ qua điều kiện phát. Kho B và auto pace chưa triển khai.
- Không có ngân hàng/giao dịch/số dư thật, không log raw answers; tests dùng dữ liệu tổng hợp và credentials test-only.
- Cảnh báo JVM Mockito/ByteBuddy dynamic agent là từ dependency test, không được che hoặc coi là failure của test.

Smoke adapter/backend thật dùng hai tài khoản synthetic và secret runtime chỉ giữ local; đã dừng JAR, xóa credentials tạm và container PostgreSQL do tác vụ tạo sau kiểm thử. Lock #9 được giữ vì recommendation runtime/dependency đang BLOCKED; không merge/deploy.

Đối chiếu dependency muộn phát hiện định nghĩa P31 ở #15; nhận định “P31 chưa có định nghĩa” trong code/evidence commit trước được thay thế bởi nội dung hiện tại. Thêm test characterization của behavior projection hiện có, không thêm thuật toán recommendation hay đọc dữ liệu mua sắm vào production. Code SHA cũ b85933b được ghi giữ như lịch sử; SHA kiểm thử hiện hành sẽ được cập nhật sau code commit bổ sung.

Bổ sung P31 không thay code production. Coordinator review test/fixture và đối chiếu #1/#15/#16; cả full API test/verify64 đều exit0, log `.ai/local/checks/20261231T170327Z-api-49242/`. CI code SHA hiện hành3afc238: PASS — api/admin/mobile/docker/tooling/checks SUCCESS; [run53005410148](https://github.com/duyaivy/FINZ/actions/runs/53005410148). Release SKIPPED đúng pull_request. Quan sát này supersedes CI b85933b/9bb2059 trước phần P31; final-head evidence được ghi trong PR body.

## Review và tích hợp main ngày 2027-01-02

- Review mới toàn bộ code/tests/migration/docs, đối chiếu Issue #9/#1/#15/#16 và client #52; root và reviewer độc lập không phát hiện P0/P1. Phạm vi nội bộ cố định; recommendation engine/full learning và public policy vẫn thuộc các Issue/quyết định riêng, không tự phê duyệt.
- Hợp nhất main #88/#89. Conflict OpenAPI được resolve theo cấu trúc JSON: giữ nguyên mọi path/operation/schema của cả Admin và Profile; 155 local refs resolve được. Graphify rebuild deterministic từ source hợp nhất.
- `TEST_DATABASE_URL=jdbc:postgresql://127.0.0.1:55439/finz_review86 TEST_DATABASE_USERNAME=finz_test TEST_DATABASE_PASSWORD=test-only bash .ai/scripts/check.sh api` tại root worktree: PASS, exit 0 cả test và verify, `BUILD SUCCESS`. PostgreSQL17 disposable riêng, 73 tests, failures/errors/skipped=0.
- Main #89 chỉ đổi admin client; source API đã test không thay đổi. Workflow/graph và CI head mới được kiểm tra trước readiness/merge. Không coi merge PR là hoàn tất recommendation engine hoặc duyệt public rollout.
