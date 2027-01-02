import { useRef, useState } from 'react'

function loginMessage(error) {
  if (error?.kind === 'forbidden') return 'Tài khoản này không có quyền quản trị.'
  if (error?.kind === 'unauthenticated') return 'Email hoặc mật khẩu không đúng, hoặc tài khoản chưa thể đăng nhập.'
  if (error?.kind === 'network') return 'Không kết nối được API. Vui lòng đăng nhập lại.'
  return 'Không thể đăng nhập. Vui lòng thử lại.'
}

export function LoginPage({ onLogin, notice }) {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [pending, setPending] = useState(false)
  const [error, setError] = useState(null)
  const submitting = useRef(false)

  async function submit(event) {
    event.preventDefault()
    if (submitting.current) return
    submitting.current = true
    setPending(true)
    setError(null)
    try {
      await onLogin({ email: email.trim(), password })
    } catch (failure) {
      setError(loginMessage(failure))
    } finally {
      setPassword('')
      setPending(false)
      submitting.current = false
    }
  }

  return (
    <main className="login-page">
      <section className="login-card" aria-labelledby="login-title">
        <p className="brand">FinZ Admin</p>
        <h1 id="login-title">Đăng nhập quản trị</h1>
        <p>Chỉ tài khoản quản trị được cấp quyền mới có thể truy cập.</p>
        {error || notice ? <p className="field-error" role="alert">{error || notice}</p> : null}
        <form className="login-form" onSubmit={submit} aria-busy={pending}>
          <label htmlFor="email">Email</label>
          <input id="email" name="email" type="email" autoComplete="username" required maxLength={254}
            value={email} disabled={pending} onChange={(event) => setEmail(event.target.value)} />
          <label htmlFor="password">Mật khẩu</label>
          <input id="password" name="password" type="password" autoComplete="current-password" required maxLength={72}
            value={password} disabled={pending} onChange={(event) => setPassword(event.target.value)} />
          <button type="submit" disabled={pending}>{pending ? 'Đang đăng nhập…' : 'Đăng nhập'}</button>
        </form>
        <p className="note">Phiên chỉ được giữ trong bộ nhớ của tab này. Tải lại trang cần đăng nhập lại.</p>
      </section>
    </main>
  )
}
