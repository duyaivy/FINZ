# Hồ sơ và onboarding nội bộ 0.5

Hai endpoint đã triển khai, dùng JWT bearer hiện có và subject từ server:

- `GET /api/v1/me/learning`: đọc hồ sơ/nháp hiện tại; không ghi khi đọc.
- `PUT /api/v1/me/onboarding`: thay toàn bộ bộ answers bằng snapshot gửi lên; không phải PATCH. Client phải gửi lại các câu đã chọn khi lưu nháp.

JSON camelCase theo [contract](contract.md). Mọi response có `Cache-Control: no-store`; lỗi dùng `{code,message,correlationId,errors}`. Không truyền `userId`, XP, điểm M, số dư, giao dịch, link hay dữ liệu ngân hàng. Property ngoài DTO bị 400, không được lưu/log.

```json
{
  "answers": {"Q01":"C","Q02":"B","Q03":"A","Q04":["B","A"],"Q05":"B","Q06":"B"},
  "onboardingVersion":"0.5",
  "revision":0,
  "timezone":"Asia/Ho_Chi_Minh",
  "confirm":true
}
```

`revision` là `profileRevision` lần đọc gần nhất; `confirm` và `onboardingVersion=0.5` bắt buộc. Timezone bỏ qua thì giữ giá trị hiện có (tài khoản mới mặc định Asia/Ho_Chi_Minh); chỉ nhận ZoneId hợp lệ. UTC được lưu bằng timestamptz. Ngày địa phương dùng timezone hồ sơ; không tạo hoạt động học khi chỉ mở hồ sơ.

Khi `confirm=false`, được thiếu câu hoặc để Q04 rỗng; các câu có mặt vẫn phải đúng mã/kiểu. Khi `confirm=true`, đủ sáu câu; Q01/Q03 A–F, Q02/Q05/Q06 A–E, Q04 mảng 1–2 mã A–F không trùng, theo thứ tự bấm. Q01.F/Q03.F là từ chối chia sẻ hợp lệ. Không hỏi câu thứ bảy hoặc chấm tự đánh giá. Hồ sơ đã hoàn thành không nhận nháp thiếu câu; có thể sửa đầy đủ mà không mất completed_at ban đầu.

Sai nghiệp vụ trả **422 INVALID_ONBOARDING**; revision cũ khác nội dung hoặc revision tương lai trả **409 STALE_REVISION**. Client tải lại và cho người dùng xem trước khi sửa tiếp, không tự phát lại thao tác sau conflict. Gửi lại cùng nội dung/version/timezone/trạng thái đã lưu không tăng revision, kể cả sau mất response. Thứ tự key JSON không quan trọng, thứ tự Q04 có ý nghĩa. Khóa row `users` bảo đảm hai cập nhật khác nhau cùng revision chỉ một thành công. Revision này độc lập `auth_version`; không thu hồi phiên khi đổi mục tiêu.

GET và PUT trả cùng snapshot phẳng:

| Trường | Nghĩa |
| --- | --- |
| profileRevision, onboardingVersion, ruleVersion, timezone, updatedAt | Metadata server; ruleVersion=0.4, thời gian UTC |
| onboardingStatus, answers | draft/completed và mã gốc Q01–Q06 của đúng tài khoản |
| ageGroup, role, moneySource, selfLevel, introductionStyle | Ánh xạ nội bộ; role ở đây là vai trò đời sống Q02, không phải role phân quyền Auth |
| goals | budget, impulse, saving, debt, insurance, invest theo thứ tự chọn |
| topicQueue, preferredLessonCodes | Thứ tự ưu tiên kho A, không phải xác nhận bài có video/đã xuất bản; UI không tạo bài hoặc URL từ các mã này |
| dailyTimeCode, declaredPace, effectivePace, paceSource | Q06 mã gốc, A→light, B/C/D→regular, E→flex; paceSource=declared |
| mastery, evidenceFamilyCount, badges | null, 0, [] trên baseline chưa có mô hình evidence/badge; không suy diễn từ tự khai hay điểm quiz cũ |
| xpTotal, lessonProgress | Tổng XP legacy hiện lưu trong user_bees và tiến độ thực từ learning API công khai, chỉ đọc; không cấp XP mới |
| featureFlags | learningEnabled=true; simulationEnabled/reviewEnabled/autoPace/legacyQuiz=false |

Kho A: mục tiêu A/C/F ưu tiên T03, B ưu tiên T05, D/E ưu tiên T01; sau các mục tiêu theo thứ tự thêm T01,T03,T05 và loại trùng. B rồi A tạo T05,T03,T01. Legacy thiếu Q04 dùng riêng T01, không tự gán mục tiêu. `preferredLessonCodes` thêm hậu tố `-B01`; việc lọc nội dung thiếu video, đã hoàn thành/bị bỏ qua và chọn bài chính thuộc recommendation endpoint sau, không được coi danh sách ưu tiên là đề xuất có thể phát. Kho B chờ kho và rule RE04 được duyệt.

V5 chỉ thêm cột vào `users`; không sửa migration cũ, không thay bảng tiến độ, quiz nháp, XP, Quest hay chi tiêu. Sửa goals tăng revision và giữ lịch sử; đổi Q06 reset pace_week_history, auto pace vẫn tắt. Bản học liệu hiện tại chưa có evidence families/badge/XP ledger 0.4; #81 lập thiết kế và compatibility trước khi các issue tiếp theo triển khai. Không chuyển XP legacy thành bằng chứng M hoặc tái cấp thưởng.

Đây là baseline thử nội bộ theo đặc tả nhúng #9/#52, không phải duyệt public rollout. Tuổi ngoài 16–25 vẫn nhận mã hợp lệ; chính sách public cần PO chốt. Tổ Ong chỉ được bật sau khi W01 được duyệt; Real Quest và cờ 1.1 không bật trong thay đổi này. TC01/TC02/P04/P09/TC39 được kiểm chứng ở phạm vi API/luồng mobile tương ứng. P31 được định nghĩa trong Issue #15: thay XP/dữ liệu mua sắm, giữ hồ sơ học tập thì danh sách bài không đổi, lõi không gọi AI hay đọc giao dịch thật. Test #9 xác nhận các mã ưu tiên hồ sơ không đổi khi thay XP/thêm dữ liệu mua sắm synthetic; recommendation engine và lọc kho khả dụng thuộc #15, chưa được coi đã kiểm chứng từ preference projection này.
