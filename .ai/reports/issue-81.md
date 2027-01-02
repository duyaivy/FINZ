# Issue #81 — Rà soát schema và migration learning v0.5

- URL Issue: https://github.com/duyaivy/FINZ/issues/81
- Agent / ngày thực hiện: Codex (tác vụ được coordinator ủy quyền), 2026-12-31
- Nhánh / worktree: `ai/issue-81-be-24-p0-sprint-1-r-so-t-schema-v-migration-learning-v0`, `.ai/worktrees/ai-issue-81-be-24-p0-sprint-1-r-so-t-schema-v-migration-learning-v0`
- Kết quả tổng thể: **BLOCKED** — audit và test an toàn baseline đã thực hiện; thiết kế Learning v0.5 chưa được BE/PO duyệt nên không tạo bảng/migration mới. Không tuyên bố toàn bộ Issue đạt nghiệm thu.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Mapping schema hiện có sang toàn bộ entity Learning0.5, variant/pool/concept, tách game/1.1 | PASS | `docs/database/learning-v0.5-audit.md`, bảng mapping đối chiếu V1–V4 và SQL tham chiếu, đủ model/profile/API/tham số/ca kiểm thử nhúng trong Issue |
| Đề xuất unique keys/FK/check/index/revision/event_id/server_seq/version pin/transaction | PASS | Các mục định danh, constraint và giao dịch trong audit; đây là proposal, không coi constraint0.5 đã được tạo |
| Legacy reward0.3/quiz/video, không mất lịch sử/no regrant/rollback | PASS | Kế hoạch expand/backfill/shadow/cutover/rollback; giữ aggregate cũ, entitlement hold khi thiếu attribution, legacy_quiz mặc định tắt; không tự bịa mapping/family |
| Audit API minh họa so OpenAPI/source | PASS | 13 operations: 9 Auth implemented + 4 Learning/Quiz proposed; đối chiếu mọi API Excel, giữ prefix/envelope hiện tại, liệt kê missing422/create/draft/submit/pins |
| Review và chỉ implement migration được BE/PO duyệt | BLOCKED | D81-01..D81-06 còn mở; proposal chuẩn bị để review, chưa có phê duyệt BE/PO; không thêm DDL0.5 hoặc sửa V1–V4 |
| Constraint/migration baseline an toàn trên PostgreSQL fresh và populated | PASS | 5 test mới PostgreSQL17.11, fresh4 migrations, snapshot24 bảng V1→V4 không đổi, rollback V2, không baseline nonempty, PK/FK được enforce |
| Retry/concurrency0.5, không duplicate XP, không phá account/học liệu/history | BLOCKED | Migration retry baseline đã test; chưa có submit/ledger/video0.5 nên TC13/17/22/23/24/27/34/36/37/39 chưa thể chạy; không lấy test baseline thay thế |
| Test PostgreSQL, trạng thái kiểm chứng trung thực | PASS | Focused5/5 và full API56/56 hai lifecycle, 0 skipped; các ca chưa triển khai được ghi BLOCKED riêng |

## Phân tích kiến trúc ban đầu

Baseline kiểm tra `d5b4995465fe868cc58b3fb6dcb8e23d8a92ad95`. Backend Java21,
Spring Boot4.2.1/Modulith2.2.0, PostgreSQL/Flyway/Hibernate validate. V1 là SQL được
giao, V2 Identity guards/indexes, V3 event registry hạ tầng, V4 password reset attempts.
24 bảng business; chưa có ledger Learning, evidence/family, interval video hoặc API
submit Learning. Những module catalog/learning/personalization/simulation hiện chỉ có
health controller; không có runtime nghiệp vụ để gán trạng thái PASS cho đặc tả0.5.

`lessons.id` hiện là row version, unique code/version; khóa thưởng0.5 phải theo bài ổn
định xuyên version. `user_bees.xp` là aggregate theo bee, không có attribution XP01–03.
Comment SQL không là constraint: FK answer chưa chặn cross-quiz; partial unique active
simulation/published content được mô tả trong comment nhưng chưa có DDL tương ứng.
Không sửa lịch sử #2 hoặc xóa Quest/spending. #9 onboarding đang ở nhánh riêng, không
coi đề xuất V5/API của #9 là đã áp dụng tại baseline này.

