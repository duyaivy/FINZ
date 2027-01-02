# Issue #52 — MB-03 onboarding và hồ sơ người học

- URL Issue: https://github.com/duyaivy/FINZ/issues/52
- Agent / ngày thực hiện: Codex, 2026-12-31 UTC
- Nhánh: `ai/issue-52-mb-03-p0-sprint-1-onboarding-v-h-s-ng-i-h-c`; worktree chuyên biệt do coordinator cấp.
- Kết quả tổng thể: PASS kiểm tra mobile cục bộ; PASS smoke adapter với backend #9 thật; NOT RUN đăng nhập mobile #22 và emulator/device end-to-end. PR draft ghi rõ các dependency trước khi rollout. Coordinator giữ lock, commit và công bố.

## Tiêu chí nghiệm thu

| Tiêu chí | Trạng thái | Bằng chứng |
| --- | --- | --- |
| Sáu câu và option nguyên văn v0.5, không câu diagnostic; đủ sáu khi xác nhận | PASS | Widget đi qua Q01–Q06; controller kiểm tra completeness, phản hồi draft không được coi completed |
| TC01: mục tiêu thứ ba bị chặn, thứ tự bấm được lưu | PASS | Unit và widget chọn B → A → C, payload giữ `[B,A]` |
| Q01/Q03 từ chối F được chấp nhận | PASS | Unit/widget hoàn tất bằng F/F, không hỏi lại |
| Nháp, back, khôi phục khi khởi tạo lại, retry, 422 và conflict revision | PASS | Controller khởi tạo mới GET nháp đúng phiên; widget back giữ lựa chọn; 422 giữ đáp án; 409 chặn save cho tới reload rõ ràng |
| TC39: logout/đổi tài khoản không lộ nháp, XP hoặc response trễ | PASS | Unit GET/PUT trễ (cả success/error), widget đổi A có XP999 sang B rỗng; logout xóa profile/answers/error |
| TC02: tự đánh giá D/thời gian A không tạo mastery | PASS | Unit và widget hiển thị `Chưa có dữ liệu`, không tạo quiz/chấm M; chọn bài ngắn do API quyết định |
| P04: hồ sơ cũ không Q04 giữ fallback server, mastery null | PASS | Fixture server completed/Q06 E trả T01-B01; không tự gán goal hay M0 |
| P09: chỉnh mục tiêu gửi đúng revision và giữ snapshot lịch sử server | PASS | PUT chỉ gửi onboarding fields; response giữ XP42, bài dở, mastery null; logic tính bài ưu tiên thuộc #9 |
| Chỉ mở Learning/Tổ Ong khi cờ máy chủ bật | PASS | Widget learning-only không hiển thị Tổ Ong; simulation-only tự mở màn đích; không suy cờ từ client |
| Adapter tích hợp backend #9 thật | PASS | Flutter adapter/controller→JAR #9→PostgreSQL17.11: nháp/restore/complete/retry409/validation422, đổi goals giữ37XP, account A/B isolation và logout |
| Auth mobile #22 / emulator-device end-to-end | NOT RUN | Chưa có luồng login mobile; boundary injectable và entry nội bộ chỉ debug; smoke dùng hai phiên synthetic được seed trong DB test |
| Test/evidence, không commit secret | PASS | 17 test; token fixture giả, token runtime chỉ ở bộ nhớ; chưa commit do coordinator công bố |

## Phân tích kiến trúc ban đầu

Shell ban đầu chỉ có `apps/mobile/lib/main.dart` và `test/widget_test.dart`, dùng material_ui; chưa có HTTP hay auth mobile. Giữ kiến trúc đơn giản với ChangeNotifier, không thêm dependency. Thêm `AuthenticatedSession`, repository injectable và HTTP dart:io cho mobile. API mới theo `/api/v1`, JSON camelCase, ApiError `{code,message,correlationId,errors:[{field,code}]}`. Không gửi userId trong request: máy chủ xác định người dùng từ bearer. `accountId` chỉ để host nhận biết thay phiên, không dùng để cấp quyền.

## Truy vấn Graphify và kết quả

Dùng graph trong đúng worktree trước lần đọc/search source đầu tiên:

