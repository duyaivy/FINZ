# Issue #21 — Flutter app shell, networking và secure session

- URL Issue: https://github.com/duyaivy/FINZ/issues/21
- Agent / ngày thực hiện: Codex / 2027-01-01–2027-01-02
- Nhánh: `ai/issue-21-mb-01-p0-sprint-1-flutter-app-shell-networking-v-secure`
- Worktree: `.ai/worktrees/ai-issue-21-mb-01-p0-sprint-1-flutter-app-shell-networking-v-secure`
- Kết quả tổng thể: PASS — implementation, 29 tests, native/dev/mock Android smoke3/3, review/re-review và CI code commit đều PASS. Final evidence-head CI được ghi trong PR sau quan sát.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Navigation auth/home, theme/components và state thống nhất | PASS | Widget tests auth gate, deep link, navigation/logout; `ChangeNotifier`, `material_ui` hiện có |
| Networking env/emulator, timeout/error/retry | PASS | Tests timeout, GET retry giới hạn, POST không retry, 401/403, response hỏng; Android gọi dev thật |
| Secure storage và refresh đồng thời chỉ một request | PASS | Tests concurrent refresh, 401 chậm, refresh thất bại/mất mạng, logout/cross-login races; native secure store roundtrip trên Android |
| API mock đã review theo contract và API dev hoạt động | PASS | Mock test đối chiếu DTO Auth/health/error; self-review và review độc lập xong; mock chỉ mô phỏng một phiên hiện tại, không mô phỏng isolation giữa nhiều login family. Dev HTTP health trên Android PASS; auth dev end-to-end NOT RUN |
| App chạy Android emulator, có route auth/home | PASS | `integration_test/smoke_test.dart`, 3 tests PASS trên emulator-5554; ảnh auth/home dưới đây |
| Tests networking/error, không secret, có hướng dẫn | PASS | 29 unit/widget tests, README, dữ liệu test tổng hợp; không đưa credential thật vào source/log/ảnh |
| PR được review | PASS | PR #90; review/re-review đóng P2, P3 giới hạn mock được ghi rõ; code-head CI SUCCESS |

## Phân tích kiến trúc ban đầu

Flutter chỉ có `material_ui` scaffold tại `apps/mobile/lib/main.dart` và một widget test; chưa HTTP/session/state library. Backend dùng Auth JSON `/api/auth/**`, role `user`/`admin`; rotation cấm retry uncertain response. Không thay backend hoặc client admin. Public health thực tế là `{service,status: UP,architecture,modules}`. Các nguồn đã đối chiếu: `docs/architecture.md`, `docs/modules.md`, `docs/api/auth.md`, `docs/api/contract.md`, `AuthController.java`, `AuthDtos.java`, `ApiHealthController.java` và cả ba app manifests.

## Truy vấn Graphify và kết quả

- `graphify query 'Flutter mobile main.dart pubspec networking authentication AuthController AuthDtos refresh' --graph graphify-out/graph.json --depth 1`: định vị main.dart và AuthController/AuthDtos, graph ban đầu 1131 nodes.
- `graphify query 'architecture.md modules.md mobile README.md widget_test.dart AndroidManifest.xml pom.xml package.json auth.md contract.md check.sh' --graph graphify-out/graph.json --depth 1`: định vị tests/contract trước đọc source.
- `graphify explain 'SessionController' --graph graphify-out/graph.json`: session.dart L6, main.dart và auth/home pages tham chiếu; kế thừa ChangeNotifier. `graphify path 'FinzApp' 'SessionController' --graph graphify-out/graph.json` không có directed path; không suy diễn runtime edge.
- Rebuild bằng `bash .ai/scripts/graph.sh`, validate bằng `python3 .ai/scripts/validate_graph.py`; chỉ deterministic local, không hosted model/upload. Snapshot đầu PASS 156 files / 1307 nodes / 2190 edges; sau fix coordinator rebuild PASS 156 files / 1310 nodes / 2194 edges; graph khoảng 1.22 MB, không có absolute private paths. Adapter ghi 96 field repairs, không drop nodes/edges; 19 file không có symbols được báo rõ.

