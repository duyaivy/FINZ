# Issue #17 — Admin Login và route protection

- URL Issue: https://github.com/duyaivy/FINZ/issues/17
- Agent / ngày thực hiện: Codex implementer + coordinator / 2027-01-01–2027-01-02
- Nhánh: `ai/issue-17-fe-02-p0-sprint-1-admin-login-v-route-protection`
- Worktree: `.ai/worktrees/ai-issue-17-fe-02-p0-sprint-1-admin-login-v-route-protection`
- Kết quả tổng thể: PASS — code, 37 tests, review/re-review và CI code head đã PASS. Đối chiếu BA-01/Figma và browser tới backend thật vẫn NOT RUN; quan sát CI evidence head được cập nhật trong PR.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Login form email/password, thông báo lỗi và chống submit lặp | PASS | Real React DOM tests: double submit chỉ gửi một login, pending disable, 401/network/USER có alert, password được xóa |
| Tích hợp access/refresh/logout theo backend contract | PASS | Controller tests gọi `/api/auth/login`, `/me`, `/refresh`, `/logout`; JSON/Bearer đúng contract; logout xóa local ngay |
| Chỉ ADMIN vào dashboard, USER bị chặn; không tự gán role | PASS | `/me` phải trả lowercase `admin`; USER bị từ chối và revoke family vừa cấp; browser smoke kiểm chứng guard |
| Expired access, failed refresh, 401/403/network | PASS | 37 tests sau sửa review, gồm single-flight, uncertain refresh không retry, late initial/retry401, downgrade role, lỗi mạng và phiên mới độc lập |
| Lưu phiên theo chính sách | PASS | Refresh nằm trong closure, access trong memory instance; browser kiểm tra localStorage/sessionStorage rỗng và reload cần login |
| Khớp chi tiết BA-01/Figma | NOT RUN | Repo hiện chỉ có shell tạm; issue không liên kết bản thiết kế BA-01. Form accessible giữ phong cách FE-01; cần owner đối chiếu khi bàn giao thiết kế |
| Hướng dẫn/test, không secret | PASS | README nêu provisioning, HTTPS, mock không bypass auth, memory-only và failure policy; chỉ credential tổng hợp trong test |
| PR được review, CI hiện tại | PASS | PR #89, re-review `ef53eed` không còn finding; code CI api/admin/mobile/docker/tooling/checks SUCCESS |

## Phân tích kiến trúc ban đầu

`App.jsx` dùng React hooks + History API, chưa có guard. `session.js` chỉ giữ access token và trước đây khai báo biến ở cấp module khiến các factory instance chia sẻ credential. Dashboard/ResourceList tạo API client riêng, chưa có refresh. Backend đã cung cấp JSON auth contract ở `/api/auth`, role `admin`/`user`, refresh rotate bắt buộc serialize và browser token memory-only (`docs/api/auth.md`). Không sửa backend trong issue này.

Giữ React/state hiện có. Controller độc lập nhận HTTP transport/clock để kiểm thử; chỉ publish authenticated sau khi `/me` xác minh ADMIN. UI dùng `useSyncExternalStore` cho auth và History API. Shared client đọc token, refresh trước request khi access hết hạn, hoặc xử lý bearer 401 rồi retry resource một lần; 403 không refresh. Snapshot lỗi refresh dẫn tới login kèm giải thích.

## Truy vấn Graphify và kết quả

Graph nguồn ban đầu: `graphify-out/graph.json`, 1131 nodes.

- `graphify query 'admin App authentication session client login refresh routes' --graph graphify-out/graph.json --depth 1`: xác định `App`, session, shared client, pages và backend login/refresh.
- `graphify query 'auth.md contract.md architecture modules package.json pom.xml pubspec.yaml session test' --graph graphify-out/graph.json --depth 1`: định vị manifests, kiến trúc, test auth.
- `graphify query 'Browser token storage refresh login contract BA-01 auth.md modules.md package.json client.test.js' --graph graphify-out/graph.json --depth 1`: đối chiếu auth/refresh contract và shell FE-01; không tìm thấy thiết kế BA-01 cụ thể.
- `graphify explain 'listMock' --graph graphify-out/graph.json`: định vị mock/test và mối liên hệ ResourceListPage. Đã đọc source thực tế; không coi graph là bằng chứng runtime.
- `bash .ai/scripts/graph.sh`: PASS, 150 files, 1175 nodes, 2047 edges; `python3 .ai/scripts/validate_graph.py`: PASS integrity/source hashes/all scopes. Graph 1.15 MB, coverage 18.6 KB, report 14.7 KB; source paths tương đối, không có credential thật. 19 file không có symbol được extractor báo rõ; 5 field types được Graphify sửa, không bỏ node/edge. Rebuild chỉ local deterministic, không hosted model/upload.

