import assert from 'node:assert/strict'
import test from 'node:test'
import { createAuthController } from '../src/auth/controller.js'

const admin = { id: 'admin-id', email: 'admin@example.test', displayName: 'Admin', role: 'admin' }
const pair = (suffix = '1') => ({ accessToken: `access-${suffix}`, refreshToken: `refresh-${suffix}`, tokenType: 'Bearer', expiresIn: 600 })
const json = (status, body) => new Response(body == null ? null : JSON.stringify(body), {
  status, headers: body == null ? {} : { 'Content-Type': 'application/json' },
})
const deferred = () => { let resolve; const promise = new Promise((done) => { resolve = done }); return { promise, resolve } }

function server(overrides = {}) {
  const calls = []
  const fetchImpl = async (path, options) => {
    calls.push({ path, options })
    if (overrides[path]) return overrides[path](options)
    if (path === '/api/auth/login') return json(200, pair())
    if (path === '/api/auth/me') return json(200, admin)
    if (path === '/api/auth/refresh') return json(200, pair('2'))
    if (path === '/api/auth/logout') return json(204)
    if (path === '/api/admin/users') return json(200, { items: [{ id: 'user-id' }] })
    throw new Error('Unexpected endpoint')
  }
  return { calls, fetchImpl }
}

test('login validates admin through me and holds credentials only inside the controller', async () => {
  const api = server()
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  assert.equal(auth.getSnapshot().status, 'anonymous')
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  assert.deepEqual(auth.getSnapshot(), { status: 'authenticated', user: admin })
  assert.deepEqual(JSON.parse(api.calls[0].options.body), { email: 'admin@example.test', password: 'owner-password' })
  assert.equal(api.calls[1].options.headers.Authorization, 'Bearer access-1')
  assert.equal(JSON.stringify(auth.getSnapshot()).includes('refresh-1'), false)
  assert.equal(auth.getRefreshToken, undefined)
  assert.deepEqual(await auth.client.get('/api/admin/users'), { items: [{ id: 'user-id' }] })
})

test('user login is rejected and its issued family is revoked without exposing protected data', async () => {
  const api = server({ '/api/auth/me': async () => json(200, { ...admin, role: 'user' }) })
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  await assert.rejects(auth.login({ email: 'user@example.test', password: 'owner-password' }), { kind: 'forbidden' })
  assert.equal(auth.getSnapshot().status, 'anonymous')
  assert.equal(api.calls.at(-1).path, '/api/auth/logout')
  assert.deepEqual(JSON.parse(api.calls.at(-1).options.body), { refreshToken: 'refresh-1' })
})

test('invalid credentials and network failure never authenticate', async () => {
  for (const reply of [async () => json(401, { code: 'INVALID_CREDENTIALS' }), async () => { throw new TypeError('offline') }]) {
    const auth = createAuthController({ fetchImpl: server({ '/api/auth/login': reply }).fetchImpl })
    await assert.rejects(auth.login({ email: 'admin@example.test', password: 'incorrect' }))
    assert.equal(auth.getSnapshot().status, 'anonymous')
  }
})

test('duplicate login calls issue a single request', async () => {
  const pending = deferred()
  const api = server({ '/api/auth/login': () => pending.promise })
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  const first = auth.login({ email: 'admin@example.test', password: 'owner-password' })
  const second = auth.login({ email: 'admin@example.test', password: 'owner-password' })
  pending.resolve(json(200, pair()))
  await Promise.all([first, second])
  assert.equal(api.calls.filter((call) => call.path === '/api/auth/login').length, 1)
})

test('concurrent expired requests serialize refresh and use the rotated bearer', async () => {
  let now = 0
  const api = server()
  const auth = createAuthController({ fetchImpl: api.fetchImpl, clock: () => now })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  now = 600_001
  await Promise.all([auth.client.get('/api/admin/users'), auth.client.get('/api/admin/users')])
  assert.equal(api.calls.filter((call) => call.path === '/api/auth/refresh').length, 1)
  const resources = api.calls.filter((call) => call.path === '/api/admin/users')
  assert.deepEqual(resources.map((call) => call.options.headers.Authorization), ['Bearer access-2', 'Bearer access-2'])
})

