# BE-13 — Khôi phục mật khẩu

> Execution: superpowers:executing-plans; TDD, review độc lập.

**Goal:** #14: reset password không lộ tài khoản, revoke mọi session khi đổi mật khẩu.
**Spec:** https://github.com/duyaivy/FINZ/issues/14 và docs/api/auth.md.
**Architecture:** PasswordResetService trong identity.internal dùng IdentityStore, VerificationMail/SMTP transport hiện có, TransactionTemplate và row lock user trước challenge. Token challengeId.secret với secret random 32 byte, hash SHA-256; purpose password_reset đã có schema. Không thêm bảng; migration V4 thêm failed_attempts với constraint 0..5 để giới hạn thử token, không dùng OTP ngắn hoặc token ở URL. DTO Reset riêng, AuthController hai POST public chính xác.
**Tech:** Java21, PostgreSQL, Spring Security BCrypt12, Mail, JUnit.

## Global Constraints
- Request reset trả cùng 202 body cho email active verified/absent/blocked/unverified/cooldown/SMTP failure.
- Reset đổi password/auth_version, consume mọi reset challenge, revoke mọi auth session trong cùng transaction.
- Không log token/password/email/exception; DTO toString redacted.
- Token sai secret cùng challenge ID tăng failed_attempts, tối đa 5 lần thì consume challenge; lookup UUID/purpose trước hash comparison.
- TTL 15 phút, cooldown >=60 giây và cap 5 email/giờ/account; token random 256bit, so khớp purpose/expiry/consumed trước BCrypt.

## Review Focus
- Reset token cũ/replay/expired, verification token không dùng reset và ngược lại.
- Hai reset đồng thời chỉ một thành công; reset/refresh serialize qua user lock.
- SMTP failure rollback giữ token cũ còn dùng được và response vẫn generic.
- Password invalid/blank/>72 UTF8 byte không consume challenge; login cũ thất bại, mới thành công.
- Status disabled/suspended/unverified không phát mail, không reset để bypass khóa account.

### Task 1: Reset flow
Files: identity/internal/PasswordResetService.java, IdentityStore.java, VerificationMail.java; identity/api/AuthController.java, AuthDtos.java; IdentitySecurity.java; AuthIntegrationTests.java.
Interfaces: request(email), reset(token,password); reset TTL cấu hình finz.auth.reset-ttl/AUTH_RESET_TTL trong constructor @Value (không phá AuthProperties ctor). DTO Reset token/password.
- [ ] RED HTTP test forgot-password/reset-password: 202/204, token hash, login new password, old token/session revoked; hiện routes chưa có nên 401.
- [ ] Implement atomic transaction, active verified account, purpose-bound lookup, token hash only, all sessions revoked + auth_version increment.
- [ ] GREEN focused test.

### Task 2: Abuse/concurrency/regressions + docs
- [ ] RED tests expired/replay/old after resend/wrong purpose; neutral absent/unverified/blocked; cooldown/cap 5; SMTP rollback; invalid password non-consumption; concurrent reset and refresh.
- [ ] Implement issuance cap/cooldown under user lock. High-entropy challenge có counter 5 lần theo challenge ID, không khóa cả account; UUID không tồn tại không tạo dữ liệu mới. Cần IP/global gateway rate limit được ghi rõ là deployment boundary, chưa chứng minh tại backend.
- [ ] Full test+verify, Modulith, graph local, review, evidence, PR Closes #14 và CI. Không merge/deploy.

## PR #79 conflict repair — 2026-12-30

User requested repairing this PR. Resume the existing clean Issue worktree under one lock and integrate main `bce146e951ad90c9a5aa43b09bf94de8bd335350` into the feature branch with a normal merge commit.

- Combine password-reset tests with main's contract and authorization tests; preserve both parent test sets.
- Retain shared error advice/correlation and method authorization, strict CORS and explicit public reset POST allowlist.
- Synchronize forgot-password/reset-password operations and Reset schema with existing OpenAPI patterns; preserve all existing operations and schemas.
- Regenerate graph locally; check compile/unit/modules, workflow and OpenAPI consistency. Local PostgreSQL server unavailable in this session, so run full integration/build on the configured CI PostgreSQL service.
- Publish normally, record code-head CI in a separate evidence commit, then inspect final-head CI.
