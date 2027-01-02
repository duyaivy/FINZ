import { normalizePageRequest, toPage } from './pagination.js'

const DATA = {
  users: [
    { id: 'user-1', displayName: 'Người học mẫu', email: 'learner@example.com', role: 'user', status: 'active' },
    { id: 'user-2', displayName: 'Quản trị mẫu', email: 'admin@example.com', role: 'admin', status: 'active' },
  ],
  topics: [
    { id: 'topic-1', title: 'Tiết kiệm cơ bản', lessons: 2, status: 'published' },
    { id: 'topic-2', title: 'Chi tiêu có kế hoạch', lessons: 1, status: 'draft' },
  ],
  lessons: [
    { id: 'lesson-1', title: 'Mục tiêu tiết kiệm đầu tiên', topic: 'Tiết kiệm cơ bản', status: 'published' },
    { id: 'lesson-2', title: 'Theo dõi khoản chi nhỏ', topic: 'Chi tiêu có kế hoạch', status: 'draft' },
  ],
  quizzes: [
    { id: 'quiz-1', title: 'Kiểm tra tiết kiệm cơ bản', questions: 1, status: 'published' },
  ],
}

export function listMock(resource, query = {}) {
  const { page, size } = normalizePageRequest(query)
  const keyword = String(query.keyword || '').trim().toLowerCase()
  const rows = DATA[resource] || []
  const filtered = keyword
    ? rows.filter((row) => JSON.stringify(row).toLowerCase().includes(keyword))
    : rows
  return toPage(filtered, page, size)
}

export const mockResources = Object.keys(DATA)
