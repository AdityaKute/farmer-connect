import { useState } from 'react'
import { Card, SectionTitle, EmptyState, BottomSheet } from '../../../components/ui'
import { Icon } from '../../../components/AppIcons'

interface Campaign {
  id: string
  title: string
  organiser: string
  goal: number
  raised: number
  daysLeft: number
  image: string
}

const CAMPAIGNS: Campaign[] = [
  {
    id: 'c1',
    title: 'पूरग्रस्त शेतकऱ्यांसाठी बियाणे मदत',
    organiser: 'किसान सेवा संस्था, सांगली',
    goal: 500000,
    raised: 312000,
    daysLeft: 18,
    image: '🌊',
  },
  {
    id: 'c2',
    title: 'ठिबक सिंचन यंत्रणा बसवण्यासाठी निधी',
    organiser: 'ग्रामशेती विकास मंडळ, नाशिक',
    goal: 250000,
    raised: 189000,
    daysLeft: 7,
    image: '💧',
  },
  {
    id: 'c3',
    title: 'शेतकरी मुलांसाठी शिष्यवृत्ती निधी',
    organiser: 'भारत कृषी फाउंडेशन',
    goal: 1000000,
    raised: 672000,
    daysLeft: 45,
    image: '📚',
  },
]

const AMOUNT_CHIPS = [100, 500, 1000, 2000]

function formatIndian(n: number): string {
  const str = String(Math.round(n))
  if (str.length <= 3) return str
  const last3 = str.slice(-3)
  const rest   = str.slice(0, -3)
  const groups = []
  let i = rest.length
  while (i > 0) {
    groups.unshift(rest.slice(Math.max(0, i - 2), i))
    i -= 2
  }
  return groups.join(',') + ',' + last3
}

