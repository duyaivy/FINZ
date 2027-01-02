import { pageCountLabel } from '../api/pagination.js'

export function Pagination({ page, totalPages, totalElements, onPageChange }) {
  const lastPage = Math.max(totalPages - 1, 0)
  return (
    <nav className="pagination" aria-label="Phân trang">
      <p>{pageCountLabel({ totalElements })}</p>
      <button type="button" onClick={() => onPageChange(page - 1)} disabled={page <= 0}>
        Trang trước
      </button>
      <span>
        Trang {totalPages === 0 ? 0 : page + 1}/{totalPages}
      </span>
      <button type="button" onClick={() => onPageChange(page + 1)} disabled={page >= lastPage || totalPages === 0}>
        Trang sau
      </button>
    </nav>
  )
}
