import assert from 'node:assert/strict'
import test from 'node:test'
import { normalizePageRequest, pageCountLabel } from '../src/api/pagination.js'

test('pagination defaults match the API contract', () => {
  assert.deepEqual(normalizePageRequest({}), { page: 0, size: 20 })
})

test('pagination rejects a negative page and a size outside 1..100', () => {
  assert.throws(() => normalizePageRequest({ page: -1, size: 20 }), /page/)
  assert.throws(() => normalizePageRequest({ page: 0, size: 0 }), /size/)
  assert.throws(() => normalizePageRequest({ page: 0, size: 101 }), /size/)
})

test('empty datasets report zero pages', () => {
  assert.equal(pageCountLabel({ page: 0, totalPages: 0, totalElements: 0 }), '0 kết quả')
})
