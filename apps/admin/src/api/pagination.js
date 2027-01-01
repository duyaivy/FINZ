export function normalizePageRequest({ page = 0, size = 20 } = {}) {
  const nextPage = Number(page)
  const nextSize = Number(size)
  if (!Number.isInteger(nextPage) || nextPage < 0) {
    throw new Error('page must be an integer >= 0')
  }
  if (!Number.isInteger(nextSize) || nextSize < 1 || nextSize > 100) {
    throw new Error('size must be an integer from 1 to 100')
  }
  return { page: nextPage, size: nextSize }
}

export function pageCountLabel({ totalElements = 0 } = {}) {
  return `${totalElements} kết quả`
}

export function toPage(items, page, size) {
  const totalElements = items.length
  const totalPages = totalElements === 0 ? 0 : Math.ceil(totalElements / size)
  const start = page * size
  return {
    items: items.slice(start, start + size),
    page,
    size,
    totalElements,
    totalPages,
  }
}
