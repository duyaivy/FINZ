import { ApiClientError, errorKind } from './errors.js'

function correlationId() {
  if (globalThis.crypto?.randomUUID) return globalThis.crypto.randomUUID()
  return '00000000-0000-4000-8000-000000000000'
}

function joinUrl(baseUrl, path) {
  const base = (baseUrl || '').replace(/\/$/, '')
  const suffix = path.startsWith('/') ? path : `/${path}`
  return `${base}${suffix}`
}

export function createApiClient({
  baseUrl = '', getAccessToken = () => null, fetchImpl = fetch,
  refreshAccessToken, onAuthenticationFailure = () => {}, getSessionGeneration = () => null,
} = {}) {
  async function request(path, options = {}, retried = false, requestGeneration = getSessionGeneration()) {
    function assertCurrentSession() {
      if (requestGeneration !== getSessionGeneration()) {
        throw new ApiClientError({ status: 401, code: 'SESSION_ENDED' })
      }
    }
    const headers = {
      Accept: 'application/json',
      'X-Correlation-ID': correlationId(),
      ...(options.headers || {}),
    }
    const token = await getAccessToken()
    assertCurrentSession()
    if (token) headers.Authorization = `Bearer ${token}`

    let response
    try {
      response = await fetchImpl(joinUrl(baseUrl, path), { credentials: 'omit', ...options, headers })
    } catch {
      throw new ApiClientError({ status: 0, code: 'NETWORK', kind: 'network' })
    }

    const contentType = response.headers?.get?.('content-type') || ''
    let body = null
    try {
      if (response.status !== 204 && contentType.includes('application/json')) body = await response.json()
    } catch {
      throw new ApiClientError({ status: response.status, code: 'INVALID_RESPONSE', kind: 'network' })
    }
    assertCurrentSession()

    if (response.status === 401 && token && refreshAccessToken && !retried) {
      await refreshAccessToken(token)
      return request(path, options, true, requestGeneration)
    }
    if (response.status === 401 && retried) onAuthenticationFailure(token)

    if (!response.ok) {
      throw new ApiClientError({
        status: response.status,
        code: body?.code,
        correlationId: body?.correlationId,
        kind: body?.code
          ? errorKind(response.status, body.code)
          : response.status >= 500
            ? 'network'
            : errorKind(response.status, body?.code),
      })
    }
    return body
  }

  return {
    get(path) {
      return request(path)
    },
    request,
  }
}
