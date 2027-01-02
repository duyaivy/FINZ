# Issue #92 — Tổ Ong lobby và gameplay native

> Thực thi superpowers:executing-plans/TDD/review/verification. Kế thừa code/evidence #91 `ce4149f`, PR base là branch #91; không merge/deploy.

**Nguồn:** `docs/design/FinZ.html` #lobby/#comb và toàn bộ game srcdoc #playfield. Đã đọc DOM/CSS/JS thực, gồm phiên bản 3D, collision/pathfinding, wallet, ngày, thoại/NPC, ca pha chế và resume.
**Thiết kế:** giữ native shell/theme #91. `HiveController` + `HiveStore` tách luật/mock khỏi widget, SharedPreferences lưu JSON local versioned; `HiveLobby`, `HiveGame`, `HiveScene` tái dùng component chung. Không API, không Real Quest.
**Asset:** giữ bee/sprite gốc. Raster hóa nền 3 phòng và 2 nhân vật từ renderer nhúng nguyên bản thành PNG offline; metadata tọa độ/collision từ cùng JS. Native Flutter chịu trách nhiệm camera/pan/zoom, đường đi, di chuyển, hotspots/HUD/dialog và tất cả state/luật. Không nhúng trình duyệt/JS vào app; ghi rõ giới hạn 2.5D so với WebGL gốc.

## Checklist và các bước
- [x] RED widget: lobby locked/unlocked, vào Chi tiêu, wallet split, next day, back/resume. `test/hive_widget_test.dart` bắt đầu bằng route demo đã có.
- [x] RED unit: split 1.000k, transfer hợp lệ/không hợp lệ, không tiền âm, pay idempotent, nghỉ 1 lần/ngày, 7 ngày/đúng mục tiêu, brew 3 bước/khóa rời ca, persistence/restart.
- [x] GREEN `lib/demo/hive/{hive_controller,hive_store,hive_lobby,hive_game,hive_scene}.dart`; data exact: m=[550,300,150], e=80,h=70, food200,repair400,headphones450,meet250,wage150.
- [x] Game/map: 3 room, actor Nam/Nữ, chạm sàn/hotspot, camera đổi góc; hướng dẫn ngày1→7, NPC và lựa chọn, ví/chuyển tiền/ledger/bag/phone, kết quả/chơi lại/resume.
- [x] Analyze/format/full tests/APK/native smoke; screenshots HTML/Flutter 390×844, ảnh Android, narrow/safearea/back.
- [x] Review độc lập, sửa/red-green, graph local, report tiếng Việt, commit/push/PR riêng và CI follow-up.

## Review focus
- Double tap/thoát route không ghi tiền hai lần; asynchronous persistence không đảo thứ tự.
- JSON cũ/hỏng không crash hoặc tạo số dư vô lý; input transfer chỉ nguyên dương <= số dư.
- Chặn rời ca và kết ngày khi đang pha; không cộng lương hoặc trừ năng lượng hai lần.
- Resume giữ ngày/ví/NPC state khi quay lại; restart xác lập ngày1 hoàn toàn.
- Native motion respect reduced motion; room assets chỉ chứa môi trường, character/HUD native riêng.
