# BE-02 — Kế hoạch hợp đồng API

> Execution: superpowers:executing-plans; TDD và review độc lập cuối nhánh.

**Goal:** Hoàn thiện #7: hợp đồng HTTP thống nhất cho React/Flutter.
**Spec:** https://github.com/duyaivy/FINZ/issues/7 và docs/api/auth.md.
**Architecture:** Dùng kiểu lỗi/DTO công khai trong shared.api; advice shared không phụ thuộc identity. AuthFailure kế thừa lỗi chung; security dùng chung error writer. Giữ /api/auth và health để tương thích; API nghiệp vụ mới /api/v1. OpenAPI tĩnh được version control để mock cả endpoint chưa triển khai.
**Tech:** Java 21, Spring Boot 4, PostgreSQL, JUnit, Jackson 3.

## Global Constraints
- Không đổi schema hoặc contract token; không trả entity, stack trace, token/password trong lỗi.
- Chỉ sửa worktree issue; không merge/deploy. Shared không import identity.
- Báo cáo FE/MB review là BLOCKED đến khi có review thật.

## Review Focus
- Correlation ID do client gửi phải giới hạn và không cho log injection.
- Các lỗi security trước MVC cũng có cùng shape/correlation.
- 404, lỗi kiểu dữ liệu, JSON, method/media type giữ HTTP semantics.
- OpenAPI phân biệt endpoint thực thi và đề xuất, không chứa đáp án quiz trước nộp.
- Pagination giới hạn size/overflow và có thứ tự ổn định do endpoint quyết định.

### Task 1: Lỗi HTTP và correlation
Files: shared/api/ApiError.java, ApiFailure.java, ApiErrors.java; shared/config/CorrelationFilter.java; identity/api/AuthErrors.java (xóa), identity/internal/AuthFailure.java, IdentitySecurity.java; AuthIntegrationTests.java.
Interfaces: ApiFailure(status,code), ApiError.write(response,status,code); errors gồm code/message/correlationId/errors (field+code).
- [ ] Thêm test HTTP validation, correlation header/body, 401/403, 404/409/500, 405/415, server không lộ dữ liệu. RED: Maven focused test thất bại vì thiếu correlation.
- [ ] Implement advice dùng status/code an toàn và filter với UUID correlation, Cache-Control no-store.
- [ ] GREEN: focused tests và full API runner đều exit 0.

### Task 2: Phân trang và hợp đồng OpenAPI
Files: shared/api/PageRequest.java, PageResponse.java, test shared/api/PageContractTests.java, docs/api/openapi.json, docs/api/contract.md.
Interfaces: PageRequest(page,size), offset(); PageResponse<T>(items,page,size,totalElements) + totalPages().
- [ ] RED: test biên pagination, immutable DTO, tổng trang. Chưa có kiểu nên compile fail.
- [ ] Implement giới hạn page>=0, size 1..100, offset long; total không âm; immutable list.
- [ ] OpenAPI 3.1 mô tả Auth đang có và Learning/Quiz đề xuất, ví dụ request/response/error và security/pagination/correlation. Không thêm endpoint giả vào production.
- [ ] GREEN: tests, parse/validate OpenAPI, full API verify; kiểm tra clients health tương thích; admin/mobile runner nếu khả dụng.

## Completion
- [ ] Regenerate local graph, kiểm tra coverage/size/privacy, diff review.
- [ ] Báo cáo tiếng Việt .ai/reports/issue-7.md, conventional code commit, push branch, PR tiếng Việt Closes #7; CI current SHA; evidence commit riêng.
