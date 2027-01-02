import { NAV_ITEMS } from '../routes.js'

export function AppShell({ path, onNavigate, onLogout, user, children }) {
  return (
    <div className="shell">
      <a className="skip-link" href="#main">
        Bỏ qua điều hướng
      </a>
      <header className="topbar">
        <p className="brand">FinZ Admin</p>
        <div className="account-menu">
          <span>{user?.displayName}</span>
          <button type="button" onClick={onLogout}>Đăng xuất</button>
        </div>
      </header>
      <div className="shell-body">
        <nav className="sidebar" aria-label="Điều hướng quản trị">
          {NAV_ITEMS.map((item) => (
            <a
              key={item.path}
              href={item.path}
              aria-current={path === item.path ? 'page' : undefined}
              onClick={(event) => {
                event.preventDefault()
                onNavigate(item.path)
              }}
            >
              {item.label}
            </a>
          ))}
        </nav>
        <main id="main" className="content">
          {children}
        </main>
      </div>
    </div>
  )
}
