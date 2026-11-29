import { useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Logo } from '../../components/ui'
import { useLocale } from '../../i18n/index.tsx'
import { usePageEntrance } from '../../motion/useGsap'

export function LanguageSelect() {
  const navigate = useNavigate()
  const { locale, setLocale } = useLocale()
  const containerRef = useRef<HTMLElement>(null)
  const [selected, setSelected] = useState<'mr' | 'en'>(() => {
    const stored = localStorage.getItem('farmer-connect-locale')
    if (stored === 'mr' || stored === 'en') return stored
    return locale
  })

  usePageEntrance(containerRef, [])

  const choose = (lang: 'mr' | 'en') => {
    setSelected(lang)
    setLocale(lang)
  }

  const handleContinue = () => {
    setLocale(selected)
    localStorage.setItem('farmer-connect-language-chosen', '1')
    navigate('/login')
  }

  return (
    <main className="login-page" ref={containerRef}>
      <div style={{ width: 'min(420px, calc(100vw - 32px))', textAlign: 'center' }}>
        <div data-fc-enter style={{ display: 'flex', justifyContent: 'center', marginBottom: 28 }}>
          <Logo />
        </div>

        <h1 data-fc-enter style={{ fontSize: 22, marginBottom: 6 }}>
          भाषा निवडा / Choose language
        </h1>
        <p data-fc-enter style={{ color: 'var(--muted)', marginBottom: 24, fontSize: 15 }}>
          तुम्ही ही भाषा नंतर सेटिंग्जमधून बदलू शकता.
        </p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 14, marginBottom: 24 }}>
          <button
            data-fc-enter
            type="button"
            className={`lang-card ${selected === 'mr' ? 'selected' : ''}`}
            onClick={() => choose('mr')}
            aria-pressed={selected === 'mr'}
          >
            <span style={{ fontSize: 24, fontWeight: 800 }}>म</span>
            <span style={{ textAlign: 'left' }}>
              <strong style={{ display: 'block', fontSize: 18 }}>मराठी</strong>
              <span style={{ fontSize: 13, color: 'var(--muted)' }}>
                शेतकरी मित्रांसाठी संपूर्ण मराठी अनुभव
              </span>
            </span>
            {selected === 'mr' && <span className="lang-check" aria-hidden="true">✓</span>}
          </button>

          <button
            data-fc-enter
            type="button"
            className={`lang-card ${selected === 'en' ? 'selected' : ''}`}
            onClick={() => choose('en')}
            aria-pressed={selected === 'en'}
          >
            <span style={{ fontSize: 22, fontWeight: 800 }}>En</span>
            <span style={{ textAlign: 'left' }}>
              <strong style={{ display: 'block', fontSize: 18 }}>English</strong>
              <span style={{ fontSize: 13, color: 'var(--muted)' }}>
                Clear English experience across all tools
              </span>
            </span>
            {selected === 'en' && <span className="lang-check" aria-hidden="true">✓</span>}
          </button>
        </div>

        <button
          data-fc-enter
          type="button"
          className="primary-btn"
          style={{ width: '100%' }}
          onClick={handleContinue}
        >
          {selected === 'mr' ? 'पुढे जा' : 'Continue'}
        </button>
      </div>
    </main>
  )
}
