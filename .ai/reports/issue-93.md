# Issue #93 — Smart Spending: kiểm tra trước/sau chi

- URL Issue: https://github.com/duyaivy/FINZ/issues/93
- Agent / ngày thực hiện: Codex / 2027-01-02
- Nhánh: `ai/issue-93-mb-ui-03-p0-mock-smart-spending-ki-m-tra-tr-c-sau-chi`
- Nhánh kế thừa / PR nền: #92 `9d88236cb28fe1f1cd4083d65c96985c809c5136`, https://github.com/duyaivy/FINZ/pull/99
- Kết quả tổng thể: PASS — local mobile/native hoàn tất; PR/CI được bổ sung sau công bố.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Bottom sheet #quick/#cashCheck native, font/màu/layout/copy gốc | PASS | `spending_sheet.dart`, ảnh HTML/Flutter 390×844 và Android; theme/component #91 |
| Trước mua: link, giá gồm ship, ngân sách, mẫu/reset, kết quả | PASS | Sample500k/650k → vượt150k; edit xóa result; <,=,> ngân sách; kiểm tra URL/money |
| Sau chi: eligibility18+, consent, ảnh local, số tiền nhập tay | PASS | Unit/widget và Android Photo Picker thật với fixture; không fetch/OCR/upload/API |
| Mock repository/controller tách widget, API adapter có thể thay sau | PASS | `SpendingRepository`, `SpendingController`, `ReceiptPicker`; eligibility từ DemoRepository |
| Back/keyboard/safe area/320×640/text1.3 và async reset/dispose | PASS | Widget tests; callback muộn không khôi phục ảnh cũ, reset/close xóa form |
| Analyze, format, full test và APK | PASS | Check.sh mobile exit0; 85 tests |
| Native screenshot và đối chiếu HTML | PASS | 5 ảnh Android, 6 ảnh HTML/Flutter đính kèm |

## Phân tích kiến trúc ban đầu

Kế thừa shell/theme/lobby/game #91/#92. Scan nav trước là preview; đổi sang bottom sheet native. Đọc DOM/CSS #quick và JS modeQ/resetQ/sampleQ/onsubmit/agreeQ; profile mẫu `answersP[0]=2` là18–22 tuổi. Giữ eligibility qua repository fixture, không dựng lại UI hồ sơ hoặc gắn API thật. Entry demo vẫn yêu cầu mock; auth flow không đổi.

## Truy vấn Graphify và kết quả

`graphify query "DemoShell MockDemoRepository Info.plist" --depth 1 --budget 1600` trước đọc source trong worktree #93. Graph xác định DemoShell/repository/interface; đọc source thực để chọn điểm nối. `bash .ai/scripts/graph.sh` local deterministic sau thay đổi; không semantic backend/model/upload. Script validate graph kiểm tra hash/coverage/paths trước staging.

## Kế hoạch và triển khai

[issue-93.md](../plans/issue-93.md). Repository chỉ tính chênh lệch bằng số nguyên đã validate, giữ pattern `[0-9]+([.][0-9]{3})*`, JS safe integer <=9007199254740991 và price>0. Giá nhập tay là tổng đã gồm ship. Kết quả0 dùng màu cảnh báo như JS gốc.

Controller giữ mode/consent/handle ảnh/result, generation guard loại callback cũ sau reset/chuyển mode/dispose. Native picker chỉ gallery, không metadata đầy đủ; app không đọc bytes ảnh, không gửi mạng, không ghi ảnh/path vào preferences hoặc log. Close/reopen tạo controller/fields mới. Mode đổi xóa fields, reset giữ mode. Minor không được vào mode ảnh.

## Các tệp thay đổi

- `lib/demo/spending/{spending_repository,spending_controller,receipt_picker,spending_sheet}.dart`: mock arithmetic, state, native gallery adapter và form.
- `lib/demo/demo_shell.dart`, `demo_repository.dart`: nối scan, eligibility profile mẫu.
- `pubspec.yaml`, `pubspec.lock`: `image_picker 1.2.4` và transitive packages; không nâng dependencies cũ.
- `ios/Runner/Info.plist`: purpose string chọn ảnh local; `android/.gitignore`: cache Kotlin phát sinh khi build, không stage cache.
- `test/spending_{repository,controller,widget}_test.dart`: 12 focused tests; giữ73 tests kế thừa.
- `integration_test/spending_smoke_test.dart`: sample/reset/consent/OS picker/after result/reopen native.
- docs thiết kế, plan/report/ảnh và graph deterministic: tài liệu/evidence.

