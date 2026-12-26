import { useEffect, useState } from 'react'
import './App.css'

const MODULES = [
  { id: 'identity', label: 'Identity', hint: 'Đăng nhập, hồ sơ người học' },
  { id: 'catalog', label: 'Catalog', hint: 'Bài học, video, quiz, thẻ ôn' },
  { id: 'learning', label: 'Learning', hint: 'Tiến độ và mức thành thạo' },
  { id: 'personalization', label: 'Personalization', hint: 'Gợi ý bài học tiếp theo' },
  { id: 'simulation', label: 'Simulation', hint: 'Tổ Ong và nhãn hành vi' },
  { id: 'admin', label: 'Admin', hint: 'API dành cho web quản trị' },
]

function App() {
  const [health, setHealth] = useState(null)
  const [error, setError] = useState('')

  useEffect(() => {
    fetch('/api/health')
      .then((response) => {
        if (!response.ok) {
          throw new Error(`API trả về ${response.status}`)
        }
        return response.json()
      })
      .then(setHealth)
      .catch((err) => setError(err.message))
  }, [])

  return (
    <main className="page">
      <header className="hero">
        <p className="eyebrow">FinZ Admin</p>
        <h1>Khung quản trị monorepo</h1>
        <p className="lead">
          Web admin gọi API Spring Boot. Backend chạy modular monolith, một ứng dụng
          với các module nghiệp vụ tách biệt.
        </p>
      </header>

      <section className="status">
        <h2>Trạng thái API</h2>
        {health ? (
          <p className="ok">
            {health.service} đang {health.status} · {health.architecture}
          </p>
        ) : (
          <p className="muted">
            {error
              ? `Chưa kết nối được API: ${error}. Hãy chạy apps/api trước.`
              : 'Đang kiểm tra http://localhost:8080/api/health ...'}
          </p>
        )}
      </section>

      <section className="grid">
        {MODULES.map((module) => (
          <article key={module.id} className="card">
            <h3>{module.label}</h3>
            <p>{module.hint}</p>
            <code>/api/{module.id}/health</code>
          </article>
        ))}
      </section>
    </main>
  )
}

export default App
