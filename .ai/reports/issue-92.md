# Issue #92 — Tổ Ong: lobby và gameplay native

- URL Issue: https://github.com/duyaivy/FINZ/issues/92
- Agent / ngày thực hiện: Codex / 2027-01-02
- Nhánh: `ai/issue-92-mb-ui-02-p0-mock-t-ong-lobby-v-gameplay-native`
- Nhánh kế thừa / PR nền: #91 `ce4149fa4fe59d9ce88e288007b1122c36096334`, https://github.com/duyaivy/FINZ/pull/98
- Kết quả tổng thể: PASS — local check/native hoàn tất; CI/PR cập nhật sau công bố.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Lobby hex, 4 tổ khóa, Chi tiêu mở, tooltip và lý do khóa | PASS | `hive_lobby.dart`; ảnh so sánh, widget test |
| Gameplay native: 3 phòng, di chuyển, HUD, camera/zoom, ví/ngày/lựa chọn/kết quả | PASS | `hive_game.dart`, `hive_scene.dart`, controller; unit/widget/native tests |
| Tách mock khỏi widget, không API/WebView/Real Quest | PASS | `HiveController`, `HiveStore`; dùng theme/shell #91 |
| Resume sau thoát/recreate app và JSON hỏng xử lý an toàn | PASS | SharedPreferences native thực; bản lưu sau mua thực phẩm khôi phục ngày2, [350,300,150] |
| Tái dùng font/ảnh nhúng và kiểm tra cùng viewport | PASS | 2 font/7 ảnh #91; 11 PNG game + projection/collision metadata từ HTML gốc; manifest hashes |
| Analyze/full test/build/Android screenshot cuối | PASS | Check.sh mobile và native smoke exit0; screenshots đính kèm |
| Tương đương toàn bộ mesh/diễn hoạt WebGL gốc | NOT RUN | Giới hạn 2.5D được ghi rõ bên dưới; không coi là pixel-perfect |

## Phân tích kiến trúc ban đầu

Kế thừa shell/theme/entry mock của #91. Đã đọc JS thực của #comb và game srcdoc: nguồn dùng Three.js 3D; các luật ví/ngày/NPC nằm riêng cuối IIFE. Dùng dữ liệu/luật gốc trong Dart, không chạy HTML/JS trong ứng dụng. Raster hóa room/actor từ geometry gốc để giữ artwork trong native 2.5D; Flutter vẽ/hit-test/di chuyển/camera/dialog độc lập.

## Truy vấn Graphify và kết quả

`graphify query "DemoShell FinzDesign MockDemoRepository TokenStore" --depth 1 --budget 1800` trong worktree #92 trước đọc source. Xác định điểm nối shell, theme, repository và session; source thực xác nhận `/demo` chỉ mở trong mock. Review độc lập cũng query graph trước source. `bash .ai/scripts/graph.sh` local deterministic sau thay đổi, không dùng semantic backend/model/upload.

## Kế hoạch và triển khai

[issue-92.md](../plans/issue-92.md). Controller dùng số nguyên nghìn đồng, không số âm/chi hai lần. Snapshot version1 được validate toàn bộ trước áp dụng, write queue giữ thứ tự; lưu local bằng `shared_preferences 2.5.6`. Game có chia ví/chuyển tiền, mua thực phẩm/tai nghe/gặp bạn/sửa xe, nghỉ/ngày, sổ/ba lô/tin nhắn, ca pha 3 bước, giới tính, tổng kết và restart. Không cộng XP cho game.

Giá trị nguyên bản: 1.000.000 ₫; m=[550,300,150], e=80, h=70; food200, repair400, headphones450, friend250, wage150 và −25 energy. Năng lượng tối đa100, nghỉ một lần/ngày. Mục tiêu: tiết kiệm >=150k và hóa đơn chưa trả0 khi chốt ngày7.

CI trước đây chỉ chạy PR base main. Mở thêm trigger `ai/issue-*` để PR stacked #92/#93 được chạy cùng toàn bộ job; không bỏ/nới check, không thay trigger deploy/release.

## Các tệp thay đổi

- `lib/demo/hive/{hive_controller,hive_store,hive_lobby,hive_scene,hive_game}.dart`: luật, persistence, lobby, geometry và màn game.
- `lib/demo/demo_shell.dart`, `lib/shell/design_system.dart`: nối lobby/game vào shell cũ, energy bar, dependency injection.
- `pubspec.yaml`, `pubspec.lock`: assets game và shared_preferences; không nâng dependencies cũ.
- `assets/game/`: 3 phòng + 6 lịch ngày2–7 + 2 actor PNG; rooms.json collision/ma trận chiếu, manifest SHA256.
- `docs/design/extract-game.cjs`, README: script local tái lập từ HTML, không chỉnh HTML gốc.
- `test/hive_{controller,map,widget}_test.dart`, `integration_test/hive_smoke_test.dart`: 15 focused tests và native persistence thực.
- `.github/workflows/ci.yml`, plan/report/ảnh và graph: kiểm chứng/CI stacked.