test('late 401 for the rotated token does not rotate a second time', async () => {
  const late = deferred()
  let oldRequests = 0
  const api = server({ '/api/admin/users': async (options) => {
    if (options.headers.Authorization === 'Bearer access-2') return json(200, { items: [] })
    oldRequests += 1
    return oldRequests === 1 ? json(401, { code: 'INVALID_CREDENTIALS' }) : late.promise
  } })
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  const first = auth.client.get('/api/admin/users')
  const second = auth.client.get('/api/admin/users')
  await first
  late.resolve(json(401, { code: 'INVALID_CREDENTIALS' }))
  await second
  assert.equal(api.calls.filter((call) => call.path === '/api/auth/refresh').length, 1)
})

test('refresh 401, network uncertainty and invalid JSON clear session without retrying refresh', async () => {
  const failures = [
    async () => json(401, { code: 'INVALID_CREDENTIALS' }),
    async () => { throw new TypeError('response lost after rotation') },
    async () => new Response('{', { status: 200, headers: { 'Content-Type': 'application/json' } }),
  ]
  for (const fail of failures) {
    let now = 0
    const api = server({ '/api/auth/refresh': fail })
    const auth = createAuthController({ fetchImpl: api.fetchImpl, clock: () => now })
    await auth.login({ email: 'admin@example.test', password: 'owner-password' })
    now = 600_001
    await assert.rejects(auth.client.get('/api/admin/users'))
    assert.equal(auth.getSnapshot().status, 'anonymous')
    assert.equal(api.calls.filter((call) => call.path === '/api/auth/refresh').length, 1)
  }
})

test('a resource 403 preserves admin session and does not refresh', async () => {
  const api = server({ '/api/admin/users': async () => json(403, { code: 'FORBIDDEN' }) })
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  await assert.rejects(auth.client.get('/api/admin/users'), { kind: 'forbidden' })
  assert.equal(auth.getSnapshot().status, 'authenticated')
  assert.equal(api.calls.filter((call) => call.path === '/api/auth/refresh').length, 0)
})

test('a retried resource 401 ends the session rather than refreshing forever', async () => {
  const api = server({ '/api/admin/users': async () => json(401, { code: 'INVALID_CREDENTIALS' }) })
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  await assert.rejects(auth.client.get('/api/admin/users'), { kind: 'unauthenticated' })
  assert.equal(auth.getSnapshot().status, 'anonymous')
  assert.equal(api.calls.filter((call) => call.path === '/api/auth/refresh').length, 1)
})

test('role downgrade after refresh denies the session and revokes the replacement family', async () => {
  let meCalls = 0
  let now = 0
  const api = server({ '/api/auth/me': async () => json(200, { ...admin, role: ++meCalls === 1 ? 'admin' : 'user' }) })
  const auth = createAuthController({ fetchImpl: api.fetchImpl, clock: () => now })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  now = 600_001
  await assert.rejects(auth.client.get('/api/admin/users'), { kind: 'forbidden' })
  assert.equal(auth.getSnapshot().status, 'anonymous')
  assert.deepEqual(JSON.parse(api.calls.at(-1).options.body), { refreshToken: 'refresh-2' })
})

test('logout clears memory immediately even when server revocation cannot be confirmed', async () => {
  const api = server({ '/api/auth/logout': async () => { throw new TypeError('offline') } })
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  const result = auth.logout()
  assert.equal(auth.getSnapshot().status, 'anonymous')
  await assert.rejects(result, { kind: 'network' })
})

test('login completion after logout cannot restore a session', async () => {
  const pending = deferred()
  const api = server({ '/api/auth/login': () => pending.promise })
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  const login = auth.login({ email: 'admin@example.test', password: 'owner-password' })
  await auth.logout()
  pending.resolve(json(200, pair()))
  await assert.rejects(login)
  assert.equal(auth.getSnapshot().status, 'anonymous')
  assert.equal(api.calls.at(-1).path, '/api/auth/logout')
})

