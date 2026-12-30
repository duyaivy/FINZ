# Issue #10 — Role USER/ADMIN và ownership

- URL: https://github.com/duyaivy/FINZ/issues/10
- Codex, 2026-12-29; nhánh ai/issue-10-be-05-p0-sprint-1-role-user-admin-v-ki-m-tra-ownership.
- Tổng thể local: PASS; code-head CI PASS; CI evidence-head được cập nhật ở PR body.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| 401 anonymous, 403 USER vào admin, ADMIN gọi method quản trị thành công | PASS | HTTP integration test thật trên test-only controller/service có @PreAuthorize; /api/admin filter giữ nguyên |
| USER đọc dữ liệu người khác và ADMIN đọc dữ liệu riêng owner khác bị chặn | PASS | methodAuthorizationRejectsIdorAndAdminPrivateDataBypass |
| Chặn role injection, khóa account và revoke session | PASS | registration injection và existing JWT/session tests; thêm disabled/đổi role/logout family độc lập |
| CORS theo môi trường | PASS | HTTP preflight trusted/untrusted + CorsConfigTests fail-fast wildcard/path/credentials |
| Review, hướng dẫn và không secret | PASS | Review độc lập, docs/api/authorization.md; diff và module test |

## Kiến trúc và Graphify

Baseline đã có JWT role user/admin, account/session checks và /api/admin role filter. Bổ sung @EnableMethodSecurity, public Ownership chỉ chấp nhận authenticated JwtAuthenticationToken và subject khớp UUID owner; không admin bypass. Export riêng class qua Modulith named interface identity::authorization; không mở internal entity/store/service. /me hiện lấy subject nên không có userId client để IDOR. Chưa có spending production; fixture HTTP/service nằm trong test configuration, không claim đã có spending API.

`graphify query "IdentitySecurity AuthIntegrationTests CorsConfig IdentityService" --graph graphify-out/graph.json --depth 1` dẫn tới filter, services và test. `graphify explain "identity" --graph graphify-out/graph.json` liệt kê package-info; source xác nhận module closed. Cross-check source thực tế trước sửa. `bash .ai/scripts/graph.sh` local deterministic, kiểm tra graph integrity/coverage, đường dẫn tương đối và không credential/cache/browser artifacts trước stage.

Kế hoạch: [.ai/plans/issue-10.md](../plans/issue-10.md). Tệp: IdentitySecurity bật method auth; Ownership public policy; AuthErrors map 401/403 từ method; CorsConfig validate exact origins; AuthIntegrationTests, CorsConfigTests và ModularityTests; docs/api/authorization.md; graph/report/plan.

## Kiểm chứng

Java21; PostgreSQL17 disposable. Full final runner dùng `TEST_DATABASE_URL=jdbc:postgresql://localhost:55432/finz_issue_10_test` từ root worktree; không dùng database có dữ liệu thật.

| Kiểm tra | Trạng thái | Lệnh / cwd | Exit | Bằng chứng |
| --- | --- | --- | --- | --- |
| RED method auth | PASS | bash mvnw -B -Dtest=AuthIntegrationTests#methodAuthorizationRejectsIdorAndAdminPrivateDataBypass test / apps/api | 1 | expected403 but200 trước bật method security |
| RED CORS | PASS | bash mvnw -B -Dtest=CorsConfigTests test / apps/api | 1 | wildcard/origin chứa path chưa bị từ chối |
| RED module export review fix | PASS | bash mvnw -B -Dtest=ModularityTests test / apps/api | 1 | named interface authorization chưa tồn tại |
| GREEN unit/integration/regression | PASS | bash .ai/scripts/check.sh api / root | 0 | test+verify exit0; 37 tests, Failures0 Errors0 Skipped0; BUILD SUCCESS |
| Build | PASS | bash mvnw -B verify / apps/api, qua runner | 0 | JAR repackaged, BUILD SUCCESS |
| Module boundaries/public interface | PASS | ModularityTests trong runner | 0 | Ownership exported; IdentityService không exported |
| Workflow | PASS | bash .ai/scripts/check.sh workflow / root | 0 | guards/shell-syntax/whitespace exit0 |
| Lint API riêng | NOT RUN | Chưa có plugin cấu hình | — | Không suy luận PASS |
| Admin/mobile | NOT RUN | Không đổi client/token/endpoint contract | — | Kiểm tra client toàn diện đã thực hiện trong BE-02 #7, không claim chạy lại ở nhánh này |
| Review độc lập | PASS | review_issue10 rồi đối chiếu/fix một lượt | — | Không Critical; thiếu module export đã sửa type-level @NamedInterface và RED→GREEN + full suite |

## Commit, PR và CI

- SHA mã nguồn đã kiểm thử: bf95209bae6ce3870a579ee8daffa9e762ffb94a (nội dung khớp full suite37 tests trước commit).
- PR: https://github.com/duyaivy/FINZ/pull/78.
- CI code-head: PASS — https://github.com/duyaivy/FINZ/actions/runs/52563719248 trên SHA bf95209bae6ce3870a579ee8daffa9e762ffb94a; api/admin/mobile/docker/tooling SUCCESS. Aggregator/final evidence-head được quan sát và ghi ở PR body; release không chạy trên PR.

## Giới hạn và quyết định

Rule owner chỉ là API policy; module nghiệp vụ phải lấy owner từ DB/query theo principal và dùng guard qua Spring proxy. Không bảo vệ self-invocation hoặc job tạo context giả; docs hướng dẫn rõ. Public health giữ nguyên, không được đưa dữ liệu riêng vào đó. Rate limiting gateway ngoài phạm vi.

Minor deferred từ review: CORS hiện chấp nhận origin có dấu hai chấm nhưng port rỗng như https://admin.example.com:; không wildcard hoặc cấp quyền origin khác, browser origin chuẩn thường không khớp nên có thể gây lỗi cấu hình/không truy cập. Chưa thêm test trực tiếp cho principal không phải JWT/null owner (guard có check fail-closed). Không claim các edge này đã được test.

Các PR #7/#10 có overlap AuthErrors và test Auth; khi tích hợp sau human review cần giữ shared advice của #7 cùng method authorization 401/403 của #10, không khôi phục advice cũ. Không merge/deploy trong task này.