- `graphify query "Issue 52 Flutter onboarding shell API session test policy implementation" --graph graphify-out/graph.json`: nhận diện shell Flutter, identity API và policy.
- `graphify query "main.dart pubspec widget_test Flutter FINZ architecture modules contract" --graph graphify-out/graph.json --budget 4000`: định vị main.dart, widget_test.dart, pubspec.yaml, architecture.md. Đối chiếu source xác nhận shell tĩnh.
- `graphify query "check.sh mobile API contract auth Android internet manifest" --graph graphify-out/graph.json --budget 2500`: định vị contract.md và ApiError.java. XML manifest không có node trong graph, dùng tìm kiếm phạm vi Android sau query để kiểm tra quyền mạng thật.
- Rebuild/validate: xem phần kiểm chứng; deterministic local, không gọi model/hosted backend.

## Kế hoạch và triển khai

Kế hoạch: [.ai/plans/issue-52.md](../plans/issue-52.md). Áp dụng Superpowers brainstorming/writing-plans/executing-plans/TDD/verification theo ủy quyền WORKFLOW.md, không thêm gate duyệt trùng.

Máy chủ giữ nháp và completion; không cache thiết bị, không persist token. Next/back đợi PUT thành công; Lưu nháp rõ ràng; làm lại bản nháp có xác nhận xóa đáp án, PUT `{answers:{}}` theo revision. Lỗi giữ lựa chọn để retry; 409 yêu cầu tải bản mới, không replay ngầm. Session generation ngăn phản hồi phiên cũ sửa state. Xác nhận làm lại nháp cũng gắn với phiên/controller đã mở dialog; đổi tài khoản trong lúc dialog đang mở không được xóa nháp của người mới. Hồ sơ chỉ PUT sáu đáp án/version/revision/timezone/confirm, không gửi M/XP/lịch sử. Snapshot kiểm tra whitelist Q01–Q06, code đúng phạm vi và Q04 là mảng 0–2 mã A–F khác nhau; phản hồi 200 sai shape thành INVALID_RESPONSE trước khi chạm state. Test xác nhận load/save lỗi giữ nguyên profile và draft cũ. Remote HTTPS bắt buộc; HTTP chỉ loopback/emulator ở debug, redirect tắt để không chuyển bearer sang origin khác.

## Các tệp thay đổi

- `apps/mobile/lib/main.dart`: entry debug, boundary phiên, form sáu bước, lỗi/retry/conflict, profile/edit/logout, đích theo cờ.
- `apps/mobile/lib/onboarding.dart`: câu hỏi, snapshot, validation, controller/session và HTTP adapter.
- `apps/mobile/test/onboarding_test.dart`: controller và HTTP loopback, session races, dữ liệu server.
- `apps/mobile/test/widget_test.dart`: luồng shell/onboarding/profile/flags, lỗi 422 và đổi tài khoản.
- Android main manifest: INTERNET cho release; debug manifest: cleartext dành cho máy phát triển, client vẫn giới hạn local.
- `.ai/plans/issue-52.md`, báo cáo này và graph artifacts: kế hoạch/bằng chứng/đồ thị cục bộ.

## Kiểm chứng

