# Issue #91 — Native demo shell and Home/Learning

> Dùng superpowers:executing-plans, TDD, review độc lập và verification-before-completion. Quyền thực thi đã được người dùng cấp; không cần duyệt lại thiết kế.

**Mục tiêu:** tái hiện `main`, `#grid`, `#lesson`, `#panel` trong `docs/design/FinZ.html` bằng Flutter native, mock độc lập API.
**Kiến trúc:** giữ auth/onboarding hiện tại. Entry `FINZ_DEMO=true` + `API_MODE=mock` mở `/demo`, theme trong shell; fixture/repository độc lập widget. #92/#93 kế thừa branch trước, PR stacked; không merge/deploy.
**Nguồn chuẩn:** HTML nguyên vẹn, SHA256 `26bd9d9281969c5d360159c69cffa5cd6249cb95da25531480a51ab57cefd3a3`.
**Lựa chọn:** native Stack/CustomPainter/overlay cho đường học và popover; dialog native cho panel. Không đổi state library, không WebView/API.

## Tiêu chí nghiệm thu
- [x] HTML gốc, font/ảnh kèm SHA và vị trí nguồn.
- [x] Header, XP/streak, chapter, đường học, trạng thái 50%/0%, preview và dismiss bằng scroll/back/Escape.
- [x] Navigation chung có điểm nối #92/#93; không dựng màn issue khác.
- [x] Mock chỉ chạy với config mock; auth/deep link không hồi quy.
- [x] Analyze, format, full test, APK build, screenshot cùng viewport và thực chạy Android.

## Thực hiện
1. RED: `test/demo_home_test.dart` dùng `FinzApp(initialRoute:'/demo', session:mockSession())`; copy chính, node, preview, scroll dismiss, panel và narrow viewport.
2. GREEN: `lib/demo/{demo_shell,learning_home,demo_repository}.dart`, `lib/shell/design_system.dart`; entry/route có điều kiện `main.dart`; asset/font trong pubspec.
3. Chạy `.ai/scripts/check.sh mobile`; native screenshot Android, HTML 390×844; safe area/back/scroll.
4. Review độc lập; sửa/test lại. `bash .ai/scripts/graph.sh`; inspect coverage/size/privacy.
5. Report tiếng Việt, commit tiếng Anh Conventional Commits; verify-publish/push/PR; CI code SHA rồi evidence SHA. PR title tiếng Anh theo AGENTS.md, body tiếng Việt.

## Review focus
- `/demo` không bypass auth ở config live.
- Popover không tràn 320px; đóng khi scroll/back/Escape.
- Semantics/tooltip, SafeArea, reduced motion.
- Không tự hoàn tất bài hoặc cộng XP.
- Font/ảnh offline, deduplicate SHA256.

## Graphify và baseline
`graphify query "main.dart pubspec.yaml design system learning app shell" --budget 2200`; `graphify query "LearnerShell HomePage FinzTheme AppConfig" --depth 1 --budget 2000`. Cross-check main/shell/config/tests: auth gate hiện có, theme tối thiểu, chưa assets. Baseline `flutter pub get && flutter test`: exit 0, 50 tests PASS.
