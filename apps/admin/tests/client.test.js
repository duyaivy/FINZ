import assert from 'node:assert/strict'
import test from 'node:test'
import { createApiClient } from '../src/api/client.js'
import { createMemorySession } from '../src/auth/session.js'

function jsonResponse(status, body) {
  return {
    ok: status >= 200 && status < 300,
    status,
    headers: { get: () => 'application/json' },
    json: async () => body,
  }
}

test('client prefixes the configured base URL and sends a correlation id', async () => {
  const calls = []
  const client = createApiClient({
    baseUrl: 'http://localhost:8080',
    fetchImpl: async (url, options) => {
      calls.push({ url, options })
      return jsonResponse(200, { service: 'finz', status: 'UP' })
    },
  })

  const body = await client.get('/api/health')
  assert.equal(body.status, 'UP')
  assert.equal(calls[0].url, 'http://localhost:8080/api/health')
  assert.match(calls[0].options.headers['X-Correlation-ID'], /^[0-9a-f-]{36}$/i)
})

test('client maps 401 and 403 from status and code without using the message', async () => {
  const unauthorized = createApiClient({
    baseUrl: '',
    fetchImpl: async () => jsonResponse(401, {
      code: 'INVALID_CREDENTIALS',
      message: 'do-not-trust-this-text',
      correlationId: '29aeed35-c1cf-4b5d-bb32-2b47e60f9565',
      errors: [],
    }),
  })

  await assert.rejects(() => unauthorized.get('/api/auth/me'), (error) => {
    assert.equal(error.status, 401)
    assert.equal(error.code, 'INVALID_CREDENTIALS')
    assert.equal(error.kind, 'unauthenticated')
    assert.equal(error.message.includes('do-not-trust-this-text'), false)
    return true
  })

  const forbidden = createApiClient({
    baseUrl: '',
    fetchImpl: async () => jsonResponse(403, {
      code: 'FORBIDDEN',
      message: 'do-not-trust-this-text',
      correlationId: '29aeed35-c1cf-4b5d-bb32-2b47e60f9565',
      errors: [],
    }),
  })

  await assert.rejects(() => forbidden.get('/api/v1/admin/users'), (error) => {
    assert.equal(error.status, 403)
    assert.equal(error.code, 'FORBIDDEN')
    assert.equal(error.kind, 'forbidden')
    return true
  })
})

test('memory session keeps the access token and never exposes a refresh token', () => {
  const session = createMemorySession()
  session.setAccessToken('access-only')
  assert.equal(session.getAccessToken(), 'access-only')
  assert.equal(session.getRefreshToken, undefined)
  session.clear()
  assert.equal(session.getAccessToken(), null)
})

test('memory sessions do not share credentials between instances', () => {
  const first = createMemorySession()
  const second = createMemorySession()
  first.setAccessToken('first-credential')
  assert.equal(second.getAccessToken(), null)
  first.clear()
})

test('client refreshes a bearer 401 once and retries with the replacement token', async () => {
  let token = 'expired'
  let refreshes = 0
  const client = createApiClient({
    getAccessToken: () => token,
    refreshAccessToken: async () => { refreshes += 1; token = 'replacement' },
    fetchImpl: async (_url, options) => options.headers.Authorization === 'Bearer replacement'
      ? jsonResponse(200, { id: 'allowed' })
      : jsonResponse(401, { code: 'INVALID_CREDENTIALS' }),
  })
  assert.deepEqual(await client.get('/api/admin/users'), { id: 'allowed' })
  assert.equal(refreshes, 1)
})

test('client leaves 403 distinct and never refreshes it', async () => {
  let refreshes = 0
  const client = createApiClient({
    getAccessToken: () => 'valid',
    refreshAccessToken: async () => { refreshes += 1 },
    fetchImpl: async () => jsonResponse(403, { code: 'FORBIDDEN' }),
  })
  await assert.rejects(client.get('/api/admin/users'), { kind: 'forbidden' })
  assert.equal(refreshes, 0)
})