## Kiểm chứng

| Kiểm tra | Trạng thái | Lệnh / thư mục | Mã thoát | Kết quả thực tế |
| --- | --- | --- | --- | --- |
| RED form | PASS | `flutter test test/spending_widget_test.dart` / apps/mobile | 1 | Chưa có Link sản phẩm/form, assertion FAIL đúng kỳ vọng |
| RED arithmetic | PASS | `flutter test test/spending_repository_test.dart` | 1 | 3 tests FAIL với stub, trước implement mẫu/tính tiền/validation |
| RED review | PASS | `flutter test test/spending_controller_test.dart test/spending_widget_test.dart` | 1 | Error picker bị result cũ che; checkbox semantic label rỗng |
| GREEN review | PASS | `flutter test test/spending_repository_test.dart test/spending_controller_test.dart test/spending_widget_test.dart` | 0 | `+12: All tests passed!` |
| Full suite | PASS | `flutter test` qua `bash .ai/scripts/check.sh mobile` | 0 | `+85: All tests passed!` (73 kế thừa +12 mới) |
| Analyze / kiểu dữ liệu | PASS | `flutter analyze` | 0 | `No issues found!` |
| Format | PASS | `dart format --output=none --set-exit-if-changed lib test` | 0 | Không có thay đổi format |
| Build APK | PASS | `flutter build apk --debug` | 0 | `Built build/app/outputs/flutter-apk/app-debug.apk` |
| Build web đối chiếu | PASS | `flutter build web --debug --dart-define=API_MODE=mock --dart-define=FINZ_DEMO=true --no-web-resources-cdn` | 0 | `Built build/web` |
| Native Android | PASS | `flutter drive --driver=test_driver/demo_driver.dart --target=integration_test/spending_smoke_test.dart -d emulator-5554` / apps/mobile | 0 | `00:20 +2: All tests passed!`, `All tests passed.`; fixture thật được chọn trong OS Photo Picker và xác nhận Done |
| iOS plist | PASS | `plutil -lint apps/mobile/ios/Runner/Info.plist` / root | 0 | `Info.plist: OK` |
| iOS runtime/build | BLOCKED | `xcrun simctl` đã kiểm tra ở #91 | 72 | Host thiếu full Xcode/simulator; không claim đã chạy iOS |
| Review độc lập | PASS | reviewer `review_93`, source/diff | — | Đã sửa Important masked picker error bằng xóa result; Minor consent semantics label + tránh focus text trùng. Có RED/GREEN. |

Các lỗi giữa quá trình: narrow text1.3 + keyboard từng tràn actions Row, đã dùng flexible controls và test lại. Semantics test từng giữ handle đến teardown quá muộn, đã dispose trước kết thúc test, giữ nguyên assertion. Native picker lần đầu timeout do chưa chọn/Done trong OS UI; runner cuối chờ OS picker, chọn đúng fixture và Done, PASS. Không bypass hoặc bỏ test.

## Ảnh chụp màn hình

Cùng viewport390×844, DPR1, reduced motion, fixture mới:

