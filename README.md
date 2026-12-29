# FINZ

Monorepo cho FinZ: web admin, backend Spring Boot và mobile Flutter.

Git root là thư mục `FINZ`. Mở đúng thư mục này trong IntelliJ IDEA.

## Cấu trúc

```text
FINZ/
  apps/
    api/        Spring Boot modular monolith
    admin/      React + Vite
    mobile/     Flutter
  docs/         Tài liệu kiến trúc và quy ước
  .github/      Issue template
```

Backend là **một** ứng dụng Spring Boot. Bên trong chia module:

- `identity` — đăng nhập, hồ sơ người học
- `catalog` — bài học, video, quiz, thẻ ôn
- `learning` — tiến độ, mức thành thạo
- `personalization` — gợi ý bài tiếp theo
- `simulation` — Tổ Ong
- `admin` — API cho web quản trị
- `shared` — cấu hình và kiểu dùng chung

Các module giữ health check. Identity đã có đăng ký, xác thực email và quản lý phiên JWT/refresh; chi tiết ở [Auth API](docs/api/auth.md).

## Yêu cầu máy

- Java 21
- Node.js LTS
- Flutter stable
- IntelliJ IDEA
- Android SDK nếu chạy mobile trên emulator

## Chạy local

Mở 3 terminal tại thư mục gốc repo. Chạy backend trước, rồi admin và mobile.

Backend cần PostgreSQL, datasource password, `JWT_SECRET` và cấu hình SMTP. Xem [hướng dẫn database](docs/database/README.md) để chạy Compose hoặc cấu hình biến môi trường trước khi khởi động.

Backend:

```powershell
cd apps/api
.\mvnw.cmd spring-boot:run
```

- API: http://localhost:8080/api/health
- PostgreSQL schema được khởi tạo qua Flyway; Hibernate chỉ validate. Không còn H2 console.

Admin, cần API đang chạy:

```powershell
cd apps/admin
npm install
npm run dev
```

Admin: http://localhost:5173

Mobile:

```powershell
cd apps/mobile
flutter pub get
flutter run
```

Khi chạy Android emulator, API của máy host là `http://10.0.2.2:8080`.

## Kiểm tra nhanh

Chuẩn bị PostgreSQL test dùng riêng theo [hướng dẫn database](docs/database/README.md); test profile dùng cổng 55432 và có thao tác xóa dữ liệu test. Chạy từng khối trong terminal riêng, hoặc chạy tuần tự như dưới đây từ thư mục gốc:

```powershell
cd apps/api
.\mvnw.cmd test -Dspring.profiles.active=test

cd ../admin
npm install
npm run build

cd ../mobile
flutter test
```

## Git

Không commit `.idea`, `node_modules`, `target`, `.dart_tool`, `local.properties`.

## AI engineering workflow

Codex CLI và Claude Code dùng chung quy trình Issue → Plan → Implement → Test →
Review → PR → Evidence. Xem [.ai/SETUP.md](.ai/SETUP.md) để cài đặt và kiểm tra.
Gán GitHub Issue cho chính mình, mở agent ở gốc FINZ, rồi gửi `Implement Issue #123`.
Chính sách chung ở [AGENTS.md](AGENTS.md); agent không tự merge hoặc deploy.

## Docker, CI, release và Coolify

Xem [hướng dẫn phát triển và phát hành](docs/development-and-release.md) cho PostgreSQL local,
CI ba ứng dụng, Semantic Version release và deploy production có approval.