| Kiểm tra | Trạng thái | Lệnh / thư mục làm việc | Mã thoát | Kết quả thực tế / trích đoạn |
| --- | --- | --- | --- | --- |
| RED controller | PASS | `flutter test test/onboarding_test.dart` / apps/mobile | 1 của flutter | `+4 -4: Some tests failed.`; choose chưa có behavior: sai thứ tự/nháp/retry. Shell thu log rồi tail trả 0, không coi là test pass |
| GREEN controller | PASS | `flutter test test/onboarding_test.dart` / apps/mobile | 0 | `+8: All tests passed!` |
| RED widget | PASS | `flutter test test/widget_test.dart` / apps/mobile | 1 của flutter | Compile thiếu session parameter lúc flow chưa tồn tại; sau triển khai có lỗi thao tác offscreen, sửa test scroll/pump đúng layout |
| RED route simulation | PASS | `flutter test test/widget_test.dart` / apps/mobile | 1 của flutter | `+4 -1` vì simulation-only chưa tự mở; thêm test mong màn đích xuất hiện rồi sửa default route |
| GREEN widget | PASS | `flutter test test/widget_test.dart` / apps/mobile | 0 | `+6: All tests passed!` |
| RED race dialog | PASS | `flutter test test/widget_test.dart` / apps/mobile | 1 của flutter | `+5 -1`: dialog mở ở A xác nhận sau khi chuyển B gây PUT xóa B; thêm guard session/controller rồi GREEN `+6` |
| RED malformed HTTP200 | PASS | `flutter test test/onboarding_test.dart` / apps/mobile | 1 của flutter | API trả Q04:[1] được nhận nhầm thành LearningSnapshot; thêm strict parser, GREEN `+11: All tests passed!` |
| Bộ kiểm tra đầu tiên | FAIL | `bash .ai/scripts/check.sh mobile` / root | 1 | 15 tests/APK PASS, analyzer báo 7 `curly_braces_in_flow_control_structures`; đã sửa đúng lint bằng dart fix, không đổi rule |
| Bộ kiểm tra sau review, trước sửa lint | FAIL | `bash .ai/scripts/check.sh mobile` / root | 1 | 17 test/build PASS; analyzer phát hiện một brace ở parser mới, đã bọc block và chạy lại toàn bộ |
| Bộ kiểm tra cuối | PASS | `bash .ai/scripts/check.sh mobile` / root | 0 | dependencies/analyze/format/test/build đều PASS, mỗi lệnh exit 0 |
| Đơn vị/HTTP/widget/hồi quy | PASS | `flutter test` qua runner / apps/mobile | 0 | `+17: All tests passed!`; HTTP server loopback thật kiểm tra bearer, `/api/v1/me/*`, thứ tự Q04, lỗi 422 |
| Lint/kiểu | PASS | `flutter analyze` qua runner / apps/mobile | 0 | `No issues found!` |
| Format | PASS | `dart format --output=none --set-exit-if-changed lib test` qua runner | 0 | 4 files, 0 changed |
| APK debug | PASS | `flutter build apk --debug` qua runner / apps/mobile | 0 | APK build hoàn tất; SDK Android có sẵn, không bị blocker |
| Smoke adapter/backend thật | PASS | `flutter test <worktree>/.ai/local/live_onboarding_test.dart` / apps/mobile; JAR #9 bind127.0.0.1:58090 và PostgreSQL test riêng | 0 | `live API9 and mobile52 share drafts, confirmation, retries and account isolation`; `+1: All tests passed!`; backend code b85933b, local-only fixtures/credentials, không gọi API production |
| Emulator/device end-to-end và auth #22 | NOT RUN | — | — | Smoke không chứng minh thao tác UI trên thiết bị hoặc đăng nhập/refresh production |
| Graph local/validate/privacy/size | PASS | `bash .ai/scripts/graph.sh`; `python3 .ai/scripts/validate_graph.py` / root | 0 | Graph deterministic, source hashes/scopes đầy đủ, không failed_sources; khoảng 1.1 MB graph.json, đường dẫn tương đối, không private key/đường dẫn home |
| Review toàn bộ diff | PASS | Coordinator review độc lập và tác giả tự kiểm tra | — | Fresh reviewer độc lập và coordinator đã đọc diff; không còn finding Critical/Important. Finding Important: HTTP200 answers sai shape có thể crash; thêm strict snapshot parser và test HTTP thật RED→GREEN; coordinator giữ quyền công bố |

Log runner cuối lưu cục bộ tại `.ai/local/checks/20261231T164900Z-mobile-41663/`; bảng trên chứa excerpt để người khác kiểm tra không phụ thuộc log ignored. Flutter 3.50.4, Dart 3.14.4. Lệnh SDK cần cache ngoài worktree; sandbox escalation đã được auto-review cho phép. Không thay dependency/lock.

## Commit, PR và CI

