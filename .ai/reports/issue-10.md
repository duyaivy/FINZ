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

## PR #78 conflict repair — 2026-12-30

This section supersedes earlier integration warnings and check results for the updated branch. Original head: `074b932ce41d0c25448068df7006b4d2590225f9`; incorporated main: `d0a4d741002b70ddacbbe45c138f8b020f2c56ab`.

Resolved modify/delete on `AuthErrors.java` by honoring main's removal: shared `ApiErrors` already handles AuthenticationException/AccessDeniedException and `AuthFailure` now extends `ApiFailure`. Combined AuthorizationProbe/GuardedData and ContractProbe imports and kept both test groups. Auto-merged IdentitySecurity retains method authorization and shared error writer; CORS retains validation plus exposed X-Correlation-ID. Graph conflicts were resolved by deterministic local regeneration.

Graph commands: `graphify query "issue.py lock verify-publish"`, `graphify query "GlobalExceptionHandler ApiErrors AuthFailure IdentitySecurity"`, `graphify query "Tests DatabaseIntegrationTests ApiApplicationTests ModularityTests CorsConfigTests PageContractTests"`, each using the worktree graph; cross-checked actual files and both parent diffs. Queries during the unresolved graph conflict could not parse the graph; restored its HEAD snapshot for queries, then rebuilt from resolved sources.

| Check | Result | Command / cwd | Exit | Evidence |
| --- | --- | --- | --- | --- |
| Compile all production/test sources; focused unit/module regression | PASS | `JAVA_HOME=<Java21> bash mvnw -B -Dtest=ModularityTests,CorsConfigTests,PageContractTests test` / apps/api | 0 | Tests run: 6, Failures: 0, Errors: 0, Skipped: 0; BUILD SUCCESS |
| Workflow guards | PASS | `python3 -m unittest discover -s .ai/tests -v` / worktree root | 0 | Ran 14 tests; OK |
| Parent test preservation | PASS | Compare @Test method names against both Git parents / root | 0 | All 26 prior PR methods and all 27 main methods retained (30 unique combined) |
| Graph | PASS | `bash .ai/scripts/graph.sh`; `python3 .ai/scripts/validate_graph.py` / root | 0 | 122 files, 1034 nodes, 1683 edges before evidence updates; local deterministic extraction; JSON valid, relative sources, approximately 970 KB graph, no private/server/cache artifacts staged |
| Local full integration/build | BLOCKED | PostgreSQL prerequisite check / root | 1 | Docker daemon unavailable; libpq initdb lacks postgres server. No existing database accessed. Full suite delegated to configured GitHub CI PostgreSQL service |
| Independent reviewer | NOT RUN | Serial diff review / root | — | No separate reviewer invoked for this conflict repair; checked both parent diffs, no tests dropped, no privilege or API contract relaxation |
| Updated code-head CI | PASS | `gh run view 52747507443` / root | 0 | All six required jobs succeeded; release skipped by PR condition |

No new behavior was requested; conflict reproduction was `git merge --no-commit --no-ff origin/main` (exit 1, five conflicted paths). Existing regression suites are retained; no new RED/GREEN behavior cycle claimed. No dependency upgrades.

### Conflict repair publication and CI evidence

- Tested repair commit: `1cdcd4fa6c3743697fb26d70b1c6f16947f2854b` (parents: original PR head and `d0a4d741002b70ddacbbe45c138f8b020f2c56ab`). Corrected the initial draft base SHA to the actual fetched main parent.
- GitHub reports `MERGEABLE` after publication. No force push or PR merge performed.
- Local workflow runner: `bash .ai/scripts/check.sh workflow`, root, exit 0; guards/shell-syntax/whitespace PASS.
- CI API evidence: `bash .ai/scripts/check.sh api`, root, test exit 0 and verify exit 0. Downloaded api-evidence Surefire XML confirms **43 tests, 0 failures, 0 errors, 0 skipped**. PostgreSQL17 service isolated in CI. Local full integration remains BLOCKED as documented, satisfied in CI.
- CI run: https://github.com/duyaivy/FINZ/actions/runs/52747507443, conclusion success on the exact repair SHA.

| Code-head CI job | Result | Evidence |
| --- | --- | --- |
| api | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52747507443/job/163255856537) |
| tooling | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52747507443/job/163255857006) |
| admin | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52747507443/job/163255857050) |
| docker | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52747507443/job/163255857115) |
| mobile | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52747507443/job/163255857263) |
| checks | PASS | [CI](https://github.com/duyaivy/FINZ/actions/runs/52747507443/job/163257930909) |

Evidence is committed separately. Final evidence-head SHA/check observations are recorded in the PR body to avoid a self-referential commit SHA. Separate API lint and absent client test/typecheck scripts remain NOT RUN, as described by the configured runners.