## Kế hoạch và triển khai

Theo [kế hoạch](../plans/issue-21.md). Chọn `http.Client` inject được, `SessionController` dùng `ChangeNotifier`, `flutter_secure_storage`; không thêm state library. Mọi route đi qua session gate, `/me` là nguồn role/profile. Default dev, mock chỉ explicit và RAM riêng; release buộc HTTPS và cấm mock. Web chỉ hỗ trợ mock để không lưu token thật vào localStorage. `API_BASE_URL` không chứa userinfo/path/query/fragment. GET thử lại một lần với mạng/timeout/5xx; POST/refresh không retry.

Token pair ghi một key native, namespace theo API origin; Android minSdk >=23, backup tắt, INTERNET ở main, cleartext chỉ debug localhost/emulator. Khi bỏ phiên do profile/persistence failure, cố revoke family vừa cấp; rotation mơ hồ dùng token cũ để revoke family, không retry refresh. Hai regression injection mô phỏng write đã áp dụng nhưng throw và clear cũng throw: credential còn trên device bị server revoke trước khi restore lại. Epoch kiểm tra trước refresh/replay và sau response; refresh task gắn epoch; hàng đợi storage tránh response cũ sau logout/login ghi lại token. Native deletion failure hiển thị rõ và vẫn cố revoke server, không treo trạng thái busy. Phiên refresh uncertain bị xóa và cần đăng nhập lại. Error UI dùng mã whitelist, không render raw server/transport detail.

Mock đối chiếu DTO Auth/health/error và unknown logout idempotent. Không giả lập business onboarding; PR #87 của #52 chưa merged vào base, giữ extension points auth/home để tích hợp sau.

## Các tệp thay đổi

- `apps/mobile/lib/core/{config,api_client,session,token_store,mock_api}.dart`: cấu hình, HTTP, session, native storage, mock transport.
- `apps/mobile/lib/main.dart`, `lib/shell/{theme,auth_page,home_page}.dart`: entry, theme/status component, form, route gate và navigation.
- `apps/mobile/pubspec.yaml`, `pubspec.lock`: HTTP, secure storage và SDK integration_test; 44 dependencies/transitives thêm, phiên bản dependency đã khóa trước đó không đổi.
- Android main/debug manifest, debug `res/xml/network_security_config.xml`, `build.gradle.kts`: permission/backup, HTTP debug có giới hạn, minSdk.
- `test/{networking,mock_api,widget}_test.dart`, `integration_test/smoke_test.dart`: regression và native/device smoke.
- `apps/mobile/README.md`, plan/report và 2 ảnh nghiệm thu; graph artifacts sau rebuild.

## Kiểm chứng

Thư mục `mobile` trong bảng là `apps/mobile` của worktree; `root` là root worktree. Các log raw giữ local ở `/private/tmp/finz21-*` và `.ai/local/checks`; trích đoạn dưới đây là bằng chứng đã review, không chỉ đường dẫn log.

