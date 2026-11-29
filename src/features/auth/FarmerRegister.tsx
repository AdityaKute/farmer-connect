import { useEffect, useRef, useState } from 'react'
import { useNavigate, useSearchParams } from 'react-router-dom'
import { Logo } from '../../components/ui'
import { Icon } from '../../components/AppIcons'
import { useAuth } from '../../auth/AuthContext'
import { useLocale } from '../../i18n/index.tsx'
import { apiRequest, ApiError } from '../../services/api'
import { usePageEntrance } from '../../motion/useGsap'

interface LocationRow {
  id: number
  state: string
  district: string
  taluka: string
}

const CROPS = ['सोयाबीन', 'कांदा', 'गहू', 'तांदूळ', 'ज्वारी', 'बाजरी', 'कापूस', 'ऊस', 'तूर']
const IRRIGATION = ['विहीर', 'ठिबक', 'कालवा', 'पाऊस (कोरडवाहू)', 'तुषार', 'शेततळे']

const FALLBACK_DISTRICTS: Record<string, string[]> = {
  Ahmednagar: ['Rahuri', 'Sangamner', 'Shrirampur', 'Nevasa'],
  Nashik: ['Niphad', 'Lasalgaon', 'Sinnar'],
  Pune: ['Baramati', 'Junnar'],
  Latur: ['Ausa', 'Latur'],
}