test('a late rejected retry cannot clear an independently logged-in session', async () => {
  const pending = deferred()
  const retryStarted = deferred()
  let logins = 0
  const api = server({
    '/api/auth/login': async () => json(200, pair(++logins === 1 ? '1' : '3')),
    '/api/admin/users': async (options) => {
      if (options.headers.Authorization === 'Bearer access-1') return json(401, { code: 'INVALID_CREDENTIALS' })
      retryStarted.resolve()
      return pending.promise
    },
  })
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  const oldRequest = auth.client.get('/api/admin/users')
  await retryStarted.promise
  await auth.logout()
  await auth.login({ email: 'admin@example.test', password: 'new-password' })
  pending.resolve(json(401, { code: 'INVALID_CREDENTIALS' }))
  await assert.rejects(oldRequest)
  assert.equal(auth.getSnapshot().status, 'authenticated')
})

test('a previous refresh flight cannot block a newly logged-in session refresh', async () => {
  const pending = deferred()
  const refreshStarted = deferred()
  let logins = 0
  let rotations = 0
  let now = 0
  const api = server({
    '/api/auth/login': async () => json(200, pair(++logins === 1 ? '1' : '3')),
    '/api/auth/refresh': async () => {
      rotations += 1
      if (rotations > 1) return json(200, pair('4'))
      refreshStarted.resolve()
      return pending.promise
    },
  })
  const auth = createAuthController({ fetchImpl: api.fetchImpl, clock: () => now })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  now = 600_001
  const oldRequest = auth.client.get('/api/admin/users').catch((error) => error)
  await refreshStarted.promise
  await auth.logout()
  await auth.login({ email: 'admin@example.test', password: 'new-password' })
  now = 1_200_002
  const nextRequest = auth.client.get('/api/admin/users')
  pending.resolve(json(200, pair('2')))
  await oldRequest
  assert.deepEqual(await nextRequest, { items: [{ id: 'user-id' }] })
  assert.equal(auth.getSnapshot().status, 'authenticated')
  assert.equal(rotations, 2)
})

test('an initial 401 from a previous login is never replayed with a new login bearer', async () => {
  const pending = deferred()
  const started = deferred()
  let logins = 0
  const api = server({
    '/api/auth/login': async () => json(200, pair(++logins === 1 ? '1' : '3')),
    '/api/admin/users': async () => { started.resolve(); return pending.promise },
  })
  const auth = createAuthController({ fetchImpl: api.fetchImpl })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  const oldRequest = auth.client.get('/api/admin/users')
  await started.promise
  await auth.logout()
  await auth.login({ email: 'admin@example.test', password: 'new-password' })
  pending.resolve(json(401, { code: 'INVALID_CREDENTIALS' }))
  await assert.rejects(oldRequest)
  assert.deepEqual(api.calls.filter((call) => call.path === '/api/admin/users')
    .map((call) => call.options.headers.Authorization), ['Bearer access-1'])
  assert.equal(auth.getSnapshot().status, 'authenticated')
})

test('failed refresh cleanup cannot capture refresh of a new login', async () => {
  const revokePending = deferred()
  const revokeStarted = deferred()
  let now = 0
  let logins = 0
  let rotations = 0
  const api = server({
    '/api/auth/login': async () => json(200, pair(++logins === 1 ? '1' : '3')),
    '/api/auth/refresh': async () => ++rotations === 1
      ? json(401, { code: 'INVALID_CREDENTIALS' }) : json(200, pair('4')),
    '/api/auth/logout': async () => { revokeStarted.resolve(); return revokePending.promise },
  })
  const auth = createAuthController({ fetchImpl: api.fetchImpl, clock: () => now })
  await auth.login({ email: 'admin@example.test', password: 'owner-password' })
  now = 600_001
  const failed = auth.client.get('/api/admin/users').catch((error) => error)
  await revokeStarted.promise
  assert.equal(auth.getSnapshot().status, 'anonymous')
  await auth.login({ email: 'admin@example.test', password: 'new-password' })
  now = 1_200_002
  const next = auth.client.get('/api/admin/users')
  revokePending.resolve(json(204))
  await failed
  assert.deepEqual(await next, { items: [{ id: 'user-id' }] })
  assert.equal(rotations, 2)
  assert.equal(auth.getSnapshot().status, 'authenticated')
})
