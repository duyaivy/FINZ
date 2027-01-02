# Issue #18 — [FE-01][P0][Sprint 1] Admin shell và shared API client

- URL Issue: https://github.com/duyaivy/FINZ/issues/18
- Agent / ngày thực hiện: Cursor Grok / 2026-12-30
- Nhánh / worktree: `ai/issue-18-fe-01-p0-sprint-1-admin-shell-v-shared-api-client` / `.ai/worktrees/ai-issue-18-fe-01-p0-sprint-1-admin-shell-v-shared-api-client`
- Kết quả tổng thể: PASS cho khung admin và CI của commit mã nguồn; review người vẫn NOT RUN

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Navigation Dashboard/Users/Topics/Lessons/Quizzes; layout responsive; loading/empty/error | PASS | Trình duyệt tại `http://localhost:5173/`: đủ 5 route, `/users` tải trực tiếp, `/khong-ton-tai` hiện lỗi, lọc rỗng hiện empty, size `0` hiện lỗi form, size `1` phân trang 2/2. Ở chiều rộng ~417px, `.sidebar` là `row` và `.shell-body` một cột. |
| API base URL theo env, HTTP client, 401/403, pagination, form validation | PASS | `apps/admin/src/config.js`, `apps/admin/src/api/client.js`, `apps/admin/src/api/pagination.js`, `apps/admin/src/validation/form.js`. Test client map 401/403 theo status/`code`, không dùng `message`. |
| Mock theo OpenAPI/`PageResponse`; không lưu refresh token ở nơi dễ lộ | PASS | Mock trả `{items,page,size,totalElements,totalPages}`. Quiz mock không có `correct`/`explanation`. `localStorage` và `sessionStorage` rỗng. Access token chỉ ở bộ nhớ. Auth hiện tại không dùng cookie HttpOnly. |
| Build thành công, route và error states hoạt động, không hardcode secret | PASS | `bash .ai/scripts/check.sh admin` PASS install/lint/test/build. `.env.example` chỉ có `VITE_API_BASE_URL` và `VITE_USE_MOCK`. Dashboard hiện “Không kết nối được API” khi API local không chạy. |
| Component dùng chung, responsive, accessibility cơ bản | PASS | `AppShell`, `StatusPanel`, `Pagination`, `FilterForm`. Có skip link, `aria-current`, `aria-invalid`, `role="alert"`/`status`, `lang="vi"`. |
| PR được review, có hướng dẫn/test tương ứng, không commit secret | NOT RUN | Test, README và PR đã có. Review người chưa diễn ra. Superpowers reviewer riêng không có trong môi trường này. Không commit secret. |

## Phân tích kiến trúc ban đầu

Admin là React 19 + Vite 8 trong `apps/admin`. Skeleton cũ chỉ gọi `/api/health`. Backend là modular monolith; health nằm ở `ApiHealthController`. Hợp đồng REST dùng lỗi `{code,message,correlationId,errors}` và phân trang `page` từ 0, `size` 1–100, `PageResponse`. OpenAPI hiện có Auth `implemented` và Learning/Quiz `proposed-review-required`. Không có endpoint list admin Users/Topics/Lessons/Quizzes. Auth dùng bearer JSON, không set cookie; web phải giữ token trong bộ nhớ. Đăng nhập thuộc #17. Figma chưa có nên giao diện là khung tạm.

Rủi ro hồi quy: CI admin trước đây không chạy test; `check.sh admin` được cập nhật để chạy `npm test`. Đường dẫn live `/api/v1/admin/{users,topics,lessons,quizzes}` chưa có trong OpenAPI; mặc định `VITE_USE_MOCK` khác `false`.

## Truy vấn Graphify và kết quả

Lệnh đã chạy trên graph worktree:

```text
graphify query "admin React App health API client" --graph graphify-out/graph.json
graphify explain "App.jsx" --graph graphify-out/graph.json
graphify path "App.jsx" "ApiHealthController" --graph graphify-out/graph.json
```

Graph ban đầu còn skeleton: `App.jsx` chứa `MODULES` và import stylesheet. Không có directed path `App.jsx` → `ApiHealthController`; quan hệ HTTP phải đối chiếu source và `vite.config.js` proxy `/api` → `http://localhost:8080`.

Sau khi sửa source, `bash .ai/scripts/graph.sh` BLOCKED trên Windows vì entry point `graphify` là file PE, không phải shebang Python. Đã chạy lại cùng pipeline local bằng Graphify Python 3.12.16:

```text
python.exe .ai/scripts/build_graph.py
graphify cluster-only . --no-label
graphify export graphml --graph graphify-out/graph.json
graphify diagnose multigraph --graph graphify-out/graph.json --json
python .ai/scripts/validate_graph.py
```

Kết quả: PASS, 144 files, 1131 nodes, 1958 edges. `validate_graph.py` PASS. Query sau rebuild thấy `createApiClient`, `AppShell`, mock, pagination và các trang mới trong Community 1. `graph.json` khoảng 1.1 MB, path tương đối, không chứa giá trị secret.

## Kế hoạch và triển khai

Kế hoạch: `.ai/plans/issue-18.md`.

Quyết định: không thêm router/state library; điều hướng History API. Client `fetch`, base URL từ `VITE_API_BASE_URL`, để trống thì dùng proxy Vite. Mock mặc định bật. Token truy cập chỉ trong bộ nhớ. Không lưu refresh token. UI tiếng Việt, ghi rõ chờ Figma.