export function FarmerFundraising() {
  const [selectedCampaign, setSelectedCampaign] = useState<Campaign | null>(null)
  const [amount, setAmount]   = useState<number | null>(null)
  const [custom, setCustom]   = useState('')
  const [step, setStep]       = useState<'pick' | 'review' | 'done'>('pick')

  const openSheet = (c: Campaign) => {
    setSelectedCampaign(c)
    setAmount(null)
    setCustom('')
    setStep('pick')
  }

  const closeSheet = () => {
    setSelectedCampaign(null)
    setStep('pick')
  }

  const finalAmount = amount ?? (custom ? parseInt(custom, 10) : 0)

  return (
    <div className="content narrow-content fc-animate-in">
      <div className="page-heading">
        <div>
          <p className="eyebrow">सामूहिक निधी</p>
          <h1>निधी संकलन</h1>
        </div>
      </div>

      {CAMPAIGNS.length === 0 ? (
        <EmptyState
          icon={<Icon name="seed" size={28}/>}
          title="कोणतीही मोहीम नाही"
          body="सध्या कोणतीही निधी मोहीम उपलब्ध नाही."
        />
      ) : (
        <div className="fc-stagger" style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          {CAMPAIGNS.map(camp => {
            const pct = Math.min(100, Math.round((camp.raised / camp.goal) * 100))
            return (
              <Card key={camp.id} className="form-card">
                <div style={{ display: 'flex', gap: 16, alignItems: 'flex-start' }}>
                  <div style={{
                    width: 56, height: 56, borderRadius: 14, background: 'var(--green-50)',
                    display: 'grid', placeItems: 'center', fontSize: 28, flexShrink: 0,
                  }}>
                    {camp.image}
                  </div>
                  <div style={{ flex: 1 }}>
                    <h3 style={{ fontSize: 15, lineHeight: 1.4, marginBottom: 4 }}>{camp.title}</h3>
                    <p style={{ fontSize: 12, color: 'var(--muted)' }}>{camp.organiser}</p>
                  </div>
                </div>

                <div style={{ marginTop: 16 }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 14, marginBottom: 6 }}>
                    <span style={{ fontWeight: 700, color: 'var(--green-700)' }}>
                      ₹{formatIndian(camp.raised)}
                    </span>
                    <span style={{ color: 'var(--muted)' }}>
                      ₹{formatIndian(camp.goal)} लक्ष्य
                    </span>
                  </div>
                  <div
                    className="fc-progress-bar"
                    role="progressbar"
                    aria-valuenow={pct}
                    aria-valuemin={0}
                    aria-valuemax={100}
                    aria-label={`${pct}% उद्दिष्ट पूर्ण`}
                  >
                    <div
                      className="fc-progress-fill"
                      style={{ '--progress-target': `${pct}%` } as React.CSSProperties}
                    />
                  </div>
                  <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 12, color: 'var(--muted)', marginTop: 4 }}>
                    <span>{pct}% पूर्ण</span>
                    <span style={{ color: camp.daysLeft <= 7 ? 'var(--red)' : 'var(--muted)', fontWeight: camp.daysLeft <= 7 ? 700 : 400 }}>
                      {camp.daysLeft} दिवस शिल्लक
                    </span>
                  </div>
                </div>

                <button
                  className="primary-btn"
                  type="button"
                  style={{ width: '100%', marginTop: 16 }}
                  onClick={() => openSheet(camp)}
                >
                  योगदान द्या
                </button>
              </Card>
            )
          })}
        </div>
      )}

      <BottomSheet
        open={!!selectedCampaign}
        onClose={closeSheet}
        title={step === 'done' ? undefined : selectedCampaign?.title}
      >
        {selectedCampaign && (
          <>
            {step === 'pick' && (
              <div>
                <p style={{ fontSize: 14, color: 'var(--muted)', marginBottom: 16 }}>
                  रक्कम निवडा किंवा प्रविष्ट करा
                </p>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10, marginBottom: 16 }}>
                  {AMOUNT_CHIPS.map(chip => (
                    <button
                      key={chip}
                      type="button"
                      onClick={() => { setAmount(chip); setCustom('') }}
                      style={{
                        minHeight: 52, border: `2px solid ${amount === chip ? 'var(--green-700)' : 'var(--line)'}`,
                        borderRadius: 10, background: amount === chip ? 'var(--green-50)' : 'white',
                        color: amount === chip ? 'var(--green-800)' : 'var(--ink)',
                        fontSize: 16, fontWeight: 800,
                      }}
                    >
                      ₹{formatIndian(chip)}
                    </button>
                  ))}
                </div>
                <label style={{ display: 'grid', gap: 6, fontSize: 14, fontWeight: 700, marginBottom: 20 }}>
                  इतर रक्कम (₹)
                  <input
                    type="number"
                    value={custom}
                    onChange={e => { setCustom(e.target.value); setAmount(null) }}
                    placeholder="रक्कम प्रविष्ट करा"
                    min="1"
                    style={{ height: 48, border: '1.5px solid var(--line)', borderRadius: 9, padding: '0 12px', fontSize: 14 }}
                  />
                </label>
                <button
                  className="primary-btn"
                  style={{ width: '100%' }}
                  disabled={finalAmount <= 0}
                  onClick={() => setStep('review')}
                >
                  पुढे — ₹{finalAmount > 0 ? formatIndian(finalAmount) : '—'}
                </button>
              </div>
            )}

            {step === 'review' && (
              <div style={{ textAlign: 'center' }}>
                <p style={{ fontSize: 14, color: 'var(--muted)', marginBottom: 8 }}>तुम्ही देणार आहात</p>
                <p style={{ fontSize: 32, fontWeight: 800, color: 'var(--green-700)', marginBottom: 4 }}>
                  ₹{formatIndian(finalAmount)}
                </p>
                <p style={{ fontSize: 14, marginBottom: 24 }}>{selectedCampaign.title}</p>
                <button
                  className="primary-btn"
                  style={{ width: '100%', marginBottom: 10 }}
                  onClick={() => setStep('done')}
                >
                  पेमेंट करा
                </button>
                <button
                  className="secondary-btn"
                  style={{ width: '100%' }}
                  onClick={() => setStep('pick')}
                >
                  मागे जा
                </button>
              </div>
            )}

            {step === 'done' && (
              <div style={{ textAlign: 'center', padding: '20px 0' }}>
                <div style={{ fontSize: 48, marginBottom: 16 }}>🚧</div>
                <h2 style={{ marginBottom: 10 }}>लवकरच येत आहे!</h2>
                <p style={{ fontSize: 14, color: 'var(--muted)', marginBottom: 24, lineHeight: 1.6 }}>
                  पेमेंट सुविधा लवकरच उपलब्ध होईल.<br/>
                  तुमची देणगी नोंदली जाईल.
                </p>
                <button className="primary-btn" style={{ width: '100%' }} onClick={closeSheet}>
                  बंद करा
                </button>
              </div>
            )}
          </>
        )}
      </BottomSheet>
    </div>
  )
}