## Kiểm chứng

| Kiểm tra | Trạng thái | Lệnh / thư mục | Mã thoát | Kết quả thực tế |
| --- | --- | --- | --- | --- |
| RED widget/controller | PASS | `flutter test test/hive_widget_test.dart`; `flutter test test/hive_controller_test.dart` / apps/mobile | 1 | Thiếu lobby/game và luật split/transfer; assertion FAIL đúng kỳ vọng |
| RED snapshot hỏng | PASS | `flutter test test/hive_controller_test.dart --plain-name 'rejects corrupt ledger'` | 1 | Snapshot ledger sai được nhận trước khi sửa validation |
| RED review | PASS | `flutter test test/hive_controller_test.dart test/hive_map_test.dart test/hive_widget_test.dart` | 1 | 201 dòng bị reset; unscale sai; wallet draft 720 bị reset300 khi actor đến nơi |
| GREEN / hồi quy | PASS | `flutter test` | 0 | `+73: All tests passed!` (58 cũ +15 mới) |
| Analyze | PASS | `flutter analyze` | 0 | `No issues found!` |
| Format | PASS | `dart format --output=none --set-exit-if-changed lib test` | 0 | Không còn thay đổi format |
| APK | PASS | `flutter build apk --debug` | 0 | `Built build/app/outputs/flutter-apk/app-debug.apk` |
| Native Android lần đầu | PASS | `flutter drive --driver=test_driver/demo_driver.dart --target=integration_test/hive_smoke_test.dart -d emulator-5554` | 0 | `All tests passed.`; lobby/wallet/shop/food purchase/flush/new-controller restore |
| Native Android cuối | PASS | cùng lệnh trên sau review | 0 | `All tests passed.`; 6 ảnh native 1080×2424, không debug banner |
| Workflow | PASS | `bash .ai/scripts/check.sh workflow` / root | 0 | 14 guard tests, shell syntax, whitespace |
| Asset extraction | PASS | `NODE_PATH=/private/tmp/finz-browser/node_modules node docs/design/extract-game.cjs docs/design/FinZ.html /private/tmp/finz-game-reproduced` | 0 | 3 room, 2 actor, rooms.json hashes giống hoàn toàn; 6 calendar variants sinh bằng cùng renderer |
| Review độc lập | PASS | reviewer `review_92`, source/diff | — | 2 Important +1 Minor đã có RED/GREEN: chấp nhận journal hợp lệ >200; đảo scale hit-test; pause/resume motion trong dialog. Sửa Back guard bằng reactive PopScope. |

Các lỗi giữa quá trình: analyzer từng FAIL vì braces/unnecessary import, đã sửa; widget test từng timeout vì fake-clock không nhường I/O asset, đã await rootBundle qua runAsync, giữ nguyên assertion. Không bỏ test hoặc nới nghiệp vụ.

## Ảnh chụp màn hình

[HTML lobby](assets/issue-92-html-lobby.png) · [Flutter lobby](assets/issue-92-flutter-lobby.png) · [HTML game](assets/issue-92-html-game.png) · [Flutter game](assets/issue-92-flutter-game.png) · [HTML wallet](assets/issue-92-html-wallet.png) · [Flutter wallet](assets/issue-92-flutter-wallet.png). HTML/Flutter web đều 390×844, DPR1, reduced motion.

