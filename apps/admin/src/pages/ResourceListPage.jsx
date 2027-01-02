import { useEffect, useState } from 'react'
import { createApiClient } from '../api/client.js'
import { userMessage } from '../api/errors.js'
import { listMock } from '../api/mock.js'
import { apiBaseUrl, useMock } from '../config.js'
import { session } from '../auth/session.js'
import { FilterForm } from '../components/FilterForm.jsx'
import { Pagination } from '../components/Pagination.jsx'
import { StatusPanel } from '../components/StatusPanel.jsx'

const client = createApiClient({
  baseUrl: apiBaseUrl,
  getAccessToken: () => session.getAccessToken(),
})

const LIVE_PATH = {
  users: '/api/v1/admin/users',
  topics: '/api/v1/admin/topics',
  lessons: '/api/v1/admin/lessons',
  quizzes: '/api/v1/admin/quizzes',
}

export function ResourceListPage({ resource, title, columns }) {
  const [page, setPage] = useState(0)
  const [size, setSize] = useState(20)
  const [keyword, setKeyword] = useState('')
  const [result, setResult] = useState(null)
  const [error, setError] = useState(null)
  const [loading, setLoading] = useState(true)
  const [reloadKey, setReloadKey] = useState(0)

  useEffect(() => {
    let cancelled = false

    const load = useMock
      ? Promise.resolve(listMock(resource, { page, size, keyword }))
      : client.get(`${LIVE_PATH[resource]}?page=${page}&size=${size}&q=${encodeURIComponent(keyword)}`)

    load
      .then((body) => {
        if (!cancelled) setResult(body)
      })
      .catch((err) => {
        if (!cancelled) {
          setResult(null)
          setError(err)
        }
      })
      .finally(() => {
        if (!cancelled) setLoading(false)
      })

    return () => {
      cancelled = true
    }
  }, [resource, page, size, keyword, reloadKey])

  return (
    <>
      <h1>{title}</h1>
      <FilterForm
        onApply={(value) => {
          setLoading(true)
          setError(null)
          setKeyword(value.keyword)
          setSize(value.size)
          setPage(0)
          setReloadKey((current) => current + 1)
        }}
      />
      {loading ? <StatusPanel title="Đang tải">Đang lấy danh sách.</StatusPanel> : null}
      {!loading && error ? (
        <StatusPanel title="Không tải được danh sách" tone="error">
          {userMessage(error)}
        </StatusPanel>
      ) : null}
      {!loading && !error && result?.items.length === 0 ? (
        <StatusPanel title="Chưa có dữ liệu">Không có mục nào khớp bộ lọc hiện tại.</StatusPanel>
      ) : null}
      {!loading && !error && result?.items.length > 0 ? (
        <div className="table-wrap">
          <table>
            <caption className="sr-only">{title}</caption>
            <thead>
              <tr>
                {columns.map((column) => (
                  <th key={column.key} scope="col">
                    {column.label}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {result.items.map((row) => (
                <tr key={row.id}>
                  {columns.map((column) => (
                    <td key={column.key}>{String(row[column.key] ?? '')}</td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ) : null}
      {!loading && !error && result ? (
        <Pagination
          page={result.page}
          totalPages={result.totalPages}
          totalElements={result.totalElements}
          onPageChange={(nextPage) => {
            setLoading(true)
            setError(null)
            setPage(nextPage)
          }}
        />
      ) : null}
    </>
  )
}
