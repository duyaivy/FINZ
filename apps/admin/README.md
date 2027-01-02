# FinZ Admin

Khung quản trị React + Vite cho Issue #18 và đăng nhập/route guard Issue #17. Giao diện hiện tại là bản tạm, chờ Figma/BA-01 được bàn giao.

## Chạy local

```powershell
cd apps/admin
copy .env.example .env
npm ci
npm run dev
```

- `VITE_API_BASE_URL`: để trống để dùng proxy Vite tới `http://localhost:8080`.
- `VITE_USE_MOCK`: mặc định `true`. Danh sách Users/Topics/Lessons/Quizzes dùng mock dạng phân trang vì API admin chưa có.
- Chạy bằng Node 24.15+ (môi trường kiểm chứng: Node 24.18.0); jsdom chỉ là dependency kiểm thử, không có trong bundle ứng dụng.
- Access/refresh token chỉ giữ trong bộ nhớ của tab; không ghi vào localStorage, sessionStorage, cookie hay URL. Reload hoặc mở tab mới cần đăng nhập lại.

## Đăng nhập quản trị

Mọi đường dẫn đều yêu cầu đăng nhập; khi mở trực tiếp `/users`, app chuyển tới `/login`, rồi quay lại `/users` sau khi xác minh quyền. Chỉ role `admin` do `GET /api/auth/me` trả về được vào shell. Tài khoản role `user` bị từ chối và app yêu cầu thu hồi family vừa tạo. Kiểm tra UI chỉ bổ trợ; backend phải tiếp tục kiểm tra ADMIN ở mọi API admin.

Auth luôn gọi API thật, kể cả khi `VITE_USE_MOCK=true`. Provision tài khoản theo [Admin bootstrap](../../docs/api/auth.md#admin-bootstrap-and-configuration), sau đó tắt bootstrap; không có tài khoản/mật khẩu admin mặc định trong frontend. Không nhập credential thật vào source hoặc biến `VITE_*` vì các biến đó có trong bundle công khai. Ngoài localhost chỉ gửi credential qua HTTPS.

App gọi `POST /api/auth/login`, `GET /api/auth/me`, `POST /api/auth/refresh`, `POST /api/auth/logout` theo [Auth contract](../../docs/api/auth.md). Access hết hạn hoặc resource trả 401 sẽ dùng một refresh request chung cho các request đồng thời; request resource chỉ retry một lần. 401 sau retry, refresh bị từ chối, response hỏng hoặc network không xác định sẽ xóa phiên và yêu cầu login lại. Không tự retry refresh vì server rotate token và phát hiện reuse. 403 resource giữ nguyên phiên và hiển thị lỗi quyền. Logout xóa memory ngay; nếu chưa xác nhận được revoke trên server, app thông báo rõ.

Users live dùng `/api/v1/admin/users` với `q/page/size`, DTO `{id,email,displayName,role,status}` và dạng phân trang chung; tương thích API Issue #27. API Topics/Lessons/Quizzes vẫn phụ thuộc các issue riêng. Khi server chưa cung cấp các endpoint này, giữ mock danh sách để phát triển UI.

## Kiểm tra

```powershell
npm test
npm run lint
npm run build
```

`npm test` chạy Node test runner cho API/controller và real React DOM qua jsdom + Vite SSR, không mở HTTP/WebSocket listener. Có ca admin/user, 401/403, network, double submit, deep link, refresh đồng thời, late 401, logout race, expiry và live users DTO. Các test thay thế HTTP tại boundary; không chứng minh tích hợp browser với PostgreSQL/API thật. Chạy smoke với tài khoản admin local đã provision để kiểm chứng môi trường thực tế.