Review cùng agent đã sửa: lint `set-state-in-effect`; 5xx không có `code` map thành lỗi mạng; bấm Lọc lại với cùng bộ lọc không còn kẹt loading.

## Các tệp thay đổi

- `apps/admin/src/App.jsx`, `App.css`, `index.html`: khung điều hướng, route, layout, `lang="vi"`.
- `apps/admin/src/components/*`: shell, trạng thái, phân trang, form lọc.
- `apps/admin/src/pages/*`: dashboard health và danh sách mock/live.
- `apps/admin/src/api/*`, `auth/session.js`, `config.js`, `routes.js`, `validation/form.js`: client, lỗi, mock, phiên bộ nhớ, env, route, validation.
- `apps/admin/tests/*`, `package.json`: `node --test`.
- `apps/admin/.env.example`, `README.md`: cấu hình local, không secret.
- `.ai/scripts/check.sh`, `.ai/TESTING.md`: CI/admin chạy `npm test`.
- `.ai/plans/issue-18.md`, `.ai/reports/issue-18.md`: kế hoạch và bằng chứng.
- `graphify-out/graph.json`, `GRAPH_REPORT.md`, `coverage.json`: graph local sau thay đổi.

## Kiểm chứng

| Kiểm tra | Trạng thái | Lệnh / thư mục làm việc | Mã thoát | Kết quả thực tế / trích đoạn / log |
| --- | --- | --- | --- | --- |
| Kiểm thử RED | NOT RUN | `node --test tests` trong `apps/admin` | — | Phiên trước ghi nhận RED `ERR_MODULE_NOT_FOUND` khi chưa có module. Log gốc không còn trong phần tiếp tục này nên không ghi PASS. |
| Kiểm thử GREEN | PASS | `npm test` / `apps/admin` | 0 | 10 pass, 0 fail. Trích: `✔ client maps 401 and 403 from status and code without using the message` |
| Kiểm thử đơn vị | PASS | `bash .ai/scripts/check.sh admin` tại worktree root; CI admin job | 0 | Local: `PASS test 0` lúc `20261230T150355Z-admin-992`. CI Node 24: 10 pass, 0 fail, duration_ms 118.62822 |
| Kiểm thử tích hợp | NOT RUN | — | — | Không có suite integration admin. Health live chưa chạy vì API local không bật. |
| Lint | PASS | `npm run lint` qua `check.sh admin` | 0 | oxlint không báo lỗi |
| Kiểm tra kiểu dữ liệu | NOT RUN | — | — | `package.json` không có script typecheck, không có tsconfig |
| Build | PASS | `npm run build` qua `check.sh admin` | 0 | `✓ built in 226ms`; `dist/assets/index-I_djYG1j.js` 228.00 kB |
| Kiểm thử hồi quy | PASS | `bash .ai/scripts/check.sh workflow` | 0 | guards 14 tests OK; shell-syntax PASS; whitespace PASS |
| Review toàn bộ diff / bảo mật / module / API | PASS | `git diff`, `git ls-files --others --exclude-standard` | 0 | Không thấy secret. Token không vào storage. Mock quiz không lộ đáp án. Giới hạn: review cùng agent, không có reviewer Superpowers riêng. |
| Browser UI | PASS | `http://localhost:5173/` | — | Route, error, empty, validation, pagination, unknown path, storage rỗng, layout hẹp. Ảnh chụp mobile timeout vì cửa sổ không vẽ frame; layout xác nhận bằng `getComputedStyle`. Health thành công NOT RUN vì API không chạy. |
| Graph rebuild bằng `graph.sh` | BLOCKED | `bash .ai/scripts/graph.sh` | 1 | `BLOCKED: expected an installed Graphify Python entry point; use uv tool install graphifyy` |
| Graph rebuild tương đương local | PASS | Graphify Python 3.12 + `validate_graph.py` | 0 | `PASS: graph integrity, current source hashes and all FINZ scopes (1131 nodes / 1958 edges)` |

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: `0f95d06664b1bee3d1009f87ae02874204f88256` (thay thế `03021d355634561318876ce27323ed3836ad86f2` sau khi sửa lệnh test cho Node 24)
- Commit evidence: xem lịch sử PR; không ghi SHA của chính commit chứa báo cáo vào báo cáo đó
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/80
- Trạng thái GitHub CI / SHA đã quan sát / liên kết kiểm tra: PASS trên `0f95d06664b1bee3d1009f87ae02874204f88256`. Run https://github.com/duyaivy/FINZ/actions/runs/52776583417. `admin` PASS, `api` PASS, `mobile` PASS, `docker` PASS, `tooling` PASS, `checks` PASS. Run trước https://github.com/duyaivy/FINZ/actions/runs/52775517685 FAIL vì `node --test tests` trên Node 24 báo `Cannot find module '.../apps/admin/tests'`.

## Rủi ro và giới hạn còn lại

- Giao diện tạm, chưa theo Figma.
- API admin list chưa tồn tại; mock không phải dữ liệu production. `VITE_USE_MOCK=false` sẽ gọi path chưa có trong OpenAPI.
- Đăng nhập thuộc #17; shell chỉ xử lý 401/403 và bộ nhớ token.
- Health live thành công chưa kiểm trên trình duyệt vì `apps/api` không chạy.
- Typecheck NOT RUN.
- `graph.sh` BLOCKED trên Windows PE launcher; graph được dựng bằng pipeline tương đương.
- Superpowers skills không có; review do cùng agent.
- Review người trên PR vẫn chờ.
- CI evidence-head sẽ được ghi ở phần thân PR sau commit báo cáo này.
- Không merge, không deploy.
