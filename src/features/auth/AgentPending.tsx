import { useNavigate } from 'react-router-dom'
import { Logo } from '../../components/ui'

type StepStatus = 'done' | 'active' | 'pending'

const STEPS = [
  { label: 'अर्ज सादर', desc: 'तुमचा अर्ज यशस्वीरित्या प्राप्त झाला आहे.' },
  { label: 'पुनरावलोकन', desc: 'प्रशासक तुमच्या अर्जाचे पुनरावलोकन करत आहेत.' },
  { label: 'मंजूर', desc: 'मंजुरी झाल्यावर SMS व ईमेल येईल.' },
]

export function AgentPending() {
  const navigate = useNavigate()
  const agentStatus: string = localStorage.getItem('fc-agent-status') || 'PENDING'
  const agentName: string   = localStorage.getItem('fc-agent-name') || 'अर्जदार'

  const currentStep = agentStatus === 'ACTIVE' ? 2 : 1

  const getStatus = (index: number): StepStatus => {
    if (index < currentStep) return 'done'
    if (index === currentStep) return 'active'
    return 'pending'
  }

  return (
    <main className="login-page fc-animate-in">
      <div style={{ width: 'min(460px, calc(100vw - 32px))', textAlign: 'center' }}>
        <div style={{ display: 'flex', justifyContent: 'center', marginBottom: 28 }}>
          <Logo/>
        </div>

        <div style={{
          width: 72, height: 72, borderRadius: '50%', background: '#fff2d7',
          display: 'grid', placeItems: 'center', margin: '0 auto 20px', fontSize: 32,
        }}>
          ⏳
        </div>

        <h1 style={{ fontSize: 20, marginBottom: 8 }}>अर्ज प्रलंबित आहे</h1>
        <p style={{ color: 'var(--muted)', fontSize: 14, marginBottom: 32, lineHeight: 1.6 }}>
          {agentName}, तुमचा शेतसहकारी अर्ज प्राप्त झाला आहे.<br/>
          पुनरावलोकन पूर्ण झाल्यावर तुम्हाला सूचित केले जाईल.
        </p>

        <section className="card" style={{ padding: '24px 28px', textAlign: 'left', marginBottom: 24 }}>
          <div className="fc-timeline">
            {STEPS.map((step, i) => {
              const status = getStatus(i)
              return (
                <div key={i} className="fc-timeline-step">
                  <div className="fc-timeline-left">
                    <div className={`fc-timeline-dot ${status}`}>
                      {status === 'done' && <span style={{ fontSize: 10 }}>✓</span>}
                      {status === 'active' && <span style={{ width: 8, height: 8, borderRadius: '50%', background: 'white', display: 'block' }}/>}
                    </div>
                    {i < STEPS.length - 1 && <div className={`fc-timeline-line ${status === 'done' ? 'done' : ''}`}/>}
                  </div>
                  <div className="fc-timeline-body">
                    <h3 style={{
                      color: status === 'pending' ? 'var(--muted)' : 'var(--ink)',
                      fontWeight: status === 'active' ? 800 : 600,
                    }}>
                      {status === 'active' && '● '}{step.label}
                    </h3>
                    <p>{step.desc}</p>
                  </div>
                </div>
              )
            })}
          </div>
        </section>

        {agentStatus === 'ACTIVE' ? (
          <button className="primary-btn" style={{ width: '100%' }} onClick={() => navigate('/login')}>
            लॉगिन करा
          </button>
        ) : (
          <button className="secondary-btn" style={{ width: '100%' }} onClick={() => navigate('/login')}>
            लॉगिन पृष्ठावर जा
          </button>
        )}

        <p style={{ marginTop: 16, fontSize: 12, color: 'var(--muted)' }}>
          सहाय्यासाठी: support@farmerconnect.in
        </p>
      </div>
    </main>
  )
}
