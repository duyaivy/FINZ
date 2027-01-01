import assert from 'node:assert/strict'
import test from 'node:test'
import { validateFilter } from '../src/validation/form.js'

test('filter validation accepts an empty keyword and a size within range', () => {
  assert.deepEqual(validateFilter({ keyword: '  ', size: '20' }), {
    ok: true,
    value: { keyword: '', size: 20 },
    errors: {},
  })
})

test('filter validation rejects a keyword longer than 100 and an invalid size', () => {
  const result = validateFilter({ keyword: 'a'.repeat(101), size: '0' })
  assert.equal(result.ok, false)
  assert.equal(result.errors.keyword, 'TOO_LONG')
  assert.equal(result.errors.size, 'OUT_OF_RANGE')
})
