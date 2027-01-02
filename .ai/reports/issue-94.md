# Issue #94 — [MB-UI-04][P0][Mock] Thành tích, XP, huy hiệu và xếp hạng

- URL Issue: https://github.com/duyaivy/FINZ/issues/94
- Agent / ngày thực hiện: Claude / 2027-01-02
- Nhánh / worktree: `ai/issue-94-mb-ui-04-p0-mock-th-nh-t-ch-xp-huy-hi-u-v-x-p-h-ng`
- Nhánh kế thừa / PR nền: #93 (`b1289bb066694293774b5b68f930771d5928e206`), https://github.com/duyaivy/FINZ/pull/100
- Kết quả tổng thể: PASS — toàn bộ kiểm tra local, Android emulator smoke test và review độc lập hoàn tất; CI trên GitHub được xác minh sau khi tạo PR.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Màn `#trophy` native, font/màu/layout/copy/asset gốc | PASS | `achievements_screen.dart`, đối chiếu 3 cặp ảnh HTML/Android (`issue-94-html-*.png` vs `issue-94-android-*.png`); tái sử dụng `asset_07.png`, font `Finz`/`FinzRegular` |
| Calculator XP mốc 5/60%/80%, không cộng XP game hay thay đổi 120 XP | PASS | `achievements_repository.dart`, `achievements_repository_test.dart`, `achievements_widget_test.dart` (bao gồm cả slider `first` và `retry`) |
| Chuỗi 3 ngày (lưới 7 ngày), 2 huy hiệu, bảng xếp hạng tuần | PASS | Widget tests và Android smoke test (`29, 30, ✓, ✓, Nay ✓, 3, 4`; 2 huy hiệu `Khởi đầu`/`Bộ ba chăm chỉ`; bảng hạng 3 người) |
| Tách mock repository khỏi widget, thay thế placeholder trong `DemoShell` | PASS | `AchievementsRepository` / `MockAchievementsRepository`, nối menu `Thêm` → `Thành tích` trong `demo_shell.dart` |
| Back, `Tiếp tục học →`, responsive `320×640` / text `1.3` / semantics | PASS | Chặn double-pop/duplicate callback; touch target >= 48dp cho nút quay lại và `Cách nhận XP`; `excludeSemantics: true` trên nút quay lại; không overflow ở `320×640` text scale `1.3` |
| Analyze, format, test, debug APK, Android smoke & ảnh đối chiếu HTML | PASS | `dart format`, `flutter analyze`, `flutter test` (97 tests), `flutter build apk --debug`, `flutter drive` trên `emulator-5554` |

## Phân tích kiến trúc ban đầu

Kế thừa `DemoShell`, `FinzDesign`, `FinzArt`, `FinzCard`, `FinzButton` từ PR #98–#100. Trước đó mục `Thành tích` trong menu `Thêm` của `DemoShell` mở `showFinzPanel` placeholder. `docs/design/FinZ.html` dòng 438–506 định nghĩa `#trophy` và dùng duy nhất ảnh `asset_07.png` (SHA256 `33195fa145ea0a964b994f698f2c71e877056461a5d0c0105dedc2ac84`) đã được trích sẵn trong `apps/mobile/assets/prototype/manifest.json`.

## Truy vấn Graphify và kết quả

- `graphify query "DemoShell FinzHeader FinzCard showFinzPanel" --graph graphify-out/graph.json`: xác định vị trí `DemoShell` (`lib/demo/demo_shell.dart`), `FinzCard`/`FinzHeader`/`showFinzPanel` (`lib/shell/design_system.dart`) và các widget demo liên quan.
- Rebuild sau triển khai: `bash .ai/scripts/graph.sh && python3 .ai/scripts/validate_graph.py` → `PASS: graph integrity, current source hashes and all FINZ scopes (2268 nodes / 3764 edges)`.

## Kế hoạch và triển khai

Xem [issue-94.md](../plans/issue-94.md).

