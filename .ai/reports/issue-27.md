# Issue #27 — Admin API người dùng và audit cơ bản

- URL Issue: https://github.com/duyaivy/FINZ/issues/27
- Agent / ngày thực hiện: Codex / 2027-01-01
- Nhánh: `ai/issue-27-be-14-p1-sprint-1-admin-api-ng-i-d-ng-v-audit-c-b-n`
- Worktree: `.ai/worktrees/ai-issue-27-be-14-p1-sprint-1-admin-api-ng-i-d-ng-v-audit-c-b-n`
- Kết quả tổng thể: BLOCKED — mã nguồn/test/build cục bộ PASS; chờ review độc lập và CI do coordinator công bố.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| ADMIN tìm kiếm/lọc/phân trang; DTO không có tài chính/auth secret | PASS | Test HTTP PostgreSQL thật kiểm tra items/tổng/trang rỗng, q/role/status, literal wildcard/SQL injection, chính xác 5 trường DTO |
| USER bị 403, kể cả sửa chính mình hoặc tài khoản khác; anonymous 401 | PASS | `userCannotListOrChangeOwnOrAnotherAccount` |
| Đổi trạng thái có audit, token tài khoản khóa không dùng được | PASS | `suspensionAuditsAndRevokesAllSessionsPermanentlyAcrossUnlock`: mọi phiên bị revoke, tăng auth_version, token cũ không hồi sinh sau mở khóa |
| Validation, admin cuối, concurrency và ownership | PASS | Payload thừa/giả adminId/role, status sai/disabled/no-op, user không tồn tại; 2 admin tự khóa đồng thời chỉ 1 thành công |
| Phiên actor bị revoke trong lúc chờ không thực thi thay đổi | PASS | Test race `waitingMutationRechecksRevokedActorSession` kiểm tra lại phiên sau lock |
| Audit và thay đổi tài khoản/phiên là atomic | PASS | `auditFailureRollsBackStatusAndRevocation` tạo lỗi constraint audit thật và xác nhận rollback status/auth_version/session |
| Hướng dẫn/test và không commit secret | PASS | `docs/api/admin-users.md`, OpenAPI, review diff và graph paths/privacy; chỉ dữ liệu test giả |
| PR được review và CI | NOT RUN | Coordinator thực hiện sau bàn giao |

## Phân tích kiến trúc ban đầu

`IdentityStore.validAccess` kiểm tra PostgreSQL cho mỗi bearer: user active/verified, role/auth_version hiện tại, session còn hạn/chưa revoke. `users` có status active/suspended/disabled và `admin_audit_logs` có JSONB changes, FK admin_id. Admin trước đó chỉ có health; React đã khai báo `/api/v1/admin/users` và shape phân trang dùng chung. Mobile tại base chỉ có scaffold, không gọi admin API.

Identity sở hữu users/auth_sessions; admin dùng `identity::account-management`, không import internals. `AdminUsersService` mở transaction để identity đổi status/revoke rồi insert audit; propagation MANDATORY ở mutation identity ngăn gọi mutation tách transaction. Không sửa migration đã áp dụng, không thêm dependency.

## Truy vấn Graphify và kết quả

Nguồn: graph chung của đúng worktree, generation local deterministic qua adapter FINZ.

- `graphify query 'Admin user status audit IdentityService IdentityStore auth integration postgres schema' --graph graphify-out/graph.json --depth 1`: định vị service/store, schema, AuthIntegrationTests; kết quả rộng bị cắt nên tiếp tục query hẹp.
- `graphify query 'IdentitySecurity AuthController AuthDtos PageResponse ApiErrors pom.xml pubspec package.json architecture modules database README check.sh' --graph graphify-out/graph.json --depth 1 --budget 4500`: định vị security, manifest và pagination.
- `graphify query 'NamedInterface authorization Ownership user_status enum' --graph graphify-out/graph.json --depth 1 --budget 1500`: định vị named interface hẹp và guard ownership.
- `graphify query 'ResourceListPage createApiClient users' --graph graphify-out/graph.json --depth 1 --budget 2000`: định vị client React hiện có trước khi đối chiếu source route/DTO.
- `graphify path 'AdminHealthController' 'Ownership' --graph graphify-out/graph.json`: không có directed path; không suy diễn runtime dependency từ kết quả này.
- `graphify explain 'IdentityStore' --graph graphify-out/graph.json` báo ambiguous; chạy lại `graphify explain 'apps_api_src_main_java_com_finz_identity_internal_identitystore_identitystore' --graph graphify-out/graph.json` và kiểm tra mã nguồn thật.

