# Issue #7 — REST API contract và hạ tầng xử lý lỗi

- URL: https://github.com/duyaivy/FINZ/issues/7
- Agent/ngày: Codex, 2026-12-29; nhánh ai/issue-7-be-02-p0-sprint-1-rest-api-contract-v-h-t-ng-x-l-l-i.
- Tổng thể: BLOCKED — chờ FE/MB review hợp đồng Learning/Quiz đề xuất; mã nguồn đã kiểm chứng local.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| OpenAPI ví dụ Auth/Learning/Quiz request/response/error | PASS | docs/api/openapi.json, validator: `docs/api/openapi.json: OK` |
| FE/MB review | BLOCKED | Chưa có review thật; Learning/Quiz đánh dấu proposed-review-required |
| Validation, lỗi chuẩn, health, không stack trace | PASS | AuthIntegrationTests, PageContractTests; full suite 37 tests |
| Review code, hướng dẫn, không secret | PASS | Review độc lập, docs/api/contract.md; diff được kiểm tra |

## Kiến trúc, Graphify và triển khai

Giữ Auth /api/auth và health hiện có; shared.api chứa ApiFailure/ApiError/ApiErrors và DTO phân trang, không phụ thuộc identity. Identity AuthFailure kế thừa public failure; security dùng chung writer. FilterRegistrationBean đăng ký correlation trước security và tránh Modulith CGLIB trên final servlet init. X-Correlation-ID chỉ nhận UUID, lỗi có errors field/code không chứa giá trị. API mới /api/v1; Learning/Quiz mới là mock contract chờ BA/FE/MB. Client React chỉ fetch /api/health, Flutter chưa có HTTP client nên không cần thay đổi call sites.

Truy vấn: `graphify query "SecurityConfig AuthException AuthController AuthService session OpenAPI tests" --graph graphify-out/graph.json --depth 1`; `graphify query "shared api WebConfig application.yml" --graph graphify-out/graph.json --depth 1`. Query dẫn tới AuthErrors, IdentitySecurity, AuthIntegrationTests; cross-check source thực tế. Graph query với --depth 0 bị CLI từ chối; chạy lại --depth 1. Graph baseline trong checkout ban đầu cũ; worktree từ origin/main có graph đúng 929 nodes. Sau thay đổi dùng `bash .ai/scripts/graph.sh` local deterministic; graph dưới 1 MB, chỉ đường dẫn tương đối, không credential hoặc browser/cache artifacts được stage.

Kế hoạch: [.ai/plans/issue-7.md](../plans/issue-7.md). Thay đổi chính: shared/api/{ApiError,ApiErrors,ApiFailure,PageRequest,PageResponse}; shared/config/{CorrelationConfig,CorrelationFilter,CorsConfig}; bỏ identity/api/AuthErrors, sửa AuthFailure và security writer; bổ sung HTTP/DTO tests, contract/OpenAPI và graph.

## Kiểm chứng

Mọi runner từ root worktree; Maven từ apps/api. Test dùng PostgreSQL17 disposable; final runner có `TEST_DATABASE_URL=jdbc:postgresql://localhost:55432/finz_issue_7_test`. Java21 qua Homebrew.

| Kiểm tra | Trạng thái | Lệnh | Exit | Bằng chứng |
| --- | --- | --- | --- | --- |
| Baseline môi trường | FAIL | bash .ai/scripts/check.sh api | 1 | Sandbox Maven cache bị chặn; lần có quyền đầy đủ thì PostgreSQL localhost:55432 refused; sau đó tạo container test không volume dữ liệu thật |
| RED HTTP | PASS | bash mvnw -B -Dtest=AuthIntegrationTests#correlationCoversValidationSecurityAndHealth+standardizesMvcAndSecurityErrorsWithoutInternalDetails test | 1 | 2 failures: thiếu X-Correlation-ID; expected409 but500 |
| RED pagination | PASS | bash mvnw -B -Dtest=PageContractTests test | 1 | Không có PageRequest/PageResponse trước triển khai |
| RED review fixes | PASS | bash mvnw -B -Dtest=AuthIntegrationTests#malformedTypedInputsAre400AndInvalidReturnValueIs500+invalidControllerReturnIs500 test | 1 | 2 failures: expected400 but500; expected500 but400 |
| Unit/integration/regression GREEN | PASS | bash .ai/scripts/check.sh api | 0 | test và verify exit0; 37 tests, Failures0, Errors0, Skipped0; BUILD SUCCESS |
| Build API | PASS | runner verify: bash mvnw -B verify | 0 | BUILD SUCCESS, JAR repackaged |
| OpenAPI | PASS | uv tool run --from openapi-spec-validator openapi-spec-validator docs/api/openapi.json | 0 | docs/api/openapi.json: OK |
| Admin | PASS | bash .ai/scripts/check.sh admin | 0 | npm ci/lint/build exit0 |
| Mobile | PASS | bash .ai/scripts/check.sh mobile | 0 | dependencies/analyze/format/test/build APK exit0 |
| Workflow | PASS | bash .ai/scripts/check.sh workflow | 0 | guards, shell-syntax, whitespace exit0 |
| API lint, admin test/typecheck riêng | NOT RUN | Không có script/plugin cấu hình | — | Không coi build là test/typecheck |
| Graph | PASS | bash .ai/scripts/graph.sh | 0 | graph integrity, current source hashes and all FINZ scopes |
| Review độc lập | PASS | review_issue7, sau đó đối chiếu/fix một lượt | — | Không Critical; typed parameter trả500 đã sửa bằng TypeMismatchException handler; return validation400 được regrade Important và sửa500; cả hai RED→GREEN, full suite xanh |

Các lỗi trung gian đã giải quyết: filter bị Modulith proxy làm init NPE; test nhầm admin health là protected (giữ health public, kiểm tra /api/admin/users); phép so sánh lỗi login cập nhật để loại duy nhất correlationId sinh riêng mỗi request. Không nới điều kiện bảo mật hoặc bỏ assertion dữ liệu trung tính.

## Commit, PR và CI

- SHA mã nguồn đã kiểm thử: eeb71aba09163319af64ffed2d6157ecac068232 (nội dung source khớp full suite 37 tests trước commit).
- PR: https://github.com/duyaivy/FINZ/pull/77 (draft chờ BA/FE/MB).
- CI mã nguồn: PASS — https://github.com/duyaivy/FINZ/actions/runs/52563275072 trên SHA eeb71aba09163319af64ffed2d6157ecac068232; api/admin/mobile/docker/tooling/checks SUCCESS. release SKIPPED đúng điều kiện PR, không deploy. CI evidence-head sẽ được ghi ở PR body sau khi push commit báo cáo.

## Rủi ro và giới hạn

BLOCKED FE/MB và BA review các mock Learning/Quiz; các API nghiệp vụ này chưa triển khai trong #7. Không cấu hình route Swagger UI production; tài liệu OpenAPI nằm trong repo để import/mock. Không thay đổi endpoint nghiệp vụ của issue khác. Pagination DTO không tự áp ordering vào query chưa tồn tại. Correlation filter hiện phục vụ request đồng bộ; endpoint async mới cần truyền MDC context theo executor. Không log dữ liệu lỗi nhạy cảm. Không merge/deploy.
