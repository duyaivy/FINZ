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
| H2 console | http://localhost:8080/h2-console |

Chạy Java trực tiếp dùng H2 in-memory. Docker Compose local dùng PostgreSQL và profile `postgres`; xem [hướng dẫn môi trường](development-and-release.md).
