# Authentication API — issues #5 and #6

The developer delegated Auth decisions on 2026-12-29 and fixed roles to `user` and `admin`. These are the contract defaults for the two clients. This document covers Auth only; the broader Learning/Quiz OpenAPI work stays in #7.

All endpoints use JSON under `/api/auth`. Unknown request properties are rejected, including injected `role` or `status`. Registration accepts email (trimmed/lowercased, valid, max 254 chars), displayName (trimmed, 1–100 chars) and password (12–72 chars and at most 72 UTF-8 bytes). Passwords use BCrypt cost 12; passwords and tokens are never logged. Registered accounts always receive role `user`. Verification is required before login. The password submitted during registration is provisional and cannot authenticate an unverified account. The email owner must explicitly choose/confirm the final password when completing verification.

| Method / path | Request | Success |
| --- | --- | --- |
| POST `/register` | `{"email":"learner@example.com","displayName":"Learner","password":"a-long-unique-password"}` | 202 generic message |
| POST `/resend-verification` | `{"email":"learner@example.com"}` | 202 same generic message |
| POST `/verify-email` | `{"token":"<token-from-email>","password":"<owner-chosen-password>"}` | 204 |
| POST `/login` | `{"email":"learner@example.com","password":"a-long-unique-password"}` | 200 token pair |
| POST `/refresh` | `{"refreshToken":"<refresh-token>"}` | 200 replacement token pair |
| POST `/logout` | `{"refreshToken":"<refresh-token>"}` | 204, including unknown token |
| GET `/me` | `Authorization: Bearer <access-token>` | 200 `{id,email,displayName,role}` |

A token pair is `{"accessToken":"<JWT>","refreshToken":"<opaque-token>","tokenType":"Bearer","expiresIn":600}`. Responses use `Cache-Control: no-store`. Tokens are returned only by login/refresh, never by registration or verification. A generic 202 is `{"message":"If eligible, verification instructions will be sent."}`. Duplicate emails return the same response without replacing credentials or sending repeated mail.

Error examples: 400 `{"code":"INVALID_REQUEST","message":"Request could not be completed"}` for invalid JSON/validation; 400 `INVALID_CHALLENGE` for invalid, expired or used verification tokens; 401 `INVALID_CREDENTIALS` for absent accounts, incorrect password, unverified/suspended/disabled accounts or invalid refresh; 403 `FORBIDDEN` for user access to admin routes. No stack traces, submitted values, OTPs, hashes or internal exception messages are returned. Bearer failures use the same 401 code with an authorization message. `/api/health`, existing module health endpoints and `/actuator/health` stay public for GET. Other routes require bearer authentication; `/api/admin/**` requires admin.

Verification uses a random 32-byte opaque token, SHA-256 hash stored in `auth_challenges`, purpose-bound and valid 30 minutes. Sending again consumes older challenges, enforces a 60-second cooldown and caps at 5 messages/hour/account using challenge history under a user row lock. Successful verification requires both the token and an owner-chosen password following registration password rules. Under the same user/challenge locks and transaction, the server replaces the provisional password hash, sets email_verified_at, and consumes the challenge. Token-only or invalid-password requests return 400 without activating the account or consuming a valid challenge. A previously verified account cannot have credentials replaced by duplicate registration, resend or challenge replay. This prevents someone who registered another person's email first from retaining access after the owner verifies it. Concurrent verification allows only one final password to commit. This avoids a short guessable OTP; invalid guesses do not consume a legitimate high-entropy challenge. SMTP failures roll back registration or resend changes; public registration/resend still return the generic 202 to avoid revealing account eligibility through provider-dependent status codes. A fixed warning contains no address, token or exception detail. If no email arrives, retry registration (after a failed first send) or resend after provider recovery. SMTP acceptance is not a guarantee of inbox delivery. SMTP occurs synchronously inside the transaction, so timing can still differ between eligible and ineligible accounts; generic status codes do not establish constant-time registration. the schema has no email outbox, so a rare database commit failure after mail acceptance can leave an unusable token; resend recovers it.