- Không WebView, không gọi API thật, không sửa backend/Real Quest/Premium (#97).
- Bảo toàn toàn bộ chức năng hiện có từ #91/#92/#93 (bao gồm bản vá Hive persistence).
- Công thức XP khớp `calcA()` trong JS: `5 + 5*(v>=3) + 5*(v>=4)`, clamp `0..5`, không giảm XP khi làm lại thấp hơn, không thay đổi `120 XP` tổng.
- Lưới 7 ngày tính theo local time `today + (i - 4)`, `i == 4` hiển thị `Nay`, `i in 2..4` sáng `✓`.

## Các tệp thay đổi

- `apps/mobile/lib/demo/achievements/achievements_repository.dart`: interface `AchievementsRepository`, models bất biến (`AchievementsData`, `AchievementBadge`, `LeaderboardEntry`, `XpCalculation`), `MockAchievementsRepository`.
- `apps/mobile/lib/demo/achievements/achievements_screen.dart`: màn hình native `AchievementsScreen` và helper `openAchievements`.
- `apps/mobile/lib/demo/demo_shell.dart`: nối mục `Thành tích` trong menu `Thêm` sang `openAchievements` và truyền callback về tab Trang chủ.
- `apps/mobile/test/achievements_repository_test.dart`: 2 unit tests kiểm tra fixture và công thức XP.
- `apps/mobile/test/achievements_widget_test.dart`: 6 widget tests (mở từ menu, calculator 2 slider, huy hiệu & xếp hạng, back & continue learning, lịch 7 ngày xác định + `320×640`/text `1.3`, double-tap guard).
- `apps/mobile/integration_test/achievements_smoke_test.dart`: Android smoke test + chụp ảnh evidence.
- `.ai/plans/issue-94.md`, `.ai/reports/issue-94.md`, `.ai/reports/assets/issue-94-*.png`: kế hoạch, báo cáo và 6 ảnh đối chiếu HTML/Android.
- `graphify-out/graph.json`, `graphify-out/GRAPH_REPORT.md`, `graphify-out/coverage.json`: cập nhật graph local deterministic.

## Kiểm chứng

| Kiểm tra | Trạng thái | Lệnh / thư mục làm việc | Mã thoát | Kết quả thực tế / trích đoạn / log |
| --- | --- | --- | --- | --- |
| Kiểm thử RED | PASS | `flutter test test/achievements_repository_test.dart test/achievements_widget_test.dart` / `apps/mobile` | 1 | Compilation FAIL đúng kỳ vọng trước khi thêm implementation |
| Format | PASS | `dart format --output=none --set-exit-if-changed lib test integration_test` / `apps/mobile` | 0 | `Formatted 52 files (0 changed) in 0.16 seconds.` |
| Lint (`flutter analyze`) | PASS | `flutter analyze` / `apps/mobile` | 0 | `No issues found! (ran in 1.6s)` |
| Kiểm thử đơn vị & widget (GREEN + hồi quy) | PASS | `flutter test` / `apps/mobile` | 0 | `+97: All tests passed!` (89 kế thừa + 8 mới cho #94) |
| Build Android debug APK | PASS | `flutter build apk --debug` / `apps/mobile` | 0 | `✓ Built build/app/outputs/flutter-apk/app-debug.apk` |
| Kiểm thử tích hợp Android | PASS | `flutter drive --driver=test_driver/demo_driver.dart --target=integration_test/achievements_smoke_test.dart -d emulator-5554 --no-pub --dart-define=API_MODE=mock --dart-define=FINZ_DEMO=true` / `apps/mobile` | 0 | `All tests passed.` (3 ảnh `issue-94-android-*.png`) |
| Ảnh HTML đối chiếu (`390×844`) | PASS | Headless Chrome CDP script local | 0 | 3 ảnh `issue-94-html-{trophy,xp,expanded}.png` |
| Review độc lập | PASS | Subagent review độc lập + sửa 3 P2 | 0 | 0 P0/P1; đã sửa cả 3 P2 (double-pop guard, touch target >=48dp & back semantics, test retry slider & double-tap) và chạy lại toàn bộ kiểm tra |
| Graphify local | PASS | `bash .ai/scripts/graph.sh && python3 .ai/scripts/validate_graph.py` | 0 | `PASS: graph integrity, current source hashes and all FINZ scopes (2268 nodes / 3764 edges)` |
| iOS / Web / Desktop | NOT RUN | — | — | Ngoài phạm vi Android-only của giai đoạn hiện tại; giữ nguyên cấu hình nền tảng |

## Review độc lập

Không có P0/P1. 3 finding P2 đã được xác minh và sửa toàn bộ:
1. Chặn double-pop / gọi trùng `onContinueLearning` khi chạm nhanh 2 lần vào nút Quay lại hoặc `Tiếp tục học →` (`_closing` + `ModalRoute.of(context)?.isCurrent`).
2. Mở rộng vùng chạm lên tối thiểu `48dp` cho nút Quay lại và nút `Cách nhận XP` (giữ nguyên kích thước hiển thị gốc) và thêm `excludeSemantics: true` trên nút Quay lại để tránh đọc trùng.
3. Bổ sung kiểm thử callback slider `Làm lại đúng` (`achievements-retry-slider`) và kiểm thử chạm nhanh 2 lần trên `Tiếp tục học →`.

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: sẽ cập nhật sau commit mã nguồn
- Commit evidence: xem lịch sử PR; không ghi SHA của chính commit chứa báo cáo vào báo cáo đó
- URL Pull Request: NOT RUN
- Trạng thái GitHub CI / SHA đã quan sát / liên kết kiểm tra: NOT RUN

## Rủi ro và giới hạn còn lại

- Hiệu ứng ripple của `InkWell` bên trong thẻ `DecoratedBox` có nền đặc hiển thị phía sau lớp fill (chỉ ảnh hưởng thẩm mỹ nhẹ khi nhấn, không ảnh hưởng chức năng).
- Chưa chạy kiểm tra iOS/Web/Desktop theo phạm vi Android-only; giữ nguyên toàn bộ cấu hình nền tảng hiện có.
- Không có backend/API thật; toàn bộ số liệu (120 XP, chuỗi 3 ngày, 2 huy hiệu, xếp hạng tuần) là mock fixture.
