# Sửa review PR #76: mật khẩu phải được chốt sau xác minh email

Góp ý: https://github.com/duyaivy/FINZ/pull/76#discussion_r5087424864 (P2).
Đã kiểm tra register → duplicate no-op → resend → verify: code cũ kích hoạt hash của người đăng ký trước.

Thiết kế: `/verify-email` nhận bắt buộc token + password theo cùng quy tắc đăng ký. Sau khi khóa user/challenge và xác minh purpose, expiry, consumed/account state, cập nhật password_hash + email_verified_at và consume token trong cùng transaction. Không đổi schema; không ghi đè user đã verified. Giữ response/error không lộ secret.

- [x] RED: đăng ký trước A → chủ email đăng ký B/resend → token-only phải bị từ chối; token+B phải kích hoạt duy nhất B.
- [x] RED: password thiếu/yếu/quá 72 byte không consume token; duplicate/replay không đổi verified credentials; verify đồng thời chỉ chốt một password.
- [x] GREEN: cập nhật DTO, controller, service và các request test hiện hữu cho contract mới.
- [x] Cập nhật docs và API examples; kiểm tra client call sites, review scope, API test/verify và graph local.
- [x] Commit code 31363b9, test đúng SHA 31/31 + verify, push; cập nhật report/evidence, reply đúng thread bằng tiếng Việt. CI code-head PASS.
- Quan sát CI evidence-head cuối: ghi trong PR body theo REPORTING.md; giữ lock đến khi hoàn tất. Không merge/deploy.
