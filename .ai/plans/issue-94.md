# Kế hoạch Issue #94 — MB-UI-04: Thành tích, XP, huy hiệu và xếp hạng

## Nguồn chuẩn & nhánh nền
- Nguồn: `docs/design/FinZ.html` (`#trophy`, dòng 438–506; `#moreFin`, dòng 428–436).
- Nhánh nền: PR #100 `origin/ai/issue-93-mb-ui-03-p0-mock-smart-spending-ki-m-tra-tr-c-sau-chi` (`b1289bb066694293774b5b68f930771d5928e206`).
- Asset tái sử dụng: `assets/prototype/asset_07.png` (SHA256 khớp data URI trong `#trophy .heroA img`), font `Finz` (`asset_00.ttf`) và `FinzRegular` (`asset_02.ttf`).

## Checklist nghiệm thu
- [ ] Thay placeholder "Thành tích" trong menu `Thêm` của `DemoShell` bằng màn hình native `#trophy`.
- [ ] Tách `AchievementsRepository` / `MockAchievementsRepository` khỏi widget (120 XP, streak 3 ngày, 2 huy hiệu, bảng hạng 3 người, không cộng XP Tổ Ong).
- [ ] Hero 120 XP kèm ảnh `asset_07.png`, nút `Cách nhận XP` mở/đóng panel 3 mốc +5 XP và calculator 2 slider `0..5` (mặc định `2/5` và `4/5`), công thức `5 + 5*(v>=3) + 5*(v>=4)` không làm thay đổi 120 XP.
- [ ] Card `Chuỗi ngày học` hiển thị lưới 7 ngày quanh ngày hiện tại (`i-4`, 3 ngày cuối sáng `✓`, nhãn `Nay`), tooltip/semantic tiếng Việt.
- [ ] Card `Huy hiệu của bạn` (`2 / 2`) với 2 huy hiệu xoay nhẹ `-7°` / `+7°`, mở/đóng/chuyển chi tiết đúng bản gốc, nêu rõ không cộng thêm XP.
- [ ] Card `Xếp hạng tuần` (`Hạng 3`) mở/đóng 3 dòng bảng hạng.
- [ ] Nút `Tiếp tục học →` đóng màn hình và về tab Trang chủ; nút quay lại và back hệ thống hoạt động đúng.
- [ ] Không WebView, không API thật, không sửa backend/Real Quest/Premium (#97).
- [ ] Kiểm thử TDD RED→GREEN, responsive `320×640` / text scale `1.3`, `flutter analyze`, format, `flutter test`, `flutter build apk --debug`, Android emulator smoke test và ảnh đối chiếu HTML `390×844`.

## Thiết kế tối thiểu & tệp thay đổi
- `apps/mobile/lib/demo/achievements/achievements_repository.dart`: models bất biến, công thức tính XP, mock fixture.
- `apps/mobile/lib/demo/achievements/achievements_screen.dart`: route/dialog full-screen `AchievementsScreen` tái sử dụng `FinzDesign`, `FinzArt`, `FinzCard`, `FinzButton`.
- `apps/mobile/lib/demo/demo_shell.dart`: nối mục `Thành tích` trong `more()` sang `openAchievements`, truyền `onContinueLearning` về tab Trang chủ.
- `apps/mobile/test/achievements_repository_test.dart`: unit test công thức XP, biên 0..5, retry < first, fixture bất biến.
- `apps/mobile/test/achievements_widget_test.dart`: widget test luồng chính, toggle, calculator, huy hiệu, xếp hạng, `Tiếp tục học →`, `320×640` + text `1.3`, semantics.
- `apps/mobile/integration_test/achievements_smoke_test.dart`: Android smoke test + chụp ảnh evidence.