## Truy vấn Graphify và kết quả

Đã query trước lần tìm kiếm/đọc source đầu tiên tại đúng graph của worktree:

```text
graphify query 'Issue 81 learning schema migration API audit PostgreSQL legacy reward safety' --graph graphify-out/graph.json
graphify query 'OpenAPI schema database README migration tests manifests architecture modules' --graph graphify-out/graph.json --depth 1 --budget 4000
graphify query 'openapi V2 V3 V4 test profile' --graph graphify-out/graph.json --depth 1 --budget 3000
graphify query 'learning catalog personalization simulation controllers' --graph graphify-out/graph.json --depth 1 --budget 2000
```

Graph ban đầu1069 nodes tìm đúng V1 tables, PostgresSchemaTests, migration V2–V4 và
health controllers. Sau đó đối chiếu actual source, OpenAPI/contract, manifests và SQL.
Query đầu có truncation nên thu hẹp các query sau; không coi graph là hợp đồng runtime.

## Kế hoạch và triển khai

[Kế hoạch](../plans/issue-81.md) ghi trước khi sửa source/docs. Lựa chọn audit+test
baseline, giữ blocker phê duyệt cho DDL0.5. Không có production behavior thay đổi,
không thêm dependency. Các test mới là characterization/integration của behavior
đang có, không phải TDD RED/GREEN cho chức năng0.5 chưa được duyệt.

Docker ban đầu không chạy; coordinator khởi động Docker Desktop. Tạo container mới
`finz-issues-9-81-postgres`, image `postgres:17-alpine`, chỉ bind localhost55438, DB
`finz_issue81`; #9 dùng DB riêng `finz_issue9` tránh truncate đua nhau. Không xóa volume
hay dữ liệu có sẵn. Test tự tạo schema UUID riêng, chỉ dọn schema đó. Docker/TCP chạy
qua sandbox escalation được duyệt. PostgreSQL log xác nhận17.11.

## Các tệp thay đổi

- `.ai/plans/issue-81.md`: tiêu chí, phương án, task và command plan.
- `docs/database/learning-v0.5-audit.md`: schema diff, thiết kế đề xuất, keys/pins/transactions, legacy/no regrant/rollback, API audit và blocker BE/PO.
- `docs/database/README.md`: liên kết audit và phạm vi safety tests.
- `apps/api/src/test/java/com/finz/identity/LearningMigrationSafetyTests.java`: 5 test Flyway/PostgreSQL trên schema cách ly.
- `.ai/reports/issue-81.md`: báo cáo bằng chứng và giới hạn.
- `graphify-out/graph.json`, `graphify-out/GRAPH_REPORT.md`, `graphify-out/coverage.json`: graph local deterministic đã rebuild/validate và review phạm vi/size/privacy.

## Kiểm chứng

Trong các lệnh Maven bên dưới, môi trường test là
`JAVA_HOME=/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home`,
`TEST_DATABASE_URL=jdbc:postgresql://127.0.0.1:55438/finz_issue81`, tài khoản test-only
đúng theo cấu hình disposable; không dùng datasource production.

