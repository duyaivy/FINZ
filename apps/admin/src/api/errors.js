const KIND_BY_STATUS = {
  401: 'unauthenticated',
  403: 'forbidden',
  404: 'not_found',
}

export class ApiClientError extends Error {
  constructor({ status, code, correlationId, kind }) {
    super(code || 'REQUEST_FAILED')
    this.name = 'ApiClientError'
    this.status = status
    this.code = code || 'REQUEST_FAILED'
    this.correlationId = correlationId || null
    this.kind = kind || KIND_BY_STATUS[status] || 'request_failed'
  }
}

export function errorKind(status, code) {
  if (status === 401 || code === 'INVALID_CREDENTIALS') return 'unauthenticated'
  if (status === 403 || code === 'FORBIDDEN') return 'forbidden'
  if (status === 404 || code === 'NOT_FOUND') return 'not_found'
  return 'request_failed'
}

export function userMessage(error) {
  if (error?.kind === 'unauthenticated') return 'Cần đăng nhập để tiếp tục.'
  if (error?.kind === 'forbidden') return 'Bạn không có quyền thực hiện thao tác này.'
  if (error?.kind === 'not_found') return 'Không tìm thấy dữ liệu.'
  if (error?.kind === 'network') return 'Không kết nối được API.'
  return 'Không tải được dữ liệu.'
}
