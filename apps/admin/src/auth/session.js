export function createMemorySession() {
  let accessToken = null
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
