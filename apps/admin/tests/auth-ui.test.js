import assert from 'node:assert/strict'
import test, { after, afterEach } from 'node:test'
import { JSDOM } from 'jsdom'
import { createServer } from 'vite'
import { createAuthController } from '../src/auth/controller.js'

const dom = new JSDOM('<!doctype html><html><body><div id="root"></div></body></html>', { url: 'http://localhost/users' })
globalThis.window = dom.window
globalThis.document = dom.window.document
globalThis.HTMLElement = dom.window.HTMLElement
globalThis.IS_REACT_ACT_ENVIRONMENT = true
const { createElement, act } = await import('react')
const { createRoot } = await import('react-dom/client')
const vite = await createServer({
  define: { 'import.meta.env.VITE_USE_MOCK': '"false"' },
  server: { middlewareMode: true, hmr: false, ws: false, watch: null },
})
const { default: App } = await vite.ssrLoadModule('/src/App.jsx')
let root

const json = (status, body) => new Response(body == null ? null : JSON.stringify(body), {
  status, headers: body == null ? {} : { 'Content-Type': 'application/json' },
})

async function render({ role = 'admin', loginReply, logoutReply, refreshReply, clock } = {}) {
  const calls = []
  const auth = createAuthController({ clock, fetchImpl: async (path, options) => {
    calls.push({ path, options })
    if (path === '/api/auth/login') return loginReply ? loginReply() : json(200, {
      accessToken: 'test-access', refreshToken: 'test-refresh', tokenType: 'Bearer', expiresIn: 600,
    })
    if (path === '/api/auth/me') return json(200, { id: 'admin-id', email: 'admin@example.test', displayName: 'Administrator', role })
    if (path === '/api/auth/logout') return logoutReply ? logoutReply() : json(204)
    if (path === '/api/auth/refresh') return refreshReply ? refreshReply() : json(401, { code: 'INVALID_CREDENTIALS' })
    if (path === '/api/health') return json(200, { service: 'finz', status: 'UP' })
    if (path.startsWith('/api/v1/admin/users?')) return json(200, {
      items: [{ id: 'user-id', email: 'learner@example.test', displayName: 'Người học API', role: 'user', status: 'active' }],
      page: 0, size: 20, totalElements: 1, totalPages: 1,
    })
    throw new Error('Unexpected request')
  } })
  window.history.replaceState({}, '', '/users')
  root = createRoot(document.getElementById('root'))
  await act(async () => { root.render(createElement(App, { authController: auth })) })
  return { auth, calls }
}

async function submit() {
  await act(async () => {
    for (const [id, value] of [['email', 'admin@example.test'], ['password', 'owner-password']]) {
      const input = document.getElementById(id)
      assert.ok(input, `missing login ${id}`)
      Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype, 'value').set.call(input, value)
      input.dispatchEvent(new window.Event('input', { bubbles: true }))
    }
  })
  await act(async () => { document.querySelector('form').dispatchEvent(new window.Event('submit', { bubbles: true, cancelable: true })) })
}

afterEach(async () => { if (root) await act(async () => root.unmount()); root = null })
after(async () => { await vite.close(); dom.window.close() })

test('anonymous deep link mounts login without navigation or protected data', async () => {
  const { calls } = await render()
  assert.ok(document.querySelector('input[type="password"]'))
  assert.equal(document.querySelector('nav'), null)
  assert.equal(document.querySelector('table'), null)
  assert.equal(calls.length, 0)
  assert.equal(window.location.pathname, '/login')
})

test('admin login restores the requested route and can open dashboard and logout', async () => {
  const { calls } = await render()
  await submit()
  assert.equal(window.location.pathname, '/users')
  assert.ok(document.querySelector('nav'))
  assert.match(document.querySelector('table').textContent, /Người học API/)
  const users = calls.find((call) => call.path.startsWith('/api/v1/admin/users?'))
  assert.equal(users.options.headers.Authorization, 'Bearer test-access')
  await act(async () => { document.querySelector('a[href="/"]').dispatchEvent(new window.MouseEvent('click', { bubbles: true, cancelable: true })) })
  assert.equal(document.querySelector('h1').textContent, 'Dashboard')
  assert.match(document.body.textContent, /finz đang UP/)
  const logout = [...document.querySelectorAll('button')].find((button) => button.textContent === 'Đăng xuất')
  await act(async () => logout.click())
  assert.equal(window.location.pathname, '/login')
  assert.equal(document.querySelector('nav'), null)
  assert.equal(calls.at(-1).path, '/api/auth/logout')
})

test('user login shows permission error and never mounts admin shell', async () => {
  await render({ role: 'user' })
  await submit()
  assert.equal(document.querySelector('nav'), null)
  assert.match(document.querySelector('[role="alert"]').textContent, /quản trị/)
  assert.equal(document.getElementById('password').value, '')
})

test('login button stays disabled and repeated submit cannot issue a second request', async () => {
  let finish
  const pending = new Promise((resolve) => { finish = resolve })
  const { calls } = await render({ loginReply: () => pending })
  await submit()
  assert.equal(document.querySelector('button[type="submit"]').disabled, true)
  await act(async () => { document.querySelector('form').dispatchEvent(new window.Event('submit', { bubbles: true, cancelable: true })) })
  assert.equal(calls.filter((call) => call.path === '/api/auth/login').length, 1)
  await act(async () => finish(json(401, { code: 'INVALID_CREDENTIALS' })))
  assert.equal(document.querySelector('button[type="submit"]').disabled, false)
  assert.match(document.querySelector('[role="alert"]').textContent, /Email hoặc mật khẩu/)
})

test('network login failure is visible and never exposes navigation', async () => {
  await render({ loginReply: async () => { throw new TypeError('offline') } })
  await submit()
  assert.match(document.querySelector('[role="alert"]').textContent, /kết nối/)
  assert.equal(document.querySelector('nav'), null)
})

test('logout revocation failure is visible after local guard has removed protected content', async () => {
  await render({ logoutReply: async () => { throw new TypeError('offline') } })
  await submit()
  const logout = [...document.querySelectorAll('button')].find((button) => button.textContent === 'Đăng xuất')
  await act(async () => logout.click())
  assert.equal(document.querySelector('nav'), null)
  assert.match(document.querySelector('[role="alert"]').textContent, /chưa xác nhận/)
})

test('expired session with failed refresh returns to login with an explanation', async () => {
  let now = 0
  await render({ clock: () => now, refreshReply: async () => json(401, { code: 'INVALID_CREDENTIALS' }) })
  await submit()
  now = 600_001
  await act(async () => { document.querySelector('a[href="/"]').dispatchEvent(new window.MouseEvent('click', { bubbles: true, cancelable: true })) })
  assert.equal(document.querySelector('nav'), null)
  assert.equal(window.location.pathname, '/login')
  assert.match(document.querySelector('[role="alert"]')?.textContent || '', /Phiên đăng nhập/)
})
