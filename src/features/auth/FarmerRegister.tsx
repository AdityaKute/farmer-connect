import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Logo } from '../../components/ui'
import { Icon } from '../../components/AppIcons'

const CROPS = ['सोयाबीन','कांदा','गहू','तांदूळ','ज्वारी','बाजरी','कापूस','ऊस','मका','हरभरा','तूर','मूग']
const IRRIGATION = ['पाऊस (कोरडवाहू)','विहीर','कालवा','ठिबक','तुषार','शेततळे']
const STATES = ['महाराष्ट्र','कर्नाटक','मध्य प्रदेश','राजस्थान','गुजरात']
const DISTRICTS: Record<string, string[]> = {
  'महाराष्ट्र': ['पुणे','नाशिक','अहमदनगर','औरंगाबाद','लातूर','सोलापूर'],
  'कर्नाटक': ['बेंगळुरू','म्हैसूर','धारवाड'],
  'मध्य प्रदेश': ['भोपाळ','इंदूर','ग्वाल्हेर'],
  'राजस्थान': ['जयपूर','जोधपूर','उदयपूर'],
  'गुजरात': ['अहमदाबाद','सुरत','वडोदरा'],
}

function StepperHeader({ step, total }: { step: number; total: number }) {
  return (
    <div style={{ marginBottom: 28 }}>
      <div className="fc-stepper">
        {Array.from({ length: total }).map((_, i) => (
          <div key={i} className="fc-step">
            <div className={`fc-step-circle ${i < step ? 'done' : i === step ? 'active' : ''}`}>
              {i < step ? '✓' : i + 1}
            </div>
            {i < total - 1 && <div className={`fc-step-line ${i < step ? 'done' : ''}`}/>}
          </div>
        ))}
      </div>
      <p style={{ textAlign: 'center', fontSize: 12, color: 'var(--muted)', marginTop: 8 }}>
        टप्पा {step + 1} / {total}
      </p>
      <div style={{ height: 4, background: 'var(--line)', borderRadius: 2, marginTop: 6 }}>
        <div style={{
          height: '100%', background: 'var(--green-700)', borderRadius: 2,
          width: `${((step + 1) / total) * 100}%`, transition: 'width 300ms ease',
        }}/>
      </div>
    </div>
  )
}