- [HTML trước mua](assets/issue-93-html-before.png) / [Flutter trước mua](assets/issue-93-flutter-before.png)
- [HTML kết quả mẫu](assets/issue-93-html-result.png) / [Flutter kết quả mẫu](assets/issue-93-flutter-result.png)
- [HTML sau chi](assets/issue-93-html-after.png) / [Flutter sau chi](assets/issue-93-flutter-after.png)
- Android: [trước mua](assets/issue-93-android-before.png), [kết quả mẫu](assets/issue-93-android-result.png), [consent](assets/issue-93-android-consent.png), [ảnh local đã chọn](assets/issue-93-android-local-image.png), [kết quả sau chi](assets/issue-93-android-after-result.png).

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: `0f867708e7a845971df7f983af13fc65e468d305`
- Commit evidence: commit riêng sau code; không tự ghi SHA của chính commit chứa báo cáo.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/100
- CI head đã quan sát: BLOCKED — [run 53265006872](https://github.com/duyaivy/FINZ/actions/runs/53265006872), head `0f867708e7a845971df7f983af13fc65e468d305`; admin/tooling PASS, api/mobile/docker pending lúc quan sát. CI final evidence head cập nhật trong PR, không tự dẫn SHA commit chứa chính báo cáo.
- #91 final CI: [success](https://github.com/duyaivy/FINZ/actions/runs/53260107321), SHA ce4149fa4fe59d9ce88e288007b1122c36096334.
- #92 final CI: [success](https://github.com/duyaivy/FINZ/actions/runs/53262714356), SHA 9d88236cb28fe1f1cd4083d65c96985c809c5136.

## Rủi ro và giới hạn còn lại

- iOS runtime BLOCKED do thiếu SDK/simulator; purpose string/plist hợp lệ, Android đã kiểm tra thật.
- Không OCR/đọc giá từ link, không backend, không Real Quest, không giao dịch thực. Eligibility hiện là fixture mặc định18–22; adapter hồ sơ thật nối sau.
- Native picker/OS có thể giữ cache tạm; app chỉ xóa handle/form khi reset/close và không xóa ảnh gốc người dùng.
- Nét font/emoji/slider và raster khác engine, không cam kết pixel-perfect tuyệt đối; ảnh so sánh đính kèm.
- Giới hạn2.5D của #92 kế thừa giữ nguyên; chưa realtime mesh/face/occlusion đầy đủ. Performance profile/60FPS: NOT RUN.
- Không merge hoặc deploy; cả ba branch/worktree giữ để review.

Đã chạy lại `flutter test` và `flutter analyze` trên code commit: exit0, 85 tests PASS, `No issues found!`. Workflow guards/shell syntax/whitespace PASS.

## Đồng bộ bản vá P2 từ PR #99

- Merge commit: `356e935e631ea192eee25042dffe59de80b2df9a` từ nhánh PR #99 (`ffe39bc0236aeb3caf3671e919fae96eb2458aa4`, code fix `96c38fd5496313278116c93399cd2af33fff2ce4`).
- Bảo toàn cấu trúc stacked PR (base của PR #100 vẫn là `ai/issue-92-mb-ui-02-p0-mock-t-ong-lobby-v-gameplay-native`).
- Mã nguồn `apps/mobile/lib/demo/demo_shell.dart` auto-merge không xung đột; xung đột chỉ nằm ở `graphify-out/*` và đã tái tạo bằng `bash .ai/scripts/graph.sh`.

| Kiểm tra sau đồng bộ PR #99 | Trạng thái | Lệnh / thư mục | Mã thoát | Kết quả thực tế |
| --- | --- | --- | --- | --- |
| Format | PASS | `dart format --output=none --set-exit-if-changed lib test` / apps/mobile | 0 | `Formatted 43 files (0 changed)` |
| Analyze | PASS | `flutter analyze` / apps/mobile | 0 | `No issues found! (ran in 1.4s)` |
| Full tests | PASS | `flutter test` / apps/mobile | 0 | `+89: All tests passed!` (85 cũ + 4 regression tests từ PR #99) |
| Android debug APK | PASS | `flutter build apk --debug` / apps/mobile | 0 | `✓ Built build/app/outputs/flutter-apk/app-debug.apk` |
| Graphify local | PASS | `bash .ai/scripts/graph.sh && python3 .ai/scripts/validate_graph.py` / root | 0 | `PASS: graph integrity, current source hashes and all FINZ scopes (2177 nodes / 3650 edges)` |
| Native Android smoke | NOT RUN | — | — | Chưa chạy lại emulator sau merge PR #99 |
| GitHub CI trên head cuối | NOT RUN | — | — | Sẽ xác minh sau khi push và cập nhật trực tiếp trên PR #100 |
