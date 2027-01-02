# Issue #52 — onboarding và hồ sơ người học

Thiết kế dùng Superpowers brainstorming, writing-plans, executing-plans và TDD theo ủy quyền WORKFLOW.md; coordinator quản lý lock, commit và publication.

## Phạm vi và quyết định
- Shell hiện chỉ có `apps/mobile/lib/main.dart`, không có auth mobile (#22). Giữ material_ui, không thêm thư viện trạng thái/dependency. Thêm điểm nối `AuthenticatedSession` để host auth tích hợp; shell nội bộ có màn kết nối phiên được cấp, không giả đăng nhập hay lưu token trên đĩa.
- HTTP bearer GET `/api/v1/me/learning`, PUT `/api/v1/me/onboarding`; JSON camelCase, revision và confirm. Origin HTTPS, HTTP chỉ loopback/emulator development.
- Máy chủ là nguồn sự thật; bản nháp khôi phục từ GET, không có cache thiết bị. Đổi phiên/logout xóa toàn bộ hiển thị, bỏ mọi response trễ. Lưu thành công mới next/back; lỗi giữ đáp án cho retry. 409 khóa ghi cho tới tải bản mới để người học xem, không tự replay.
- Sáu câu nguyên văn ticket; Q04 theo thứ tự bấm tối đa 2, F Q01/Q03 hợp lệ. Không diagnostic hay suy ra M/XP.
- Hồ sơ sửa sáu đáp án, PUT không gửi lịch sử; dùng snapshot response để giữ M/XP/bài dở. Chỉ mở Learning/Tổ Ong khi feature flag bật. Màn đích đọc dữ liệu server; không tạo gameplay hoặc bài học thiếu học liệu.

## Checklist nghiệm thu
1. Sáu câu chính xác, complete chỉ server xác nhận, max2/order/F.
2. Nháp server, back/restart/retry, lỗi 422, conflict revision.
3. Riêng phiên/tài khoản, logout, response races.
4. TC01/TC02/TC39, P04/P09 qua controller/widget/HTTP contract.
5. Check mobile đầy đủ; APK nếu thiếu SDK ghi BLOCKED. Graph local rebuild/validate/privacy.

### Task 1: Model, session, HTTP và bộ điều khiển
Viết unit/HTTP tests trước cho validation/order, restore/account races, draft/confirm/error/conflict và contract bearer. Chạy RED rồi tạo implementation, chạy GREEN. Expected: test fail vì behavior còn thiếu rồi pass.

### Task 2: Flow có thể mở từ shell
Widget tests trước cho entry/session setup, sáu bước/back/save, lỗi và profile/edit/flags/logout. Thêm UI đơn giản responsive và privacy copy. Expected: RED thiếu flow rồi GREEN.

### Task 3: Kiểm chứng và bàn giao
Chạy formatter, `bash .ai/scripts/check.sh mobile`, graph local + validate, diff review. Report tiếng Việt `.ai/reports/issue-52.md`, coordinator review/publish. Expected: analyzer/tests PASS; SDK thiếu ghi BLOCKED, không tuyên bố ready khi check mandatory blocked.

## Rủi ro/review focus
Phiên do #22 cấp chưa có; màn kết nối chỉ phục vụ thử nội bộ. Draft chưa sync không tồn tại sau kill. Response sai/malformed không được xác nhận completion. Thay đổi phiên trong PUT/GET không làm lộ dữ liệu. Legacy completed thiếu Q04 vẫn hiển thị server fallback. Token không được log/persist; HTTPS remote bắt buộc.

## Kết quả thực thi
Task 1–3 hoàn tất cục bộ; runner cuối nằm trong report. Review coordinator phát hiện malformed HTTP200 answers; sửa strict snapshot parser với 11 fixture lỗi, test thật RED→GREEN. Tổng 17 test. Không có commit/push/merge/deploy từ subagent. Coordinator thực hiện publication/CI và điền SHA/PR.

## Tích hợp sau review PR #90

Giữ FinzApp/session/secure storage/HTTP/native policy đã merge ở #90. Chuyển form cũ sang LearnerShell và repository dùng SessionController; boundary theo account ổn định qua refresh, response cũ vẫn bị generation/epoch loại. Chỉ completed server mới mở home, cờ server điều khiển điều hướng. Giữ hai bộ tests, thêm regression login→onboarding, refresh giữ edits, logout/account switch,422 fields/409 và mock onboarding. HTTP standalone đổi sang http để giữ web mock. Không mở game/review hoặc tạo học liệu mới. Native4 smoke và web mock build chứng minh tích hợp ngoài widget test. Các quyết định public/learning runtime vẫn giữ riêng.