- SHA commit mã nguồn đã kiểm thử: `41063008b4bdc1bc71fed312a4799797c23ae3ce`; coordinator chạy lại `flutter test` trên đúng commit: exit0, `+17: All tests passed!`.
- Commit evidence: thực hiện riêng theo REPORTING.md, không ghi SHA của chính commit chứa báo cáo.
- URL Pull Request: https://github.com/duyaivy/FINZ/pull/87 — draft; backend #9 tại https://github.com/duyaivy/FINZ/pull/86.
- GitHub CI code SHA `41063008b4bdc1bc71fed312a4799797c23ae3ce`: **PASS** — api/admin/mobile/docker/tooling/checks SUCCESS, [run53003748128](https://github.com/duyaivy/FINZ/actions/runs/53003748128). Release SKIPPED đúng pull_request; final-head evidence commit sẽ ghi trong PR body.

## Rủi ro và giới hạn còn lại

- #22 chưa cung cấp login mobile: release host phải inject AuthenticatedSession; release không lộ màn nhập token. Debug “Phiên thử nội bộ” yêu cầu token API thật đã cấp; không có token hardcode, không phải đăng nhập production.
- Nháp chỉ bảo đảm sau PUT thành công. Câu chưa đồng bộ mất khi process bị kill; UI có Lưu nháp và trạng thái đồng bộ rõ ràng. Không lưu bí mật/nháp vào ổ đĩa.
- Learning/Tổ Ong là màn đích chứa trạng thái/danh sách đề xuất, chưa phải bài học/video/game. Không tạo asset/URL/nội dung hay phần thưởng giả; module nội dung thuộc issue sau.
- Mastery, XP, progress, nhịp học và mã đề xuất lấy nguyên snapshot server. Test client không chứng minh thuật toán cá nhân hóa backend; test P04/P09 client xác nhận không ghi đè và hiển thị phản hồi đã được cấp.
- Policy tuổi ngoài 16–25 và public rollout vẫn cần PO; bản nội bộ chấp nhận tất cả option Q01 như ticket.

Smoke thật do coordinator thực hiện sau review: hai account UUID synthetic, bearer đã ký bằng secret chỉ dùng server test, không có credentials/token trong tệp tracked. Kiểm tra gửi lại cùng payload revision cũ giữ revision2/37XP, stale payload khác409, Q04 ba goals422, A→B→A khôi phục đúng profile. Nhãn danh sách được chỉnh thành “Ưu tiên học tập từ hồ sơ” để không tuyên bố học liệu đã khả dụng.

Coordinator chạy lại toàn bộ `bash .ai/scripts/check.sh mobile` sau chỉnh nhãn cuối: exit0, dependencies/analyze/format/test/build đều PASS; `+17: All tests passed!`, `No issues found!`, APK debug thành công. Log local `.ai/local/checks/20261231T165354Z-mobile-44470/`.

Đã dọn JAR/container PostgreSQL và credentials synthetic do tác vụ tạo sau smoke; không thay dữ liệu môi trường có sẵn. Lock #52 giữ vì auth #22/device E2E và màn nội dung vẫn NOT RUN; không merge/deploy.

## Review và tích hợp PR #90 ngày 2027-01-02

- Review mới toàn bộ diff/source/Issue #52/#9/#21/#22 và evidence; root cùng reviewer độc lập không phát hiện P0/P1. P2 mất field lỗi422 qua session adapter đã tái hiện RED (expected answers.Q04, actual[]) rồi sửa whitelist/propagation; nhánh Ôn tập có placeholder riêng khi cờ bật. Re-review không phát hiện P0/P1 mới.
- Resolve source conflict bằng giữ FinzApp/session/auth/secure storage/network policy của #90 và chuyển form/profile gốc #87 sang `shell/learner_shell.dart`. Giữ nguyên bộ tests gốc #87 tại `onboarding_widget_test.dart`; tests shell/auth/network của #90 vẫn chạy. SessionLearningRepository dùng request/refresh chung; boundary tài khoản ổn định không reconnect khi rotate token; logout/đổi account bỏ dữ liệu và response cũ.
- Chỉ mở home khi completed do server xác nhận. Cờ server điều khiển Learning/Review/Simulation; NavigationBar chỉ tạo khi có ít nhất hai mục theo ràng buộc thư viện. Giữ health/native storage/auth của shell; HttpLearningRepository standalone chuyển sang http để không mất web mock. Không thêm state library/dependency hoặc tạo học liệu/đáp án/XP.
- Regression RED: shell sau login không có onboarding; mock GET profile404; authenticated422 mất field. GREEN: toàn bộ50 tests PASS, exit0. Vòng trung gian gặp assert NavigationBar khi chỉ một flag bật và test scroll ngoài viewport; đã sửa điều kiện thực tế và thao tác test, không bỏ test.
- `bash .ai/scripts/check.sh mobile` vòng trước fields fix PASS49 tests/analyze/format/APK. Sau fields fix, `flutter test --reporter expanded`: PASS50/50; `flutter build web --dart-define=API_MODE=mock`: PASS, exit0. Runner cuối sau cập nhật test helper chạy lại trước commit; kết quả ghi bên dưới.
- Android emulator: `flutter test integration_test/smoke_test.dart -d emulator-5554 --dart-define-from-file=<local synthetic config>`: PASS4/4, exit0. Native secure-store roundtrip, HTTP health thật, mock login/onboarding/home/profile/logout, real dev login→sáu câu→completed→refresh→logout→login lại khôi phục profile→logout. Backend JAR #86 đã verify, PostgreSQL17 disposable127.0.0.1:55439, API127.0.0.1:18027; tài khoản synthetic, secret/token không tracked/logged.
- Android lần đầu FAIL vì test dùng pumpAndSettle không đợi HTTP khi UI không animation; sửa điều kiện chờ busy/save/home, rerun PASS4. Backend được kiểm tra độc lập login200/me200/profile200/logout204. Lần khởi động API đầu dùng java hệ thống thiếu runtime; dùng Java21 cụ thể và rerun thành công.
- Web dev với token thật/iOS/signed release vẫn NOT RUN. Mock chỉ một account mẫu ở RAM, không chứng minh TC39 backend; fixtures nhiều account và backend tests kiểm chứng isolation riêng. Policy public/recommendation/assets/runtime game vẫn thuộc Issue/phê duyệt riêng.
- Sandbox auto-review một lệnh ghép hết thời gian trước thực thi; tách ghi workspace và Flutter SDK command, retry được duyệt và hoàn tất. Không coi lần chưa chạy là PASS.

- Runner sau fields fix: FAIL analyzer vì3 thiếu braces trong test mới; tests50/format/APK vẫn PASS. Đã thêm braces, giữ nguyên lint rules và chạy lại runner. Không coi vòng FAIL là PASS.

- Runner cuối `.ai/local/checks/20270102T043558Z-mobile-24189/`: PASS, exit0 cả dependencies/analyze/format/test/build; `No issues found!`, `+50: All tests passed!`, debug APK build thành công. Workflow guards/shell syntax/whitespace PASS. Graph local1597 nodes/2707 edges,178 source hashes, failed_sources=[], khoảng1.49MB; không absolute private paths/credential markers. Rebuild sau evidence trước commit.

### Commit mã nguồn đã kiểm chứng sau tích hợp

- SHA source hiện hành: `716fe862d4b3111c4fa66671a5531041d05e5eb8`; `flutter test --reporter expanded` post-commit PASS50/50, exit0. `git diff 30f62b5 HEAD -- apps/mobile` rỗng: merge backend #86 không đổi mobile đã kiểm chứng bằng full runner/native4/web build.
- Graph sau hợp nhất backend: PASS1679 nodes/2950 edges; sẽ rebuild sau evidence để hashes mô tả đúng cây cuối. CI cho evidence head phải xanh trước Ready/squash; quan sát final-head ghi trực tiếp trong PR để không tạo SHA vòng tròn.

### Đồng bộ cuối sau audit #85

- Main `56b6625` đã merge audit/test #85. `apps/mobile` không thay đổi; source mobile đã PASS50/native4/web được giữ nguyên. API kết hợp78 tests/verify được kiểm chứng trong #85.
- Rebuild Graphify từ source của tất cả PR đã merge cùng bản tích hợp này, giữ đầy đủ API/admin/mobile/docs và source hashes. Chỉ publish các artifact graph.json/GRAPH_REPORT.md/coverage.json; caches/browser output local.
- Tài nguyên test do lượt review tạo đã dọn: API localhost, emulator, PostgreSQL disposable và cấu hình synthetic. Không thay tài nguyên/dữ liệu có sẵn. CI head cuối được ghi trong PR sau push; không merge trước khi tất cả checks bắt buộc SUCCESS.
