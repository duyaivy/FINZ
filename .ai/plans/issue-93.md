# Issue #93 — Smart Spending trước/sau chi

> Thực thi superpowers:executing-plans, TDD, review và verification. Worktree riêng, kế thừa #92 `9d88236`; PR base là branch #92. Không merge/deploy.

**Nguồn:** `docs/design/FinZ.html` #quick/#cashCheck và JS resetQ/modeQ/sampleQ/onsubmit/agreeQ. Profile mẫu `answersP[0]=2` (18–22); dưới18 không chuyển mode ảnh. Giữ labels/copy/form/pattern/consent như prototype.
**Kiến trúc:** `SpendingRepository` mock arithmetic tách widget; `SpendingController` quản lý mode/consent/ảnh/result và async picker generation. `ReceiptPicker` adapter dùng native image_picker gallery, không đọc giá/OCR/upload/backend. Hook eligibility từ DemoRepository để adapter hồ sơ có thể thay sau. Theme/button/card/shell chung #91/#92.

## Thực hiện và tiêu chí
- [x] RED widget: entry scan→form, sample 500k/650k→vượt150k, edit xóa result, reset/close/reopen, narrow viewport/keyboard/back.
- [x] RED unit: pattern `[0-9]+([.][0-9]{3})*`, budget0, price>0, JS safe integers; >budget/<budget/=budget và copy/color đúng; URL http(s) bắt buộc trước mua.
- [x] GREEN `lib/demo/spending/{spending_repository,spending_controller,receipt_picker,spending_sheet}.dart`; eligibility và entry nối shell.
- [x] Test 18+/consent, picker cancel/error, không mở picker khi chưa consent; async result cũ không sống lại sau reset/đổi mode/đóng sheet. Reset giữ mode, chuyển mode xóa dữ liệu.
- [x] image_picker + iOS purpose string tối thiểu; chọn ảnh local, chỉ hiển thị tên, không upload/đọc metadata/số tiền.
- [x] Analyze/format/full test/APK/native screenshot, kiểm tra Photo Picker Android thực, HTML/Flutter viewport390×844, review độc lập/sửa và graph local.
- [x] Evidence tiếng Việt, commit/title tiếng Anh, PR riêng, code/evidence SHA, CI final-head. Theo dõi CI #99 trong lúc thực hiện.

## Review focus
- Không vượt số nguyên an toàn trên web/native; tổng giá đã gồm ship là số người dùng tự xác nhận.
- Consent/eligibility cần đồng thời đúng; không lưu ảnh/path vào SharedPreferences/log hoặc gửi mạng.
- Picker Future hoàn tất sau reset/dispose không cập nhật UI cũ; error text an toàn, cancel giữ trạng thái hợp lý.
- Form scroll + keyboard/safe area 320×640; reset/close không giữ dữ liệu cá nhân.
- Không dựng lại hồ sơ/Real Quest hoặc tự thêm chức năng đọc link/OCR.
