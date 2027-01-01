# Admin authentication implementation plan — Issue #17

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans task-by-task.

**Goal:** Admin đăng nhập, truy cập dashboard, giữ phiên trong bộ nhớ và đăng xuất theo backend contract.
**Architecture:** Giữ React hooks và History API đang có. Một controller giữ refresh token riêng trong closure, kiểm chứng role qua `/api/auth/me`, phát snapshot cho React; shared client serialize refresh và retry resource đúng một lần. Không thêm state library hay tự giải mã JWT để cấp quyền.
**Tech Stack:** React 19, Vite, Node test runner; jsdom chỉ dùng kiểm thử UI.
**Spec:** https://github.com/duyaivy/FINZ/issues/17; `docs/api/auth.md`, `docs/api/authorization.md`.

## Global Constraints

- Chỉ sửa worktree #17; coordinator giữ lock và publish. Commit English, PR title English theo AGENTS user mới nhất; report Vietnamese.
- Backend roles là `admin`/`user`; auth JSON ở `/api/auth`, không phải `/api/v1/auth`.
- Access/refresh token chỉ giữ memory, không localStorage/sessionStorage/cookie/URL. Reload cần login lại.
- Refresh chỉ một request đồng thời, không retry refresh khi network/401/response không xác định; clear session và login lại.
- 403 resource không refresh hoặc tự cấp role. Server vẫn là nơi quyết định quyền; mock chỉ danh sách.
- Graphify query trước source exploration; build local bằng `.ai/scripts/graph.sh`.

## Thiết kế và lựa chọn

Giữ controller độc lập với React để test concurrency và lifecycle, dùng `useSyncExternalStore` nối vào App. Đưa toàn bộ token vào local/sessionStorage trái contract; thêm router/state framework không cần thiết. Login form dùng email/password, thông báo tiếng Việt, disable và ref chống submit trùng. BA-01 không có thiết kế màn hình trong source hiện tại; giữ giao diện tạm accessible của FE-01, ghi rõ giới hạn Figma.

## Acceptance checklist

- [x] Form login, lỗi/submit lặp, access/refresh/logout đúng contract.
- [x] ADMIN vào dashboard; USER bị từ chối và thu hồi session vừa cấp.
- [x] Expiry, failed refresh, 401/403, network, logout và request đua không hồi sinh phiên.
- [x] Token memory-only, không tự gán quyền; giữ protected deep link khi login.
- [x] UI và networking tests; hướng dẫn chạy/provision admin; self-review không secret. Fresh review do coordinator tiếp tục.

## Review Focus

- Request 401 đến muộn sau rotation dùng token mới, không rotate lần hai.
- Login/refresh hoàn tất sau logout không khôi phục session.
- Refresh network/JSON lỗi phải clear, không tự retry refresh.
- USER hợp lệ và role thay đổi không được mount dashboard.
- Logout network lỗi vẫn xóa local state, thông báo server revocation chưa xác nhận.

### Task 1: Session/controller và shared client

**Files:** `apps/admin/src/auth/session.js`, `auth/controller.js`, `auth/index.js`, `api/client.js`, `tests/auth.test.js`, `tests/client.test.js`.
**Interfaces:** `createAuthController({baseUrl, fetchImpl, clock, memory})` → `{login, logout, client, subscribe, getSnapshot}`; session access-only API cũ vẫn giữ.
- [ ] Viết test isolation và 401 retry/concurrent refresh; chạy RED bằng `node --test tests/client.test.js tests/auth.test.js`.
- [ ] Cài controller tối thiểu, kiểm chứng `/me` role trước snapshot authenticated, epoch vô hiệu hóa pending login/refresh.
- [ ] GREEN full `npm test`: admin/user, bad credentials, 403, expired/failed refresh/network, logout race.

### Task 2: Login UI và guard

**Files:** `apps/admin/src/App.jsx`, `pages/LoginPage.jsx`, `components/AppShell.jsx`, `pages/DashboardPage.jsx`, `pages/ResourceListPage.jsx`, `App.css`, `tests/auth-ui.test.js`, `package.json`, `package-lock.json`.
- [ ] Thêm jsdom dev dependency và UI tests dùng real React/DOM, HTTP fake ở boundary; RED thiếu login guard.
- [ ] Nối controller subscription, bảo vệ mọi route, login redirect và logout button; pages dùng shared authenticated client.
- [ ] GREEN UI: anonymous deep link không tải dữ liệu, duplicate submit, admin dashboard, USER/error, logout.

### Task 3: Evidence, kiểm chứng và graph

- [ ] Cập nhật `apps/admin/README.md`, `.ai/reports/issue-17.md` tiếng Việt theo template.
- [ ] Chạy `bash .ai/scripts/check.sh admin`, workflow; ghi exact exits, summary/log sanitized; typecheck NOT RUN (không configured).
- [ ] Local graph rebuild/validation; xem privacy, size, coverage và full diff/new files trước commit.
- [ ] Commit code/tests/plan/draft report English Conventional Commit, bàn giao coordinator fresh review/publish.

## Nhật ký

- Baseline `npm test` tại `apps/admin`: PASS, exit 0, 10 tests.
- Graph query `admin App authentication session client login refresh routes` xác định App chưa guard, session chỉ access memory, pages tạo client riêng. `docs/api/auth.md` xác nhận refresh JSON rotate/serialize, memory-only browser và lowercase role.
- Pre-flight: client chỉ phục vụ frontend; controller + UI cùng worktree; #21/#27 tách worktree. Không sửa backend contract.
- Task 1: complete — shared-client RED 2 assertion fail; controller suite GREEN; self-review race RED 2 fail rồi GREEN. Không tính ERR_MODULE_NOT_FOUND lúc scaffolding là assertion RED.
- Task 2: complete — UI RED 6 assertion fail, DTO RED 2 fail, expired explanation RED 1 fail; final `npm test` 35/35; browser Chromium smoke do coordinator PASS với synthetic auth.
- Task 3: code validation complete — official admin runner PASS install/lint/test/build, workflow14 tests PASS; local graph 150 files/1175 nodes/2047 edges. Báo cáo/ảnh sẵn sàng, coordinator nhận fresh review/publish.
- Ruling: không có BA-01/Figma trong issue/source nên giữ form accessible theo shell hiện tại — chi tiết visual chờ BA, có thể cần chỉnh giao diện sau khi bàn giao.
- Ruling: users `displayName` alignment được coordinator yêu cầu để tương thích #27; không thêm chức năng khóa/mở khóa UI ngoài issue.
- Review fix: hai Important races từ reviewer được tái hiện RED (14 pass/2 fail), sửa generation-bound resource request và detach refreshFlight tại login. GREEN full37/37 + lint/build/official runner; reviewer reproduction2/2 GREEN. Same-generation late401 dedupe vẫn PASS. Chờ coordinator scoped re-review/publish.
