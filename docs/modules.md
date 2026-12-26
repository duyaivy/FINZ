# Module backend

| Module | Package | Việc phụ trách |
|---|---|---|
| identity | `com.finz.identity` | Tài khoản, phiên đăng nhập, hồ sơ người học |
| catalog | `com.finz.catalog` | Chủ đề, bài học, video, quiz, flashcard |
| learning | `com.finz.learning` | Tiến độ học, điểm quiz, mức thành thạo |
| personalization | `com.finz.personalization` | Quy tắc gợi ý bài tiếp theo |
| simulation | `com.finz.simulation` | Tình huống Tổ Ong, nhãn hành vi |
| admin | `com.finz.admin` | API dành cho web admin |
| shared | `com.finz.shared` | CORS, health tổng, kiểu dùng chung |

Health check hiện có:

- `GET /api/health`
- `GET /api/{module}/health`
