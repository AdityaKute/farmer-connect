import { Link } from 'react-router-dom'

export function NotFound() {
  return (
    <main className="login-page">
      <section className="login-card card">
        <h1>404</h1>
        <p className="muted">हे पृष्ठ सापडले नाही.</p>
        <Link className="primary-btn" to="/">मुख्य पृष्ठ</Link>
      </section>
    </main>
  )
}
