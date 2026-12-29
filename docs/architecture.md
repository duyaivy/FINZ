# Kiến trúc FinZ

## Tổng quan

FinZ dùng monorepo. Ba ứng dụng chạy riêng, dùng chung một backend.

```text
Flutter mobile  ─┐
                 ├─ HTTP/JSON ─► Spring Boot modular monolith ─► Database
Web admin       ─┘
```

## Modular monolith

Backend build và deploy thành một JAR. Code chia theo nghiệp vụ, không tách microservice ở MVP.

Quy ước module:

1. Module khác chỉ gọi qua package `api` hoặc kiểu công khai.
2. Không import repository hay entity nội bộ của module khác.
3. `shared` chỉ chứa cấu hình và kiểu dùng chung thật sự.
4. Mỗi quyết định cá nhân hóa sau này cần mã quy tắc và lý do, theo bộ tiêu chí của nhóm.

## Cổng mặc định

| App | Cổng |
|---|---|
| API | 8080 |
| Admin | 5173 |
| PostgreSQL | 5432 (local server); Compose uses its private network |

Chạy Java trực tiếp và Docker Compose đều dùng PostgreSQL, Flyway migration và Hibernate validate. Cấu hình datasource password, `JWT_SECRET` và SMTP trước khi chạy; xem [database](database/README.md), [Auth API](api/auth.md) và [hướng dẫn môi trường](development-and-release.md).