## Kế hoạch và triển khai

Xem `.ai/plans/issue-27.md`. Hai endpoint canonical: `GET /api/v1/admin/users` và `PATCH /api/v1/admin/users/{userId}/status`. Giữ bảo vệ prefix legacy `/api/admin/**`; thêm prefix v1 vào allowlist ADMIN. List có sort ổn định created_at,id; size tối đa100, q literal tối đa100 ký tự. DTO chỉ id/email/displayName/role/status; no-store.

Chỉ active↔suspended; disabled terminal, no-op 409. Bảo vệ admin cuối tính theo verified+active; unverified không tính fallback. PostgreSQL transaction advisory lock `270027` serialize các mutation quản trị giữa instances; sau lock kiểm tra lại actor, session và auth_version. Tăng auth_version và revoke mọi session target ở cả hai chiều, nên token cũ không hồi sinh sau mở khóa. Audit chỉ có actor/target UUID, action/entity và before/after status; không có email/free text/financial/token.

Quyết định: endpoint dùng v1 để khớp client hiện có; permanent disable và UI thao tác status nằm ngoài phạm vi khóa/mở khóa. Các mutation quản trị serialize là trade-off có chủ đích cho MVP, tránh race mất admin cuối.

## Các tệp thay đổi

- `apps/api/src/main/java/com/finz/admin/api/AdminUsersController.java`: HTTP/validation/no-store.
- `apps/api/src/main/java/com/finz/admin/internal/AdminUsersService.java`: orchestration transaction và audit append.
- `apps/api/src/main/java/com/finz/identity/api/AdminAccounts.java`: named interface và DTO tối giản.
- `apps/api/src/main/java/com/finz/identity/internal/AdminAccountService.java`: query/filter/page, actor validation, state/last-admin/revoke.
- `apps/api/src/main/java/com/finz/identity/internal/IdentitySecurity.java`: ADMIN prefix v1.
- `apps/api/src/test/java/com/finz/admin/AdminUsersIntegrationTests.java`: 8 test HTTP/PostgreSQL mới.
- `apps/api/src/test/java/com/finz/ModularityTests.java`: kiểm tra interface được export, internal implementation không export.
- `docs/api/admin-users.md`, `docs/api/openapi.json`: hướng dẫn và contract implemented.
- `.ai/plans/issue-27.md`, báo cáo này và 3 artifact graph được review.

## Kiểm chứng

Database dùng container PostgreSQL17 disposable riêng `finz-issue-27-test`, bind `127.0.0.1:55427`, database `finz_issue_27_test`; không truncate/reset database dùng chung. Java21 ở `/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home`. Các lệnh Maven có `JAVA_HOME` và `TEST_DATABASE_URL/USERNAME/PASSWORD` trỏ riêng test (không dùng secret thật).