| Kiểm tra | Trạng thái | Lệnh / thư mục làm việc | Mã thoát | Kết quả thực tế / trích đoạn |
| --- | --- | --- | --- | --- |
| Kiểm thử RED / GREEN production0.5 | NOT RUN | — | — | Không đổi behavior production, không implement DDL0.5; không bịa red cycle. Test mới mô tả baseline đang có |
| Focused PostgreSQL | PASS | `bash mvnw -B -Dtest=LearningMigrationSafetyTests test` / `apps/api` | 0 | `Tests run: 5, Failures: 0, Errors: 0, Skipped: 0`; `BUILD SUCCESS` |
| Kiểm thử đơn vị, tích hợp, hồi quy | PASS | `bash .ai/scripts/check.sh api` → `bash mvnw -B test` / `apps/api` | 0 | `Tests run: 56, Failures: 0, Errors: 0, Skipped: 0`; Auth38, AdminBootstrap2, LearningMigrationSafety5, DemoSeed1, PostgresSchema3, Context1, CORS2, Page2, Modularity2 |
| Build / lifecycle verify | PASS | cùng runner → `bash mvnw -B verify` / `apps/api` | 0 | `Tests run: 56, Failures: 0, Errors: 0, Skipped: 0`; `BUILD SUCCESS`, JAR tạo thành công |
| Modularity | PASS | `ModularityTests` trong hai lifecycle trên | 0 | `Tests run: 2, Failures: 0, Errors: 0, Skipped: 0` |
| Lint API riêng | NOT RUN | `apps/api/pom.xml` | — | Không cấu hình plugin lint riêng; runner cũng báo NOT RUN |
| Kiểm tra kiểu riêng | NOT RUN | — | — | Java compile trong test/verify; không có tool typecheck riêng |
| Admin/mobile | NOT RUN | — | — | Không sửa client/contract/production behavior, scope audit/test backend; manifests đã đọc |
| V1 giữ nguyên tham chiếu | PASS | `cmp apps/api/src/main/resources/db/migration/V1__supplied_finz_schema.sql docs/database/finz_v2.0.0.sql` / root worktree | 0 | Không có khác biệt byte; không migration cũ nào nằm trong diff |
| Whitespace | PASS | `git diff --check` / root worktree | 0 | Không output lỗi |
| Graph local rebuild/validation | PASS | `bash .ai/scripts/graph.sh`; `python3 .ai/scripts/validate_graph.py` / root worktree | 0 | `PASS: graph integrity, current source hashes and all FINZ scopes (1111 nodes / 1899 edges)`;128 source hashes, failed_sources=[] |
| Local Markdown links | PASS | Script Python kiểm tra target tương đối của bốn tài liệu sửa/thêm / root worktree | 0 | `local markdown links: PASS` |
| Self-review toàn bộ diff / bảo mật / module / API | PASS | `git diff`, `git diff --no-index /dev/null <new-file>`, đọc toàn bộ tài liệu/test mới / root worktree | 0/1 theo git diff có thay đổi | Không thay migration/production API; test chỉ schema UUID và fixture giả; proposal/API gaps không được mô tả như đã triển khai; sửa một typo trước handoff |
| Review độc lập coordinator | PASS | Đọc source/test/audit đầy đủ và chạy lại focused PostgreSQL5 tests | 0 | Không có finding Critical/Important; BE/PO approval vẫn BLOCKED riêng |

Trích bằng chứng PostgreSQL được lưu trong report để đọc được ngoài máy local:

```text
Database: jdbc:postgresql://127.0.0.1:55438/finz_issue81 (PostgreSQL 17.11)
Migrating schema "issue81_<uuid>" to version "2 - identity integrity"
Migration of schema "issue81_<uuid>" to version "2 - identity integrity" failed! Changes successfully rolled back.
Tests run: 5, Failures: 0, Errors: 0, Skipped: 0
Tests run: 56, Failures: 0, Errors: 0, Skipped: 0
BUILD SUCCESS
```

Dòng ERROR V2 là failure được test chủ đích: auth_version=-1 làm check thứ ba lỗi,
test xác nhận cả hai check trước đó rollback, history không có failed/success V2,
reconcile field rồi retry V2–V4 thành công mà không repair. Không phải lỗi suite.
Maven có warning metadata401 từ optional Flyway/Redgate feeds và ByteBuddy dynamic
agent; các dependency cần thiết đã resolve, test/build exit0, không bypass check.
Raw log local giữ ở `.ai/local/checks/20261231T163737Z-api-31152/` và
`/tmp/finz-issue81-focused.log`; các excerpt trên mới là bằng chứng tracked.

Graph đã review: `graph.json` từ1,051,867 lên1,106,009 byte (~5.1%),1111 nodes/1899
edges/86 communities;128 source hashes,121 đường dẫn source có symbols, không đường
dẫn tuyệt đối hoặc `.env/.aws/.ai/local`. Audit có13 nodes, test có15 nodes, các phạm
vi API/admin/mobile/docs đều được validator xác nhận. Không remote model/API call.
OpenAPI JSON hiện bị extractor liệt kê skipped, nên audit contract đọc JSON/source
thật thay vì suy từ graph.16 code/config files không có symbols và5 field repairs là
warning extractor hiện có, không bỏ node/edge; failed_sources=[]. Browser/GraphML/cache
và scratch `.superpowers` giữ local/ignored, không đề nghị stage.

