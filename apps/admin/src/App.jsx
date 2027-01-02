import { useEffect, useRef, useState, useSyncExternalStore } from 'react'
import { AppShell } from './components/AppShell.jsx'
import { StatusPanel } from './components/StatusPanel.jsx'
import { DashboardPage } from './pages/DashboardPage.jsx'
import { ResourceListPage } from './pages/ResourceListPage.jsx'
import { LoginPage } from './pages/LoginPage.jsx'
import { auth } from './auth/index.js'
import { isKnownPath, normalizePath } from './routes.js'
import './App.css'

const PAGES = {
  '/users': {
    resource: 'users',
    title: 'Users',
    columns: [
      { key: 'displayName', label: 'Tên' },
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

function subscribeLocation(listener) {
  window.addEventListener('popstate', listener)
  return () => window.removeEventListener('popstate', listener)
}

function currentPath() {
  return normalizePath(window.location.pathname)
}

function navigate(nextPath, replace = false) {
  window.history[replace ? 'replaceState' : 'pushState']({}, '', nextPath)
  window.dispatchEvent(new window.PopStateEvent('popstate'))
}

export default function App({ authController = auth }) {
  const path = useSyncExternalStore(subscribeLocation, currentPath, currentPath)
  const [notice, setNotice] = useState(null)
  const session = useSyncExternalStore(authController.subscribe, authController.getSnapshot, authController.getSnapshot)
  const returnPath = useRef(isKnownPath(path) ? path : '/')

  useEffect(() => {
    if (session.status !== 'authenticated' && path !== '/login') {
      returnPath.current = isKnownPath(path) ? path : '/'
      navigate('/login', true)
    } else if (session.status === 'authenticated' && path === '/login') {
      navigate(returnPath.current, true)
    }
  }, [session.status, path])

  if (session.status !== 'authenticated') {
    return <LoginPage notice={notice || (session.reason === 'session_expired' ? 'Phiên đăng nhập đã kết thúc. Vui lòng đăng nhập lại.' : null)} onLogin={async (credentials) => {
      setNotice(null)
      await authController.login(credentials)
    }} />
  }

  const page = PAGES[path]

  return (
    <AppShell path={path} user={session.user} onNavigate={navigate} onLogout={async () => {
      setNotice(null)
      try {
        await authController.logout()
      } catch {
        setNotice('Đã xóa phiên trên tab này nhưng chưa xác nhận thu hồi phiên trên máy chủ do lỗi kết nối.')
      }
    }}>
      {path === '/' ? <DashboardPage client={authController.client} /> : null}
      {page ? <ResourceListPage key={path} client={authController.client} {...page} /> : null}
      {!isKnownPath(path) && path !== '/login' ? (
        <StatusPanel title="Không tìm thấy trang" tone="error">
          Đường dẫn này không có trong khung quản trị.
        </StatusPanel>
      ) : null}
    </AppShell>
  )
}
