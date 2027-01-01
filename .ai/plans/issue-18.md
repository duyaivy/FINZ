# FE-01 — Kế hoạch admin shell và shared API client

**Goal:** Hoàn thiện #18: khung quản trị dùng chung cho `apps/admin`.
**Spec:** https://github.com/duyaivy/FINZ/issues/18
**Architecture:** Giữ React + Vite. Không thêm router hay state library. Điều hướng bằng History API. API client dùng `fetch`, base URL từ `VITE_API_BASE_URL`. Access token chỉ giữ trong bộ nhớ. Refresh token không lưu ở `localStorage`. Mock danh sách theo dạng `PageResponse` và lỗi `{code,message,correlationId,errors}` vì OpenAPI chưa có endpoint admin Users/Topics/Lessons/Quizzes.
**Tech:** React 19, Vite 8, oxlint, `node --test`.

## Global Constraints
- Không làm trên `main`. Không commit secret. Không hardcode token.
- Giao diện tạm, chờ Figma. Không coi mock là API production.
- Đăng nhập thuộc #17. #18 chỉ xử lý 401/403 và không lưu refresh token.
- Superpowers skills không có trong môi trường Cursor này; review cuối do cùng agent thực hiện và ghi rõ giới hạn.

## Acceptance checklist
- [x] Navigation Dashboard/Users/Topics/Lessons/Quizzes, layout responsive, loading/empty/error.
- [x] API base URL theo env, HTTP client, 401/403, pagination, form validation.
- [x] Mock theo hợp đồng OpenAPI/PageResponse; không lưu refresh token ở nơi dễ lộ.
- [x] Build thành công, route và error states hoạt động, không hardcode secret.
- [x] Component dùng chung, responsive, accessibility cơ bản.
- [x] Có test cho client, pagination, validation và mock.

## Review Focus
- 401/403 dựa vào HTTP status và `code`, không dựa vào `message`.
- Token không ghi vào storage hay log.
- Page/size ngoài biên bị từ chối trước khi gọi API.
- Mock không trả đáp án đúng của quiz.
- Route không tồn tại hiện trang lỗi, không làm trắng màn hình.

## Tasks
1. RED: `node --test` thất bại vì chưa có module client, pagination, validation, mock.
2. GREEN: implement shell, client, mock, form, CSS responsive.
3. Chạy `npm test`, `npm run lint`, `npm run build`, kiểm tra trình duyệt.
4. Cập nhật graph, review diff, báo cáo, commit, push, PR.
