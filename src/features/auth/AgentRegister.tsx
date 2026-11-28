import { useState, useRef } from 'react'
import { useNavigate } from 'react-router-dom'
import { Logo } from '../../components/ui'

const DISTRICTS = ['पुणे','नाशिक','अहमदनगर','औरंगाबाद','लातूर','सोलापूर','कोल्हापूर','सांगली']

export function AgentRegister() {
  const navigate = useNavigate()
  const fileRef  = useRef<HTMLInputElement>(null)
  const [name, setName]         = useState('')
  const [district, setDistrict] = useState('')
  const [taluka, setTaluka]     = useState('')
  const [photoName, setPhotoName] = useState('')
  const [submitting, setSubmitting] = useState(false)

  const handleSubmit = () => {
    if (!name.trim() || !district) return
    setSubmitting(true)
    setTimeout(() => {
      localStorage.setItem('fc-agent-status', 'PENDING')
      localStorage.setItem('fc-agent-name', name)
      navigate('/register/agent/pending')
    }, 800)
  }

  return (
    <main className="login-page" style={{ alignItems: 'flex-start', paddingTop: 40 }}>
      <div style={{ width: 'min(480px, calc(100vw - 32px))' }} className="fc-animate-in">
        <div style={{ display: 'flex', justifyContent: 'center', marginBottom: 24 }}>
          <Logo/>
        </div>
        <h1 style={{ textAlign: 'center', marginBottom: 6, fontSize: 20 }}>शेतसहकारी नोंदणी</h1>
        <p style={{ textAlign: 'center', color: 'var(--muted)', fontSize: 14, marginBottom: 28 }}>
          ShetSahakari Registration
        </p>

        <section className="card" style={{ padding: 24 }}>
          <div style={{ display: 'grid', gap: 16 }}>
            <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
              पूर्ण नाव *
              <input
                value={name}
                onChange={e => setName(e.target.value)}
                placeholder="उदा. सुनील देशमुख"
                style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 14 }}
              />
            </label>
            <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
              जिल्हा विनंती *
              <select
                value={district}
                onChange={e => setDistrict(e.target.value)}
                style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 14, background: 'white' }}
              >
                <option value="">जिल्हा निवडा</option>
                {DISTRICTS.map(d => <option key={d} value={d}>{d}</option>)}
              </select>
            </label>
            <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
              तालुका
              <input
                value={taluka}
                onChange={e => setTaluka(e.target.value)}
                placeholder="तालुका प्रविष्ट करा"
                style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 14 }}
              />
            </label>
            <div>
              <p style={{ fontSize: 14, fontWeight: 700, marginBottom: 8 }}>ओळखपत्र फोटो (पर्यायी)</p>
              <input
                ref={fileRef}
                type="file"
                accept="image/*"
                hidden
                onChange={e => setPhotoName(e.target.files?.[0]?.name || '')}
              />
              <button
                type="button"
                onClick={() => fileRef.current?.click()}
                className="upload-box"
                style={{ width: '100%', minHeight: 90, cursor: 'pointer' }}
              >
                {photoName ? (
                  <span style={{ color: 'var(--green-700)', fontWeight: 600, fontSize: 14 }}>
                    ✓ {photoName}
                  </span>
                ) : (
                  <>
                    <span style={{ fontSize: 24 }}>📷</span>
                    <b style={{ marginTop: 6, fontSize: 14 }}>फोटो अपलोड करा</b>
                    <small style={{ color: 'var(--muted)', fontSize: 12 }}>JPG, PNG – जास्तीत जास्त 5MB</small>
                  </>
                )}
              </button>
            </div>
          </div>
        </section>

        <button
          className="primary-btn"
          type="button"
          style={{ width: '100%', marginTop: 20 }}
          disabled={!name.trim() || !district || submitting}
          onClick={handleSubmit}
        >
          {submitting ? 'सादर करत आहे...' : 'अर्ज सादर करा'}
        </button>

        <p style={{ textAlign: 'center', marginTop: 16, fontSize: 14, color: 'var(--muted)' }}>
          आधीच खाते आहे?{' '}
          <button
            type="button"
            onClick={() => navigate('/login')}
            style={{ background: 'none', border: 'none', color: 'var(--green-700)', fontWeight: 700, fontSize: 14, cursor: 'pointer', padding: 0 }}
          >
            लॉगिन करा
          </button>
        </p>
      </div>
    </main>
  )
}
