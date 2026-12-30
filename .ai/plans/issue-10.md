# BE-05 — Role và ownership

> Execution: superpowers:executing-plans; TDD và review độc lập.

**Goal:** #10, bảo vệ theo role và dữ liệu owner.
**Spec:** https://github.com/duyaivy/FINZ/issues/10, docs/api/auth.md.
**Architecture:** Giữ JWT/session/account validation hiện có. Bật method security và cung cấp Ownership trong identity.api cho module khác dùng; guard chỉ so với principal đã xác thực, không tự cho admin bypass. Production /me vốn lấy subject, không nhận userId. Test fixture riêng kiểm chứng method authorization/IDOR; không thêm spending endpoint giả.
**Tech:** Java21/Spring Security/PostgreSQL/JUnit.

## Global Constraints
- Role database lowercase user/admin; đăng ký không nhận role/status.
- Admin không được đọc dữ liệu riêng user khác; không import identity.internal từ module khác.
- Không chỉnh schema hoặc token format; giữ health GET công khai, các route mới yêu cầu authentication.

## Review Focus
- Method authorization phải hoạt động bên ngoài /api/admin, gồm 401/403 và admin thành công.
- IDOR: owner được phép, user khác/admin khác owner bị 403, UUID null/invalid fail closed.
- Account suspended/disabled, role/authVersion thay đổi, logout/refresh reuse vô hiệu access như baseline.
- CORS chỉ trusted exact origins, không wildcard/credentials, chặn origin lạ và preflight sai.
- Test controllers chỉ sống dưới test configuration, không bị component scan ở context khác.

### Task 1: Method/ownership authorization
Files: identity/internal/IdentitySecurity.java; identity/api/Ownership.java; identity/api/AuthErrors.java; test identity/AuthIntegrationTests.java.
Interfaces: bean ownership.isOwner(UUID ownerId), @PreAuthorize("@ownership.isOwner(#ownerId)"); @EnableMethodSecurity.
- [ ] RED: test HTTP gọi service được method guard: user vào admin method 403, admin 200; owner 200, user khác/admin 403. Unauthenticated 401. Baseline chưa bật method auth nên 200.
- [ ] Implement guard và map AccessDeniedException 403, AuthenticationException 401.
- [ ] GREEN focused test và full API runner.

### Task 2: CORS và regression
Files: shared/config/CorsConfig.java; tests shared/config/CorsConfigTests.java, identity/AuthIntegrationTests.java; docs/api/authorization.md.
- [ ] RED cấu hình wildcard/origin có path bị reject; list trimmed/deduplicated; origin trống không mở CORS. HTTP preflight origin hợp lệ 200, origin lạ 403; không credentials.
- [ ] Implement exact http/https origins, validate fail fast. Tránh wildcard fallback từ cấu hình sai.
- [ ] Regression role injection/suspension/auth_version/logout/replay giữ nguyên; bổ sung disabled và role change/session revocation.
- [ ] Full runner test+verify, Modulith, graph local, review, report, PR Closes #10 và CI. Không merge/deploy.

## PR #78 conflict repair — 2026-12-30

User explicitly requested repairing this PR. Resume its existing clean worktree with one fresh Issue lock; integrate `origin/main` d0a4d741002b70ddacbbe45c138f8b020f2c56ab into the feature branch without rewriting history.

- Keep shared `ApiErrors`/`ApiFailure` and correlation responses from main; remove obsolete identity `AuthErrors` advice.
- Combine test configuration imports and retain every contract and authorization test from both parents.
- Retain method security, narrow ownership API and strict CORS together with exposed correlation headers.
- Regenerate the graph locally, review both parent diffs, run available unit/module and workflow checks, then publish and inspect current-head CI for PostgreSQL integration, app builds and Docker smoke.
