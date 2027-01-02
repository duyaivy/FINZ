# FinZ Mobile

Flutter learner shell có route `/auth` và `/home`, navigation Học tập/Ôn tập/Tổ Ong, theme/components chung và `SessionController` (`ChangeNotifier`). Mọi route đi qua session gate; không đọc JWT để tự cấp quyền. Sau đăng nhập, `GET /api/v1/me/learning` quyết định mở onboarding Q01–Q06 hay home/profile. `lib/shell/learner_shell.dart` giữ form và profile; `SessionLearningRepository` dùng session/client chung để refresh không xóa đáp án chưa lưu. Navigation chỉ hiển thị các tính năng có cờ bật từ server. Các màn học/video/game vẫn chờ học liệu/runtime tương ứng.

## Chạy mock

```sh
flutter pub get
flutter run --dart-define=API_MODE=mock
```

Chỉ bật mock bằng `API_MODE=mock`. Nhập email hợp lệ và mật khẩu giả bất kỳ. Banner chỉ rõ dữ liệu mẫu; transport `MockApiClient` không gửi request mạng, phiên mock chỉ ở RAM và không đọc secure storage thật. Mock auth/health/onboarding dùng cùng DTO/path với contract [Auth](../../docs/api/auth.md) và `ApiHealthController`: login/refresh trả token pair, `/me` trả id/email/displayName/role, health có `status: UP`. Test đối chiếu payload/rotation/logout nằm ở `test/mock_api_test.dart`. Mock phục vụ UI một phiên hiện tại; không mô phỏng isolation/revocation giữa nhiều login family độc lập. Mọi email mock dùng cùng tài khoản mẫu, hồ sơ mock chỉ ở RAM; không dùng mock để kiểm chứng cách ly tài khoản. Dùng backend thật hoặc fixtures nhiều account trong test cho TC39. Không dùng mock để kết luận family semantics của backend thật, email verification, backend authorization hoặc lưu trữ native.

## Chạy với API dev

Khởi động backend và PostgreSQL theo [hướng dẫn database](../../docs/database/README.md), dùng tài khoản đã xác minh. Không đưa password/token vào source hoặc `--dart-define`.

```sh
flutter run -d emulator-5554 --dart-define=API_MODE=dev \
  --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

`API_MODE` mặc định `dev`; Android emulator gọi host qua `10.0.2.2`. iOS simulator debug có thể dùng `http://localhost:8080` với cấu hình network local của host. Base URL chỉ là origin (không path/query/userinfo). Timeout mặc định 10 giây. GET thử lại tối đa một lần khi lỗi mạng/timeout/5xx; không retry POST hoặc refresh. Lỗi UI dùng mã đã whitelist, không hiển thị raw exception/server message. Chỉ lưu correlation ID dạng UUID.

Release bắt buộc `API_BASE_URL=https://<trusted-api-host>` và không cho mock hoặc HTTP. Android chỉ debug mới cho HTTP tới `10.0.2.2`, `localhost`, `127.0.0.1`; release dùng HTTPS. Không bật cleartext toàn ứng dụng. Web chỉ hỗ trợ mock để không dùng localStorage cho phiên thật. iOS và web chưa thuộc kiểm chứng Android của issue này.

## Phiên và bảo mật

`flutter_secure_storage` lưu token pair JSON trong một key, namespace theo API origin. Android dùng secure storage native; `minSdk >= 23`, backup bị tắt. Tokens không vào URL/log/preferences thường. Không tự viết thuật toán mật mã. Khi khởi động, `/api/auth/me` xác nhận phiên. 401 chỉ tạo một refresh request đang chạy, đổi cả pair trước retry; 401 chậm dùng access token mới mà không rotate thêm. 403 không refresh và không đổi role.

Refresh rotation backend không cho retry response mất mạng không rõ kết quả: client xóa phiên và yêu cầu đăng nhập lại, kể cả timeout. Logout xóa phiên local trước khi gọi server; server chưa xác nhận thu hồi thì hiển thị rõ. Epoch và hàng đợi ghi storage ngăn request cũ sau logout/login khôi phục credential. Nếu native storage không thể xóa, UI báo xóa dữ liệu ứng dụng; client vẫn thoát local và cố thu hồi trên server. Khi bỏ phiên do login/profile/persist hoặc refresh thất bại, client cố revoke token pair vừa cấp (hoặc family token cũ khi rotation chưa rõ kết quả). Nếu cả storage và mạng đều lỗi, không thể cam kết đã xóa hoặc thu hồi credential: cần xóa dữ liệu app, kết nối lại để đăng xuất hoặc thu hồi phiên bằng chính sách backend. Không coi storage failure là đã xóa credential thành công.

Tham khảo dependency: [http](https://pub.dev/packages/http), [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage). Giữ lockfile; không chạy upgrade để vượt check.

## Kiểm tra

Từ root repo:

```sh
bash .ai/scripts/check.sh mobile
```

Runner chạy dependency resolution, analyzer, format `lib test`, widget/unit tests và debug APK. Kiểm tra thêm integration format và native Android (cần backend disposable ở host port 18027):

```sh
cd apps/mobile
dart format --output=none --set-exit-if-changed lib test integration_test
flutter test integration_test/smoke_test.dart -d emulator-5554 \
  --dart-define=SMOKE_API_BASE_URL=http://10.0.2.2:18027
```

Integration suite dùng secure storage thật với token tổng hợp, xóa key test sau kiểm tra; gọi HTTP health thật và chạy mock login/home/health/navigation/logout trên emulator. Không dùng tài khoản thật. Auth dev end-to-end và iOS native cần kiểm chứng riêng khi tích hợp issue auth tương ứng.

## Onboarding và hồ sơ

Đăng nhập thực đi qua secure session; người chưa hoàn tất trả lời đúng sáu câu trước home. Q04 giữ thứ tự tối đa hai; Q01/Q03 cho từ chối. Next/back/save đồng bộ nháp theo tài khoản; retry không tự xác nhận hoàn tất; 409 yêu cầu tải hồ sơ mới. Logout xóa UI và session, bản nháp đã đồng bộ nằm trên server. Hồ sơ sửa đáp án không gửi M/XP/lịch sử. `preferredLessonCodes` là ưu tiên, không xác nhận có video. Tham khảo [contract onboarding](../../docs/api/onboarding.md). Các policy public và recommendation runtime vẫn thuộc issue riêng.

Entry nhập token debug chỉ còn ở LearnerShell standalone phục vụ kiểm thử boundary; ứng dụng mặc định dùng màn login. HTTP adapter standalone dùng `http`, tắt redirect và giữ timeout20 giây; session adapter dùng networking chung. Web mock vẫn build được, web dev với token thật vẫn bị chặn.