export function FarmerRegister() {
  const navigate = useNavigate()
  const [params] = useSearchParams()
  const { user, registerFarmer } = useAuth()
  const { locale, setLocale, t } = useLocale()
  const scopeRef = useRef<HTMLElement>(null)

  const [step, setStep] = useState(0)
  const [name, setName] = useState(user?.name && !user.name.startsWith('User ') ? user.name : '')
  const [mobile, setMobile] = useState(params.get('mobile') || user?.mobile || '')
  const [locations, setLocations] = useState<LocationRow[]>([])
  const [district, setDistrict] = useState('Ahmednagar')
  const [taluka, setTaluka] = useState('Rahuri')
  const [village, setVillage] = useState('')
  const [crops, setCrops] = useState<string[]>(['सोयाबीन', 'कांदा'])
  const [land, setLand] = useState('2.5')
  const [irrigation, setIrrigation] = useState('विहीर')
  const [submitting, setSubmitting] = useState(false)
  const [error, setError] = useState('')

  usePageEntrance(scopeRef, [step])

  useEffect(() => {
    apiRequest<LocationRow[]>('/api/locations')
      .then(rows => {
        if (Array.isArray(rows) && rows.length > 0) {
          setLocations(rows)
          setDistrict(rows[0].district)
          setTaluka(rows[0].taluka)
        }
      })
      .catch(() => {})
  }, [])

  const districts = locations.length > 0
    ? Array.from(new Set(locations.map(l => l.district)))
    : Object.keys(FALLBACK_DISTRICTS)

  const talukas = locations.length > 0
    ? Array.from(new Set(locations.filter(l => l.district === district).map(l => l.taluka)))
    : FALLBACK_DISTRICTS[district] || ['Rahuri']

  const toggleCrop = (crop: string) => {
    setCrops(prev => (prev.includes(crop) ? (prev.length > 1 ? prev.filter(c => c !== crop) : prev) : [...prev, crop]))
  }

  const handleSubmit = async () => {
    setError('')
    if (step < 2) {
      setStep(s => s + 1)
      return
    }
    if (!/^[6-9]\d{9}$/.test(mobile.trim())) {
      setError(t('वैध १०-अंकी मोबाईल नंबर टाका.', 'Enter a valid 10-digit Indian mobile number.'))
      return
    }
    setSubmitting(true)
    try {
      await registerFarmer({
        name: name.trim(),
        mobile: mobile.trim(),
        district,
        taluka,
        village: village.trim() || taluka,
        crops: crops.join(', '),
        landAcres: Number(land) || 2.0,
        irrigation,
      })
      navigate('/farmer/dashboard', { replace: true })
    } catch (err) {
      setError(err instanceof ApiError ? err.localized(locale) : t('नोंदणी अयशस्वी.', 'Registration failed.'))
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <main ref={scopeRef} className="login-page" style={{ alignItems: 'flex-start', paddingTop: 40 }}>
      <div style={{ width: 'min(520px, calc(100vw - 32px))' }}>
        <div data-fc-enter style={{ display: 'flex', justifyContent: 'center', marginBottom: 20 }}>
          <Logo />
        </div>
        <h1 data-fc-enter style={{ textAlign: 'center', marginBottom: 20, fontSize: 22 }}>
          {t('शेतकरी नोंदणी', 'Farmer Registration')}
        </h1>

        <div data-fc-enter className="fc-stepper" aria-label={`Step ${step + 1} of 3`}>
          {[0, 1, 2].map(i => (
            <div key={i} className="fc-step">
              <div className={`fc-step-circle ${i < step ? 'done' : i === step ? 'active' : ''}`}>
                {i < step ? '✓' : i + 1}
              </div>
              {i < 2 && <div className={`fc-step-line ${i < step ? 'done' : ''}`} />}
            </div>
          ))}
        </div>

        <section data-fc-enter className="card" style={{ padding: 24 }}>
          {step === 0 && (
            <div style={{ display: 'grid', gap: 16 }}>
              <h2>{t('मूलभूत माहिती', 'Basic Details')}</h2>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                {t('पूर्ण नाव *', 'Full Name *')}
                <input
                  value={name}
                  onChange={e => setName(e.target.value)}
                  placeholder={t('उदा. रामराव पाटील', 'e.g. Ramrao Patil')}
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 15 }}
                />
              </label>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                {t('मोबाईल नंबर *', 'Mobile Number *')}
                <input
                  value={mobile}
                  onChange={e => setMobile(e.target.value.replace(/\D/g, '').slice(0, 10))}
                  placeholder="9876543210"
                  type="tel"
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 15 }}
                />
              </label>
              <div>
                <p style={{ fontSize: 14, fontWeight: 700, marginBottom: 8 }}>{t('भाषा प्राधान्य', 'Language')}</p>
                <div style={{ display: 'flex', gap: 10 }}>
                  {(['mr', 'en'] as const).map(l => (
                    <button
                      key={l}
                      type="button"
                      onClick={() => setLocale(l)}
                      style={{
                        flex: 1, minHeight: 48,
                        border: `2px solid ${locale === l ? 'var(--green-700)' : 'var(--line)'}`,
                        borderRadius: 9,
                        background: locale === l ? 'var(--green-50)' : 'var(--white)',
                        color: locale === l ? 'var(--green-800)' : 'var(--ink)',
                        fontWeight: 700,
                      }}
                    >
                      {l === 'mr' ? 'मराठी' : 'English'}
                    </button>
                  ))}
                </div>
              </div>
            </div>
          )}

          {step === 1 && (
            <div style={{ display: 'grid', gap: 14 }}>
              <h2>{t('स्थान माहिती', 'Farm Location')}</h2>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                {t('जिल्हा', 'District')}
                <select
                  value={district}
                  onChange={e => {
                    const nextDist = e.target.value
                    setDistrict(nextDist)
                    const nextTal = locations.filter(l => l.district === nextDist)[0]?.taluka ||
                      (FALLBACK_DISTRICTS[nextDist]?.[0] ?? 'Rahuri')
                    setTaluka(nextTal)
                  }}
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', background: 'var(--white)' }}
                >
                  {districts.map(d => <option key={d} value={d}>{d}</option>)}
                </select>
              </label>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                {t('तालुका', 'Taluka')}
                <select
                  value={taluka}
                  onChange={e => setTaluka(e.target.value)}
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', background: 'var(--white)' }}
                >
                  {talukas.map(tl => <option key={tl} value={tl}>{tl}</option>)}
                </select>
              </label>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                {t('गाव', 'Village')}
                <input
                  value={village}
                  onChange={e => setVillage(e.target.value)}
                  placeholder={t('तुमचे गाव', 'Village name')}
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px' }}
                />
              </label>
            </div>
          )}

          {step === 2 && (
            <div style={{ display: 'grid', gap: 16 }}>
              <h2>{t('शेती माहिती', 'Farm Details')}</h2>
              <div>
                <p style={{ fontSize: 14, fontWeight: 700, marginBottom: 8 }}>
                  {t('पिके निवडा', 'Select Crops')}
                </p>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
                  {CROPS.map(crop => (
                    <button
                      key={crop}
                      type="button"
                      onClick={() => toggleCrop(crop)}
                      style={{
                        minHeight: 44, padding: '0 14px', borderRadius: 18,
                        border: `1.5px solid ${crops.includes(crop) ? 'var(--green-700)' : 'var(--line)'}`,
                        background: crops.includes(crop) ? 'var(--green-700)' : 'var(--white)',
                        color: crops.includes(crop) ? 'var(--on-primary)' : 'var(--ink)',
                        fontSize: 14, fontWeight: 600,
                      }}
                    >
                      {crop}
                    </button>
                  ))}
                </div>
              </div>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                {t('जमीन (एकरात)', 'Land Area (Acres)')}
                <input
                  type="number"
                  step="0.5"
                  min="0"
                  value={land}
                  onChange={e => setLand(e.target.value)}
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px' }}
                />
              </label>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                {t('सिंचन प्रकार', 'Irrigation')}
                <select
                  value={irrigation}
                  onChange={e => setIrrigation(e.target.value)}
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', background: 'var(--white)' }}
                >
                  {IRRIGATION.map(opt => <option key={opt} value={opt}>{opt}</option>)}
                </select>
              </label>
            </div>
          )}

          {error && <p className="login-error" role="alert">{error}</p>}
        </section>

        <div style={{ display: 'flex', gap: 10, marginTop: 20 }}>
          {step > 0 && (
            <button className="secondary-btn" type="button" onClick={() => setStep(s => s - 1)}>
              {t('मागे', 'Back')}
            </button>
          )}
          <button
            className="primary-btn"
            type="button"
            style={{ flex: 1 }}
            disabled={submitting || (step === 0 && !name.trim())}
            onClick={() => void handleSubmit()}
          >
            {step === 2
              ? submitting
                ? t('जतन होत आहे...', 'Saving...')
                : t('नोंदणी पूर्ण करा', 'Complete Registration')
              : t('पुढे', 'Next')}
            {step < 2 && <Icon name="chevron" size={16} />}
          </button>
        </div>
      </div>
    </main>
  )
}
