# FinZ prototype → Flutter native

`FinZ.html` là bản gốc do người dùng cung cấp, được sao chép nguyên byte từ thư mục gốc; SHA256: `26bd9d9281969c5d360159c69cffa5cd6249cb95da25531480a51ab57cefd3a3`. Không chạy HTML trong ứng dụng. Không WebView.

Chạy demo riêng, không backend:

```sh
cd apps/mobile
flutter run --dart-define=API_MODE=mock --dart-define=FINZ_DEMO=true
```

Entry mặc định vẫn là auth/onboarding. Route `/demo` chỉ mở với cấu hình mock; cấu hình release đã cấm mock trong `ApiConfig`. Không thay contract API. Mock fixture nằm trong `lib/demo/demo_repository.dart`; tokens/component chung ở `lib/shell/design_system.dart`.

## Danh sách assets

Tệp nhúng đã được giải mã nguyên byte, deduplicate bằng SHA256; manifest đầy đủ: `apps/mobile/assets/prototype/manifest.json`. Không phụ thuộc font/image CDN.

| Tệp | Nguồn / sử dụng |
| --- | --- |
| `asset_00.ttf` | CSS `@font-face N` → `Finz` |
| `asset_02.ttf` | CSS `@font-face NR` → `FinzRegular` |
| `asset_01.webp` | `.brand`, logo FinZ |
| `asset_03.png` | `.intro`, ong chào |
| `asset_04.png` | `article`, ong đọc sách |
| `asset_05.png` | `#comb`, ong tiết kiệm |
| `asset_06.png` | `#comb .sprite`, atlas 2×2 đầu tư/chi tiêu/nợ/bảo hiểm; native clip/quadrant |
| `asset_07.png`, `asset_08.png` | ảnh ong trong playfield/avatar gốc, giữ để tái sử dụng |

Đường học, watermark và icon điều hướng được vẽ native; giữ màu/size theo CSS. Preview chỉ hiển thị nội dung prototype, không giả lập hoàn tất video/quiz hoặc cộng XP. Các màn ngoài #91–#93 không được triển khai lại.

## Đối chiếu giao diện

Ảnh HTML và Flutter web được chụp cùng viewport 390×844, device scale 1, reduced motion, dữ liệu mới. Flutter web dùng chính widget của bản Android để đối chiếu kích thước; ảnh Android được ghi riêng làm bằng chứng native. SafeArea Android thêm vùng system bars. Kiểm tra widget ở 320×640 và text scale 1.3 để phát hiện overflow.

## Tổ Ong (#92)

`lib/demo/hive/` chứa controller, lưu local (`shared_preferences`, key `finz.demo.hive.v1`), lobby, scene và HUD native. Ảnh `assets/game/room_{0,1,2}.png`, `actor_{0,1}.png`, 6 ảnh `room_0_day_{2..7}.png` (lịch đúng ngày) và `rooms.json` được trích từ renderer/geometry nhúng trong HTML gốc. Script local `extract-game.cjs` dùng Playwright + Chrome; không tải mã hoặc asset từ internet:

```sh
NODE_PATH=/path/to/playwright/node_modules node docs/design/extract-game.cjs docs/design/FinZ.html apps/mobile/assets/game
```

Scene native dùng nền 2.5D raster, collision/ma trận chiếu gốc, pathfinding BFS, camera theo nhân vật, zoom và hotspots riêng. Không chạy JS/HTML trong app. Đây không phải engine mesh 3D thời gian thực: xoay nhân vật, occlusion chính xác và diễn hoạt khuôn mặt WebGL không được tái hiện đầy đủ. Room images chứa NPC/tĩnh vật gốc; nhân vật người chơi tách PNG trong suốt và di chuyển native. Quy tắc ví/ngày/chi phí/lương/energy/kết quả giữ theo JS, không cộng XP cho game.