Access JWTs use HS256, fixed issuer `finz-api`, audience `finz-clients`, user ID subject, role, auth_version and session ID. `JWT_SECRET` must contain at least 32 bytes; generate random high entropy material and share it only among trusted API instances. Expiry is checked with zero grace. Every bearer request also verifies the current account, role, auth version, session revocation and session expiry in PostgreSQL. Logout and suspension therefore invalidate access immediately. Database outages fail authentication closed rather than trusting an unchecked session.

Refresh tokens are random 32-byte opaque secrets; only hashes are persisted. A family expires 30 days after login; rotation never extends that absolute expiry. Transactions lock user then session and create at most one successor per old token. Reusing any revoked token revokes the whole family and returns 401; the revocation commits before the error is returned. With two concurrent refreshes, at most one request succeeds, and the second revokes that successor too. Clients MUST serialize refresh and MUST NOT automatically retry an uncertain refresh response; ask the user to log in again after 401 or an ambiguous network outcome. Separate logins create independent families. Logout revokes the supplied token's family, including already-rotated tokens, and is idempotent.

Web and mobile use the same JSON token contract. This implementation does not set authentication cookies. Web should hold tokens in memory; mobile should use platform secure storage. Do not use localStorage or put tokens in URLs. Send bearer access headers and refresh secrets only over HTTPS outside localhost. Because auth uses explicit bearer headers/JSON, the API is stateless and CSRF protection is disabled. A future cookie-based web BFF must reintroduce CSRF protection and define a separate contract. Configure CORS with explicit trusted origins via `CORS_ALLOWED_ORIGINS`; credentials are not enabled.

## SMTP configuration

Spring Mail `JavaMailSender` is the Java equivalent needed here, with Spring Boot's mail starter. Configure `SMTP_HOST`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `SMTP_AUTH`, `SMTP_STARTTLS`, and `MAIL_FROM`. Outside local development, use an authenticated provider and set both auth and STARTTLS to true. Connection/read/write timeouts are 5 seconds. SMTP is not part of aggregate application health by default, so an optional local SMTP server does not prevent API/database startup. Mail failures emit fixed, secret-free warnings. Set `MAIL_HEALTH_ENABLED=true` when a deployment explicitly requires SMTP in its health status; monitor delivery separately. Compose defaults to a development SMTP server on the host at `host.docker.internal:1025`; provide one or point the settings at an existing SMTP provider. Local API defaults to `localhost:1025`. No real provider credentials are committed. The email contains the token to paste into the client's verification screen; no frontend URL or deep link is assumed.

## Admin bootstrap and configuration

Bootstrap is off by default. For first provisioning only set `ADMIN_BOOTSTRAP_ENABLED=true`, `ADMIN_EMAIL`, and `ADMIN_PASSWORD` through a secret store or ignored local environment file. The password follows registration rules. Startup creates a verified admin, does not reset an existing admin password, and refuses to promote an existing public user. Disable bootstrap and remove the password setting after provisioning. Do not expose admin creation in public registration.

Optional settings: `AUTH_ACCESS_TTL` (default PT10M, max PT1H), `AUTH_REFRESH_TTL` (default P30D, max P90D), `AUTH_VERIFICATION_TTL` (PT30M), `AUTH_RESEND_COOLDOWN` (PT1M). Durations must be positive. No credential has a production default.

Before production, configure gateway IP/global rate limits for login, verification and registration to protect SMTP and BCrypt capacity. Account-based resend limits are implemented here; distributed IP limits, challenge cleanup/retention, real-provider deliverability and a browser/mobile verification screen are outside these backend issues. Password reset #14 và chính sách revoke mọi session được mô tả ở phần Khôi phục mật khẩu bên dưới.

## Manual API flow

```sh
curl -i http://localhost:8080/api/auth/register \
  -H 'Content-Type: application/json' \
  -d '{"email":"learner@example.com","displayName":"Learner","password":"a-long-unique-password"}'
# Read the verification email, then choose/confirm your password on the verification screen.
# POST {"token":"<token-from-email>","password":"<owner-chosen-password>"} to /verify-email.
# Login to obtain the accessToken/refreshToken and GET /me with a Bearer header.
# POST refreshToken to /refresh once; discard the old refresh token immediately.
# POST the current refresh token to /logout; its access token will then receive 401.
```

