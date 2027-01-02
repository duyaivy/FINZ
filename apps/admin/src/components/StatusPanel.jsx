export function StatusPanel({ title, children, tone = 'muted' }) {
  return (
    <section className={`status-panel ${tone}`} role={tone === 'error' ? 'alert' : 'status'}>
      <h2>{title}</h2>
      <div>{children}</div>
    </section>
  )
}
