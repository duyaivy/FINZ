import { useEffect, useState } from 'react'
import { AppShell } from './components/AppShell.jsx'
import { StatusPanel } from './components/StatusPanel.jsx'
import { DashboardPage } from './pages/DashboardPage.jsx'
import { ResourceListPage } from './pages/ResourceListPage.jsx'
import { isKnownPath, normalizePath } from './routes.js'
import './App.css'

const PAGES = {
  '/users': {
    resource: 'users',
    title: 'Users',
    columns: [
      { key: 'name', label: 'Tên' },
      { key: 'email', label: 'Email' },
      { key: 'role', label: 'Vai trò' },
      { key: 'status', label: 'Trạng thái' },
    ],
  },
  '/topics': {
    resource: 'topics',
    title: 'Topics',
    columns: [
      { key: 'title', label: 'Chủ đề' },
      { key: 'lessons', label: 'Số bài' },
      { key: 'status', label: 'Trạng thái' },
    ],
  },
  '/lessons': {
    resource: 'lessons',
    title: 'Lessons',
    columns: [
      { key: 'title', label: 'Bài học' },
      { key: 'topic', label: 'Chủ đề' },
      { key: 'status', label: 'Trạng thái' },
    ],
  },
  '/quizzes': {
    resource: 'quizzes',
    title: 'Quizzes',
    columns: [
      { key: 'title', label: 'Quiz' },
      { key: 'questions', label: 'Số câu' },
      { key: 'status', label: 'Trạng thái' },
    ],
  },
}

export default function App() {
  const [path, setPath] = useState(() => normalizePath(window.location.pathname))

  useEffect(() => {
    const onPop = () => setPath(normalizePath(window.location.pathname))
    window.addEventListener('popstate', onPop)
    return () => window.removeEventListener('popstate', onPop)
  }, [])

  function navigate(nextPath) {
    window.history.pushState({}, '', nextPath)
    setPath(nextPath)
  }

  const page = PAGES[path]

  return (
    <AppShell path={path} onNavigate={navigate}>
      {path === '/' ? <DashboardPage /> : null}
      {page ? <ResourceListPage key={path} {...page} /> : null}
      {!isKnownPath(path) ? (
        <StatusPanel title="Không tìm thấy trang" tone="error">
          Đường dẫn này không có trong khung quản trị.
        </StatusPanel>
      ) : null}
    </AppShell>
  )
}