| Kiểm tra | Trạng thái | Lệnh / thư mục làm việc | Mã thoát | Kết quả thực tế / trích đoạn |
| --- | --- | --- | --- | --- |
| Toolchain và baseline | PASS | `flutter --version`; `flutter pub get && flutter test` / mobile | 0 | Flutter 3.50.4, Dart 3.14.4; baseline `+1: All tests passed!` |
| RED networking/session | PASS | `flutter test test/networking_test.dart` / mobile | 1 dự kiến | Imports/classes chưa tồn tại; `+0 -1: Some tests failed.` |
| RED UI | PASS | `flutter test test/widget_test.dart` / mobile | 1 dự kiến | `No named parameter with the name 'session'`, mock chưa tồn tại |
| RED regressions self-review | PASS | `flutter test test/networking_test.dart test/mock_api_test.dart` / mobile | 1 dự kiến | 3 fail: health DTO mismatch, cross-login refresh và private retry sau logout; đều có tests trước fix |
| RED native storage failure | PASS | `flutter test test/networking_test.dart --plain-name 'native deletion error'` / mobile | 1 dự kiến | `Bad state: native private diagnostic`; hiện đã đổi sang safe UI và revoke |
| RED mock fidelity | PASS | `flutter test test/mock_api_test.dart --plain-name 'mock error envelope'` / mobile | 1 dự kiến | Expected đủ error envelope, actual chỉ `code`; hiện đã khớp và unknown logout idempotent |
| GREEN unit/widget/regression | PASS | `flutter test` / mobile | 0 | `+29: All tests passed!` |
| Lint và type analysis | PASS | `flutter analyze` / mobile | 0 | `No issues found!` |
| Format | PASS | `dart format --output=none --set-exit-if-changed lib test integration_test` / mobile | 0 | `Formatted 13 files (0 changed)` |
| Mandatory runner | PASS | `bash .ai/scripts/check.sh mobile` / root | 0 | dependencies/analyze/format/test/build đều PASS; coordinator chạy lại trên bản sửa cleanup: `.ai/local/checks/20270102T010517Z-mobile-89985/`, cả 5 check PASS; post-commit test ghi riêng bên dưới |
| Debug APK và mock app | PASS | `flutter build apk --debug`; `flutter run -d emulator-5554 --dart-define=API_MODE=mock --no-resident` / mobile | 0 | `Built build/app/outputs/flutter-apk/app-debug.apk`; app auth/home thực tế trên emulator |
| Android native/dev/mock integration | PASS | `flutter test integration_test/smoke_test.dart -d emulator-5554 --dart-define=SMOKE_API_BASE_URL=http://10.0.2.2:18027` / mobile | 0 | `+3: All tests passed!`: native storage, dev HTTP health, mock auth/home/health/navigation/logout; coordinator chạy lại sau sửa cleanup cũng PASS3/3 |
| Lần Android/dev đầu | FAIL | Lệnh integration như trên / mobile | 1 | NETWORK_ERROR; host curl cũng 000 do tiến trình API local đã dừng. Coordinator khởi động lại disposable API, rerun GREEN; không sửa/bypass network security |
| Review toàn bộ diff/secret/API | PASS | `git diff`; đọc cả tệp mới; kiểm tra lock versions / root | 0 | Self-review sửa health/races/storage/mock; ảnh không secret; root review độc lập và scoped re-review đã PASS |
| Graph local / integrity / privacy | PASS | `bash .ai/scripts/graph.sh`; `python3 .ai/scripts/validate_graph.py` / root | 0 | `PASS: graph integrity, current source hashes and all FINZ scopes (1310 nodes / 2194 edges)` sau fix; paths tương đối, ảnh ~214 KB |
| Review độc lập | PASS | Review toàn bộ staged diff / root | 0 | Phát hiện P2 cleanup login/refresh, đã tái hiện RED và sửa; P3 mock family được giới hạn rõ trong README; scoped re-review xác nhận P2 đóng, không có regression mới |
| RED cleanup sau review | PASS | `flutter test test/networking_test.dart --plain-name 'storage failure revokes'` / mobile | 1 dự kiến | 2 tests fail: Expected logout1, Actual0 cho login và refresh khi native write áp dụng rồi throw + clear throw |
| GREEN cleanup + hồi quy | PASS | `flutter test` / mobile | 0 | `+29: All tests passed!`; credential còn trong store không restore được khi server đã revoke |
| Coordinator post-commit | PASS | `flutter test --reporter expanded` / mobile | 0 | `+29: All tests passed!` trên `e39cf61` |
| Coordinator sai thư mục lần đầu | FAIL | `flutter test --reporter expanded` / root | 1 | `Test directory "test" not found.`; không thực thi test; rerun từ đúng `apps/mobile` PASS29/29, không sửa code để bỏ qua |
| API dev auth end-to-end, iOS | NOT RUN | — | — | Android integration chỉ dùng health dev thật và auth mock; không dùng tài khoản thật |