[Android lobby](assets/issue-92-android-lobby.png) · [Android game](assets/issue-92-android-game.png) · [Android shop](assets/issue-92-android-shop.png) · [Android purchase](assets/issue-92-android-purchase.png) · [Android resume](assets/issue-92-android-resume.png).

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: `8fafaacf23042e21317fa9e945c1cc24880c0d9c`
- Commit evidence: commit riêng sau code.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/99
- CI head đã quan sát: BLOCKED — [run 53262627044](https://github.com/duyaivy/FINZ/actions/runs/53262627044), head `8fafaacf23042e21317fa9e945c1cc24880c0d9c`; admin/tooling PASS, api/mobile/docker pending lúc quan sát. Kết quả final evidence head được cập nhật trong PR để không tự dẫn SHA của commit chứa báo cáo.
- PR #98 của #91: [final head CI success](https://github.com/duyaivy/FINZ/actions/runs/53260107321), SHA ce4149fa4fe59d9ce88e288007b1122c36096334; cập nhật trong PR #98, không sửa branch nền đã publish.

## Rủi ro và giới hạn còn lại

- 2.5D raster native không tái tạo toàn bộ mesh/face/occlusion/đồ vật cầm tay động của WebGL; camera pan/zoom và đi bộ là native. NPC/môi trường là asset tĩnh; chuyển Nam/Nữ đổi sprite người chơi. Calendar room0 có ảnh đúng ngày1–7.
- Không tuyên bố pixel-perfect: camera/aspect-ratio, emoji/shadow và slider native khác renderer trình duyệt. Ảnh so sánh thể hiện trực tiếp giới hạn.
- iOS: NOT RUN vì thiếu simulator/Xcode đầy đủ. Kiểm tra performance profile/60FPS: NOT RUN; debug emulator có frame chậm khi decode/chụp ảnh, không coi là benchmark.
- Chỉ mock local, chưa API, không Real Quest. Không merge hoặc deploy.

Rà soát cuối: card “Vào Tổ Ong →” từ Home mở game Chi tiêu trực tiếp, Back về lobby, đúng onclick gốc; RED/GREEN widget test riêng cho route này.

## Xử lý hai review thread P2 trên PR #99

- Thread `PRRT_kwDOWiADGs7LSndv` (`apps/mobile/lib/demo/demo_shell.dart:67`):
  - Xác minh: `playHive()` không kiểm tra `hiveController.ready`, và `HiveController` chưa chặn mutation trong khi `restore()` đang chạy bất đồng bộ.
  - Khắc phục: gate `playHive()` bằng `if (!hiveController.ready) return;`; `HiveLobby` hiển thị `Đang tải tiến độ đã lưu...` khi `!controller.ready`; `HiveController.restore()` chống gọi song song bằng `_restoreFuture` và bật `_restoring` trong lúc đọc để toàn bộ 14 mutator bỏ qua thay đổi trước khi restore hoàn tất.
- Thread `PRRT_kwDOWiADGs7LSndz` (`apps/mobile/lib/demo/hive/hive_store.dart:25`):
  - Xác minh chữ ký `SharedPreferences.setString` trong `shared_preferences-2.5.6/lib/src/shared_preferences_legacy.dart:180` trả `Future<bool>` và ghi `_preferenceCache` trước khi gọi `_store.setValue(...)`.
  - Khắc phục: `PreferencesHiveStore.write` kiểm tra kết quả `bool`, gọi `prefs.reload()` khi `false` (bỏ qua lỗi reload phụ để không che lỗi ghi) rồi throw `StateError('SharedPreferences.setString returned false')`. `HiveController` giữ `_dirtyJson`, theo dõi `_writeId` và `_saveFailed`, không xóa `warning` lạc quan trước khi ghi thành công, và bổ sung `retrySave()`. `HiveGame` hiển thị banner lỗi lưu và nút `Thử lại`; `HiveLobby` cũng hiển thị nút `Thử lại` khi `saveFailed`.
- SHA commit mã nguồn mới đã kiểm thử: `96c38fd5496313278116c93399cd2af33fff2ce4` (thay thế `8fafaacf23042e21317fa9e945c1cc24880c0d9c`).

| Kiểm tra sau review P2 | Trạng thái | Lệnh / thư mục | Mã thoát | Kết quả thực tế |
| --- | --- | --- | --- | --- |
| RED regression tests | PASS | `flutter test test/hive_controller_test.dart test/hive_widget_test.dart` / apps/mobile | 1 | Thiếu `saveFailed`, `hasUnsavedChanges`, `retrySave` đúng kỳ vọng trước khi implement |
| Format | PASS | `dart format --output=none --set-exit-if-changed lib test` / apps/mobile | 0 | `Formatted 36 files (0 changed)` |
| Analyze | PASS | `flutter analyze` / apps/mobile | 0 | `No issues found! (ran in 1.4s)` |
| Full tests | PASS | `flutter test` / apps/mobile | 0 | `+77: All tests passed!` (73 cũ + 4 regression tests mới) |
| Android debug APK | PASS | `flutter build apk --debug` / apps/mobile | 0 | `✓ Built build/app/outputs/flutter-apk/app-debug.apk` |
| Native Android smoke | NOT RUN | — | — | Chưa chạy lại emulator sau bản vá P2; chỉ chạy `flutter analyze`, `flutter test` và build APK debug theo yêu cầu |
| GitHub CI trên head cuối | NOT RUN | — | — | Sẽ xác minh sau khi push và cập nhật trực tiếp trên PR #99 |

Đã chạy lại `flutter test` và `flutter analyze` trên commit `96c38fd`: exit0, 77 tests PASS, `No issues found!`.