## Kế hoạch và triển khai

Kế hoạch: [issue-17.md](../plans/issue-17.md). Đã chọn controller memory-only thay vì browser persistence trái contract; giữ History API, không thêm router/state framework. `jsdom@31.3.0` chỉ là dev dependency cho kiểm thử React DOM; không nâng các dependency có sẵn.

Controller serialize login/refresh, kiểm tra `/me` sau mỗi rotation, giữ refresh token riêng, bỏ token cũ và không retry refresh uncertain. Generation ngăn response login/refresh cũ hồi sinh session sau logout; so sánh bearer ngăn late retry401 xóa session đăng nhập mới. Khi USER bị từ chối, role downgrade hoặc login bị hủy, app cố gắng revoke family nhưng không che lỗi gốc. Logout network lỗi vẫn clear local, thông báo chưa xác nhận revoke server.

Đã thống nhất với implementer #27: users vẫn ở `/api/v1/admin/users`, DTO `displayName` thay cho `name`; mock/cột users và UI test live mode đã đồng bộ. Các endpoint catalog chưa thuộc phạm vi này.

## Các tệp thay đổi

- `apps/admin/src/auth/controller.js`, `auth/index.js`, `auth/session.js`: auth lifecycle, shared instance và isolation của memory session.
- `apps/admin/src/api/client.js`: async access getter, bearer401 refresh/retry một lần, phân biệt 403, JSON lỗi, không cookie credential.
- `apps/admin/src/App.jsx`, `pages/LoginPage.jsx`, `components/AppShell.jsx`, `App.css`: login/guard, deep link, History API subscription, logout, accessible form/alerts và layout.
- `pages/DashboardPage.jsx`, `pages/ResourceListPage.jsx`: dùng cùng authenticated client.
- `src/api/mock.js`: users DTO `displayName` khớp #27.
- `tests/auth.test.js`, `tests/auth-ui.test.js`, `tests/client.test.js`, `tests/mock.test.js`: auth/network/concurrency và real UI regression.
- `package.json`, `package-lock.json`: jsdom dev-only, `npm test` chạy mọi `tests/*.test.js`.
- `README.md`, plan/report, ảnh evidence và ba artifact graph được review.

## Kiểm chứng

Thư mục làm việc mặc định cho npm: `apps/admin` trong worktree #17; runner/graph/workflow chạy tại root worktree.