Lần runner đầu FAIL analyzer (11 lint/deprecated import), sau đó sửa braces và giữ `material_ui` theo SDK; analyzer và full runner đã PASS. Lần analyzer trung gian cũng bắt import đổi tên nhầm, đã sửa trước GREEN. Không giảm lint/test để chạy qua.

### Ảnh nghiệm thu

Ảnh chụp trực tiếp Pixel_9 Android emulator, debug `API_MODE=mock`; không phải ảnh chứng minh auth dev. Form auth trống; home dùng identity mẫu, không credential/token.

![Auth mock trên Android](assets/issue-21-auth-mock.png)
![Home mock trên Android](assets/issue-21-home-mock.png)

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: `e39cf61d2855154794a930f0038b9626a5bb1514`; coordinator `flutter test --reporter expanded` sau commit PASS29/29.
- Commit evidence: coordinator ghi riêng theo REPORTING; không ghi SHA của chính commit chứa báo cáo.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/90
- CI code commit: PASS tại `e39cf61d2855154794a930f0038b9626a5bb1514`; api/admin/mobile/docker/tooling/checks SUCCESS; release không chạy với pull_request. Run: https://github.com/duyaivy/FINZ/actions/runs/53227362230.
- CI evidence head: coordinator ghi quan sát cuối trong PR sau push; không tự tham chiếu SHA của báo cáo.

## Rủi ro và giới hạn còn lại

- Review/re-review và code-head CI đã PASS. P2 cleanup đóng bằng RED2→GREEN29 tests; P3 giới hạn mock được ghi rõ. Final evidence-head CI do coordinator ghi trực tiếp trong PR sau quan sát.
- Dev auth email/login/logout end-to-end, iOS và production release build: NOT RUN. Mock không chứng minh authorization backend hoặc deliverability.
- Android smoke cần backend disposable đang chạy, không cần credential. Native storage test dùng key riêng và xóa sau kiểm tra.
- Native storage không xóa được thì không hứa token đã bị xóa: UI yêu cầu xóa dữ liệu app, vẫn cố revoke server. Logout offline chỉ xác nhận local, không xác nhận server.
- P3 được ghi rõ: mock chỉ mô phỏng một phiên hiện tại; không dùng để xác nhận isolation/revocation giữa nhiều family. Production dùng backend thật, không thay yêu cầu family độc lập.
- Khi cả native delete và mạng revoke đều lỗi, UI chỉ có thể yêu cầu xóa dữ liệu app/thu hồi phiên theo backend; không hứa credential đã vô hiệu.
- Onboarding #52/PR #87 chưa merged; cần tích hợp extension points sau review hai nhánh.

## Review và tích hợp main ngày 2027-01-02

- Review mới toàn bộ Dart/native settings/tests/evidence, đối chiếu Issue #21 và DTO Auth/health thực tế; root và reviewer độc lập không phát hiện P0/P1. Reviewer chạy lại Flutter29/29 PASS.
- `bash .ai/scripts/check.sh mobile` tại root worktree: PASS, exit 0; dependencies/analyze/format/29 tests/debug APK đều PASS. Auth dev end-to-end và iOS vẫn NOT RUN.
- Hợp nhất main sau #89 (`02918c6`); chỉ conflict Graphify, source mobile giữ nguyên. Rebuild deterministic local từ toàn bộ source kết hợp và validate trước commit.
- P2 không block: khi restore gặp lỗi `/me` đồng thời secure storage không xóa được, nhánh catch chưa best-effort revoke family như login/refresh. UI đã thông báo xóa dữ liệu app; có thể bổ sung cleanup đồng nhất ở issue sau. Không comment PR vì không có P0/P1.
- CI cho head mới được đọc trực tiếp trước squash merge; CI cũ trong báo cáo là lịch sử.
