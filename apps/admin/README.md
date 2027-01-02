# FinZ Admin

Khung quản trị React + Vite cho Issue #18. Giao diện hiện tại là bản tạm, chờ Figma.

## Chạy local

```powershell
cd apps/admin
copy .env.example .env
npm ci
npm run dev
```

- `VITE_API_BASE_URL`: để trống để dùng proxy Vite tới `http://localhost:8080`.
- `VITE_USE_MOCK`: mặc định `true`. Danh sách Users/Topics/Lessons/Quizzes dùng mock dạng phân trang vì API admin chưa có.
- Access token chỉ giữ trong bộ nhớ. Không lưu refresh token vào `localStorage`.

## Kiểm tra

```powershell
npm test
npm run lint
npm run build
```

Đăng nhập admin thuộc Issue #17. Khung này chỉ hiển thị lỗi 401/403.
