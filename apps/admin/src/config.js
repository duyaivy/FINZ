const rawBase = import.meta.env.VITE_API_BASE_URL
const mockFlag = import.meta.env.VITE_USE_MOCK

export const apiBaseUrl = typeof rawBase === 'string' ? rawBase.trim() : ''
export const useMock = mockFlag !== 'false'
