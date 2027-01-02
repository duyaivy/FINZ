import assert from 'node:assert/strict'
import test from 'node:test'
import { listMock } from '../src/api/mock.js'

test('mock lists use the shared page shape and can return an empty page', () => {
  const page = listMock('topics', { page: 0, size: 20, keyword: '' })
  assert.equal(Array.isArray(page.items), true)
  assert.equal(page.page, 0)
  assert.equal(page.size, 20)
  assert.equal(typeof page.totalElements, 'number')
  assert.equal(typeof page.totalPages, 'number')

  const empty = listMock('topics', { page: 0, size: 20, keyword: 'không-có-mục-này' })
  assert.deepEqual(empty.items, [])
  assert.equal(empty.totalElements, 0)
  assert.equal(empty.totalPages, 0)
})

test('quiz mock does not include a correct option or explanation', () => {
  const page = listMock('quizzes', { page: 0, size: 20, keyword: '' })
  const serialized = JSON.stringify(page)
  assert.equal(serialized.includes('correct'), false)
  assert.equal(serialized.includes('explanation'), false)
})

test('user mock matches the reviewed minimal admin DTO displayName field', () => {
  const page = listMock('users', { keyword: 'Người học mẫu' })
  assert.equal(page.items[0].displayName, 'Người học mẫu')
  assert.deepEqual(Object.keys(page.items[0]).sort(), ['displayName', 'email', 'id', 'role', 'status'])
})