| Kiểm tra | Trạng thái | Lệnh / thư mục làm việc | Mã thoát | Kết quả thực tế / trích đoạn |
| --- | --- | --- | --- | --- |
| Baseline | PASS | `npm test` / `apps/admin` | 0 | `tests 10`, `pass 10`, `fail 0` |
| RED shared client/session | PASS | `node --test tests/client.test.js` | 1 (mong đợi) | 2 fail: session instance thứ hai nhận `first-credential` thay vì null; bearer401 không refresh |
| GREEN shared client/session | PASS | cùng lệnh sau sửa | 0 | `tests 6`, `pass 6`, `fail 0` |
| Khởi tạo controller test | FAIL | `node --test tests/auth.test.js` trước khi tạo module | 1 | `ERR_MODULE_NOT_FOUND`; đã khắc phục khi tạo controller và GREEN ở 35 tests. Không coi lỗi thiếu module này là RED assertion chứng minh hành vi |
| RED UI guard | PASS | `node --test tests/auth-ui.test.js` sau sửa harness `ws:false` | 1 (mong đợi) | 6 assertion fail vì App cũ mount shell, không có input login; lần đầu trước đó có EPERM WebSocket do test harness, đã khắc phục không mở listener |
| RED race regression | PASS | `node --test tests/auth.test.js` | 1 (mong đợi) | 2 fail: late retry401 làm session mới anonymous; refreshFlight cũ chặn refresh của login mới |
| RED DTO compatibility | PASS | `node --test tests/auth-ui.test.js tests/mock.test.js` | 1 (mong đợi) | Tên users trống với `displayName` API; mock thiếu `displayName` |
| RED expired-session explanation | PASS | `node --test tests/auth-ui.test.js` | 1 (mong đợi) | Guard về login nhưng thiếu giải thích; assertion alert nhận chuỗi rỗng |
| GREEN unit + DOM + regression | PASS | `npm test` | 0 | `tests 37`, `pass 37`, `fail 0` sau sửa review; real React DOM + HTTP boundary fixture |
| Lint | PASS | `npm run lint` | 0 | `oxlint`, không warning; warning set-state-in-effect ở lượt trước đã sửa bằng external History API store |
| Build | PASS | `bash .ai/scripts/check.sh admin` → `npm run build` | 0 | Runner cuối PASS install/lint/test/build với `tests 35`, `pass 35`, `fail 0`; `34 modules transformed`, `built in 326ms` |
| Dependency install | PASS | `npm install --save-dev --save-exact jsdom`; runner `npm ci` | 0 | `found 0 vulnerabilities`; fsevents optional script warning giữ nguyên, không mở blanket script approval |
| Kiểm tra kiểu dữ liệu riêng | NOT RUN | — | — | Không có typecheck script/tsconfig; không coi build là typecheck |
| Workflow | PASS | `bash .ai/scripts/check.sh workflow` / root worktree | 0 | PASS guards/shell-syntax/whitespace; `Ran 14 tests`, `OK`; log local `20270101T134641Z-workflow-14566` |
| Browser smoke Chromium | PASS | `node /private/tmp/finz-issue-17-browser.cjs` / root host, coordinator | 0 | Guard deep link, USER revoke, 401, network abort, ADMIN dashboard, memory-only storage, logout, reload-login; HTTP auth tổng hợp route-intercepted |
| Live browser → backend/PostgreSQL | NOT RUN | — | — | Browser smoke dùng fixture auth; không tuyên bố live end-to-end |
| Graph deterministic/privacy/coverage | PASS | `bash .ai/scripts/graph.sh`; `python3 .ai/scripts/validate_graph.py` | 0 | `PASS: 150 files, 1175 nodes, 2047 edges`; `PASS: graph integrity, current source hashes and all FINZ scopes` |
| Self-review diff/bảo mật/API | PASS | `git diff`, new files, `git diff --check`; xem ảnh evidence | 0 | Đã kiểm tra transport, role, token exposure, lifecycle races, lockfile chỉ thêm jsdom và DTO #27; không secret thật |
| Fresh review + re-review | PASS | Toàn diff `14f6768`; scoped fix `ef53eed` / root worktree | 0 | Reviewer xác nhận cả hai Important đã sửa, generation/refresh-flight isolation đúng, không còn finding mở |

Log runner local cuối: `.ai/local/checks/20270101T134645Z-admin-14629/`; bảng trên giữ trích đoạn để người đọc không phụ thuộc log bị ignore. Lượt browser đầu timeout trong lúc HMR chỉnh App; coordinator chạy lại khi source ổn định và PASS, không kết luận đây là lỗi sản phẩm. Lỗi khởi tạo module và harness WebSocket đã khắc phục; không còn test/lint/build FAIL ở code cuối.

Ảnh thật đã xem để kiểm tra không có credential/PII thật: [login](assets/issue-17-login.png), [dashboard](assets/issue-17-dashboard.png). Login trống; dashboard dùng tên tổng hợp `Browser fixture` và đang hiển thị lỗi health vì API thật không chạy trong smoke. Ảnh không chứng minh backend health/live integration.

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: `ef53eedbbecbb48ff69d4dec2e35f85908d764b9`; coordinator chạy lại `npm test` PASS37/37 và reproduction reviewer PASS2/2 trên commit này.
- Commit evidence: xem lịch sử PR; không ghi SHA chính commit chứa báo cáo vào báo cáo đó.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/89
- CI code commit: PASS tại `ef53eedbbecbb48ff69d4dec2e35f85908d764b9`; api/admin/mobile/docker/tooling/checks SUCCESS; release không chạy với pull_request. Run: https://github.com/duyaivy/FINZ/actions/runs/53226568088.
- CI evidence head: coordinator ghi quan sát cuối vào PR sau khi push, không tự tham chiếu SHA báo cáo.
- Root giữ lock và quyền publish; implementer không push, không tạo PR, không merge/deploy.

## Sửa sau review độc lập

Reviewer đọc diff tại `14f6768fe32840fb5de0e59c0ca45eb2dec4d827` và xác nhận hai race Important. Không có Critical/Minor riêng. Implementer tái hiện trước khi sửa bằng `node --test tests/auth.test.js`: exit 1, `tests 16`, `pass 14`, `fail 2`. Case initial401 cũ gửi thêm `Bearer access-3` của login mới; case refresh thất bại chờ revoke khiến request phiên mới nhận lỗi cũ.

