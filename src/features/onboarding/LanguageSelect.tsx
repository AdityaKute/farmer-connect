import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Logo } from '../../components/ui'

export function LanguageSelect() {
  const navigate = useNavigate()
  const [selected, setSelected] = useState<'mr' | 'en'>(() => {
    const stored = localStorage.getItem('farmer-connect-locale')
    if (stored === 'mr' || stored === 'en') return stored
    const lang = navigator.language || ''
    return lang.startsWith('mr') ? 'mr' : 'en'
  })

  const handleContinue = () => {
    localStorage.setItem('farmer-connect-locale', selected)
    localStorage.setItem('farmer-connect-language-chosen', '1')
    navigate('/login')
  }

  return (
    <main className="login-page fc-animate-in">
      <div style={{ width: 'min(420px, calc(100vw - 32px))', textAlign: 'center' }}>
        <div style={{ display: 'flex', justifyContent: 'center', marginBottom: 32 }}>
          <Logo/>
        </div>

        <h1 style={{ fontSize: 20, marginBottom: 6 }}>भाषा निवडा</h1>
        <p style={{ color: 'var(--muted)', marginBottom: 28, fontSize: 14 }}>
          Choose your language
        </p>

        <div className="fc-stagger" style={{ display: 'flex', flexDirection: 'column', gap: 14, marginBottom: 28 }}>
          <button
            type="button"
            className={`lang-card ${selected === 'mr' ? 'selected' : ''}`}
            onClick={() => setSelected('mr')}
            aria-pressed={selected === 'mr'}
          >
            <span style={{ fontSize: 28 }}>🌾</span>
            <span>
              <strong style={{ display: 'block', fontSize: 18 }}>मराठी</strong>
              <span style={{ fontSize: 13, color: 'var(--muted)' }}>Marathi</span>
            </span>
            {selected === 'mr' && (
              <span className="lang-check" aria-hidden="true">✓</span>
            )}
          </button>

          <button
            type="button"
            className={`lang-card ${selected === 'en' ? 'selected' : ''}`}
            onClick={() => setSelected('en')}
            aria-pressed={selected === 'en'}
          >
            <span style={{ fontSize: 28 }}>🌐</span>
            <span>
              <strong style={{ display: 'block', fontSize: 18 }}>English</strong>
              <span style={{ fontSize: 13, color: 'var(--muted)' }}>इंग्रजी</span>
            </span>
            {selected === 'en' && (
              <span className="lang-check" aria-hidden="true">✓</span>
            )}
          </button>
        </div>

        <button
          type="button"
          className="primary-btn"
          style={{ width: '100%' }}
          onClick={handleContinue}
        >
          पुढे / Continue
        </button>
      </div>
    </main>
  )
}
