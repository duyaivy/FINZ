export const NAV_ITEMS = [
  { path: '/', label: 'Dashboard' },
  { path: '/users', label: 'Users' },
  { path: '/topics', label: 'Topics' },
  { path: '/lessons', label: 'Lessons' },
  { path: '/quizzes', label: 'Quizzes' },
]

export function normalizePath(pathname) {
  if (!pathname || pathname === '') return '/'
  if (pathname.length > 1 && pathname.endsWith('/')) return pathname.slice(0, -1)
  return pathname
}

export function isKnownPath(pathname) {
  const path = normalizePath(pathname)
  return NAV_ITEMS.some((item) => item.path === path)
}
