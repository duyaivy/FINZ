import { createApiClient } from '../api/client.js'
import { ApiClientError } from '../api/errors.js'
import { createMemorySession } from './session.js'

const anonymous = Object.freeze({ status: 'anonymous', user: null })
const unauthorized = () => new ApiClientError({ status: 401, code: 'INVALID_CREDENTIALS' })

export function createAuthController({ baseUrl = '', fetchImpl = fetch, clock = Date.now, memory = createMemorySession() } = {}) {
  const transport = createApiClient({ baseUrl, fetchImpl })
  const listeners = new Set()
  let snapshot = anonymous
  let refreshToken = null
  let expiresAt = 0
  let generation = 0
  let loginFlight = null
  let refreshFlight = null

  function publish(value) {
    snapshot = value
    listeners.forEach((listener) => listener())
  }

  function clear(reason) {
    memory.clear()
    refreshToken = null
    expiresAt = 0
    publish(reason ? { ...anonymous, reason } : anonymous)
  }

  function post(path, body) {
    return transport.request(`/api/auth/${path}`, {
      method: 'POST', cache: 'no-store',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body),
    })
  }

  async function revoke(token) {
    if (token) await post('logout', { refreshToken: token })
  }

  async function verify(candidate) {
    if (!candidate?.accessToken || !candidate?.refreshToken || candidate.tokenType !== 'Bearer'
      || !Number.isFinite(candidate.expiresIn) || candidate.expiresIn <= 0) {
      throw new ApiClientError({ status: 0, code: 'INVALID_RESPONSE', kind: 'network' })
    }
    const user = await transport.request('/api/auth/me', {
      cache: 'no-store', headers: { Authorization: `Bearer ${candidate.accessToken}` },
    })
    if (user?.role !== 'admin') throw new ApiClientError({ status: 403, code: 'FORBIDDEN' })
    return { id: user.id, email: user.email, displayName: user.displayName, role: user.role }
  }

  function accept(candidate, user) {
    memory.setAccessToken(candidate.accessToken)
    refreshToken = candidate.refreshToken
    expiresAt = clock() + candidate.expiresIn * 1000
    publish({ status: 'authenticated', user })
  }

  function login(credentials) {
    if (loginFlight) return loginFlight
    const current = ++generation
    refreshFlight = null
    clear()
    let candidate
    const flight = (async () => {
      try {
        candidate = await post('login', { email: credentials.email, password: credentials.password })
        if (current !== generation) throw unauthorized()
        const user = await verify(candidate)
        if (current !== generation) throw unauthorized()
        accept(candidate, user)
      } catch (error) {
        if (current === generation) clear()
        // A rejected USER login or a cancelled login must not leave a live family behind.
        await revoke(candidate?.refreshToken).catch(() => {})
        throw error
      } finally {
        if (loginFlight === flight) loginFlight = null
      }
    })()
    loginFlight = flight
    return flight
  }

  function refresh(rejectedToken) {
    if (snapshot.status !== 'authenticated' || !refreshToken) return Promise.reject(unauthorized())
    // Another request already replaced this bearer while its 401 was in transit.
    if (rejectedToken && memory.getAccessToken() !== rejectedToken) return Promise.resolve()
    if (refreshFlight) return refreshFlight
    const current = generation
    const previousRefresh = refreshToken
    let candidate
    const flight = (async () => {
      try {
        candidate = await post('refresh', { refreshToken: previousRefresh })
        if (current !== generation) throw unauthorized()
        const user = await verify(candidate)
        if (current !== generation) throw unauthorized()
        accept(candidate, user)
      } catch (error) {
        if (current === generation) clear('session_expired')
        // Never retry an uncertain rotation. Logout accepts even a rotated family token.
        await revoke(candidate?.refreshToken || previousRefresh).catch(() => {})
        throw error
      } finally {
        if (refreshFlight === flight) refreshFlight = null
      }
    })()
    refreshFlight = flight
    return flight
  }

  const client = createApiClient({
    baseUrl, fetchImpl,
    getSessionGeneration: () => generation,
    getAccessToken: async () => {
      if (snapshot.status !== 'authenticated') throw unauthorized()
      if (clock() >= expiresAt) await refresh()
      if (snapshot.status !== 'authenticated') throw unauthorized()
      return memory.getAccessToken()
    },
    refreshAccessToken: refresh,
    onAuthenticationFailure: (rejectedToken) => {
      if (memory.getAccessToken() === rejectedToken) { generation += 1; clear('session_expired') }
    },
  })

  return {
    client,
    login,
    async logout() {
      const token = refreshToken
      generation += 1
      loginFlight = null
      refreshFlight = null
      clear()
      await revoke(token)
    },
    getSnapshot: () => snapshot,
    subscribe(listener) {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
  }
}