export function FarmerRegister() {
  const navigate = useNavigate()
  const [step, setStep] = useState(0)
  const [done, setDone] = useState(false)

  // Step 1
  const [name, setName]       = useState('')
  const [langPref, setLangPref] = useState<'mr'|'en'>('mr')

  // Step 2
  const [state, setState]     = useState('')
  const [district, setDistrict] = useState('')
  const [taluka, setTaluka]   = useState('')
  const [village, setVillage] = useState('')

  // Step 3
  const [crops, setCrops]     = useState<string[]>([])
  const [land, setLand]       = useState('')
  const [irrigation, setIrrigation] = useState('')

  const toggleCrop = (crop: string) =>
    setCrops(prev => prev.includes(crop) ? prev.filter(c => c !== crop) : [...prev, crop])

  const saveAndNext = () => {
    const draft = { name, langPref, state, district, taluka, village, crops, land, irrigation }
    localStorage.setItem('fc-farmer-register-draft', JSON.stringify(draft))
    if (step < 2) {
      setStep(s => s + 1)
    } else {
      setDone(true)
    }
  }

  if (done) {
    return (
      <main className="login-page">
        <div style={{ width: 'min(480px, calc(100vw - 32px))', textAlign: 'center' }}>
          <div style={{ marginBottom: 24 }}>
            <svg width="80" height="80" viewBox="0 0 80 80" fill="none" aria-hidden="true">
              <circle cx="40" cy="40" r="40" fill="#e1f3e7"/>
              <path
                d="M22 42l12 12 24-24"
                stroke="var(--green-700)" strokeWidth="4"
                strokeLinecap="round" strokeLinejoin="round"
                strokeDasharray="40" strokeDashoffset="40"
                style={{ animation: 'fc-draw-check 600ms ease forwards' }}
              />
            </svg>
          </div>
          <h1 style={{ fontSize: 22, marginBottom: 10 }}>नोंदणी यशस्वी! 🎉</h1>
          <p style={{ color: 'var(--muted)', fontSize: 14, marginBottom: 24 }}>
            तुमची शेतकरी म्हणून नोंदणी झाली आहे. आता लॉगिन करा.
          </p>
          <button className="primary-btn" style={{ width: '100%' }} onClick={() => navigate('/login')}>
            लॉगिन करा
          </button>
        </div>
      </main>
    )
  }

  return (
    <main className="login-page" style={{ alignItems: 'flex-start', paddingTop: 40 }}>
      <div style={{ width: 'min(520px, calc(100vw - 32px))' }} className="fc-animate-in">
        <div style={{ display: 'flex', justifyContent: 'center', marginBottom: 24 }}>
          <Logo/>
        </div>
        <h1 style={{ textAlign: 'center', marginBottom: 24, fontSize: 20 }}>
          शेतकरी नोंदणी
        </h1>

        <StepperHeader step={step} total={3}/>

        <section className="card" style={{ padding: 24 }}>
          {step === 0 && (
            <div style={{ display: 'grid', gap: 16 }}>
              <h2 style={{ marginBottom: 4 }}>मूलभूत माहिती</h2>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                पूर्ण नाव *
                <input
                  value={name}
                  onChange={e => setName(e.target.value)}
                  placeholder="उदा. राजेश पाटील"
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 14 }}
                />
              </label>
              <div>
                <p style={{ fontSize: 14, fontWeight: 700, marginBottom: 10 }}>भाषा प्राधान्य</p>
                <div style={{ display: 'flex', gap: 10 }}>
                  {(['mr','en'] as const).map(l => (
                    <button
                      key={l}
                      type="button"
                      onClick={() => setLangPref(l)}
                      style={{
                        flex: 1, minHeight: 48, border: `2px solid ${langPref === l ? 'var(--green-700)' : 'var(--line)'}`,
                        borderRadius: 9, background: langPref === l ? 'var(--green-50)' : 'white',
                        color: langPref === l ? 'var(--green-800)' : 'var(--ink)', fontWeight: 700, fontSize: 14,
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
              <h2 style={{ marginBottom: 4 }}>स्थान माहिती</h2>
              {[
                { label: 'राज्य', val: state, set: setState, opts: STATES },
                { label: 'जिल्हा', val: district, set: setDistrict, opts: state ? (DISTRICTS[state] || []) : [] },
              ].map(({ label, val, set, opts }) => (
                <label key={label} style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                  {label}
                  <select
                    value={val}
                    onChange={e => set(e.target.value)}
                    style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 14, background: 'white' }}
                  >
                    <option value="">{label} निवडा</option>
                    {opts.map(o => <option key={o} value={o}>{o}</option>)}
                  </select>
                </label>
              ))}
              {[
                { label: 'तालुका', val: taluka, set: setTaluka },
                { label: 'गाव', val: village, set: setVillage },
              ].map(({ label, val, set }) => (
                <label key={label} style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                  {label}
                  <input
                    value={val}
                    onChange={e => set(e.target.value)}
                    placeholder={`${label} प्रविष्ट करा`}
                    style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 14 }}
                  />
                </label>
              ))}
            </div>
          )}

          {step === 2 && (
            <div style={{ display: 'grid', gap: 16 }}>
              <h2 style={{ marginBottom: 4 }}>शेती माहिती</h2>
              <div>
                <p style={{ fontSize: 14, fontWeight: 700, marginBottom: 10 }}>पिके निवडा (एकापेक्षा जास्त)</p>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
                  {CROPS.map(crop => (
                    <button
                      key={crop}
                      type="button"
                      onClick={() => toggleCrop(crop)}
                      style={{
                        minHeight: 44, padding: '0 14px', borderRadius: 18,
                        border: `1.5px solid ${crops.includes(crop) ? 'var(--green-700)' : 'var(--line)'}`,
                        background: crops.includes(crop) ? 'var(--green-700)' : 'white',
                        color: crops.includes(crop) ? 'white' : 'var(--ink)',
                        fontSize: 14, fontWeight: 600,
                      }}
                    >
                      {crop}
                    </button>
                  ))}
                </div>
              </div>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                जमीन (एकरात)
                <input
                  type="number"
                  value={land}
                  onChange={e => setLand(e.target.value)}
                  placeholder="उदा. 2.5"
                  min="0"
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 14 }}
                />
              </label>
              <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700 }}>
                सिंचन प्रकार
                <select
                  value={irrigation}
                  onChange={e => setIrrigation(e.target.value)}
                  style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 14, background: 'white' }}
                >
                  <option value="">निवडा</option>
                  {IRRIGATION.map(opt => <option key={opt} value={opt}>{opt}</option>)}
                </select>
              </label>
            </div>
          )}
        </section>

        <div style={{ display: 'flex', gap: 10, marginTop: 20 }}>
          {step > 0 && (
            <button className="secondary-btn" type="button" onClick={() => setStep(s => s - 1)}>
              <span style={{ display: 'inline-flex', transform: 'rotate(180deg)' }}><Icon name="chevron" size={16}/></span> मागे
            </button>
          )}
          <button
            className="primary-btn"
            type="button"
            style={{ flex: 1 }}
            disabled={step === 0 && !name.trim()}
            onClick={saveAndNext}
          >
            {step === 2 ? 'नोंदणी पूर्ण करा' : 'पुढे'}
            {step < 2 && <Icon name="chevron" size={16}/>}
          </button>
        </div>

        <p style={{ textAlign: 'center', marginTop: 20, fontSize: 14, color: 'var(--muted)' }}>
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
