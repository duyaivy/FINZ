import { useEffect, useState } from 'react'
import { createApiClient } from '../api/client.js'
import { userMessage } from '../api/errors.js'
import { apiBaseUrl, useMock } from '../config.js'
import { session } from '../auth/session.js'
import { StatusPanel } from '../components/StatusPanel.jsx'

const client = createApiClient({
  baseUrl: apiBaseUrl,
  getAccessToken: () => session.getAccessToken(),
})

export function DashboardPage() {
  const [health, setHealth] = useState(null)
  const [error, setError] = useState(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    let cancelled = false
    client
      .get('/api/health')
      .then((body) => {
        if (!cancelled) setHealth(body)
      })
      .catch((err) => {
        if (!cancelled) setError(err)
      })
      .finally(() => {
        if (!cancelled) setLoading(false)
      })
    return () => {
      cancelled = true
    }
  }, [])

  return (
    <>
      <h1>Dashboard</h1>
      <p>Khung quản trị dùng chung. Các trang danh sách đang dùng dữ liệu mock cho đến khi API admin sẵn sàng.</p>
      {loading ? <StatusPanel title="Đang tải">Đang kiểm tra API.</StatusPanel> : null}
      {!loading && error ? (
        <StatusPanel title="Không kết nối được API" tone="error">
          {userMessage(error)} Hãy chạy apps/api nếu cần health thật.
        </StatusPanel>
      ) : null}
      {!loading && health ? (
        <StatusPanel title="Trạng thái API" tone="ok">
          {health.service} đang {health.status}
          {health.architecture ? ` · ${health.architecture}` : ''}
        </StatusPanel>
      ) : null}
      <StatusPanel title="Nguồn dữ liệu">
        {useMock ? 'Danh sách đang dùng mock theo dạng phân trang của API.' : 'Danh sách đang gọi API thật.'}
      </StatusPanel>
    </>
  )
}
