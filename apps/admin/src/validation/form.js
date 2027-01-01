export function validateFilter({ keyword = '', size = 20 } = {}) {
  const errors = {}
  const trimmed = String(keyword).trim()
  const nextSize = Number(size)

  if (trimmed.length > 100) errors.keyword = 'TOO_LONG'
  if (!Number.isInteger(nextSize) || nextSize < 1 || nextSize > 100) errors.size = 'OUT_OF_RANGE'

  if (Object.keys(errors).length > 0) {
    return { ok: false, value: null, errors }
  }
  return { ok: true, value: { keyword: trimmed, size: nextSize }, errors: {} }
}

export function fieldMessage(code) {
  if (code === 'TOO_LONG') return 'Tối đa 100 ký tự.'
  if (code === 'OUT_OF_RANGE') return 'Số dòng mỗi trang phải từ 1 đến 100.'
  return 'Giá trị không hợp lệ.'
}