Coordinator chạy lại `bash mvnw -B -Dtest=LearningMigrationSafetyTests test` trên cùng DB test: exit0, `Tests run: 5, Failures: 0, Errors: 0, Skipped: 0`, `BUILD SUCCESS`; đã kiểm chứng độc lập trước commit.

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: `fc11f0c106759700ad1bea544a1b9191ba1857bc`; coordinator chạy lại focused5/5 trên chính commit này (exit0).
- Commit mã nguồn: `fc11f0c`; evidence được commit riêng, không ghi SHA của chính commit chứa report.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/85 — draft để BE/PO review.
- GitHub CI code SHA `fc11f0c106759700ad1bea544a1b9191ba1857bc`: **PASS** — api/admin/mobile/docker/tooling/checks đều SUCCESS, [run53002513437](https://github.com/duyaivy/FINZ/actions/runs/53002513437). Release SKIPPED đúng pull_request, không deploy/merge. Final-head observations được ghi trong PR body sau evidence commit.

## Rủi ro và giới hạn còn lại

- **BLOCKED** D81-01..06: BE/PO chưa duyệt stable ID, concept/family/pool/assets, legacy reward/hold/grandfather, RE15/D2/phase, API transition và DDL/backfill/lock/rollback plan.
- **BLOCKED** test migration0.5 fresh/populated và runtime retry/concurrency/XP/video/game/review: chưa có approved migration/service. Test baseline không chứng minh các ca này PASS.
- **NOT RUN** DBML v4 / DB production clone / backup-restore thực tế: chưa có nguồn hoặc quyền/dữ liệu bàn giao; audit dùng SQL tham chiếu thật trong repo.
- Không có bảng mới, migration mới, đổi lịch sử, merge/deploy hoặc thay dữ liệu ngoài DB test. Container test giữ chạy cho coordinator hoàn tất kiểm tra #9 rồi tự dọn tài nguyên test theo kế hoạch.

Lock vẫn giữ tại thời điểm báo cáo vì D81-01..06 đang BLOCKED; PR draft là tài liệu review, chưa phải phê duyệt thiết kế hoặc lệnh triển khai.

## Review và tích hợp main ngày 2027-01-02

- Review mới toàn bộ audit và test, đối chiếu Issue #81 và source SQL/Flyway; reviewer độc lập không phát hiện P0/P1. Phạm vi merge chỉ audit/proposal và characterization tests V1–V4; các quyết định D81-01..06 vẫn BLOCKED, không phê duyệt hoặc triển khai DDL0.5.
- Hợp nhất main `68eddb0`; chỉ conflict Graphify. Rebuild local từ source kết hợp, không sửa migration cũ hoặc bỏ chức năng Admin đã merge.
- `TEST_DATABASE_URL=jdbc:postgresql://127.0.0.1:55439/finz_review TEST_DATABASE_USERNAME=finz_test TEST_DATABASE_PASSWORD=test-only bash .ai/scripts/check.sh api` tại root worktree: PASS, exit 0 cả test/verify. PostgreSQL disposable17; 65 tests, failures/errors/skipped đều 0, `BUILD SUCCESS`. Không truy cập DB thật.
- Graph validator PASS 1240 nodes / 2221 edges trước bổ sung evidence; rebuild lại trước commit. API lint riêng NOT RUN vì không cấu hình. CI head mới kiểm tra trực tiếp trước merge.

### Kiểm tra sau merge onboarding #86

- Main `5c4b2be` đã có V5 onboarding; audit vẫn mô tả baseline V1–V4 và không phê duyệt DDL Learning0.5. README giữ cả hướng dẫn onboarding và audit.
- Chạy lại `bash .ai/scripts/check.sh api` với DB test riêng như trên: PASS, test/verify exit0;78 tests, failures/errors/skipped=0, `BUILD SUCCESS`. Gồm V4 characterization5 tests và V5 onboarding13 tests cùng toàn bộ regression/module boundaries.
- CI head cũ `0aabb53` PASS nhưng không dùng thay CI head sau resolve main mới; head mới phải xanh trước merge. Issue #81 giữ mở cho BE/PO chốt D81-01..06 và triển khai/kiểm chứng Learning0.5 sau này.
