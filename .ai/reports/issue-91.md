# Issue #91 — App shell, design tokens và Home/Learning

- URL Issue: https://github.com/duyaivy/FINZ/issues/91
- Agent / ngày thực hiện: Codex / 2027-01-02
- Nhánh: `ai/issue-91-mb-ui-01-p0-mock-app-shell-design-tokens-v-home-learnin`
- Kết quả tổng thể: PASS — kiểm tra local hoàn tất; CI/PR ghi riêng sau công bố.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| HTML gốc, font/ảnh nhúng được lưu và tái sử dụng | PASS | `docs/design/FinZ.html`, SHA256 `26bd9d9281969c5d360159c69cffa5cd6249cb95da25531480a51ab57cefd3a3`; manifest 2 font + 7 ảnh nguyên byte |
| Native shell/header/đường học/preview và trạng thái mock | PASS | `lib/demo/`, `lib/shell/design_system.dart`, `navigation_icon.dart`; không WebView |
| Mock riêng, không phá auth hoặc gọi backend | PASS | `/demo` chỉ mở với `ApiConfig.mock`; test live gate đếm 0 request; auth/onboarding suite giữ nguyên |
| Scroll, Back, Escape, chạm lại node, Home về đầu, viewport hẹp | PASS | 8 widget tests mới; smoke Android |
| Đối chiếu ảnh cùng viewport 390×844 | PASS | `assets/issue-91-{html,flutter}-{home,lesson}.png`; đối chiếu thủ công đã chỉnh spacing, coin, nav strokes |
| Analyze/test/build và screenshot native | PASS | check.sh mobile exit 0, 58 tests; Android smoke/screenshot |

## Phân tích kiến trúc ban đầu

`main.dart` dùng session gate, auth/onboarding đã triển khai; `HomePage` chỉ là shell ban đầu. Thêm `/demo` được giới hạn cấu hình mock, không thay flow mặc định. Fixture có interface độc lập, theme/component dùng chung không đổi state library. Màn ngoài #91 dùng preview điều hướng, #92/#93 sẽ nối vào cùng shell.

## Truy vấn Graphify và kết quả

- `graphify query "Flutter mobile design system prototype FinZ.html issue workflow worktree scripts"` — entry mobile và quy trình.
- `graphify query "main.dart pubspec.yaml design system learning app shell" --budget 2200` — main/session/shell/test.
- `graphify query "LearnerShell HomePage FinzTheme AppConfig" --depth 1 --budget 2000` — xác định shell/theme.
- Đã đọc source thực tế sau graph. `bash .ai/scripts/graph.sh` chỉ deterministic extraction local; không semantic backend/model/upload.

## Kế hoạch và triển khai

[issue-91.md](../plans/issue-91.md). Chọn widget native + CustomPainter cho đường học/icon, Stack/TapRegion cho popover neo vào node, dialog native cho preview. Font N/NR và ảnh nhúng được giữ nguyên. Entry: `flutter run --dart-define=API_MODE=mock --dart-define=FINZ_DEMO=true`.

## Các tệp thay đổi

- `apps/mobile/lib/main.dart`: entry/route mock có điều kiện, giữ auth gate.
- `apps/mobile/lib/demo/`: shell, Home, repository/fixture.
- `apps/mobile/lib/shell/design_system.dart`, `navigation_icon.dart`: token/component và stroke icon theo HTML.
- `apps/mobile/pubspec.yaml`, `assets/prototype/`: khai báo font/ảnh, manifest hashes.
- `apps/mobile/test/demo_{home,gate}_test.dart`, `integration_test/demo_smoke_test.dart`, `test_driver/demo_driver.dart`: kiểm thử thực và capture native.
- `docs/design/`, `.ai/plans/issue-91.md`, báo cáo/ảnh, graph deterministic: thiết kế và bằng chứng.

## Kiểm chứng