Đã gắn generation vào từng request ngay khi bắt đầu, kiểm tra trước gửi HTTP và sau response, giữ nguyên generation qua retry. Response/request của login cũ bị reject bằng `SESSION_ENDED`, không clear phiên mới hoặc gửi lại dưới bearer mới. Rotation trong cùng generation vẫn dùng shortcut token mới và chỉ một refresh. `login()` tách `refreshFlight` cũ ngay khi tạo generation mới; `finally` vẫn so identity nên cleanup cũ không xóa flight mới.

| Kiểm tra bổ sung | Trạng thái | Lệnh / thư mục | Mã thoát | Kết quả |
| --- | --- | --- | --- | --- |
| RED hai race reviewer | PASS | `node --test tests/auth.test.js` / `apps/admin` trước sửa | 1 (mong đợi) | 14 pass, 2 fail đúng interleaving |
| GREEN toàn bộ | PASS | `npm test`; `npm run lint`; `npm run build` / `apps/admin` | 0 | 37/37, oxlint sạch, production build thành công |
| Runner code sau sửa | PASS | `bash .ai/scripts/check.sh admin` / root worktree | 0 | PASS install/lint/test/build; logs `.ai/local/checks/20270101T135228Z-admin-20350/` |
| Repro độc lập sau sửa | PASS | `node --test /private/tmp/finz-review-17-races.cjs` / root worktree | 0 | `tests 2`, `pass 2`, `fail 0`; script tạm của reviewer, hai case đã có bản portable trong suite repo |
| Graph sau sửa | PASS | `bash .ai/scripts/graph.sh` / root worktree | 0 | 150 files, 1176 nodes, 2049 edges; integrity/source hashes/all scopes PASS |

Kết quả 37 tests và graph 1176/2049 thay thế mốc 35 tests và graph 1175/2047 trước review trong bảng lịch sử ở trên. Hai finding đã sửa; không còn failure local. Scoped re-review đã PASS tại `ef53eed`, PR #89 và code-head CI đã PASS. Final evidence-head CI được coordinator ghi trực tiếp ở PR sau quan sát.

## Rủi ro và giới hạn còn lại

- Thiết kế BA-01/Figma chưa bàn giao; chưa thể xác nhận giao diện khớp bản thiết kế cụ thể.
- Auth và resource fixtures kiểm thử contract phía frontend; browser-to-live-backend chưa chạy. Backend authorization vẫn bắt buộc, permission UI không thay thế kiểm tra server.
- Mỗi reload/tab mới yêu cầu login theo chính sách memory-only hiện hành. Không có “remember me” hoặc cookie BFF.
- Logout/revoke cần network; khi thất bại chỉ bảo đảm local memory đã xóa, không tuyên bố server đã revoke. Không lưu token để retry về sau.
- API Topics/Lessons/Quizzes phụ thuộc issue riêng; mock danh sách không cấp quyền đăng nhập.
- Node 24.15+ phù hợp jsdom đã pin; đã chạy Node 24.18.0. Code-head CI đã PASS; final evidence-head CI được ghi ở PR sau quan sát.

## Review và tích hợp main ngày 2027-01-02

- Review mới độc lập toàn bộ diff và source, đối chiếu Issue #17, contract Auth và API Users #88. Không phát hiện P0/P1. Reviewer bổ sung chạy `node --test tests/auth.test.js tests/client.test.js`: PASS 22/22.
- Hợp nhất `origin/main` tại `68eddb0` vào nhánh PR #89; chỉ conflict ba Graphify artifacts. Rebuild từ toàn bộ source kết hợp bằng `bash .ai/scripts/graph.sh`, không chọn bỏ source đã merge.
- `bash .ai/scripts/check.sh admin` tại root worktree: PASS, exit 0; `npm ci`, lint, 37 tests và build đều PASS. Typecheck riêng NOT RUN vì không có script.
- `bash .ai/scripts/check.sh workflow`: PASS, exit 0; guards, shell syntax, whitespace.
- Graph local validate PASS 1243 nodes / 2227 edges trước cập nhật evidence; paths tương đối, graph khoảng 1.27 MB. Rebuild lại sau evidence trước commit. CI cho head mới được kiểm tra trực tiếp trước merge; kết quả cũ trong báo cáo là lịch sử.