Integration tests run real HTTP, real BCrypt, PostgreSQL/Flyway, real JWT signing/validation, transaction locking and an in-process mail transport substitute. They cover pre-registration takeover prevention, final password choice at verification, invalid password non-consumption, concurrent verification, protection of verified credentials, duplicate registration races, injection, expiry/one-use/resend limits, SMTP failure rollback, login states, JWT expiry/signature/issuer/audience, role authorization, logout/reuse/concurrent refresh and account invalidation. They do not prove delivery through a real external SMTP provider.

References: [Spring Boot mail](https://docs.spring.io/spring-boot/reference/io/email.html), [Spring Security JWT](https://docs.spring.io/spring-security/reference/servlet/oauth2/resource-server/jwt.html).

## Khôi phục mật khẩu — issue #14

`POST /api/auth/forgot-password` nhận `{"email":"learner@example.com"}`, normalize email giống đăng ký, trả 202 `{"message":"If eligible, password reset instructions will be sent."}` và `Cache-Control: no-store`. Response/body giống nhau cho tài khoản không tồn tại, chưa verify, suspended/disabled, cooldown, cap giờ hoặc SMTP failure. Chỉ active/verified mới nhận mail. Không đổi trạng thái khóa tài khoản. Gửi lại cùng endpoint, tối thiểu 60 giây (hoặc AUTH_RESEND_COOLDOWN dài hơn), tối đa 5 mail/giờ/account, tính trên lịch sử kể cả token đã dùng; toàn bộ issuance serialize bằng user row lock. Timing giữa eligibility/SMTP có thể khác nhau; generic response không phải bằng chứng constant-time.

Email chứa token để nhập trong app, không dùng token trên URL. Token định dạng `challengeId.secret`: UUID công khai định danh challenge và secret random 32 byte base64url. Chỉ hash SHA-256 toàn token được lưu trong auth_challenges, purpose password_reset. TTL mặc định 15 phút, `AUTH_RESET_TTL` cấu hình duration dương tối đa 1 giờ. V4 thêm failed_attempts integer 0..5, không thêm bảng/business entity. Sai secret của cùng challenge ID tăng counter; lần thứ 5 consume token. ID không tồn tại/format sai không tạo row, không chạy BCrypt. Dùng constant-time hash comparison; token cũ/hết hạn/đã dùng/wrong purpose đều 400 INVALID_CHALLENGE. Verification token không dùng được để reset và ngược lại. Không khóa toàn account vì token sai; owner yêu cầu lại sau cooldown. Gateway cần IP/global limits để chống capacity abuse và phân tán qua nhiều API instance.

`POST /api/auth/reset-password` nhận `{"token":"<challengeId.secret-from-email>","password":"<new-owner-chosen-password>"}`, trả 204 thành công. Password theo quy tắc đăng ký (không blank, 12–72 chars, tối đa 72 UTF-8 bytes); invalid input 400 INVALID_REQUEST và không consume challenge. Success dưới cùng transaction và user/challenge locks: thay BCrypt12 password hash, tăng auth_version, consume mọi reset challenge còn mở, revoke mọi session chưa revoke của user ở tất cả login families. Không auto-login, không trả token mới; client xóa credential cũ và đăng nhập lại. Access và refresh cũ đều bị từ chối ngay sau commit. Reset/replay đồng thời chỉ một password được commit; refresh đua với reset không để phiên credential cũ còn dùng được.

SMTP failure rollback challenge/consumption, token cũ còn dùng được; controller chỉ ghi fixed warning không email/token/password/exception detail và vẫn trả 202. SMTP chạy trong transaction như verification; mail có thể được provider chấp nhận trước khi DB commit lỗi, resend là đường phục hồi. Thực tế delivery qua provider và UI reset thuộc tích hợp sau, chưa được chứng minh bằng in-process mail test.

Integration tests bao phủ happy path, hash-only storage, revoke mọi login family, password cũ/mới, expiry/replay/wrong purpose/old after resend, neutral account states, SMTP rollback, cap/cooldown, failed-attempt cap, invalid password non-consumption, concurrent reset và reset/refresh race. Chạy API runner với PostgreSQL disposable; không chạy test truncate trên dữ liệu thật. OpenAPI #7 hiện mô tả Auth baseline; khi tích hợp các PR cần bổ sung hai reset operation này vào OpenAPI đã review.
