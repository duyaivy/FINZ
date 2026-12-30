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

export function createApiClient({ baseUrl = '', getAccessToken = () => null, fetchImpl = fetch } = {}) {
  async function request(path, options = {}) {
    const headers = {
      Accept: 'application/json',
      'X-Correlation-ID': correlationId(),
      ...(options.headers || {}),
    }
    const token = getAccessToken()
    if (token) headers.Authorization = `Bearer ${token}`

    let response
    try {
      response = await fetchImpl(joinUrl(baseUrl, path), { ...options, headers })
    } catch {
      throw new ApiClientError({ status: 0, code: 'NETWORK', kind: 'network' })
    }

    const contentType = response.headers?.get?.('content-type') || ''
    const body = contentType.includes('application/json') ? await response.json() : null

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
