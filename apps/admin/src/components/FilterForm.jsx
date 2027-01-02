import { useState } from 'react'
import { fieldMessage, validateFilter } from '../validation/form.js'

export function FilterForm({ onApply }) {
  const [keyword, setKeyword] = useState('')
  const [size, setSize] = useState('20')
  const [errors, setErrors] = useState({})

  function handleSubmit(event) {
    event.preventDefault()
    const result = validateFilter({ keyword, size })
    setErrors(result.errors)
    if (result.ok) onApply(result.value)
  }

  return (
    <form className="filter-form" onSubmit={handleSubmit} noValidate>
      <div>
        <label htmlFor="filter-keyword">Từ khóa</label>
        <input
          id="filter-keyword"
          name="keyword"
          value={keyword}
          onChange={(event) => setKeyword(event.target.value)}
          aria-invalid={Boolean(errors.keyword)}
          aria-describedby={errors.keyword ? 'filter-keyword-error' : undefined}
        />
        {errors.keyword ? (
          <p id="filter-keyword-error" className="field-error">
            {fieldMessage(errors.keyword)}
          </p>
        ) : null}
      </div>
      <div>
        <label htmlFor="filter-size">Số dòng</label>
        <input
          id="filter-size"
          name="size"
          inputMode="numeric"
          value={size}
          onChange={(event) => setSize(event.target.value)}
          aria-invalid={Boolean(errors.size)}
          aria-describedby={errors.size ? 'filter-size-error' : undefined}
        />
        {errors.size ? (
          <p id="filter-size-error" className="field-error">
            {fieldMessage(errors.size)}
          </p>
        ) : null}
      </div>
      <button type="submit">Lọc</button>
    </form>
  )
}