| Kiểm tra | Trạng thái | Lệnh / thư mục làm việc | Mã thoát | Kết quả thực tế / trích đoạn |
| --- | --- | --- | --- | --- |
| RED endpoint | PASS | `bash mvnw -B -Dtest=AdminUsersIntegrationTests test` / `apps/api` | 1 | `Tests run: 7, Failures: 6, Errors: 0, Skipped: 0`; expected200/409/400, actual404 vì endpoint chưa tồn tại |
| GREEN đầu tiên + module | PASS | `bash mvnw -B -Dtest=AdminUsersIntegrationTests,ModularityTests test` / `apps/api` | 0 | `Tests run: 10, Failures: 0, Errors: 0, Skipped: 0`; `BUILD SUCCESS` |
| RED race actor | PASS | `bash mvnw -B '-Dtest=AdminUsersIntegrationTests#waitingMutationRechecksRevokedActorSession' test` / `apps/api` | 1 | `Tests run: 1, Failures: 1, Errors: 0`; expected403, actual200; nguyên nhân chỉ kiểm tra actor status sau lock, thiếu session revalidation |
| GREEN/hồi quy HTTP/DB/đơn vị/module | PASS | `bash .ai/scripts/check.sh api` → `bash mvnw -B test` / root → `apps/api` | 0 | `Tests run: 60, Failures: 0, Errors: 0, Skipped: 0`; gồm 8 test admin mới, 38 AuthIntegrationTests và 3 Modulith tests; `BUILD SUCCESS` |
| Build verify | PASS | `bash .ai/scripts/check.sh api` → `bash mvnw -B verify` / `apps/api` | 0 | `Tests run: 60, Failures: 0, Errors: 0, Skipped: 0`; executable JAR; `BUILD SUCCESS` |
| Java typecheck | PASS | Maven compiler trong test lifecycle / `apps/api` | 0 | Compile main/test thành công; không cấu hình typecheck riêng |
| API lint riêng | NOT RUN | — | — | Không cấu hình trong pom.xml |
| OpenAPI JSON/refs/tương thích cũ | PASS | Python parse JSON, resolve local refs và so sánh mọi path/schema cũ với HEAD / root | 0 | `PASS: valid JSON, all local refs resolve, existing contracts unchanged, ADMIN bearer routes present` |
| Graph local | PASS | `bash .ai/scripts/graph.sh`; `python3 .ai/scripts/validate_graph.py` / root | 0 | `PASS: graph integrity, current source hashes and all FINZ scopes (1198 nodes / 2136 edges)`; 151 file, parser sửa 5 field, không bỏ node/edge |
| Graph privacy/size | PASS | Python kiểm tra source path và nội dung / root | 0 | graph.json 1,227,140 bytes, relative paths; không có task-local credential/lock token |
| Whitespace | PASS | `git diff --check` / root | 0 | Không output |
| Client regression build | NOT RUN | — | — | API mới; source React/mobile đã đối chiếu, các task #17/#21 kiểm chứng client riêng; không đổi code client trong #27 |
| Review toàn diff | PASS | Đọc toàn bộ source mới, diff, untracked files / root | 0 | Sửa race stale actor theo RED→GREEN; không có internal cross-module import, migration edit, token/PII dư thừa trong audit |
| Review độc lập | NOT RUN | — | — | Chờ coordinator phân công reviewer sau code commit |

Raw log giữ cục bộ tại `.ai/local/checks/20270101T134243Z-api-10784/` và `/private/tmp/finz-issue-27-*.log`; bảng trên chép excerpt đã review để người khác không phụ thuộc local paths.

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: NOT RUN — coordinator ghi sau code commit.
- Commit evidence: coordinator ghi riêng sau publish/CI; không ghi SHA tự tham chiếu.
- URL Pull Request: NOT RUN
- Trạng thái GitHub CI / SHA đã quan sát / liên kết: NOT RUN — chưa publish.

## Rủi ro và giới hạn còn lại

- BLOCKED: review độc lập và CI chưa hoàn tất tại thời điểm bản nháp.
- NOT RUN: lint riêng không cấu hình; không claim frontend/emulator kiểm chứng cho riêng issue backend.
- List dùng READ_COMMITTED nên total và items có thể phản ánh hai thời điểm nếu tài khoản được tạo đồng thời; order ổn định và giới hạn page giữ nguyên.
- Tất cả mutation admin tuần tự hóa qua advisory lock; phù hợp MVP nhưng cần đánh giá tải nếu quản trị số lượng lớn.
- Không thêm endpoint đọc/sửa/xóa audit, đổi role, permanent disable hoặc UI status.
