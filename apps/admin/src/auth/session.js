let accessToken = null

export function createMemorySession() {
  return {
    getAccessToken() {
      return accessToken
    },
    setAccessToken(token) {
      accessToken = token || null
    },
    clear() {
      accessToken = null
    },
  }
}

export const session = createMemorySession()