| Kiểm tra | Trạng thái | Lệnh / thư mục | Mã thoát | Kết quả thực tế |
| --- | --- | --- | --- | --- |
| Baseline | PASS | `flutter pub get && flutter test` / `apps/mobile` | 0 | `50 tests`, `All tests passed!` |
| RED Home | PASS | `flutter test test/demo_home_test.dart` / `apps/mobile` | 1 | 4 tests FAIL vì Home demo chưa có, đúng kỳ vọng RED |
| RED review | PASS | `flutter test test/demo_home_test.dart --plain-name 'same lesson'` và `--plain-name 'Home returns'` | 1 | Reproduce node không toggle/Home không về đầu; reviewer còn reproduce mất focus Escape |
| GREEN review | PASS | `flutter test test/demo_home_test.dart test/demo_gate_test.dart` | 0 | `+8: All tests passed!` |
| Analyze | PASS | `flutter analyze` / `apps/mobile` | 0 | `No issues found!` |
| Format | PASS | `dart format --output=none --set-exit-if-changed lib test` | 0 | Không có thay đổi format |
| Full test | PASS | `flutter test` | 0 | `+58: All tests passed!` |
| APK debug | PASS | `flutter build apk --debug` | 0 | `Built build/app/outputs/flutter-apk/app-debug.apk` |
| Native Android | NOT RUN | `flutter drive --driver=test_driver/demo_driver.dart --target=integration_test/demo_smoke_test.dart -d emulator-5554` | 0 | `All tests passed.`; Android emulator Pixel 9 API 36, screenshot 1080×2424 |
| Review độc lập | PASS | reviewer `review_91`; xem diff/source và test tạm | — | Đã sửa 3 Important: same-node toggle, Home scroll-to-top, focus Escape. Đã thêm pointer arrow (Minor). Test hồi quy GREEN. |

Ảnh tham chiếu và thực chạy: [HTML Home](assets/issue-91-html-home.png), [Flutter Home](assets/issue-91-flutter-home.png), [HTML popover](assets/issue-91-html-lesson.png), [Flutter popover](assets/issue-91-flutter-lesson.png), [Android Home](assets/issue-91-android-home.png), [Android preview](assets/issue-91-android-preview.png).

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: `be74be8a390459c746c63a2f58d1145f1a500091`
- Commit evidence: commit riêng sau code, không tự dẫn SHA commit chứa chính báo cáo.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/98
- GitHub CI / SHA: BLOCKED — [run 53259830460](https://github.com/duyaivy/FINZ/actions/runs/53259830460), head `be74be8a390459c746c63a2f58d1145f1a500091`, lúc quan sát admin/tooling/docker PASS; api/mobile pending. Theo dõi lại head evidence trong PR, không suy diễn PASS.

## Rủi ro và giới hạn còn lại

- Không cam kết pixel-perfect tuyệt đối: shader/emoji, nét chữ và bóng đổ khác giữa Chrome/Android. Ảnh đối chiếu công khai để review.
- iOS: NOT RUN — máy chỉ có command-line tools, không có `simctl`/iOS simulator. Android native được dùng làm bằng chứng.
- Video/quiz thật, các màn ngoài #91, backend/Real Quest: ngoài phạm vi; không giả lập hoàn tất bài để cộng XP.
- Release mock bị chặn đúng policy; ảnh web dùng `flutter build web --debug`. Build web release ban đầu hiển thị cấu hình không hợp lệ nên đã loại ảnh đó và chụp lại đúng chế độ; không nới gate.
- Không merge/deploy. Tiêu đề PR tiếng Anh theo AGENTS.md/người dùng, nội dung/evidence tiếng Việt.

Git push streaming lần đầu trả HTTP 401; command-scoped `http.postBuffer=52428800` và `http.version=HTTP/1.1` đã push thành công, không đổi cấu hình global. Test và analyze chạy lại trên code commit: exit 0, 58 tests PASS, `No issues found!`.
