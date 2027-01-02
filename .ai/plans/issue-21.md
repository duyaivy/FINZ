# Issue #21 — Flutter shell, networking và secure session

Nguồn: https://github.com/duyaivy/FINZ/issues/21; contract `docs/api/auth.md`, `docs/api/contract.md`. Coordinator giữ lock; worktree riêng, không merge/deploy.

## Yêu cầu và thiết kế
- Navigation auth/home, theme/components chung, state thống nhất; giữ Flutter/material_ui hiện tại.
- Client base URL qua `--dart-define`, Android emulator `10.0.2.2`, timeout và lỗi an toàn, retry chỉ GET (một lần cho mạng/5xx), không retry mutation hoặc refresh.
- Token pair JSON trong một mục platform secure storage; mock dùng RAM riêng. Khôi phục phiên xác minh `/api/auth/me`; 401 refresh single-flight, thay token atomically; 403 không refresh. Refresh lỗi/timeout xóa phiên, đăng nhập lại; không decode JWT để tự cấp quyền.
- Logout xóa phiên cục bộ kể cả mất mạng; epoch ngăn response cũ sau logout/login khôi phục phiên. Request 401 trễ dùng token mới, không rotation lặp.
- Mock transport theo cùng DTO auth/health của backend, chỉ bật explicit `API_MODE=mock`, không credential thật hoặc request mạng.

So sánh: thêm Dio + state library tăng surface không cần thiết; `http.Client` inject được + ChangeNotifier đủ skeleton và kiểm thử deterministic. Secure storage là dependency mới cần thiết theo issue, không tự viết mật mã.

## Task 1: Baseline và RED
Đọc manifests/tests, contract, Android config. Chạy baseline `flutter test`. Viết tests config, networking GET retry/timeout/error và mutation không retry; session single-flight, stale 401, expiry restore, refresh failure, logout races, secure adapter; widget auth/home/logout và mock.
Expected: test mới FAIL trước implementation (missing imports/classes).

## Task 2: GREEN networking/session
Tạo `lib/core/config.dart`, `api_client.dart`, `session.dart`, `token_store.dart`, `mock_api.dart`. Thêm http và flutter_secure_storage; không cập nhật dependencies khác. Triển khai interfaces theo tests và contract.
Expected: `flutter test test/networking_test.dart` PASS.

## Task 3: Shell và platform
Tạo theme/components/auth/home giữ app entry. Route gate theo session, form error/loading, bottom navigation và health dev check. Android INTERNET ở main, cleartext chỉ debug localhost/emulator, disable backup secure tokens. Hướng dẫn mock/dev/HTTPS/session và Android smoke. PR #87 (issue #52 onboarding) chưa merged: không sao chép worktree, giữ auth/home là extension points.
Expected: `flutter test` PASS; mock và dev cùng API path.

## Task 4: Validation và review
`bash .ai/scripts/check.sh mobile`, Android emulator launch/run nếu SDK hoạt động, HTTP dev smoke nếu backend disposable khả dụng; không coi mock là proof dev backend. `bash .ai/scripts/graph.sh`, `python3 .ai/scripts/validate_graph.py`, `git diff --check`. Review diff, privacy graph, red/green evidence `.ai/reports/issue-21.md` tiếng Việt; commit English. Root fresh review/publication.

## Rủi ro và regression
Native secure storage cần host platform; widget mocks không chứng minh keystore thật. Android emulator/SDK build là gate riêng. iOS/web không thuộc acceptance Android; không lưu token web qua localStorage. Không retry refresh timeout vì server có thể đã rotate. Không dùng tài khoản thật cho test. Mock không chứng minh API dev hoạt động.

## Tiến độ bàn giao
Task 1–3 hoàn thành: baseline/RED và 27 tests GREEN; native storage + dev health + mock Android smoke 3/3 PASS. Task 4 local runner PASS, root còn fresh review/PR/CI. Self-review tìm và sửa health DTO, cross-login refresh task, late retry-after-logout, storage deletion recovery, mock envelope/idempotent logout bằng tests RED→GREEN. Quyết định: giữ ChangeNotifier/material_ui; web chỉ mock để không lưu phiên thật trong browser; release yêu cầu HTTPS explicit. Không có sửa business onboarding hoặc dependency đang khóa.
